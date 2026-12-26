import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pracownia_raglanu/engine/raglan_engine.dart';
import 'package:pracownia_raglanu/engine/raglan_models.dart';
import 'package:pracownia_raglanu/services/auth_allowlist_service.dart';
import 'package:pracownia_raglanu/services/cloud_projects_service.dart';
import 'package:pracownia_raglanu/services/gemini_knitting_service.dart';
import 'package:pracownia_raglanu/ui/patterns_list_view.dart';
import 'package:pracownia_raglanu/ui/studio_shell.dart';
import 'package:pracownia_raglanu/ui/studio_theme.dart';
import 'package:pracownia_raglanu/ui/tab_setup.dart';
import 'package:pracownia_raglanu/ui/tab_steps.dart';
import 'package:pracownia_raglanu/ui/tab_verifier_assistant.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeUser implements User {
  FakeUser({
    required this.uid,
    required this.email,
    this.emailVerified = true,
  });

  @override
  final String uid;

  @override
  final String? email;

  @override
  final bool emailVerified;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeAuthAllowlistService extends ChangeNotifier
    implements AuthAllowlistService {
  FakeAuthAllowlistService({AuthSessionState? initialState})
    : _state = initialState ?? const AuthSessionState(cloudConfigured: true);

  AuthSessionState _state;
  int signInCalls = 0;
  int signOutCalls = 0;
  int recheckCalls = 0;

  @override
  AuthSessionState get state => _state;

  void setSessionState(AuthSessionState next) {
    _state = next;
    notifyListeners();
  }

  @override
  Future<void> signInWithGoogle() async {
    signInCalls++;
  }

  @override
  Future<void> signOut() async {
    signOutCalls++;
    _state = AuthSessionState(cloudConfigured: _state.cloudConfigured);
    notifyListeners();
  }

  @override
  Future<void> recheckAccess() async {
    recheckCalls++;
  }

  @override
  Future<List<AllowedUserRecord>> listAllowedUsers() async => const [];

  @override
  Future<String?> addAllowedUser({
    required String rawEmail,
    required String displayName,
  }) async => null;

  @override
  Future<String?> removeAllowedUser(String emailLower) async => null;
}

class FakeCloudProjectsService implements CloudProjectsService {
  FakeCloudProjectsService({
    required this.authService,
    List<SavedCloudProject>? initialProjects,
  }) : store = List<SavedCloudProject>.from(initialProjects ?? const []);

  @override
  final AuthAllowlistService authService;

  final List<SavedCloudProject> store;
  final List<
    ({
      String projectId,
      RaglanConfig config,
      int lastCompletedBodyRow,
      int lastCompletedSleeveRow,
      String notes,
    })
  >
  savedPayloads = [];

  int listCalls = 0;
  int saveCalls = 0;
  int deleteCalls = 0;
  int activeSaves = 0;
  int maxConcurrentSaves = 0;
  int _clockTick = 0;
  Future<String?> Function(String projectId, RaglanConfig config)? onSaveHook;

  @override
  bool get canSync =>
      authService.state.isAuthorized &&
      authService.state.user != null &&
      authService.state.emailLower != null;

  String _safeId(String raw) {
    final cleaned = raw.replaceAll(RegExp(r'[^a-zA-Z0-9_\-]'), '_');
    final trimmed = cleaned.length > 64 ? cleaned.substring(0, 64) : cleaned;
    return trimmed.isEmpty ? 'projekt_1' : trimmed;
  }

  @override
  String? docIdForCurrentUser(String rawProjectId) {
    final user = authService.state.user;
    if (user == null) return null;
    final prefix = '${user.uid}_';
    final base = rawProjectId.startsWith(prefix)
        ? rawProjectId.substring(prefix.length)
        : rawProjectId;
    return '$prefix${_safeId(base)}';
  }

  @override
  Future<List<SavedCloudProject>> listProjects() async {
    listCalls++;
    if (!canSync) return const [];
    final uid = authService.state.user!.uid;
    final copy = store.where((p) => p.ownerId == uid).toList();
    copy.sort((a, b) {
      final ad =
          a.updatedAt ?? a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bd =
          b.updatedAt ?? b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bd.compareTo(ad);
    });
    return copy;
  }

  @override
  Future<String?> saveProject({
    required String projectId,
    required RaglanConfig config,
    required int lastCompletedBodyRow,
    required int lastCompletedSleeveRow,
    String notes = '',
  }) async {
    saveCalls++;
    if (!canSync) {
      return 'Zapisywanie wymaga zalogowania na zatwierdzone konto.';
    }
    final user = authService.state.user!;
    final emailLower = authService.state.emailLower!;
    final docId = docIdForCurrentUser(projectId)!;
    final cleanTitle = config.titlePl.trim().isEmpty
        ? 'Projekt raglanowy'
        : (config.titlePl.trim().length > kMaxPatternTitleLength
              ? config.titlePl.trim().substring(0, kMaxPatternTitleLength)
              : config.titlePl.trim());
    final syncedConfig = config.copyWith(titlePl: cleanTitle);

    activeSaves++;
    maxConcurrentSaves = math.max(maxConcurrentSaves, activeSaves);
    savedPayloads.add((
      projectId: docId,
      config: syncedConfig,
      lastCompletedBodyRow: lastCompletedBodyRow,
      lastCompletedSleeveRow: lastCompletedSleeveRow,
      notes: notes,
    ));

    try {
      final hookResult = onSaveHook != null
          ? await onSaveHook!(docId, syncedConfig)
          : null;
      if (hookResult != null) return hookResult;

      final compiled = RaglanEngine.calculatePattern(syncedConfig);
      final clamped = clampContiguousProgress(
        compiled,
        lastBodyRow: lastCompletedBodyRow,
        lastSleeveRow: lastCompletedSleeveRow,
      );
      final hasSleeves = syncedConfig.garmentType != GarmentType.hat &&
          compiled.sleeveRows.isNotEmpty;
      final completedBodyCount =
          compiled.rows.where((r) => r.rowNumber <= clamped.body).length;
      final completedSleeveCount = hasSleeves
          ? compiled.sleeveRows
                .where((r) => r.rowNumber <= clamped.sleeve)
                .length
          : 0;
      final totalSleeveCount = hasSleeves ? compiled.sleeveRows.length : 0;

      _clockTick++;
      final now = DateTime(2026, 12, 25, 12, 0, _clockTick);
      final existingIdx = store.indexWhere((p) => p.projectId == docId);
      final saved = SavedCloudProject(
        projectId: docId,
        ownerId: user.uid,
        ownerEmail: emailLower,
        titlePl: cleanTitle,
        garmentType: syncedConfig.garmentType,
        config: syncedConfig,
        lastCompletedBodyRow: clamped.body,
        lastCompletedSleeveRow: clamped.sleeve,
        notes: notes,
        createdAt: existingIdx >= 0 ? store[existingIdx].createdAt : now,
        updatedAt: now,
        completedBodyCount: completedBodyCount,
        totalBodyCount: compiled.rows.length,
        completedSleeveCount: completedSleeveCount,
        totalSleeveCount: totalSleeveCount,
      );
      if (existingIdx >= 0) {
        store[existingIdx] = saved;
      } else {
        store.add(saved);
      }
      return null;
    } finally {
      activeSaves--;
    }
  }

  @override
  Future<String?> renameProject({
    required SavedCloudProject project,
    required String newTitlePl,
  }) {
    return saveProject(
      projectId: project.projectId,
      config: project.config.copyWith(titlePl: newTitlePl),
      lastCompletedBodyRow: project.lastCompletedBodyRow,
      lastCompletedSleeveRow: project.lastCompletedSleeveRow,
      notes: project.notes,
    );
  }

  @override
  Future<String?> deleteProject(String projectId) async {
    deleteCalls++;
    if (!canSync) return 'Usuwanie wymaga zalogowania na zatwierdzone konto.';
    final docId = docIdForCurrentUser(projectId)!;
    store.removeWhere((p) => p.projectId == docId);
    return null;
  }
}

class FakeGeminiKnittingService implements GeminiKnittingService {
  FakeGeminiKnittingService({required this.authService});

  @override
  final AuthAllowlistService authService;

  int extractCalls = 0;
  int askCalls = 0;
  ImageExtractionResult? nextImageResult;
  String nextChatReply = 'Masz wystarczający zapas włóczki.';

  @override
  bool get isAvailable => authService.state.isAuthorized;

