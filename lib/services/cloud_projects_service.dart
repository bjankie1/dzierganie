import 'dart:convert';
import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show debugPrint;

import '../engine/raglan_engine.dart';
import '../engine/raglan_models.dart';
import 'auth_allowlist_service.dart';
import 'firebase_bootstrap.dart';

class SavedCloudProject {
  const SavedCloudProject({
    required this.projectId,
    required this.ownerId,
    required this.ownerEmail,
    required this.titlePl,
    required this.garmentType,
    required this.config,
    required this.completedBodyRows,
    required this.completedSleeveRows,
    required this.notes,
    this.createdAt,
    this.updatedAt,
    this.completedBodyCount = 0,
    this.totalBodyCount = 0,
    this.completedSleeveCount = 0,
    this.totalSleeveCount = 0,
  });

  final String projectId;
  final String ownerId;
  final String ownerEmail;
  final String titlePl;
  final GarmentType garmentType;
  final RaglanConfig config;
  final Set<int> completedBodyRows;
  final Set<int> completedSleeveRows;
  final String notes;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int completedBodyCount;
  final int totalBodyCount;
  final int completedSleeveCount;
  final int totalSleeveCount;

  int get completedRowsCount => completedBodyCount + completedSleeveCount;
  int get totalRowsCount => totalBodyCount + totalSleeveCount;
}

class CloudProjectsService {
  CloudProjectsService({required this.authService});

  final AuthAllowlistService authService;
  static final math.Random _rng = math.Random();

  static String generatePatternId() {
    final ts = DateTime.now().millisecondsSinceEpoch;
    final randHex4 = _rng
        .nextInt(0x10000)
        .toRadixString(16)
        .padLeft(4, '0');
    return 'wzor_${ts}_$randHex4';
  }

  FirebaseFirestore? get _db =>
      FirebaseBootstrap.isConfigured && Firebase.apps.isNotEmpty
          ? FirebaseFirestore.instanceFor(
              app: Firebase.app(),
              databaseId: FirebaseBootstrap.databaseId,
            )
          : null;

  bool get canSync =>
      _db != null &&
      authService.state.isAuthorized &&
      authService.state.user != null &&
      authService.state.emailLower != null;

  String _safeId(String raw) {
    final cleaned = raw.replaceAll(RegExp(r'[^a-zA-Z0-9_\-]'), '_');
    final trimmed = cleaned.length > 64 ? cleaned.substring(0, 64) : cleaned;
    return trimmed.isEmpty ? 'projekt_1' : trimmed;
  }

  String _docId(String uid, String raw) {
    // Strip prefix if caller already passed a fully-qualified docId (e.g. from SavedCloudProject.projectId).
    final prefix = '${uid}_';
    final base = raw.startsWith(prefix) ? raw.substring(prefix.length) : raw;
    return '$prefix${_safeId(base)}';
  }

  String? docIdForCurrentUser(String rawProjectId) {
    final user = authService.state.user;
    if (user == null) return null;
    return _docId(user.uid, rawProjectId);
  }

  String _boundedTitle(String title) {
    final t = title.trim();
    if (t.isEmpty) return 'Projekt raglanowy';
    return truncateUtf16Safe(t, kMaxPatternTitleLength);
  }

  Future<List<SavedCloudProject>> listProjects() async {
    final db = _db;
    final user = authService.state.user;
    if (!canSync || db == null || user == null) return const [];

    // Filter strictly by ownerId so security rules prove the query; sort client-side.
    final snap = await db
        .collection('knitting_projects')
        .where('ownerId', isEqualTo: user.uid)
        .get();

    final projects = <SavedCloudProject>[];
    for (final doc in snap.docs) {
      try {
        final d = doc.data();
        final cfgRaw = jsonDecode(d['configJson'] as String? ?? '{}');
        final bodyRaw = jsonDecode(d['completedBodyRowsJson'] as String? ?? '[]');
        final sleeveRaw =
            jsonDecode(d['completedSleeveRowsJson'] as String? ?? '[]');
        if (cfgRaw is! Map<String, dynamic>) continue;

        final parsedCfg = RaglanConfig.fromJson(cfgRaw);
        final resolvedTitle = _boundedTitle(
          d['titlePl'] as String? ?? parsedCfg.titlePl,
        );
        final syncedConfig = parsedCfg.copyWith(titlePl: resolvedTitle);
        final compiled = RaglanEngine.calculatePattern(syncedConfig);

        final rawBodySet = bodyRaw is List
            ? bodyRaw.whereType<num>().map((e) => e.toInt()).toSet()
            : <int>{};
        final rawSleeveSet = sleeveRaw is List
            ? sleeveRaw.whereType<num>().map((e) => e.toInt()).toSet()
            : <int>{};

        final validBodyNumbers = compiled.rows.map((r) => r.rowNumber).toSet();
        final filteredBodySet = rawBodySet.intersection(validBodyNumbers);
        final hasSleeves = syncedConfig.garmentType != GarmentType.hat;
        final validSleeveNumbers = hasSleeves
            ? compiled.sleeveRows.map((r) => r.rowNumber).toSet()
            : <int>{};
        final filteredSleeveSet = rawSleeveSet.intersection(validSleeveNumbers);

        final createdTs = d['createdAt'];
        final updatedTs = d['updatedAt'];
        projects.add(
          SavedCloudProject(
            projectId: doc.id,
            ownerId: d['ownerId'] as String? ?? user.uid,
            ownerEmail: d['ownerEmail'] as String? ?? '',
            titlePl: resolvedTitle,
            garmentType: GarmentType.fromId(d['garmentType'] as String?),
            config: syncedConfig,
            completedBodyRows: filteredBodySet,
            completedSleeveRows: filteredSleeveSet,
            notes: d['notes'] as String? ?? '',
            createdAt: createdTs is Timestamp ? createdTs.toDate() : null,
            updatedAt: updatedTs is Timestamp ? updatedTs.toDate() : null,
            completedBodyCount: filteredBodySet.length,
            totalBodyCount: compiled.rows.length,
            completedSleeveCount: filteredSleeveSet.length,
            totalSleeveCount: validSleeveNumbers.length,
          ),
        );
      } catch (_) {
        debugPrint('CloudProjectsService: pominięto uszkodzony dokument ${doc.id}');
      }
    }
    projects.sort((a, b) {
      final ad = a.updatedAt ?? a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bd = b.updatedAt ?? b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bd.compareTo(ad);
    });
    return projects;
  }

