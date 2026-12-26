import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../engine/raglan_engine.dart';
import '../engine/raglan_models.dart';
import '../services/auth_allowlist_service.dart';
import '../services/cloud_projects_service.dart';
import '../services/gemini_knitting_service.dart';
import 'account_dialogs.dart';
import 'patterns_list_view.dart';
import 'studio_theme.dart';
import 'tab_setup.dart';
import 'tab_steps.dart';
import 'tab_verifier_assistant.dart';
import 'tab_visualizer.dart';

class StudioShell extends StatefulWidget {
  const StudioShell({
    super.key,
    required this.isDark,
    required this.onToggleTheme,
    this.authService,
    this.cloudService,
    this.geminiService,
  });

  final bool isDark;
  final VoidCallback onToggleTheme;
  final AuthAllowlistService? authService;
  final CloudProjectsService? cloudService;
  final GeminiKnittingService? geminiService;

  @override
  State<StudioShell> createState() => _StudioShellState();
}

class _StudioShellState extends State<StudioShell> {
  late final bool _ownsAuthService;
  late final AuthAllowlistService _authService;
  late final CloudProjectsService _cloudService;
  late final GeminiKnittingService _geminiService;

  int _tabIndex = 0;
  bool _showingPatternsList = false;

  late String _activeProjectId;
  late RaglanConfig _config;
  late CompiledPattern _pattern;
  bool _simulateKomin = false;
  String _activeNotes = '';

  int _vizActiveRow = 0;
  int _verifyRowNumber = 27;

  int _lastCompletedBodyRow = 0;
  int _lastCompletedSleeveRow = 0;

  List<SavedCloudProject> _cloudProjects = const [];
  bool _isLoadingProjects = false;
  bool _isSavingCloud = false;
  bool _hasUnsavedGuestEdits = false;
  String? _projectsErrorPl;
  String? _bootstrappedUid;
  String? _lastSignedInUid;
  int _sessionEpoch = 0;
  int _stepsFocusToken = 0;
  int _listRequestSeq = 0;
  bool _isProgressDialogOpen = false;
  bool _isCrudDialogOpen = false;

  Timer? _autoSaveTimer;
  Future<void>? _activeSaveFuture;
  bool _pendingSaveAfterCurrent = false;
  bool _pendingShowError = false;
  late final Future<SharedPreferences?> _prefsFuture;

  bool get _hasStartedProgress =>
      _lastCompletedBodyRow > 0 || _lastCompletedSleeveRow > 0;

  int get _completedRowsCount {
    final bodyCount =
        _pattern.rows.where((r) => r.rowNumber <= _lastCompletedBodyRow).length;
    final hasSleeves = _pattern.config.garmentType != GarmentType.hat &&
        _pattern.sleeveRows.isNotEmpty;
    final sleeveCount = hasSleeves
        ? _pattern.sleeveRows
            .where((r) => r.rowNumber <= _lastCompletedSleeveRow)
            .length
        : 0;
    return bodyCount + sleeveCount;
  }