  @override
  Future<ImageExtractionResult> extractConfigFromImage({
    required Uint8List bytes,
    required String mimeType,
    String userNote = '',
  }) async {
    extractCalls++;
    return nextImageResult ??
        const ImageExtractionResult(
          patch: {'gaugeSts': 22.0},
          summaryPl: 'Odczytano próbkę 22 o./10 cm.',
        );
  }

  @override
  Future<String> askKnittingCoach({
    required List<KnittingChatMessage> history,
    required String message,
    required CompiledPattern pattern,
  }) async {
    askCalls++;
    return nextChatReply;
  }
}

SavedCloudProject _makeSavedProject({
  required String projectId,
  required String uid,
  String ownerEmail = 'knitter@example.com',
  required RaglanConfig config,
  int lastCompletedBodyRow = 0,
  int lastCompletedSleeveRow = 0,
  String notes = '',
  DateTime? createdAt,
  DateTime? updatedAt,
}) {
  final compiled = RaglanEngine.calculatePattern(config);
  final clamped = clampContiguousProgress(
    compiled,
    lastBodyRow: lastCompletedBodyRow,
    lastSleeveRow: lastCompletedSleeveRow,
  );
  final hasSleeves =
      config.garmentType != GarmentType.hat && compiled.sleeveRows.isNotEmpty;
  final completedBodyCount =
      compiled.rows.where((r) => r.rowNumber <= clamped.body).length;
  final completedSleeveCount = hasSleeves
      ? compiled.sleeveRows.where((r) => r.rowNumber <= clamped.sleeve).length
      : 0;
  final totalSleeveCount = hasSleeves ? compiled.sleeveRows.length : 0;
  return SavedCloudProject(
    projectId: projectId,
    ownerId: uid,
    ownerEmail: ownerEmail,
    titlePl: config.titlePl,
    garmentType: config.garmentType,
    config: config,
    lastCompletedBodyRow: clamped.body,
    lastCompletedSleeveRow: clamped.sleeve,
    notes: notes,
    createdAt: createdAt ?? DateTime(2026, 12, 20, 10, 0),
    updatedAt: updatedAt ?? DateTime(2026, 12, 24, 15, 30),
    completedBodyCount: completedBodyCount,
    totalBodyCount: compiled.rows.length,
    completedSleeveCount: completedSleeveCount,
    totalSleeveCount: totalSleeveCount,
  );
}

Widget _wrapStudio({
  required FakeAuthAllowlistService auth,
  required FakeCloudProjectsService cloud,
  FakeGeminiKnittingService? gemini,
}) {
  return MaterialApp(
    theme: buildStudioTheme(Brightness.light),
    home: StudioShell(
      isDark: false,
      onToggleTheme: () {},
      authService: auth,
      cloudService: cloud,
      geminiService: gemini ?? FakeGeminiKnittingService(authService: auth),
    ),
  );
}

void _setViewport(WidgetTester tester, {Size size = const Size(1280, 900)}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

final Uint8List _png1x1 = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
);

Finder _fieldByLabel(String label) => find.widgetWithText(TextField, label);

TextField _textFieldByLabel(WidgetTester tester, String label) =>
    tester.widget<TextField>(_fieldByLabel(label));