  Future<String?> saveProject({
    required String projectId,
    required RaglanConfig config,
    required Set<int> completedBodyRows,
    required Set<int> completedSleeveRows,
    String notes = '',
  }) async {
    final db = _db;
    final user = authService.state.user;
    final emailLower = authService.state.emailLower;
    if (!canSync || db == null || user == null || emailLower == null) {
      return 'Zapisywanie wymaga zalogowania na zatwierdzone konto.';
    }

    final docId = _docId(user.uid, projectId);
    final cleanTitle = _boundedTitle(config.titlePl);
    final syncedConfig = config.copyWith(titlePl: cleanTitle);
    final configJson = jsonEncode(syncedConfig.toJson());
    final bodyJson = jsonEncode(completedBodyRows.toList()..sort());
    final sleeveJson = jsonEncode(completedSleeveRows.toList()..sort());
    final cleanNotes = truncateUtf16Safe(notes, 2000);

    if (utf8.encode(configJson).length > 16384) {
      return 'Konfiguracja projektu przekracza dopuszczalny rozmiar.';
    }
    if (utf8.encode(bodyJson).length > 4096 ||
        utf8.encode(sleeveJson).length > 4096) {
      return 'Zapis postępu przekracza dopuszczalny rozmiar.';
    }

    try {
      final ref = db.collection('knitting_projects').doc(docId);
      // Sekwencyjność zapisów na nowym dokumencie zapewnia kolejka po stronie
      // StudioShell._flushCloudSave() (ochrona niezmienności createdAt w firestore.rules).
      final existing = await ref.get();
      if (existing.exists) {
        await ref.update({
          'titlePl': cleanTitle,
          'garmentType': syncedConfig.garmentType.id,
          'configJson': configJson,
          'completedBodyRowsJson': bodyJson,
          'completedSleeveRowsJson': sleeveJson,
          'notes': cleanNotes,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      } else {
        await ref.set({
          'ownerId': user.uid,
          'ownerEmail': emailLower,
          'titlePl': cleanTitle,
          'garmentType': syncedConfig.garmentType.id,
          'configJson': configJson,
          'completedBodyRowsJson': bodyJson,
          'completedSleeveRowsJson': sleeveJson,
          'notes': cleanNotes,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
      return null;
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        return 'Nie można zapisać wzoru. Sprawdź, czy nazwa nie przekracza limitu długości '
            '(szczególnie przy polskich znakach), skróć ją lub skontaktuj się z administratorem '
            '($kAdminEmailLower).';
      }
      return 'Nie udało się zapisać wzoru. Sprawdź połączenie z internetem i spróbuj ponownie.';
    } catch (e) {
      return 'Nie udało się zapisać projektu: $e';
    }
  }

  Future<String?> renameProject({
    required SavedCloudProject project,
    required String newTitlePl,
  }) {
    return saveProject(
      projectId: project.projectId,
      config: project.config.copyWith(titlePl: newTitlePl),
      completedBodyRows: project.completedBodyRows,
      completedSleeveRows: project.completedSleeveRows,
      notes: project.notes,
    );
  }

  Future<String?> deleteProject(String projectId) async {
    final db = _db;
    final user = authService.state.user;
    if (!canSync || db == null || user == null) {
      return 'Usuwanie wymaga zalogowania na zatwierdzone konto.';
    }
    try {
      await db
          .collection('knitting_projects')
          .doc(_docId(user.uid, projectId))
          .delete();
      return null;
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        return 'Nie można usunąć wzoru. Sprawdź uprawnienia konta lub skontaktuj się '
            'z administratorem ($kAdminEmailLower).';
      }
      return 'Nie udało się usunąć wzoru. Sprawdź połączenie z internetem i spróbuj ponownie.';
    } catch (e) {
      return 'Nie udało się usunąć projektu: $e';
    }
  }
}