  @override
  void initState() {
    super.initState();
    _ownsAuthService = widget.authService == null;
    _authService = (widget.authService ?? AuthAllowlistService())
      ..addListener(_onAuthChanged);
    _cloudService =
        widget.cloudService ?? CloudProjectsService(authService: _authService);
    _geminiService =
        widget.geminiService ?? GeminiKnittingService(authService: _authService);

    _activeProjectId = CloudProjectsService.generatePatternId();
    _config = builtInPresets['wife_turquoise_cardigan']!;
    _pattern = RaglanEngine.calculatePattern(_config);
    _prefsFuture = _loadPrefs();

    final initialUser = _authService.state.user;
    if (initialUser != null) {
      _lastSignedInUid = initialUser.uid;
      if (_authService.state.isAuthorized) {
        _bootstrappedUid = initialUser.uid;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _bootstrappedUid == initialUser.uid) {
            unawaited(_bootstrapUserPatterns(initialUser.uid));
          }
        });
      }
    }
  }

  Future<SharedPreferences?> _loadPrefs() async {
    try {
      return await SharedPreferences.getInstance();
    } catch (_) {
      return null;
    }
  }

  String _lastProjectPrefKey(String uid) => 'pracownia_last_project_$uid';

  Future<void> _rememberLastProjectForUser(String uid, String docId) async {
    if (!_cloudService.canSync || _authService.state.user?.uid != uid) {
      return;
    }
    final prefs = await _prefsFuture;
    if (prefs == null) return;
    await prefs.setString(_lastProjectPrefKey(uid), docId);
  }

  void _resetSessionToGuestStarter() {
    _autoSaveTimer?.cancel();
    _pendingSaveAfterCurrent = false;
    _pendingShowError = false;
    _bootstrappedUid = null;
    _lastSignedInUid = null;
    final starter = builtInPresets['wife_turquoise_cardigan']!;
    final compiled = RaglanEngine.calculatePattern(starter);
    setState(() {
      _cloudProjects = const [];
      _isLoadingProjects = false;
      _isSavingCloud = false;
      _projectsErrorPl = null;
      _hasUnsavedGuestEdits = false;
      _activeNotes = '';
      _simulateKomin = false;
      _lastCompletedBodyRow = 0;
      _lastCompletedSleeveRow = 0;
      _stepsFocusToken = 0;
      _tabIndex = 0;
      _showingPatternsList = false;
      _vizActiveRow = 0;
      _activeProjectId = CloudProjectsService.generatePatternId();
      _config = starter;
      _pattern = compiled;
      _verifyRowNumber = compiled.rows.any((r) => r.rowNumber == 27)
          ? 27
          : (compiled.rows.isNotEmpty ? compiled.rows.first.rowNumber : 1);
      _sessionEpoch++;
    });
  }

  Future<void> _handleSignOut() async {
    await _flushBeforeTransition(showSnackOnError: false);
    await _authService.signOut();
    if (mounted && !_authService.state.isSignedIn && _lastSignedInUid != null) {
      _resetSessionToGuestStarter();
    }
  }

  void _onAuthChanged() {
    if (!mounted) return;
    final auth = _authService.state;
    final user = auth.user;
    if (!auth.isSignedIn) {
      if (_lastSignedInUid != null) {
        _resetSessionToGuestStarter();
      } else {
        _autoSaveTimer?.cancel();
        _pendingSaveAfterCurrent = false;
        _pendingShowError = false;
        _bootstrappedUid = null;
        setState(() {
          _cloudProjects = const [];
          _isLoadingProjects = false;
          _isSavingCloud = false;
          _projectsErrorPl = null;
        });
      }
      return;
    }

    if (user != null) {
      if (_lastSignedInUid != null && _lastSignedInUid != user.uid) {
        _resetSessionToGuestStarter();
      }
      _lastSignedInUid = user.uid;
    }

    if (!auth.isAuthorized) {
      _autoSaveTimer?.cancel();
      _pendingSaveAfterCurrent = false;
      _pendingShowError = false;
      _bootstrappedUid = null;
      setState(() {
        _cloudProjects = const [];
        _isLoadingProjects = false;
      });
      return;
    }

    if (auth.isAuthorized && user != null && user.uid != _bootstrappedUid) {
      _bootstrappedUid = user.uid;
      unawaited(_bootstrapUserPatterns(user.uid));
      return;
    }

    setState(() {});
  }

  void _openTargetProject(SavedCloudProject target, {required String uid}) {
    final hasProgress = target.completedRowsCount > 0;
    _applyLoadedProject(target, rememberUid: uid);
    setState(() {
      _showingPatternsList = false;
      _tabIndex = hasProgress ? 2 : 0;
      _stepsFocusToken = hasProgress ? _stepsFocusToken + 1 : 0;
    });
  }

  Future<void> _bootstrapUserPatterns(String uid) async {
    final reqSeq = ++_listRequestSeq;
    setState(() {
      _isLoadingProjects = true;
      _projectsErrorPl = null;
    });
    try {
      final prefs = await _prefsFuture;
      final list = await _cloudService.listProjects();
      if (!mounted || _bootstrappedUid != uid || reqSeq != _listRequestSeq) {
        return;
      }

      setState(() {
        _cloudProjects = list;
        _isLoadingProjects = false;
        _projectsErrorPl = null;
      });

      if (list.isEmpty) {
        await _flushCloudSave(showSnackOnError: true);
        if (!mounted || _bootstrappedUid != uid || reqSeq != _listRequestSeq) {
          return;
        }
        await _refreshCloudProjects(showLoader: false);
        if (!mounted || _bootstrappedUid != uid) return;
        setState(() {
          _showingPatternsList = false;
          _tabIndex = 0;
          _stepsFocusToken = 0;
        });
        return;
      }

      final lastId = prefs?.getString(_lastProjectPrefKey(uid));
      final target =
          list.where((p) => p.projectId == lastId).firstOrNull ?? list.first;

      if (_hasUnsavedGuestEdits) {
        final choice = await showGuestDraftOnSignInDialog(
          context,
          draftTitle: _config.titlePl,
          lastAccountTitle: target.titlePl,
        );
        if (!mounted || _bootstrappedUid != uid || reqSeq != _listRequestSeq) {
          return;
        }
        if (choice == GuestDraftChoice.saveAsNew) {
          await _flushCloudSave(showSnackOnError: true);
          if (!mounted || _bootstrappedUid != uid) return;
          await _refreshCloudProjects(showLoader: false);
          if (!mounted || _bootstrappedUid != uid) return;
          setState(() => _showingPatternsList = false);
        } else if (choice == GuestDraftChoice.discardAndOpenLast) {
          _hasUnsavedGuestEdits = false;
          _openTargetProject(target, uid: uid);
        }
      } else {
        _openTargetProject(target, uid: uid);
      }
    } catch (e) {
      if (!mounted || _bootstrappedUid != uid || reqSeq != _listRequestSeq) {
        return;
      }
      setState(() {
        _isLoadingProjects = false;
        _projectsErrorPl =
            'Nie udało się pobrać listy wzorów: $e. Odśwież listę lub sprawdź połączenie.';
      });
    }
  }

  void _applyLoadedProject(SavedCloudProject proj, {String? rememberUid}) {
    final compiled = RaglanEngine.calculatePattern(proj.config);
    final clamped = clampContiguousProgress(
      compiled,
      lastBodyRow: proj.lastCompletedBodyRow,
      lastSleeveRow: proj.lastCompletedSleeveRow,
    );
    setState(() {
      _activeProjectId = proj.projectId;
      _config = proj.config;
      _activeNotes = proj.notes;
      _simulateKomin = proj.config.unIncreasedNeckRows > 6;
      _pattern = compiled;
      _lastCompletedBodyRow = clamped.body;
      _lastCompletedSleeveRow = clamped.sleeve;
      _hasUnsavedGuestEdits = false;
      final maxRow = compiled.rows.isNotEmpty ? compiled.rows.last.rowNumber : 1;
      if (_vizActiveRow > maxRow) _vizActiveRow = 0;
      _verifyRowNumber = compiled.rows.any((r) => r.rowNumber == 27)
          ? 27
          : (compiled.rows.isNotEmpty ? compiled.rows.first.rowNumber : 1);
    });
    if (rememberUid != null) {
      unawaited(_rememberLastProjectForUser(rememberUid, proj.projectId));
    }
  }

  Future<void> _refreshCloudProjects({bool showLoader = true}) async {
    if (!_cloudService.canSync) return;
    final startedUid = _authService.state.user?.uid;
    final reqSeq = ++_listRequestSeq;
    if (showLoader && mounted) {
      setState(() {
        _isLoadingProjects = true;
        _projectsErrorPl = null;
      });
    }
    try {
      final list = await _cloudService.listProjects();
      if (!mounted ||
          _authService.state.user?.uid != startedUid ||
          reqSeq != _listRequestSeq) {
        return;
      }
      setState(() {
        _cloudProjects = list;
        _isLoadingProjects = false;
        _projectsErrorPl = null;
      });
    } catch (e) {
      if (!mounted ||
          _authService.state.user?.uid != startedUid ||
          reqSeq != _listRequestSeq) {
        return;
      }
      setState(() {
        _isLoadingProjects = false;
        _projectsErrorPl =
            'Nie udało się odświeżyć listy wzorów: $e. Sprawdź połączenie z internetem i kliknij „Odśwież listę”.';
      });
    }
  }

  void _scheduleAutoSave({required Duration delay}) {
    if (_cloudService.canSync) {
      _autoSaveTimer?.cancel();
      _autoSaveTimer = Timer(delay, () {
        unawaited(_flushCloudSave(showSnackOnError: true));
      });
    } else if (!_authService.state.isSignedIn) {
      _hasUnsavedGuestEdits = true;
    }
  }

  Future<void> _flushBeforeTransition({bool showSnackOnError = false}) async {
    if (!_cloudService.canSync) return;
    if (_autoSaveTimer?.isActive ?? false) {
      await _flushCloudSave(showSnackOnError: showSnackOnError);
    } else if (_activeSaveFuture != null) {
      await _activeSaveFuture;
    }
  }

  Future<void> _flushCloudSave({bool showSnackOnError = false}) async {
    _autoSaveTimer?.cancel();
    if (!_cloudService.canSync) return;
    if (_activeSaveFuture != null) {
      _pendingSaveAfterCurrent = true;
      _pendingShowError = _pendingShowError || showSnackOnError;
      await _activeSaveFuture;
      return;
    }

    final completer = Completer<void>();
    _activeSaveFuture = completer.future;
    var currentShowError = showSnackOnError;
    try {
      while (true) {
        _pendingSaveAfterCurrent = false;
        _pendingShowError = false;
        final startedUid = _authService.state.user?.uid;
        final startedProjectId = _activeProjectId;
        if (!_cloudService.canSync || startedUid == null) break;

        final snapshotConfig = _config;
        final snapshotBodyRow = _lastCompletedBodyRow;
        final snapshotSleeveRow = _lastCompletedSleeveRow;
        final snapshotNotes = _activeNotes;

        if (mounted) {
          setState(() => _isSavingCloud = true);
        }
        final err = await _cloudService.saveProject(
          projectId: startedProjectId,
          config: snapshotConfig,
          lastCompletedBodyRow: snapshotBodyRow,
          lastCompletedSleeveRow: snapshotSleeveRow,
          notes: snapshotNotes,
        );
        if (!mounted) break;
        final stillSameSession = _authService.state.user?.uid == startedUid &&
            _activeProjectId == startedProjectId;
        if (err == null) {
          if (stillSameSession) {
            final docId = _cloudService.docIdForCurrentUser(startedProjectId);
            if (docId != null) {
              unawaited(_rememberLastProjectForUser(startedUid, docId));
            }
            _hasUnsavedGuestEdits = false;
          }
        } else if (currentShowError && stillSameSession) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(err)),
          );
        }
        if (!_pendingSaveAfterCurrent) break;
        currentShowError = _pendingShowError;
      }
    } finally {
      _activeSaveFuture = null;
      _pendingSaveAfterCurrent = false;
      _pendingShowError = false;
      if (mounted) {
        setState(() => _isSavingCloud = false);
      }
      completer.complete();
    }
  }

  Future<String?> _requestConfigChange(
    RaglanConfig next, {
    bool? simKomin,
    bool scheduleSave = true,
  }) async {
    final komin = (simKomin ?? _simulateKomin) &&
        next.garmentType != GarmentType.hat;
    final effective = komin
        ? next.copyWith(unIncreasedNeckRows: 16)
        : next.copyWith(unIncreasedNeckRows: 0);

    final needsDialog = _hasStartedProgress &&
        _config.hasStructuralDifferenceFrom(effective);

    if (!needsDialog) {
      final compiled = RaglanEngine.calculatePattern(effective);
      setState(() {
        _config = effective;
        _simulateKomin = komin;
        _pattern = compiled;
        final maxRow = compiled.rows.isNotEmpty
            ? compiled.rows.last.rowNumber
            : 1;
        if (_vizActiveRow > maxRow) _vizActiveRow = 0;
        if (_verifyRowNumber > maxRow) _verifyRowNumber = maxRow;
      });
      if (scheduleSave) {
        _scheduleAutoSave(delay: const Duration(milliseconds: 800));
      }
      return 'Zastosowano zmianę parametrów wzoru.';
    }

    if (_isProgressDialogOpen) return null;
    _isProgressDialogOpen = true;
    final ProgressConflictChoice? choice;
    try {
      choice = await showProgressConflictDialog(
        context,
        completedRowsCount: _completedRowsCount,
      );
    } finally {
      _isProgressDialogOpen = false;
    }
    if (!mounted ||
        choice == null ||
        choice == ProgressConflictChoice.cancel) {
      return null;
    }

    if (choice == ProgressConflictChoice.copyAndApply) {
      await _flushBeforeTransition(showSnackOnError: false);
      if (!mounted) return null;
      final copyTitle = buildBoundedCopyTitle(_config.titlePl);
      final newConfig = effective.copyWith(titlePl: copyTitle);
      final newId = CloudProjectsService.generatePatternId();
      final compiled = RaglanEngine.calculatePattern(newConfig);
      setState(() {
        _activeProjectId = newId;
        _config = newConfig;
        _simulateKomin = komin;
        _pattern = compiled;
        _lastCompletedBodyRow = 0;
        _lastCompletedSleeveRow = 0;
        _stepsFocusToken = 0;
        _vizActiveRow = 0;
        _verifyRowNumber = compiled.rows.any((r) => r.rowNumber == 27)
            ? 27
            : (compiled.rows.isNotEmpty ? compiled.rows.first.rowNumber : 1);
      });
      if (_cloudService.canSync) {
        await _flushCloudSave(showSnackOnError: true);
      } else if (!_authService.state.isSignedIn) {
        _hasUnsavedGuestEdits = true;
      }
      return 'Utworzono kopię „$copyTitle” i nałożono zmianę.';
    }

    final compiled = RaglanEngine.calculatePattern(effective);
    setState(() {
      _config = effective;
      _simulateKomin = komin;
      _pattern = compiled;
      _lastCompletedBodyRow = 0;
      _lastCompletedSleeveRow = 0;
      _stepsFocusToken = 0;
      final maxRow = compiled.rows.isNotEmpty ? compiled.rows.last.rowNumber : 1;
      if (_vizActiveRow > maxRow) _vizActiveRow = 0;
      if (_verifyRowNumber > maxRow) _verifyRowNumber = maxRow;
    });
    if (scheduleSave) {
      _scheduleAutoSave(delay: const Duration(milliseconds: 800));
    }
    return 'Zastosowano zmianę i wyzerowano postęp rzędów.';
  }

  void _toggleBodyRow(int rowNum) {
    final next = toggleContiguousBodyRow(
      _pattern,
      currentBody: _lastCompletedBodyRow,
      currentSleeve: _lastCompletedSleeveRow,
      tappedRow: rowNum,
    );
    setState(() {
      _lastCompletedBodyRow = next.body;
      _lastCompletedSleeveRow = next.sleeve;
    });
    _scheduleAutoSave(delay: const Duration(milliseconds: 350));
  }

  void _toggleSleeveRow(int rowNum) {
    final nextSleeve = toggleContiguousSleeveRow(
      _pattern,
      currentBody: _lastCompletedBodyRow,
      currentSleeve: _lastCompletedSleeveRow,
      tappedRow: rowNum,
    );
    if (nextSleeve == _lastCompletedSleeveRow) return;
    setState(() {
      _lastCompletedSleeveRow = nextSleeve;
    });
    _scheduleAutoSave(delay: const Duration(milliseconds: 350));
  }

  void _resetProgress() {
    setState(() {
      _lastCompletedBodyRow = 0;
      _lastCompletedSleeveRow = 0;
      _stepsFocusToken = 0;
    });
    _scheduleAutoSave(delay: const Duration(milliseconds: 350));
  }

  Future<void> _openPatternsList() async {
    await _flushBeforeTransition(showSnackOnError: false);
    if (!mounted) return;
    setState(() => _showingPatternsList = true);
    if (_cloudService.canSync) {
      await _refreshCloudProjects(showLoader: true);
    }
  }

  Future<void> _createNewPattern() async {
    if (_isCrudDialogOpen) return;
    _isCrudDialogOpen = true;
    final ({String titlePl, NewPatternChoice choice})? res;
    try {
      res = await showCreatePatternDialog(
        context,
        currentPatternTitle: _config.titlePl,
      );
    } finally {
      _isCrudDialogOpen = false;
    }
    if (res == null || !mounted) return;

    await _flushBeforeTransition(showSnackOnError: false);
    if (!mounted) return;

    final base = switch (res.choice) {
      NewPatternChoice.cardigan => createNeutralConfigForType(
        GarmentType.cardigan,
        titlePl: res.titlePl,
      ),
      NewPatternChoice.pullover => createNeutralConfigForType(
        GarmentType.pullover,
        titlePl: res.titlePl,
      ),
      NewPatternChoice.hat => createNeutralConfigForType(
        GarmentType.hat,
        titlePl: res.titlePl,
      ),
      NewPatternChoice.copyCurrent => _config,
    };
    final newConfig = base.copyWith(
      titlePl: res.titlePl,
      unIncreasedNeckRows: 0,
    );
    final newId = CloudProjectsService.generatePatternId();
    final compiled = RaglanEngine.calculatePattern(newConfig);

    setState(() {
      _activeProjectId = newId;
      _config = newConfig;
      _activeNotes = '';
      _simulateKomin = false;
      _pattern = compiled;
      _lastCompletedBodyRow = 0;
      _lastCompletedSleeveRow = 0;
      _stepsFocusToken = 0;
      _vizActiveRow = 0;
      _verifyRowNumber = compiled.rows.any((r) => r.rowNumber == 27)
          ? 27
          : (compiled.rows.isNotEmpty ? compiled.rows.first.rowNumber : 1);
      _showingPatternsList = false;
      _tabIndex = 0;
    });

    if (_cloudService.canSync) {
      await _flushCloudSave(showSnackOnError: true);
      await _refreshCloudProjects(showLoader: false);
    } else {
      _hasUnsavedGuestEdits = true;
    }
  }

  Future<void> _openCloudPattern(SavedCloudProject proj) async {
    await _flushBeforeTransition(showSnackOnError: false);
    if (!mounted) return;
    final uid = _authService.state.user?.uid;
    if (uid != null) {
      _openTargetProject(proj, uid: uid);
      return;
    }
    final hasProgress = proj.completedRowsCount > 0;
    _applyLoadedProject(proj);
    setState(() {
      _showingPatternsList = false;
      _tabIndex = hasProgress ? 2 : 0;
      _stepsFocusToken = hasProgress ? _stepsFocusToken + 1 : 0;
    });
  }

  Future<void> _renameCloudPattern(SavedCloudProject proj) async {
    if (_isCrudDialogOpen) return;
    _isCrudDialogOpen = true;
    final String? nextTitle;
    try {
      nextTitle = await showRenamePatternDialog(
        context,
        initialTitle: proj.titlePl,
      );
    } finally {
      _isCrudDialogOpen = false;
    }
    if (nextTitle == null || nextTitle == proj.titlePl || !mounted) return;

    final startedUid = _authService.state.user?.uid;
    final activeDocId = _cloudService.docIdForCurrentUser(_activeProjectId);
    if (proj.projectId == activeDocId) {
      await _flushBeforeTransition(showSnackOnError: false);
    } else if (_activeSaveFuture != null) {
      await _activeSaveFuture;
    }
    if (!mounted || _authService.state.user?.uid != startedUid) return;

    final err = await _cloudService.renameProject(
      project: proj,
      newTitlePl: nextTitle,
    );
    if (!mounted || _authService.state.user?.uid != startedUid) return;
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      return;
    }
    final currentActiveDocId =
        _cloudService.docIdForCurrentUser(_activeProjectId);
    if (proj.projectId == currentActiveDocId) {
      setState(() {
        _config = _config.copyWith(titlePl: nextTitle);
        _pattern = RaglanEngine.calculatePattern(_config);
      });
    }
    await _refreshCloudProjects(showLoader: false);
  }

  Future<void> _duplicateCloudPattern(SavedCloudProject proj) async {
    if (_isCrudDialogOpen) return;
    _isCrudDialogOpen = true;
    final startedUid = _authService.state.user?.uid;
    final String? copyTitle;
    try {
      await _flushBeforeTransition(showSnackOnError: false);
      if (!mounted || _authService.state.user?.uid != startedUid) return;
      // Przekazuj surowy proj.titlePl — showCopyPatternNameDialog samo wywołuje
      // buildBoundedCopyTitle dokładnie raz (bez podwójnego sufiksu).
      copyTitle = await showCopyPatternNameDialog(
        context,
        initialTitle: proj.titlePl,
      );
    } finally {
      _isCrudDialogOpen = false;
    }
    if (copyTitle == null ||
        !mounted ||
        _authService.state.user?.uid != startedUid) {
      return;
    }

    final newId = CloudProjectsService.generatePatternId();
    final copyConfig = proj.config.copyWith(
      titlePl: copyTitle,
      unIncreasedNeckRows: 0,
    );
    final err = await _cloudService.saveProject(
      projectId: newId,
      config: copyConfig,
      lastCompletedBodyRow: 0,
      lastCompletedSleeveRow: 0,
      notes: proj.notes,
    );
    if (!mounted || _authService.state.user?.uid != startedUid) return;
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      return;
    }
    await _refreshCloudProjects(showLoader: false);
    if (!mounted || _authService.state.user?.uid != startedUid) return;

    final uid = _authService.state.user?.uid;
    final newDocId = _cloudService.docIdForCurrentUser(newId) ?? newId;
    final existingCopy = _cloudProjects
        .where((p) => p.projectId == newDocId)
        .firstOrNull;
    final compiled = RaglanEngine.calculatePattern(copyConfig);
    final loadedCopy = existingCopy ??
        SavedCloudProject(
          projectId: newDocId,
          ownerId: uid ?? proj.ownerId,
          ownerEmail: _authService.state.emailLower ?? proj.ownerEmail,
          titlePl: copyTitle,
          garmentType: copyConfig.garmentType,
          config: copyConfig,
          lastCompletedBodyRow: 0,
          lastCompletedSleeveRow: 0,
          notes: proj.notes,
          totalBodyCount: compiled.rows.length,
          totalSleeveCount: copyConfig.garmentType == GarmentType.hat
              ? 0
              : compiled.sleeveRows.length,
        );
    _applyLoadedProject(loadedCopy, rememberUid: uid);
    setState(() {
      _stepsFocusToken = 0;
      _showingPatternsList = false;
      _tabIndex = 0;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Utworzono i otwarto kopię: „$copyTitle”')),
    );
  }

  Future<void> _deleteCloudPattern(SavedCloudProject proj) async {
    if (_isCrudDialogOpen) return;
    _isCrudDialogOpen = true;
    final bool confirmed;
    try {
      confirmed = await showDeletePatternConfirmDialog(
        context,
        titlePl: proj.titlePl,
      );
    } finally {
      _isCrudDialogOpen = false;
    }
    if (!confirmed || !mounted) return;

    final activeDocId = _cloudService.docIdForCurrentUser(_activeProjectId);
    if (proj.projectId == activeDocId) {
      _autoSaveTimer?.cancel();
      _pendingSaveAfterCurrent = false;
      _pendingShowError = false;
      final inFlight = _activeSaveFuture;
      if (inFlight != null) {
        await inFlight;
      }
      if (!mounted) return;
    }

    final err = await _cloudService.deleteProject(proj.projectId);
    if (!mounted) return;
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      return;
    }
    await _refreshCloudProjects(showLoader: false);
    if (!mounted) return;
    if (proj.projectId == activeDocId) {
      if (_cloudProjects.isNotEmpty) {
        _applyLoadedProject(
          _cloudProjects.first,
          rememberUid: _authService.state.user?.uid,
        );
      } else {
        final starter = builtInPresets['wife_turquoise_cardigan']!;
        final compiled = RaglanEngine.calculatePattern(starter);
        setState(() {
          _activeProjectId = CloudProjectsService.generatePatternId();
          _config = starter;
          _activeNotes = '';
          _simulateKomin = false;
          _pattern = compiled;
          _lastCompletedBodyRow = 0;
          _lastCompletedSleeveRow = 0;
          _stepsFocusToken = 0;
          _vizActiveRow = 0;
          _verifyRowNumber = compiled.rows.any((r) => r.rowNumber == 27)
              ? 27
              : (compiled.rows.isNotEmpty ? compiled.rows.first.rowNumber : 1);
        });
      }
    }
  }

  Future<String?> _handleApplyAiPatch(
    Map<String, dynamic> patch,
    String summary,
  ) async {
    final merged = _config.mergePatch(patch);
    final outcome = await _requestConfigChange(merged);
    if (outcome == null) return null;
    final message = outcome == 'Zastosowano zmianę parametrów wzoru.'
        ? 'Zastosowano odczyt: $summary'
        : outcome;
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
    return message;
  }

  void _openAdminAllowlist() {
    showAdminAllowlistDialog(context: context, authService: _authService);
  }

  @override
  void dispose() {
    _autoSaveTimer?.cancel();
    _authService.removeListener(_onAuthChanged);
    if (_ownsAuthService) {
      _authService.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.sizeOf(context).width;
    final isWide = screenW >= 768;
    final isCompactBar = screenW < 640;
    final auth = _authService.state;
    final activeDocId = _cloudService.docIdForCurrentUser(_activeProjectId);

    final editorBody = IndexedStack(
      index: _tabIndex,
      children: [
        TabSetupView(
          key: ValueKey('setup_${_sessionEpoch}_$_activeProjectId'),
          authState: auth,
          config: _config,
          pattern: _pattern,
          simulateKomin: _simulateKomin,
          hasStartedProgress: _hasStartedProgress,
          canSyncCloud: _cloudService.canSync,
          isSavingCloud: _isSavingCloud,
          onConfigChanged: (next) => unawaited(_requestConfigChange(next)),
          onToggleKomin: (v) =>
              unawaited(_requestConfigChange(_config, simKomin: v)),
          onCreateNewPattern: _createNewPattern,
          onOpenPatternsList: _openPatternsList,
          onRecheckAccess: _authService.recheckAccess,
          onSignOut: _handleSignOut,
          onRequestSignIn: auth.cloudConfigured && !auth.isSignedIn
              ? _authService.signInWithGoogle
              : null,
          onJumpToVisualizer: () => setState(() => _tabIndex = 1),
          onJumpToSteps: () => setState(() => _tabIndex = 2),
          geminiService: _geminiService,
          onApplyAiPatch: _handleApplyAiPatch,
        ),
        TabVisualizerView(
          pattern: _pattern,
          activeRowNumber: _vizActiveRow,
          onActiveRowChanged: (r) => setState(() => _vizActiveRow = r),
          onSwitchRaglanLineStyle: (style) => unawaited(
            _requestConfigChange(_config.copyWith(raglanLineStyle: style)),
          ),
        ),
        TabStepsView(
          key: ValueKey('steps_${_sessionEpoch}_$_activeProjectId'),
          pattern: _pattern,
          lastCompletedBodyRow: _lastCompletedBodyRow,
          lastCompletedSleeveRow: _lastCompletedSleeveRow,
          authState: auth,
          onToggleBodyRow: _toggleBodyRow,
          onToggleSleeveRow: _toggleSleeveRow,
          onShowRowIn3D: (r) => setState(() {
            _vizActiveRow = r;
            _tabIndex = 1;
          }),
          onVerifyRow: (r) => setState(() {
            _verifyRowNumber = r;
            _tabIndex = 3;
          }),
          onResetProgress: _resetProgress,
          onOpenPatternsList: _openPatternsList,
          onRecheckAccess: _authService.recheckAccess,
          onSignOut: _handleSignOut,
          openFocusToken: _stepsFocusToken,
          canSyncCloud: _cloudService.canSync,
          isSavingCloud: _isSavingCloud,
        ),
        TabVerifierAssistantView(
          key: ValueKey('verifier_${_sessionEpoch}_$_activeProjectId'),
          activeProjectId: _activeProjectId,
          pattern: _pattern,
          verifyRowNumber: _verifyRowNumber,
          onVerifyRowChanged: (r) => setState(() => _verifyRowNumber = r),
          authService: _authService,
          geminiService: _geminiService,
          onSignOut: _handleSignOut,
        ),
      ],
    );

    const navItems = [
      (icon: Icons.tune_outlined, active: Icons.tune, label: 'Projekt'),
      (
        icon: Icons.view_in_ar_outlined,
        active: Icons.view_in_ar,
        label: 'Podgląd 3D',
      ),
      (
        icon: Icons.checklist_outlined,
        active: Icons.checklist,
        label: 'Instrukcja',
      ),
      (
        icon: Icons.fact_check_outlined,
        active: Icons.fact_check,
        label: 'Weryfikator',
      ),
    ];

    final patternsListWidget = PatternsListView(
      authState: auth,
      projects: _cloudProjects,
      activeDocId: activeDocId,
      isLoading: _isLoadingProjects,
      errorPl: _projectsErrorPl,
      onSignIn: _authService.signInWithGoogle,
      onSignOut: _handleSignOut,
      onRecheckAccess: _authService.recheckAccess,
      onBackToActivePattern: () => setState(() => _showingPatternsList = false),
      onRefresh: () => _refreshCloudProjects(showLoader: true),
      onCreateNewPattern: _createNewPattern,
      onOpenProject: _openCloudPattern,
      onRenameProject: _renameCloudPattern,
      onDuplicateProject: _duplicateCloudPattern,
      onDeleteProject: _deleteCloudPattern,
    );

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: StudioColors.teal,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.checkroom, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Pracownia Raglanu',
                    style: TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w800,
                      height: 1.1,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    _config.titlePl,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          if (isCompactBar)
            IconButton(
              key: const Key('appbar_patterns_list_btn'),
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              tooltip: _showingPatternsList
                  ? 'Wróć do wzoru'
                  : 'Lista wzorów',
              onPressed: _showingPatternsList
                  ? () => setState(() => _showingPatternsList = false)
                  : _openPatternsList,
              icon: Icon(
                _showingPatternsList
                    ? Icons.arrow_back_rounded
                    : Icons.view_list_rounded,
              ),
            )
          else
            TextButton.icon(
              key: const Key('appbar_patterns_list_btn'),
              onPressed: _showingPatternsList
                  ? () => setState(() => _showingPatternsList = false)
                  : _openPatternsList,
              icon: Icon(
                _showingPatternsList
                    ? Icons.arrow_back_rounded
                    : Icons.view_list_rounded,
                size: 18,
              ),
              label: Text(
                _showingPatternsList ? 'Wróć do wzoru' : 'Lista wzorów',
              ),
            ),
          if (auth.isAdmin)
            IconButton(
              tooltip: 'Lista uprawnionych kont',
              onPressed: _openAdminAllowlist,
              icon: const Icon(Icons.admin_panel_settings_outlined),
            ),
          IconButton(
            tooltip: widget.isDark ? 'Tryb jasny' : 'Tryb ciemny',
            onPressed: widget.onToggleTheme,
            icon: Icon(
              widget.isDark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
          ),
          if (auth.cloudConfigured)
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: auth.isSignedIn
                  ? PopupMenuButton<String>(
                      tooltip: auth.user?.email ?? 'Konto',
                      icon: CircleAvatar(
                        radius: 15,
                        backgroundColor: StudioColors.teal.withValues(
                          alpha: 0.16,
                        ),
                        child: Text(
                          (auth.user?.email ?? 'U')[0].toUpperCase(),
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: StudioColors.teal,
                          ),
                        ),
                      ),
                      onSelected: (v) {
                        if (v == 'logout') unawaited(_handleSignOut());
                        if (v == 'admin') _openAdminAllowlist();
                      },
                      itemBuilder: (ctx) => [
                        PopupMenuItem(
                          enabled: false,
                          child: Text(auth.user?.email ?? 'Zalogowano'),
                        ),
                        if (auth.isAdmin)
                          const PopupMenuItem(
                            value: 'admin',
                            child: Text('Lista uprawnionych kont'),
                          ),
                        const PopupMenuItem(
                          value: 'logout',
                          child: Text('Wyloguj'),
                        ),
                      ],
                    )
                  : TextButton.icon(
                      onPressed: _authService.signInWithGoogle,
                      icon: const Icon(Icons.login, size: 18),
                      label: const Text('Zaloguj'),
                    ),
            ),
        ],
      ),
      body: _showingPatternsList
          ? patternsListWidget
          : (isWide
                ? Row(
                    children: [
                      NavigationRail(
                        selectedIndex: _tabIndex,
                        onDestinationSelected: (i) =>
                            setState(() => _tabIndex = i),
                        labelType: NavigationRailLabelType.all,
                        destinations: [
                          for (final item in navItems)
                            NavigationRailDestination(
                              icon: Icon(item.icon),
                              selectedIcon: Icon(item.active),
                              label: Text(item.label),
                            ),
                        ],
                      ),
                      const VerticalDivider(width: 1),
                      Expanded(child: editorBody),
                    ],
                  )
                : editorBody),
      bottomNavigationBar: _showingPatternsList || isWide
          ? null
          : NavigationBar(
              selectedIndex: _tabIndex,
              onDestinationSelected: (i) => setState(() => _tabIndex = i),
              destinations: [
                for (final item in navItems)
                  NavigationDestination(
                    icon: Icon(item.icon),
                    selectedIcon: Icon(item.active),
                    label: item.label,
                  ),
              ],
            ),
    );
  }
}