Future<void> _pumpSteps(WidgetTester tester, {int count = 8}) async {
  for (var i = 0; i < count; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> _tapNavTab(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(
      of: find.byType(NavigationRail),
      matching: find.text(label),
    ),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('D-01 / D-02 / D-03: access control & unauthorized UX', () {
    testWidgets(
      'unauthorized signed-in user sees admin email and keys on all 4 screens, zero cloud calls, and RAM calculator works',
      (tester) async {
        _setViewport(tester);
        final unauthUser = FakeUser(uid: 'u_unauth', email: 'obca@example.com');
        final auth = FakeAuthAllowlistService(
          initialState: AuthSessionState(
            cloudConfigured: true,
            user: unauthUser,
            isAuthorized: false,
            errorPl: 'To konto nie znajduje się na liście dostępu.',
          ),
        );
        final cloud = FakeCloudProjectsService(authService: auth);
        await tester.pumpWidget(_wrapStudio(auth: auth, cloud: cloud));
        await _pumpSteps(tester, count: 4);

        expect(cloud.listCalls, 0);
        expect(cloud.saveCalls, 0);
        expect(find.textContaining('Tryb bez logowania'), findsNothing);

        // Verify all 3 IndexedStack tabs simultaneously mount UnauthorizedAccessPanel with all 4 keys
        for (final tabType in const [
          TabSetupView,
          TabStepsView,
          TabVerifierAssistantView,
        ]) {
          final scope = find.byType(tabType, skipOffstage: false);
          expect(scope, findsOneWidget);
          expect(
            find.descendant(
              of: scope,
              matching: find.text(kAdminEmailLower, skipOffstage: false),
              skipOffstage: false,
            ),
            findsOneWidget,
          );
          for (final key in const [
            Key('access_denied_signout_btn'),
            Key('access_denied_recheck_btn'),
            Key('access_denied_mailto_btn'),
            Key('access_denied_copy_email_btn'),
          ]) {
            expect(
              find.descendant(
                of: scope,
                matching: find.byKey(key, skipOffstage: false),
                skipOffstage: false,
              ),
              findsOneWidget,
            );
          }
        }

        // Calculator still reacts in RAM (gauge 18 -> 22 changes cast-on / summary)
        final beforeSummary = RaglanEngine.calculatePattern(
          builtInPresets['wife_turquoise_cardigan']!,
        ).summary.castOnTotal;
        final afterSummary = RaglanEngine.calculatePattern(
          builtInPresets['wife_turquoise_cardigan']!.copyWith(gaugeSts: 22.0),
        ).summary.castOnTotal;
        expect(afterSummary, isNot(equals(beforeSummary)));
        expect(find.text('$beforeSummary o.'), findsWidgets);
        await tester.enterText(_fieldByLabel('Oczka na 10 cm'), '22');
        await tester.pump(const Duration(milliseconds: 150));
        expect(find.text('$afterSummary o.'), findsWidgets);
        expect(cloud.saveCalls, 0);

        // PatternsListView shows full UnauthorizedAccessPanel
        await tester.tap(find.byKey(const Key('appbar_patterns_list_btn')));
        await _pumpSteps(tester, count: 4);
        final listScope = find.byType(PatternsListView);
        expect(listScope, findsOneWidget);
        expect(
          find.descendant(
            of: listScope,
            matching: find.text(kAdminEmailLower),
          ),
          findsOneWidget,
        );
        for (final key in const [
          Key('access_denied_signout_btn'),
          Key('access_denied_recheck_btn'),
          Key('access_denied_mailto_btn'),
          Key('access_denied_copy_email_btn'),
        ]) {
          expect(
            find.descendant(of: listScope, matching: find.byKey(key)),
            findsOneWidget,
          );
        }
        expect(find.textContaining('Tryb bez logowania'), findsNothing);
        expect(cloud.listCalls, 0);
        expect(cloud.saveCalls, 0);

        // isCheckingAccess=true shows spinner and checking copy without error
        auth.setSessionState(
          AuthSessionState(
            cloudConfigured: true,
            user: unauthUser,
            isCheckingAccess: true,
            isAuthorized: false,
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.byType(CircularProgressIndicator), findsWidgets);
        expect(find.text('Sprawdzam uprawnienia konta...'), findsOneWidget);
        expect(find.text('Brak dostępu do bazy wzorów'), findsNothing);

        // Return to denied state and tap sign out on UnauthorizedAccessPanel -> D-08 reset
        auth.setSessionState(
          AuthSessionState(
            cloudConfigured: true,
            user: unauthUser,
            isAuthorized: false,
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));
        await tester.tap(
          find.descendant(
            of: listScope,
            matching: find.byKey(const Key('access_denied_signout_btn')),
          ),
        );
        await _pumpSteps(tester, count: 4);
        expect(auth.signOutCalls, 1);
        expect(
          find.text(builtInPresets['wife_turquoise_cardigan']!.titlePl),
          findsWidgets,
        );
      },
    );
  });

  group('D-04 / D-05: auto-save debounce, flush & serialization', () {
    testWidgets(
      'no presets or manual save banner; debounces 800ms title / 350ms rows, flushes on list open, serializes concurrent saves',
      (tester) async {
        _setViewport(tester);
        final user = FakeUser(uid: 'u1', email: 'ania@example.com');
        final auth = FakeAuthAllowlistService(
          initialState: AuthSessionState(
            cloudConfigured: true,
            user: user,
            isAuthorized: true,
          ),
        );
        final starter = builtInPresets['wife_turquoise_cardigan']!;
        final cloud = FakeCloudProjectsService(
          authService: auth,
          initialProjects: [
            _makeSavedProject(
              projectId: 'u1_p1',
              uid: 'u1',
              ownerEmail: 'ania@example.com',
              config: starter,
            ),
          ],
        );

        await tester.pumpWidget(_wrapStudio(auth: auth, cloud: cloud));
        await _pumpSteps(tester, count: 6);
        expect(find.text('Gotowe projekty startowe'), findsNothing);
        expect(cloud.saveCalls, 0);

        // Title edit debounces at 800ms
        await tester.enterText(_fieldByLabel('Nazwa wzoru'), 'Kardigan A');
        await tester.pump(const Duration(milliseconds: 400));
        expect(cloud.saveCalls, 0);
        await tester.pump(const Duration(milliseconds: 450));
        expect(cloud.saveCalls, 1);
        expect(cloud.savedPayloads.last.config.titlePl, 'Kardigan A');

        // Row toggle debounces at 350ms
        await _tapNavTab(tester, 'Instrukcja');
        await tester.pump(const Duration(milliseconds: 200));
        await tester.tap(find.byType(Checkbox).first);
        await tester.pump(const Duration(milliseconds: 200));
        expect(cloud.saveCalls, 1);
        await tester.pump(const Duration(milliseconds: 200));
        expect(cloud.saveCalls, 2);
        expect(cloud.savedPayloads.last.lastCompletedBodyRow, 1);

        // Opening Lista wzorów flushes pending timer immediately and shows no manual save banner
        await tester.tap(find.byType(Checkbox).first); // uncheck row 1
        await tester.pump(const Duration(milliseconds: 100));
        expect(cloud.saveCalls, 2);
        await tester.tap(find.byKey(const Key('appbar_patterns_list_btn')));
        await _pumpSteps(tester, count: 4);
        expect(cloud.saveCalls, 3);
        expect(cloud.savedPayloads.last.lastCompletedBodyRow, 0);
        expect(find.textContaining('Zapisz bieżący wzór w bazie'), findsNothing);

        // Return to setup and test save serialization (maxConcurrentSaves == 1)
        await tester.tap(find.text('Wróć do aktualnego wzoru'));
        await _pumpSteps(tester, count: 3);
        await tester.tap(find.text('Projekt'));
        await _pumpSteps(tester, count: 3);

        final firstSaveGate = Completer<String?>();
        var hookCall = 0;
        cloud.onSaveHook = (docId, cfg) {
          hookCall++;
          if (hookCall == 1) {
            return firstSaveGate.future;
          }
          return Future.value(null);
        };

        await tester.enterText(_fieldByLabel('Nazwa wzoru'), 'Kardigan B');
        await tester.pump(const Duration(milliseconds: 850));
        expect(cloud.saveCalls, 4);
        expect(cloud.activeSaves, 1);
        expect(cloud.maxConcurrentSaves, 1);

        // Queue a second save while first is still in flight
        await tester.enterText(_fieldByLabel('Nazwa wzoru'), 'Kardigan C');
        await tester.pump(const Duration(milliseconds: 850));
        expect(cloud.activeSaves, 1);
        expect(cloud.saveCalls, 4); // queued behind _activeSaveFuture!
        expect(cloud.maxConcurrentSaves, 1);

        // Release first save -> queued second save executes sequentially
        firstSaveGate.complete(null);
        await _pumpSteps(tester, count: 6);
        expect(cloud.saveCalls, 5);
        expect(cloud.activeSaves, 0);
        expect(cloud.maxConcurrentSaves, 1);
        expect(cloud.savedPayloads.last.config.titlePl, 'Kardigan C');
      },
    );
  });

  group('D-06: progress protection dialog & async AI patch', () {
    testWidgets(
      'non-structural edits bypass dialog; numeric edits wait for submit/blur; copy/reset/cancel + IntField reset work properly',
      (tester) async {
        _setViewport(tester);
        final user = FakeUser(uid: 'u1', email: 'ania@example.com');
        final auth = FakeAuthAllowlistService(
          initialState: AuthSessionState(
            cloudConfigured: true,
            user: user,
            isAuthorized: true,
          ),
        );
        final starter = builtInPresets['wife_turquoise_cardigan']!;
        final cloud = FakeCloudProjectsService(
          authService: auth,
          initialProjects: [
            _makeSavedProject(
              projectId: 'u1_started',
              uid: 'u1',
              ownerEmail: 'ania@example.com',
              config: starter,
              lastCompletedBodyRow: 3,
            ),
          ],
        );
        await tester.pumpWidget(_wrapStudio(auth: auth, cloud: cloud));
        await _pumpSteps(tester, count: 6);

        // Started pattern opens on Instrukcja (D-11); go to Projekt for edits
        await tester.tap(find.text('Projekt'));
        await _pumpSteps(tester, count: 3);

        // titlePl edit does NOT open D-06 dialog
        await tester.enterText(_fieldByLabel('Nazwa wzoru'), 'Nowa nazwa');
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.text('Wzór ma już zapisany postęp'), findsNothing);

        // mohairFuzz slider change does NOT open D-06 dialog
        final slider = find.byType(Slider);
        await tester.ensureVisible(slider);
        await tester.drag(slider, const Offset(-60, 0));
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.text('Wzór ma już zapisany postęp'), findsNothing);

        // Typing '20' in _NumField does NOT open dialog mid-typing
        final gaugeFinder = _fieldByLabel('Oczka na 10 cm');
        await tester.ensureVisible(gaugeFinder);
        await tester.enterText(gaugeFinder, '20');
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.text('Wzór ma już zapisany postęp'), findsNothing);

        // Submit opens dialog -> Cancel restores '18' and preserves progress
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await _pumpSteps(tester, count: 4);
        expect(find.text('Wzór ma już zapisany postęp'), findsOneWidget);
        expect(find.text('Zachowaj obecny wzór i postęp'), findsOneWidget);
        await tester.tap(find.byKey(const Key('d06_cancel_btn')));
        await _pumpSteps(tester, count: 4);
        expect(
          _textFieldByLabel(tester, 'Oczka na 10 cm').controller?.text,
          '18',
        );
        await _tapNavTab(tester, 'Instrukcja');
        await _pumpSteps(tester, count: 6);
        final stepsAfterCancel = tester.widget<TabStepsView>(
          find.byType(TabStepsView),
        );
        expect(stepsAfterCancel.lastCompletedBodyRow, 3);
        expect(find.text('Rząd 4'), findsOneWidget);

        // Back to Projekt -> submit '20' -> d06_copy_btn keeps original and creates 0% copy showing '20'
        await tester.tap(find.text('Projekt'));
        await _pumpSteps(tester, count: 3);
        await tester.ensureVisible(gaugeFinder);
        await tester.enterText(gaugeFinder, '20');
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await _pumpSteps(tester, count: 4);
        await tester.tap(find.byKey(const Key('d06_copy_btn')));
        await _pumpSteps(tester, count: 6);
        expect(
          _textFieldByLabel(tester, 'Oczka na 10 cm').controller?.text,
          '20',
        );
        expect(cloud.store.length, 2);
        final orig = cloud.store.firstWhere((p) => p.projectId == 'u1_started');
        expect(orig.lastCompletedBodyRow, 3);
        expect(orig.config.gaugeSts, 18.0);
        final copy = cloud.store.firstWhere((p) => p.projectId != 'u1_started');
        expect(copy.lastCompletedBodyRow, 0);
        expect(copy.config.gaugeSts, 20.0);

        // Unstarted copy: editing gauge applies immediately without dialog
        await tester.enterText(gaugeFinder, '19');
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.text('Wzór ma już zapisany postęp'), findsNothing);
        expect(
          _textFieldByLabel(tester, 'Oczka na 10 cm').controller?.text,
          '19',
        );

        // Mark 1 row on the copy so it becomes started, then test d06_reset_btn on _NumField and _IntField
        await _tapNavTab(tester, 'Instrukcja');
        await _pumpSteps(tester, count: 3);
        await tester.tap(find.byType(Checkbox).first);
        await tester.pump(const Duration(milliseconds: 100));
        await tester.tap(find.text('Projekt'));
        await _pumpSteps(tester, count: 3);

        await tester.ensureVisible(gaugeFinder);
        await tester.enterText(gaugeFinder, '20');
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await _pumpSteps(tester, count: 4);
        expect(find.text('Wzór ma już zapisany postęp'), findsOneWidget);
        await tester.tap(find.byKey(const Key('d06_reset_btn')));
        await _pumpSteps(tester, count: 4);
        expect(
          _textFieldByLabel(tester, 'Oczka na 10 cm').controller?.text,
          '20',
        );
        await _tapNavTab(tester, 'Instrukcja');
        await _pumpSteps(tester, count: 3);
        expect(find.textContaining('0 / '), findsOneWidget);

        // Start progress again and test _IntField ('Szerokość plisy (o.)', initially 7 -> 9) with d06_reset_btn
        await tester.tap(find.byType(Checkbox).first);
        await tester.pump(const Duration(milliseconds: 100));
        await tester.tap(find.text('Projekt'));
        await _pumpSteps(tester, count: 3);
        final bandFinder = _fieldByLabel('Szerokość plisy (o.)');
        await tester.ensureVisible(bandFinder);
        expect(
          _textFieldByLabel(tester, 'Szerokość plisy (o.)').controller?.text,
          '7',
        );
        await tester.enterText(bandFinder, '9');
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.text('Wzór ma już zapisany postęp'), findsNothing);
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await _pumpSteps(tester, count: 4);
        expect(find.text('Wzór ma już zapisany postęp'), findsOneWidget);
        await tester.tap(find.byKey(const Key('d06_reset_btn')));
        await _pumpSteps(tester, count: 4);
        expect(
          _textFieldByLabel(tester, 'Szerokość plisy (o.)').controller?.text,
          '9',
        );
      },
    );

    testWidgets(
      'async AI photo patch returning null shows cancellation notice without chat success entry',
      (tester) async {
        _setViewport(tester);
        final user = FakeUser(uid: 'u1', email: 'ania@example.com');
        final auth = FakeAuthAllowlistService(
          initialState: AuthSessionState(
            cloudConfigured: true,
            user: user,
            isAuthorized: true,
          ),
        );
        final gemini = FakeGeminiKnittingService(authService: auth)
          ..nextImageResult = const ImageExtractionResult(
            patch: {'gaugeSts': 24.0},
            summaryPl: 'Próbka 24 o.',
          );
        final config = builtInPresets['wife_turquoise_cardigan']!;
        final pattern = RaglanEngine.calculatePattern(config);
        var applyCalls = 0;

        await tester.pumpWidget(
          MaterialApp(
            theme: buildStudioTheme(Brightness.light),
            home: Scaffold(
              body: TabSetupView(
                authState: auth.state,
                config: config,
                pattern: pattern,
                simulateKomin: false,
                hasStartedProgress: false,
                canSyncCloud: true,
                isSavingCloud: false,
                onConfigChanged: (_) {},
                onToggleKomin: (_) {},
                onCreateNewPattern: () {},
                onOpenPatternsList: () {},
                onRecheckAccess: () {},
                onSignOut: () {},
                onJumpToVisualizer: () {},
                onJumpToSteps: () {},
                geminiService: gemini,
                onApplyAiPatch: (_, _) async {
                  applyCalls++;
                  return null;
                },
                photoPickerOverride: () async => (
                  bytes: _png1x1,
                  name: 'probka.png',
                  mimeType: 'image/png',
                ),
              ),
            ),
          ),
        );
        await _pumpSteps(tester, count: 3);

        final photoBtn = find.text('Dodaj zdjęcie wzoru / etykiety / swetra');
        await tester.ensureVisible(photoBtn);
        await tester.tap(photoBtn);
        await _pumpSteps(tester, count: 6);

        expect(gemini.extractCalls, 1);
        expect(applyCalls, 1);
        expect(
          find.text('Anulowano zastosowanie odczytu ze zdjęcia.'),
          findsOneWidget,
        );
        expect(find.textContaining('Próbka 24 o.'), findsNothing);
      },
    );

    testWidgets(
      'authorized user sees photo import only in TabSetupView and updated verifier subtitle',
      (tester) async {
        _setViewport(tester);
        final user = FakeUser(uid: 'u1', email: 'ania@example.com');
        final auth = FakeAuthAllowlistService(
          initialState: AuthSessionState(
            cloudConfigured: true,
            user: user,
            isAuthorized: true,
          ),
        );
        final cloud = FakeCloudProjectsService(authService: auth);

        await tester.pumpWidget(_wrapStudio(auth: auth, cloud: cloud));
        await _pumpSteps(tester, count: 6);

        final photoBtnFinder = find.text(
          'Dodaj zdjęcie wzoru / etykiety / swetra',
          skipOffstage: false,
        );
        expect(
          find.descendant(
            of: find.byType(TabSetupView, skipOffstage: false),
            matching: photoBtnFinder,
            skipOffstage: false,
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byType(TabVerifierAssistantView, skipOffstage: false),
            matching: photoBtnFinder,
            skipOffstage: false,
          ),
          findsNothing,
        );

        await _tapNavTab(tester, 'Weryfikator');
        await _pumpSteps(tester, count: 4);

        expect(
          find.text(
            'Pomoc dziewiarska krok po kroku dopasowana do bieżącego wzoru',
          ),
          findsOneWidget,
        );
        expect(
          find.text('Dodaj zdjęcie wzoru / etykiety / swetra'),
          findsNothing,
        );
      },
    );

    testWidgets(
      'admin sees no allowlist button inside verifier card while both AppBar entries remain',
      (tester) async {
        _setViewport(tester);
        final adminUser = FakeUser(uid: 'admin-1', email: kAdminEmailLower);
        final auth = FakeAuthAllowlistService(
          initialState: AuthSessionState(
            cloudConfigured: true,
            user: adminUser,
            isAdmin: true,
            isAuthorized: true,
          ),
        );
        final cloud = FakeCloudProjectsService(authService: auth);

        await tester.pumpWidget(_wrapStudio(auth: auth, cloud: cloud));
        await _pumpSteps(tester, count: 6);

        await tester.tap(find.text('Weryfikator'));
        await _pumpSteps(tester, count: 4);

        expect(find.byTooltip('Zarządzaj listą kont'), findsNothing);
        expect(
          find.descendant(
            of: find.byType(AppBar),
            matching: find.byTooltip('Lista uprawnionych kont'),
          ),
          findsOneWidget,
        );

        await tester.tap(find.byTooltip(kAdminEmailLower));
        await _pumpSteps(tester, count: 4);

        expect(find.text('Lista uprawnionych kont'), findsOneWidget);
      },
    );
  });

  group('D-07 / PAT-06 / PAT-02: guest to signed-in transitions', () {
    testWidgets(
      'guest mode performs zero cloud and SharedPreferences writes; empty account auto-saves starter',
      (tester) async {
        _setViewport(tester);
        final auth = FakeAuthAllowlistService(
          initialState: const AuthSessionState(cloudConfigured: true),
        );
        final cloud = FakeCloudProjectsService(authService: auth);
        await tester.pumpWidget(_wrapStudio(auth: auth, cloud: cloud));
        await _pumpSteps(tester, count: 4);

        await tester.enterText(_fieldByLabel('Nazwa wzoru'), 'Szkic gościa');
        await _tapNavTab(tester, 'Instrukcja');
        await _pumpSteps(tester, count: 2);
        await tester.tap(find.byType(Checkbox).first);
        await tester.pump(const Duration(milliseconds: 1000));

        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getKeys(), isEmpty);
        expect(cloud.saveCalls, 0);

        // Reset back to starter (verify WR-08 confirmation dialog cancel/confirm)
        await tester.tap(find.byTooltip('Wyzeruj postęp'));
        await _pumpSteps(tester, count: 2);
        expect(find.text('Wyzerować postęp rzędów?'), findsOneWidget);
        await tester.tap(find.byKey(const Key('reset_progress_cancel_btn')));
        await _pumpSteps(tester, count: 2);
        expect(
          tester.widget<Checkbox>(find.byType(Checkbox).first).value,
          isTrue,
        );
        await tester.tap(find.byTooltip('Wyzeruj postęp'));
        await _pumpSteps(tester, count: 2);
        await tester.tap(find.byKey(const Key('reset_progress_confirm_btn')));
        await _pumpSteps(tester, count: 2);
        await tester.tap(find.text('Projekt'));
        await _pumpSteps(tester, count: 2);
        await tester.enterText(
          _fieldByLabel('Nazwa wzoru'),
          builtInPresets['wife_turquoise_cardigan']!.titlePl,
        );
        auth.setSessionState(
          AuthSessionState(
            cloudConfigured: true,
            user: FakeUser(uid: 'u_empty', email: 'nowa@example.com'),
            isAuthorized: true,
          ),
        );
        await _pumpSteps(tester, count: 8);
        expect(cloud.saveCalls, 1);
        expect(
          cloud.savedPayloads.single.config.titlePl,
          builtInPresets['wife_turquoise_cardigan']!.titlePl,
        );
      },
    );

    testWidgets(
      'signing in without guest edits opens pracownia_last_project_<uid> via awaited _prefsFuture (Pitfall 2)',
      (tester) async {
        _setViewport(tester);
        SharedPreferences.setMockInitialValues({
          'pracownia_last_project_u1': 'u1_last',
        });

        final auth = FakeAuthAllowlistService(
          initialState: AuthSessionState(
            cloudConfigured: true,
            user: FakeUser(uid: 'u1', email: 'ania@example.com'),
            isAuthorized: true,
          ),
        );
        final newer = _makeSavedProject(
          projectId: 'u1_newer',
          uid: 'u1',
          config: builtInPresets['wife_turquoise_cardigan']!.copyWith(
            titlePl: 'Nowszy wzór',
          ),
          updatedAt: DateTime(2026, 12, 25, 14, 0),
        );
        final remembered = _makeSavedProject(
          projectId: 'u1_last',
          uid: 'u1',
          config: builtInPresets['cable_pullover']!.copyWith(
            titlePl: 'Ostatnio otwarty przez u1',
          ),
          updatedAt: DateTime(2026, 12, 24, 14, 0),
        );
        final cloud = FakeCloudProjectsService(
          authService: auth,
          initialProjects: [newer, remembered],
        );

        await tester.pumpWidget(_wrapStudio(auth: auth, cloud: cloud));
        await _pumpSteps(tester, count: 8);

        expect(cloud.listCalls, 1);
        expect(find.text('Ostatnio otwarty przez u1'), findsWidgets);
        expect(find.text('Nowszy wzór'), findsNothing);
      },
    );

    testWidgets(
      'signing in with guest edits on non-empty account shows D-07 dialog (save draft path)',
      (tester) async {
        _setViewport(tester);
        final accountProject = _makeSavedProject(
          projectId: 'u1_existing',
          uid: 'u1',
          config: builtInPresets['wife_turquoise_cardigan']!.copyWith(
            titlePl: 'Istniejący z konta',
          ),
        );
        final authSave = FakeAuthAllowlistService();
        final cloudSave = FakeCloudProjectsService(
          authService: authSave,
          initialProjects: [accountProject],
        );
        await tester.pumpWidget(_wrapStudio(auth: authSave, cloud: cloudSave));
        await _pumpSteps(tester, count: 3);
        await tester.enterText(_fieldByLabel('Nazwa wzoru'), 'Szkic do zapisu');
        await tester.pump(const Duration(milliseconds: 100));

        authSave.setSessionState(
          AuthSessionState(
            cloudConfigured: true,
            user: FakeUser(uid: 'u1', email: 'ania@example.com'),
            isAuthorized: true,
          ),
        );
        await _pumpSteps(tester, count: 6);
        expect(
          find.text('Masz niezapisany szkic z trybu gościa'),
          findsOneWidget,
        );
        await tester.tap(find.byKey(const Key('d07_save_draft_btn')));
        await _pumpSteps(tester, count: 8);
        expect(cloudSave.saveCalls, 1);
        expect(find.text('Szkic do zapisu'), findsWidgets);
        expect(
          cloudSave.store.any((p) => p.titlePl == 'Szkic do zapisu'),
          isTrue,
        );
      },
    );

    testWidgets(
      'signing in with guest edits on non-empty account shows D-07 dialog (discard draft path)',
      (tester) async {
        _setViewport(tester);
        SharedPreferences.setMockInitialValues({
          'pracownia_last_project_u1': 'u1_existing',
        });
        final accountProject = _makeSavedProject(
          projectId: 'u1_existing',
          uid: 'u1',
          config: builtInPresets['wife_turquoise_cardigan']!.copyWith(
            titlePl: 'Istniejący z konta',
          ),
        );
        final authDiscard = FakeAuthAllowlistService();
        final cloudDiscard = FakeCloudProjectsService(
          authService: authDiscard,
          initialProjects: [accountProject],
        );
        await tester.pumpWidget(
          _wrapStudio(auth: authDiscard, cloud: cloudDiscard),
        );
        await _pumpSteps(tester, count: 4);
        await tester.enterText(_fieldByLabel('Nazwa wzoru'), 'Do odrzucenia');
        await tester.pump(const Duration(milliseconds: 100));

        authDiscard.setSessionState(
          AuthSessionState(
            cloudConfigured: true,
            user: FakeUser(uid: 'u1', email: 'ania@example.com'),
            isAuthorized: true,
          ),
        );
        await _pumpSteps(tester, count: 6);
        expect(
          find.text('Masz niezapisany szkic z trybu gościa'),
          findsOneWidget,
        );
        await tester.tap(find.byKey(const Key('d07_discard_draft_btn')));
        await _pumpSteps(tester, count: 6);
        expect(cloudDiscard.saveCalls, 0);
        expect(find.text('Istniejący z konta'), findsWidgets);
        expect(find.text('Do odrzucenia'), findsNothing);
      },
    );
  });

  group('D-08: sign-out resets RAM, patterns list & verifier state', () {
    testWidgets(
      'signing out resets active pattern to starter 0 rows, clears list, rotates verifier key and clears chat/verifier state',
      (tester) async {
        _setViewport(tester);
        final user = FakeUser(uid: 'u1', email: 'ania@example.com');
        final auth = FakeAuthAllowlistService(
          initialState: AuthSessionState(
            cloudConfigured: true,
            user: user,
            isAuthorized: true,
          ),
        );
        final gemini = FakeGeminiKnittingService(authService: auth)
          ..nextChatReply = 'Masz zapas 2 motków.';
        final custom = _makeSavedProject(
          projectId: 'u1_custom',
          uid: 'u1',
          config: builtInPresets['cable_pullover']!.copyWith(
            titlePl: 'Prywatny sweter Ani',
          ),
          lastCompletedBodyRow: 4,
        );
        final cloud = FakeCloudProjectsService(
          authService: auth,
          initialProjects: [custom],
        );

        await tester.pumpWidget(
          _wrapStudio(auth: auth, cloud: cloud, gemini: gemini),
        );
        await _pumpSteps(tester, count: 6);
        expect(find.text('Prywatny sweter Ani'), findsWidgets);

        // Open Weryfikator, populate _actualSections via demo button & send a chat message
        await tester.tap(find.text('Weryfikator'));
        await _pumpSteps(tester, count: 4);
        final keyBefore = tester
            .widget<TabVerifierAssistantView>(
              find.byType(TabVerifierAssistantView),
            )
            .key;
        await tester.tap(
          find.text('Demo: Rząd 27 (+1 o. na lewym przodzie)'),
        );
        await _pumpSteps(tester, count: 2);
        expect(find.text('Wyczyść wpisane'), findsOneWidget);

        await tester.enterText(
          find.widgetWithText(TextField, 'Zadaj pytanie o bieżący wzór...'),
          'Czy starczy włóczki?',
        );
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await _pumpSteps(tester, count: 4);
        expect(find.text('Masz zapas 2 motków.'), findsOneWidget);

        // Sign out via AppBar account menu (unfocus blinking cursor first)
        FocusManager.instance.primaryFocus?.unfocus();
        await tester.pump(const Duration(milliseconds: 50));
        await tester.tap(find.byType(PopupMenuButton<String>));
        await tester.pump(const Duration(milliseconds: 50));
        await tester.pump(const Duration(milliseconds: 400));
        await tester.tap(find.text('Wyloguj'));
        await _pumpSteps(tester, count: 6);

        expect(auth.signOutCalls, 1);
        expect(
          find.text(builtInPresets['wife_turquoise_cardigan']!.titlePl),
          findsWidgets,
        );
        expect(find.text('Prywatny sweter Ani'), findsNothing);

        // Verifier got a new Key and cleared _actualSections
        final verifierAfter = tester.widget<TabVerifierAssistantView>(
          find.byType(TabVerifierAssistantView, skipOffstage: false),
        );
        expect(verifierAfter.key, isNot(equals(keyBefore)));
        expect(
          find.descendant(
            of: find.byType(TabVerifierAssistantView, skipOffstage: false),
            matching: find.text('Wyczyść wpisane'),
            skipOffstage: false,
          ),
          findsNothing,
        );

        // Steps show 0 completed rows
        await _tapNavTab(tester, 'Instrukcja');
        await _pumpSteps(tester, count: 3);
        expect(find.textContaining('0 / '), findsOneWidget);

        // Patterns list shows guest gate (no leaked patterns from previous user)
        await tester.tap(find.byKey(const Key('appbar_patterns_list_btn')));
        await _pumpSteps(tester, count: 3);
        expect(find.text('Lista wzorów — wymagane logowanie'), findsOneWidget);
        expect(find.text('Prywatny sweter Ani'), findsNothing);

        // Sign back in -> verify chat history is completely empty
        auth.setSessionState(
          AuthSessionState(
            cloudConfigured: true,
            user: user,
            isAuthorized: true,
          ),
        );
        await _pumpSteps(tester, count: 6);
        await tester.tap(find.text('Weryfikator'));
        await _pumpSteps(tester, count: 3);
        expect(find.text('Masz zapas 2 motków.'), findsNothing);
        expect(find.text('Czy starczy włóczki?'), findsNothing);
      },
    );
  });

  group('D-09 / D-10 / D-11 / D-12: dialogs, duplicate, smart open & delete', () {
    testWidgets(
      'create dialog has 4 neutral choices; duplicate prompts copy name and opens 0% copy; smart open focuses row 46 / sleeves / allDone; deleting last pattern cancels timer and shows empty state',
      (tester) async {
        _setViewport(tester);
        final user = FakeUser(uid: 'u1', email: 'ania@example.com');
        final auth = FakeAuthAllowlistService(
          initialState: AuthSessionState(
            cloudConfigured: true,
            user: user,
            isAuthorized: true,
          ),
        );

        final baseCfg = builtInPresets['wife_turquoise_cardigan']!;
        final compiledBase = RaglanEngine.calculatePattern(baseCfg);
        final lastBodyNum = compiledBase.rows.last.rowNumber;
        final lastSleeveNum = compiledBase.sleeveRows.last.rowNumber;

        final unstarted = _makeSavedProject(
          projectId: 'u1_unstarted',
          uid: 'u1',
          config: baseCfg.copyWith(titlePl: 'Nierozpoczęty projekt'),
          updatedAt: DateTime(2026, 12, 25, 10, 0),
        );
        final body45 = _makeSavedProject(
          projectId: 'u1_body45',
          uid: 'u1',
          config: baseCfg.copyWith(titlePl: 'W połowie korpusu'),
          lastCompletedBodyRow: 45,
          updatedAt: DateTime(2026, 12, 25, 9, 0),
        );
        final sleevesNext = _makeSavedProject(
          projectId: 'u1_sleeves',
          uid: 'u1',
          config: baseCfg.copyWith(titlePl: 'Czas na rękawy'),
          lastCompletedBodyRow: lastBodyNum,
          updatedAt: DateTime(2026, 12, 25, 8, 0),
        );
        final allDone = _makeSavedProject(
          projectId: 'u1_done',
          uid: 'u1',
          config: baseCfg.copyWith(titlePl: 'Gotowy kardigan'),
          lastCompletedBodyRow: lastBodyNum,
          lastCompletedSleeveRow: lastSleeveNum,
          updatedAt: DateTime(2026, 12, 25, 7, 0),
        );

        final cloud = FakeCloudProjectsService(
          authService: auth,
          initialProjects: [unstarted, body45, sleevesNext, allDone],
        );

        await tester.pumpWidget(_wrapStudio(auth: auth, cloud: cloud));
        await _pumpSteps(tester, count: 6);

        // D-09: + Nowy wzór dialog has exclusively 4 ChoiceChips
        await tester.tap(find.text('+ Nowy wzór'));
        await _pumpSteps(tester, count: 3);
        final dlg = find.byType(AlertDialog);
        expect(
          find.descendant(of: dlg, matching: find.byType(ChoiceChip)),
          findsNWidgets(4),
        );
        for (final label in const [
          'Kardigan',
          'Sweter w okrążeniach',
          'Czapka',
          'Kopia bieżącego wzoru',
        ]) {
          expect(
            find.descendant(of: dlg, matching: find.text(label)),
            findsOneWidget,
          );
        }
        await tester.tap(
          find.descendant(of: dlg, matching: find.text('Wróć do listy')),
        );
        await _pumpSteps(tester, count: 3);

        // Open Lista wzorów and verify D-12 finalized progress copy
        await tester.tap(find.byKey(const Key('appbar_patterns_list_btn')));
        await _pumpSteps(tester, count: 4);
        expect(
          find.textContaining('Ukończone rzędy: 45 z '),
          findsOneWidget,
        );

        // D-11: Open body45 -> switches to Instrukcja and scrolls to Rząd 46
        final body45Card = find.ancestor(
          of: find.text('W połowie korpusu'),
          matching: find.byType(Card),
        );
        await tester.tap(
          find.descendant(of: body45Card, matching: find.text('Otwórz')),
        );
        await _pumpSteps(tester, count: 16);
        await tester.pump(const Duration(milliseconds: 300));
        final stepsScroll = tester.widget<CustomScrollView>(
          find.descendant(
            of: find.byType(TabStepsView),
            matching: find.byType(CustomScrollView),
          ),
        );
        final pos = stepsScroll.controller?.position;
        final visibleRows = find
            .descendant(
              of: find.byType(TabStepsView),
              matching: find.textContaining(RegExp(r'^Rząd \d+$')),
            )
            .evaluate()
            .map((e) => (e.widget as Text).data)
            .toList();
        expect(
          find.text('Rząd 46'),
          findsOneWidget,
          reason:
              'pixels=${pos?.pixels}, maxExtent=${pos?.maxScrollExtent}, visibleRows=$visibleRows',
        );

        // D-11: Open sleevesNext -> switches to sleeves section
        await tester.tap(find.byKey(const Key('appbar_patterns_list_btn')));
        await _pumpSteps(tester, count: 4);
        final sleevesCard = find.ancestor(
          of: find.text('Czas na rękawy'),
          matching: find.byType(Card),
        );
        await tester.tap(
          find.descendant(of: sleevesCard, matching: find.text('Otwórz')),
        );
        await _pumpSteps(tester, count: 10);
        expect(find.text('Okrążenie rękawa 1'), findsOneWidget);

        // D-11: Open allDone -> shows all-done banner
        await tester.tap(find.byKey(const Key('appbar_patterns_list_btn')));
        await _pumpSteps(tester, count: 4);
        final allDoneCard = find.ancestor(
          of: find.text('Gotowy kardigan'),
          matching: find.byType(Card),
        );
        final allDoneOpenBtn = find.descendant(
          of: allDoneCard,
          matching: find.text('Otwórz'),
        );
        await tester.ensureVisible(allDoneOpenBtn);
        await tester.pump(const Duration(milliseconds: 100));
        await tester.tap(allDoneOpenBtn);
        await _pumpSteps(tester, count: 8);
        expect(
          find.text('Wszystkie rzędy tego wzoru są ukończone.'),
          findsOneWidget,
        );

        // D-11: Open unstarted -> opens Projekt tab
        await tester.tap(find.byKey(const Key('appbar_patterns_list_btn')));
        await _pumpSteps(tester, count: 4);
        final unstartedCard = find.ancestor(
          of: find.text('Nierozpoczęty projekt'),
          matching: find.byType(Card),
        );
        final unstartedOpenBtn = find.descendant(
          of: unstartedCard,
          matching: find.text('Otwórz'),
        );
        await tester.ensureVisible(unstartedOpenBtn);
        await tester.pump(const Duration(milliseconds: 100));
        await tester.tap(unstartedOpenBtn);
        await _pumpSteps(tester, count: 6);
        expect(find.text('Nazwa i zarządzanie wzorem'), findsOneWidget);

        // D-10: Duplikuj opens copy name dialog with '<tytuł> (kopia)' and immediately opens 0% copy on Projekt
        await tester.tap(find.byKey(const Key('appbar_patterns_list_btn')));
        await _pumpSteps(tester, count: 4);
        final body45CardDup = find.ancestor(
          of: find.text('W połowie korpusu'),
          matching: find.byType(Card),
        );
        final dupBtn = find.descendant(
          of: body45CardDup,
          matching: find.text('Duplikuj'),
        );
        await tester.ensureVisible(dupBtn);
        await tester.pump(const Duration(milliseconds: 100));
        await tester.tap(dupBtn);
        await _pumpSteps(tester, count: 4);
        expect(find.text('Duplikuj wzór'), findsOneWidget);
        expect(find.text('Wróć bez kopiowania'), findsOneWidget);
        final dupField = tester.widget<TextField>(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.byType(TextField),
          ),
        );
        expect(dupField.controller?.text, 'W połowie korpusu (kopia)');
        await tester.tap(find.text('Utwórz i otwórz kopię'));
        await _pumpSteps(tester, count: 6);
        expect(find.text('Nazwa i zarządzanie wzorem'), findsOneWidget);
        expect(find.text('W połowie korpusu (kopia)'), findsWidgets);
        final createdCopy = cloud.store.firstWhere(
          (p) => p.titlePl == 'W połowie korpusu (kopia)',
        );
        expect(createdCopy.completedRowsCount, 0);
      },
    );

    testWidgets(
      'deleting last active pattern cancels pending auto-save and displays empty state + Utwórz pierwszy wzór',
      (tester) async {
        _setViewport(tester);
        final user = FakeUser(uid: 'u1', email: 'ania@example.com');
        final auth = FakeAuthAllowlistService(
          initialState: AuthSessionState(
            cloudConfigured: true,
            user: user,
            isAuthorized: true,
          ),
        );
        final only = _makeSavedProject(
          projectId: 'u1_only',
          uid: 'u1',
          config: builtInPresets['wife_turquoise_cardigan']!.copyWith(
            titlePl: 'Jedyny wzór',
          ),
        );
        final cloud = FakeCloudProjectsService(
          authService: auth,
          initialProjects: [only],
        );

        await tester.pumpWidget(_wrapStudio(auth: auth, cloud: cloud));
        await _pumpSteps(tester, count: 6);

        // Schedule a pending edit and open Lista wzorów (flushes once immediately)
        await tester.enterText(_fieldByLabel('Nazwa wzoru'), 'Jedyny wzór 2');
        await tester.pump(const Duration(milliseconds: 100));
        await tester.tap(find.byKey(const Key('appbar_patterns_list_btn')));
        await _pumpSteps(tester, count: 4);
        final savesBeforeDelete = cloud.saveCalls;
        expect(savesBeforeDelete, 1);

        // Cancel delete keeps pattern
        await tester.tap(find.text('Usuń'));
        await _pumpSteps(tester, count: 3);
        expect(find.text('Zachowaj wzór'), findsOneWidget);
        await tester.tap(find.text('Zachowaj wzór'));
        await _pumpSteps(tester, count: 3);
        expect(cloud.deleteCalls, 0);

        // Confirm delete removes last pattern, cancels timer, shows empty state
        await tester.tap(find.text('Usuń'));
        await _pumpSteps(tester, count: 3);
        await tester.tap(find.text('Usuń wzór'));
        await _pumpSteps(tester, count: 6);
        expect(cloud.deleteCalls, 1);
        expect(find.text('+ Utwórz pierwszy wzór'), findsOneWidget);

        await tester.pump(const Duration(milliseconds: 1000));
        expect(cloud.saveCalls, savesBeforeDelete);
      },
    );
  });

  group('Code review regressions (CR-01, CR-02, CR-04)', () {
    testWidgets(
      'CR-01: opening Lista wzorów and signing out wait for in-flight save without overwriting with wrong pattern',
      (tester) async {
        _setViewport(tester);
        final user = FakeUser(uid: 'u1', email: 'ania@example.com');
        final auth = FakeAuthAllowlistService(
          initialState: AuthSessionState(
            cloudConfigured: true,
            user: user,
            isAuthorized: true,
          ),
        );
        final p1 = _makeSavedProject(
          projectId: 'u1_first',
          uid: 'u1',
          config: builtInPresets['wife_turquoise_cardigan']!.copyWith(
            titlePl: 'Wzór Pierwszy',
          ),
        );
        final p2 = _makeSavedProject(
          projectId: 'u1_second',
          uid: 'u1',
          config: builtInPresets['wife_turquoise_cardigan']!.copyWith(
            titlePl: 'Wzór Drugi',
          ),
        );
        final saveGate = Completer<String?>();
        final cloud = FakeCloudProjectsService(
          authService: auth,
          initialProjects: [p1, p2],
        );
        cloud.onSaveHook = (_, _) => saveGate.future;

        await tester.pumpWidget(_wrapStudio(auth: auth, cloud: cloud));
        await _pumpSteps(tester, count: 6);

        // Trigger debounce save (timer fires -> S1 enters in-flight state)
        await tester.enterText(_fieldByLabel('Nazwa wzoru'), 'Wzór Pierwszy Edytowany');
        await tester.pump(const Duration(milliseconds: 850));
        expect(cloud.saveCalls, 1);

        // Open Lista wzorów while timer is inactive and S1 is still in flight
        await tester.tap(find.byKey(const Key('appbar_patterns_list_btn')));
        await tester.pump();
        expect(find.text('Lista wzorów'), findsWidgets);

        // Complete S1 -> list refreshes cleanly with the edited title
        saveGate.complete(null);
        await _pumpSteps(tester, count: 6);
        expect(cloud.saveCalls, 1);
        expect(cloud.savedPayloads.single.projectId, 'u1_first');
        expect(
          cloud.savedPayloads.single.config.titlePl,
          'Wzór Pierwszy Edytowany',
        );
        expect(cloud.maxConcurrentSaves, 1);
      },
    );

    testWidgets(
      'CR-02: D-07 guest draft dialog cannot be dismissed by Escape or barrier tap',
      (tester) async {
        _setViewport(tester);
        final auth = FakeAuthAllowlistService(
          initialState: const AuthSessionState(cloudConfigured: true),
        );
        final existing = _makeSavedProject(
          projectId: 'u1_existing',
          uid: 'u1',
          config: builtInPresets['wife_turquoise_cardigan']!.copyWith(
            titlePl: 'Zapisany na koncie',
          ),
        );
        final cloud = FakeCloudProjectsService(
          authService: auth,
          initialProjects: [existing],
        );

        await tester.pumpWidget(_wrapStudio(auth: auth, cloud: cloud));
        await _pumpSteps(tester, count: 4);

        await tester.enterText(_fieldByLabel('Nazwa wzoru'), 'Cenny szkic gościa');
        auth.setSessionState(
          AuthSessionState(
            cloudConfigured: true,
            user: FakeUser(uid: 'u1', email: 'ania@example.com'),
            isAuthorized: true,
          ),
        );
        await _pumpSteps(tester, count: 6);
        expect(find.byKey(const Key('d07_save_draft_btn')), findsOneWidget);

        // Attempt Escape and barrier tap — dialog must stay open and draft intact
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pump(const Duration(milliseconds: 200));
        await tester.tapAt(const Offset(10, 10));
        await tester.pump(const Duration(milliseconds: 200));
        expect(find.byKey(const Key('d07_save_draft_btn')), findsOneWidget);

        // Explicit choice saves the guest draft
        await tester.tap(find.byKey(const Key('d07_save_draft_btn')));
        await _pumpSteps(tester, count: 6);
        expect(cloud.saveCalls, 1);
        expect(cloud.savedPayloads.single.config.titlePl, 'Cenny szkic gościa');
      },
    );

    testWidgets(
      'CR-04: direct uid A -> uid B switch resets RAM and saves starter to empty account B instead of A private pattern',
      (tester) async {
        _setViewport(tester);
        final userA = FakeUser(uid: 'uA', email: 'ania@example.com');
        final userB = FakeUser(uid: 'uB', email: 'basia@example.com');
        final auth = FakeAuthAllowlistService(
          initialState: AuthSessionState(
            cloudConfigured: true,
            user: userA,
            isAuthorized: true,
          ),
        );
        final privateA = _makeSavedProject(
          projectId: 'uA_secret',
          uid: 'uA',
          config: builtInPresets['wife_turquoise_cardigan']!.copyWith(
            titlePl: 'Prywatny wzór Ani',
          ),
          lastCompletedBodyRow: 3,
        );
        final cloud = FakeCloudProjectsService(
          authService: auth,
          initialProjects: [privateA],
        );

        await tester.pumpWidget(_wrapStudio(auth: auth, cloud: cloud));
        await _pumpSteps(tester, count: 6);
        expect(find.text('Prywatny wzór Ani'), findsWidgets);

        // Switch directly from uid A to empty uid B without intermediate signed-out state
        auth.setSessionState(
          AuthSessionState(
            cloudConfigured: true,
            user: userB,
            isAuthorized: true,
          ),
        );
        await _pumpSteps(tester, count: 8);

        expect(cloud.saveCalls, 1);
        expect(
          cloud.savedPayloads.single.config.titlePl,
          builtInPresets['wife_turquoise_cardigan']!.titlePl,
        );
        expect(cloud.savedPayloads.single.lastCompletedBodyRow, 0);
      },
    );
  });

  group('Contiguous progress & multi-line instructions (261226-bvy)', () {
    testWidgets(
      'tapping row 10 marks prefix 1..10 and tapping row 6 rolls back to 5',
      (tester) async {
        _setViewport(tester, size: const Size(1280, 1200));
        final auth = FakeAuthAllowlistService(
          initialState: const AuthSessionState(cloudConfigured: true),
        );
        final cloud = FakeCloudProjectsService(authService: auth);
        await tester.pumpWidget(_wrapStudio(auth: auth, cloud: cloud));
        await _pumpSteps(tester, count: 4);

        await _tapNavTab(tester, 'Instrukcja');
        await _pumpSteps(tester, count: 4);

        final scrollable = find.descendant(
          of: find.byType(TabStepsView),
          matching: find.byType(Scrollable),
        ).first;

        // Scroll to row 10 and tap it -> contiguous cursor jumps to 10
        await tester.scrollUntilVisible(
          find.text('Rząd 10'),
          300,
          scrollable: scrollable,
        );
        await _pumpSteps(tester, count: 2);
        await tester.tap(find.text('Rząd 10'));
        await _pumpSteps(tester, count: 2);
        expect(
          tester.widget<TabStepsView>(find.byType(TabStepsView)).lastCompletedBodyRow,
          10,
        );

        // Scroll back up to row 6 (marked done) and tap it -> rollback to 5
        await tester.scrollUntilVisible(
          find.text('Rząd 6'),
          -300,
          scrollable: scrollable,
        );
        await _pumpSteps(tester, count: 2);
        final row6Card = find.ancestor(
          of: find.text('Rząd 6'),
          matching: find.byType(Card),
        ).first;
        expect(
          tester.widget<Checkbox>(
            find.descendant(of: row6Card, matching: find.byType(Checkbox)),
          ).value,
          isTrue,
        );
        await tester.tap(find.text('Rząd 6'));
        await _pumpSteps(tester, count: 2);
        expect(
          tester.widget<TabStepsView>(find.byType(TabStepsView)).lastCompletedBodyRow,
          5,
        );
      },
    );

    testWidgets(
      'sleeves are locked with banner before splitRow and unlock in parallel at splitRow',
      (tester) async {
        _setViewport(tester);
        final user = FakeUser(uid: 'u1', email: 'ania@example.com');
        final auth = FakeAuthAllowlistService(
          initialState: AuthSessionState(
            cloudConfigured: true,
            user: user,
            isAuthorized: true,
          ),
        );
        final baseCfg = builtInPresets['wife_turquoise_cardigan']!;
        final compiled = RaglanEngine.calculatePattern(baseCfg);
        final splitRow = underarmSplitRowNumber(compiled)!;

        final cloud = FakeCloudProjectsService(
          authService: auth,
          initialProjects: [
            _makeSavedProject(
              projectId: 'u1_before_split',
              uid: 'u1',
              config: baseCfg.copyWith(titlePl: 'Przed podziałem'),
              lastCompletedBodyRow: splitRow - 1,
            ),
          ],
        );

        await tester.pumpWidget(_wrapStudio(auth: auth, cloud: cloud));
        await _pumpSteps(tester, count: 16);
        await tester.pump(const Duration(milliseconds: 300));

        Future<void> scrollToHeader() async {
          final stepsScroll = tester.widget<CustomScrollView>(
            find.descendant(
              of: find.byType(TabStepsView),
              matching: find.byType(CustomScrollView),
            ),
          );
          stepsScroll.controller?.jumpTo(0);
          await _pumpSteps(tester, count: 4);
        }

        // Switch to Rękawy while body is at splitRow - 1 -> locked + banner
        await scrollToHeader();
        await tester.tap(find.textContaining('Rękawy ('));
        await _pumpSteps(tester, count: 4);

        final expectedBanner =
            'Rękawy dzierga się po wykonaniu podziału pod pachą (ukończ Rząd $splitRow w sekcji Karczek i korpus, aby odblokować oznaczanie okrążeń rękawów).';
        expect(find.text(expectedBanner), findsOneWidget);

        final lockedCheckbox = tester.widget<Checkbox>(
          find.byType(Checkbox).first,
        );
        expect(lockedCheckbox.onChanged, isNull);
        await tester.tap(find.text('Okrążenie rękawa 1'));
        await _pumpSteps(tester, count: 2);
        expect(
          tester.widget<TabStepsView>(find.byType(TabStepsView)).lastCompletedSleeveRow,
          0,
        );

        // Complete splitRow in Karczek i korpus (body still unfinished)
        await tester.tap(find.textContaining('Karczek i korpus ('));
        await _pumpSteps(tester, count: 6);
        final bodyScroll = find.descendant(
          of: find.byType(TabStepsView),
          matching: find.byType(Scrollable),
        ).first;
        if (find.text('Rząd $splitRow').evaluate().isEmpty) {
          await tester.scrollUntilVisible(
            find.text('Rząd $splitRow'),
            800,
            scrollable: bodyScroll,
            maxScrolls: 150,
          );
          await _pumpSteps(tester, count: 2);
        }
        await tester.tap(find.text('Rząd $splitRow'));
        await _pumpSteps(tester, count: 2);
        expect(
          tester.widget<TabStepsView>(find.byType(TabStepsView)).lastCompletedBodyRow,
          splitRow,
        );

        // Switch back to Rękawy -> unlocked, banner gone, tapping advances sleeve cursor independently
        await scrollToHeader();
        await tester.tap(find.textContaining('Rękawy ('));
        await _pumpSteps(tester, count: 4);
        expect(find.text(expectedBanner), findsNothing);

        final unlockedCheckbox = tester.widget<Checkbox>(
          find.byType(Checkbox).first,
        );
        expect(unlockedCheckbox.onChanged, isNotNull);

        await tester.tap(find.text('Okrążenie rękawa 1'));
        await _pumpSteps(tester, count: 2);
        final stepsAfterSleeve = tester.widget<TabStepsView>(
          find.byType(TabStepsView),
        );
        expect(stepsAfterSleeve.lastCompletedSleeveRow, 1);
        expect(stepsAfterSleeve.lastCompletedBodyRow, splitRow);
      },
    );

    testWidgets(
      'instruction blocks render with zone headers and bullets, without SelectableText or raw arrow separator',
      (tester) async {
        _setViewport(tester);
        final auth = FakeAuthAllowlistService(
          initialState: const AuthSessionState(cloudConfigured: true),
        );
        final cloud = FakeCloudProjectsService(authService: auth);
        await tester.pumpWidget(_wrapStudio(auth: auth, cloud: cloud));
        await _pumpSteps(tester, count: 4);

        await _tapNavTab(tester, 'Instrukcja');
        await _pumpSteps(tester, count: 4);

        final stepsScope = find.byType(TabStepsView);
        expect(
          find.descendant(
            of: stepsScope,
            matching: find.byType(SelectableText),
          ),
          findsNothing,
        );

        final allRichTexts = find.descendant(
          of: stepsScope,
          matching: find.byType(RichText),
        );
        var foundBullet = false;
        var foundZoneHeader = false;
        for (final el in allRichTexts.evaluate()) {
          final text = (el.widget as RichText).text.toPlainText();
          expect(
            text.contains(' -> '),
            isFalse,
            reason: 'Raw arrow separator leaked into rendered text: $text',
          );
          if (text.trim() == '•') foundBullet = true;
          if (text.contains('Prawy przód')) foundZoneHeader = true;
        }
        expect(foundBullet, isTrue);
        expect(foundZoneHeader, isTrue);
      },
    );
  });
}
