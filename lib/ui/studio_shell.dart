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
  });

  final bool isDark;
  final VoidCallback onToggleTheme;

  @override
  State<StudioShell> createState() => _StudioShellState();
}

class _StudioShellState extends State<StudioShell> {
  late final AuthAllowlistService _authService;
  late final CloudProjectsService _cloudService;
  late final GeminiKnittingService _geminiService;

  int _tabIndex = 0;
  bool _showingPatternsList = false;

  String _activePresetId = 'wife_turquoise_cardigan';
  late String _activeProjectId;
  late RaglanConfig _config;
  late CompiledPattern _pattern;
  bool _simulateKomin = false;
  String _activeNotes = '';

  int _vizActiveRow = 0;
  int _verifyRowNumber = 27;

  Set<int> _completedBodyRows = {};
  Set<int> _completedSleeveRows = {};

  List<SavedCloudProject> _cloudProjects = const [];
  bool _isLoadingProjects = false;
  bool _isSavingCloud = false;
  bool _isCurrentPersistedInCloud = false;
  bool _hasUnsavedGuestEdits = false;
  String? _projectsErrorPl;
  String? _bootstrappedUid;

  Timer? _autoSaveTimer;
  SharedPreferences? _prefs;

  @override
  void initState() {
    super.initState();
    _authService = AuthAllowlistService()..addListener(_onAuthChanged);
    _cloudService = CloudProjectsService(authService: _authService);
    _geminiService = GeminiKnittingService(authService: _authService);

    _activeProjectId = CloudProjectsService.generatePatternId();
    _config = builtInPresets['wife_turquoise_cardigan']!;
    _pattern = RaglanEngine.calculatePattern(_config);
    _initPrefs();
  }

  Future<void> _initPrefs() async {
    try {
      _prefs = await SharedPreferences.getInstance();
    } catch (_) {
      // Safe fallback in environments without storage.
    }
  }

  String _lastProjectPrefKey(String uid) => 'pracownia_last_project_$uid';

  void _rememberLastProjectForUser(String uid, String docId) {
    _prefs?.setString(_lastProjectPrefKey(uid), docId);
  }

  void _onAuthChanged() {
    if (!mounted) return;
    final auth = _authService.state;
    if (!auth.isSignedIn) {
      _autoSaveTimer?.cancel();
      _bootstrappedUid = null;
      setState(() {
        _cloudProjects = const [];
        _isLoadingProjects = false;
        _isSavingCloud = false;
        _isCurrentPersistedInCloud = false;
        _projectsErrorPl = null;
      });
      return;
    }

    final user = auth.user;
    if (auth.isAuthorized && user != null && user.uid != _bootstrappedUid) {
      _bootstrappedUid = user.uid;
      unawaited(_bootstrapUserPatterns(user.uid));
      return;
    }

    setState(() {});
  }

  Future<void> _bootstrapUserPatterns(String uid) async {
    setState(() {
      _isLoadingProjects = true;
      _projectsErrorPl = null;
    });
    try {
      if (_hasUnsavedGuestEdits) {
        _hasUnsavedGuestEdits = false;
        await _flushCloudSave(showSnackOnError: true);
        await _refreshCloudProjects(showLoader: false);
        if (mounted) {
          setState(() => _isLoadingProjects = false);
        }
        return;
      }

      final list = await _cloudService.listProjects();
      if (!mounted || _bootstrappedUid != uid) return;

      if (list.isNotEmpty) {
        final lastId = _prefs?.getString(_lastProjectPrefKey(uid));
        final target =
            list.where((p) => p.projectId == lastId).firstOrNull ?? list.first;
        _applyLoadedProject(target, rememberUid: uid);
        setState(() {
          _cloudProjects = list;
          _isLoadingProjects = false;
          _showingPatternsList = false;
        });
      } else {
        await _flushCloudSave(showSnackOnError: false);
        final refreshed = await _cloudService.listProjects();
        if (!mounted || _bootstrappedUid != uid) return;
        setState(() {
          _cloudProjects = refreshed;
          _isLoadingProjects = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingProjects = false;
        _projectsErrorPl = 'Nie udało się pobrać listy wzorów: $e';
      });
    }
  }

  void _applyLoadedProject(SavedCloudProject proj, {String? rememberUid}) {
    final compiled = RaglanEngine.calculatePattern(proj.config);
    setState(() {
      _activeProjectId = proj.projectId;
      _activePresetId = proj.config.id;
      _config = proj.config;
      _activeNotes = proj.notes;
      _simulateKomin = proj.config.unIncreasedNeckRows > 6;
      _pattern = compiled;
      _completedBodyRows = Set.from(proj.completedBodyRows);
      _completedSleeveRows = Set.from(proj.completedSleeveRows);
      _isCurrentPersistedInCloud = true;
      _hasUnsavedGuestEdits = false;
      final maxRow = compiled.rows.isNotEmpty ? compiled.rows.last.rowNumber : 1;
      if (_vizActiveRow > maxRow) _vizActiveRow = 0;
      _verifyRowNumber = compiled.rows.any((r) => r.rowNumber == 27)
          ? 27
          : (compiled.rows.isNotEmpty ? compiled.rows.first.rowNumber : 1);
    });
    if (rememberUid != null) {
      _rememberLastProjectForUser(rememberUid, proj.projectId);
    }
  }

  Future<void> _refreshCloudProjects({bool showLoader = true}) async {
    if (!_cloudService.canSync) return;
    if (showLoader && mounted) {
      setState(() {
        _isLoadingProjects = true;
        _projectsErrorPl = null;
      });
    }
    try {
      final list = await _cloudService.listProjects();
      if (!mounted) return;
      final activeDocId = _cloudService.docIdForCurrentUser(_activeProjectId);
      setState(() {
        _cloudProjects = list;
        _isLoadingProjects = false;
        _isCurrentPersistedInCloud =
            activeDocId != null && list.any((p) => p.projectId == activeDocId);
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingProjects = false;
        _projectsErrorPl = 'Nie udało się odświeżyć listy wzorów: $e';
      });
    }
  }

  void _scheduleAutoSave({required Duration delay}) {
    if (_cloudService.canSync) {
      _autoSaveTimer?.cancel();
      _autoSaveTimer = Timer(delay, () {
        unawaited(_flushCloudSave(showSnackOnError: false));
      });
    } else if (!_authService.state.isSignedIn) {
      _hasUnsavedGuestEdits = true;
    }
  }

  Future<void> _flushCloudSave({bool showSnackOnError = false}) async {
    _autoSaveTimer?.cancel();
    if (!_cloudService.canSync) return;
    final user = _authService.state.user;
    if (user == null) return;

    if (mounted) {
      setState(() => _isSavingCloud = true);
    }
    final projectId = _activeProjectId;
    final err = await _cloudService.saveProject(
      projectId: projectId,
      config: _config,
      completedBodyRows: _completedBodyRows,
      completedSleeveRows: _completedSleeveRows,
      notes: _activeNotes,
    );
    if (!mounted) return;
    if (err == null) {
      final docId = _cloudService.docIdForCurrentUser(projectId);
      if (docId != null) {
        _rememberLastProjectForUser(user.uid, docId);
      }
      setState(() {
        _isSavingCloud = false;
        _isCurrentPersistedInCloud = true;
        _hasUnsavedGuestEdits = false;
      });
    } else {
      setState(() => _isSavingCloud = false);
      if (showSnackOnError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(err)),
        );
      }
    }
  }

  void _recompute(
    RaglanConfig next, {
    bool? simKomin,
    bool scheduleSave = true,
  }) {
    final komin = simKomin ?? _simulateKomin;
    final effective = komin && next.garmentType != GarmentType.hat
        ? next.copyWith(unIncreasedNeckRows: 16)
        : next.copyWith(unIncreasedNeckRows: 0);
    setState(() {
      _config = effective;
      _simulateKomin = komin;
      _pattern = RaglanEngine.calculatePattern(effective);
      final maxRow = _pattern.rows.isNotEmpty
          ? _pattern.rows.last.rowNumber
          : 1;
      if (_vizActiveRow > maxRow) _vizActiveRow = 0;
      if (_verifyRowNumber > maxRow) _verifyRowNumber = maxRow;
    });
    if (scheduleSave) {
      _scheduleAutoSave(delay: const Duration(milliseconds: 800));
    }
  }

  void _selectPreset(String id) {
    final preset = builtInPresets[id];
    if (preset == null) return;
    final isDefaultTitle = builtInPresets.values.any(
      (p) => p.titlePl.trim() == _config.titlePl.trim(),
    );
    final nextConfig = isDefaultTitle
        ? preset
        : preset.copyWith(titlePl: _config.titlePl);
    _activePresetId = id;
    _recompute(nextConfig, simKomin: false);
    if (_pattern.rows.any((r) => r.rowNumber == 27)) {
      _verifyRowNumber = 27;
    } else if (_pattern.rows.isNotEmpty) {
      _verifyRowNumber = _pattern.rows.first.rowNumber;
    }
  }

  void _toggleBodyRow(int rowNum) {
    setState(() {
      if (!_completedBodyRows.remove(rowNum)) {
        _completedBodyRows.add(rowNum);
      }
    });
    _scheduleAutoSave(delay: const Duration(milliseconds: 350));
  }

  void _toggleSleeveRow(int rowNum) {
    setState(() {
      if (!_completedSleeveRows.remove(rowNum)) {
        _completedSleeveRows.add(rowNum);
      }
    });
    _scheduleAutoSave(delay: const Duration(milliseconds: 350));
  }

  void _resetProgress() {
    setState(() {
      _completedBodyRows = {};
      _completedSleeveRows = {};
    });
    _scheduleAutoSave(delay: const Duration(milliseconds: 350));
  }

  Future<void> _openPatternsList() async {
    if (_cloudService.canSync && (_autoSaveTimer?.isActive ?? false)) {
      await _flushCloudSave(showSnackOnError: false);
    }
    if (!mounted) return;
    setState(() => _showingPatternsList = true);
    if (_cloudService.canSync) {
      await _refreshCloudProjects(showLoader: true);
    }
  }

  Future<void> _createNewPattern() async {
    final res = await showCreatePatternDialog(
      context,
      currentPatternTitle: _config.titlePl,
    );
    if (res == null || !mounted) return;

    if (_cloudService.canSync && (_autoSaveTimer?.isActive ?? false)) {
      await _flushCloudSave(showSnackOnError: false);
    }

    final base = res.templateId == 'duplicate_current'
        ? _config
        : (builtInPresets[res.templateId] ??
              builtInPresets['wife_turquoise_cardigan']!);
    final newConfig = base.copyWith(
      titlePl: res.titlePl,
      unIncreasedNeckRows: 0,
    );
    final newId = CloudProjectsService.generatePatternId();
    final compiled = RaglanEngine.calculatePattern(newConfig);

    setState(() {
      _activeProjectId = newId;
      _activePresetId = base.id;
      _config = newConfig;
      _activeNotes = '';
      _simulateKomin = false;
      _pattern = compiled;
      _completedBodyRows = {};
      _completedSleeveRows = {};
      _vizActiveRow = 0;
      _verifyRowNumber = compiled.rows.any((r) => r.rowNumber == 27)
          ? 27
          : (compiled.rows.isNotEmpty ? compiled.rows.first.rowNumber : 1);
      _isCurrentPersistedInCloud = false;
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
    if (_cloudService.canSync && (_autoSaveTimer?.isActive ?? false)) {
      await _flushCloudSave(showSnackOnError: false);
    }
    if (!mounted) return;
    _applyLoadedProject(proj, rememberUid: _authService.state.user?.uid);
    setState(() {
      _showingPatternsList = false;
      _tabIndex = 0;
    });
  }

  Future<void> _renameCloudPattern(SavedCloudProject proj) async {
    final nextTitle = await showRenamePatternDialog(
      context,
      initialTitle: proj.titlePl,
    );
    if (nextTitle == null || nextTitle == proj.titlePl || !mounted) return;

    final err = await _cloudService.renameProject(
      project: proj,
      newTitlePl: nextTitle,
    );
    if (!mounted) return;
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      return;
    }
    final activeDocId = _cloudService.docIdForCurrentUser(_activeProjectId);
    if (proj.projectId == activeDocId) {
      setState(() {
        _config = _config.copyWith(titlePl: nextTitle);
        _pattern = RaglanEngine.calculatePattern(_config);
      });
    }
    await _refreshCloudProjects(showLoader: false);
  }

  Future<void> _duplicateCloudPattern(SavedCloudProject proj) async {
    if (_cloudService.canSync && (_autoSaveTimer?.isActive ?? false)) {
      await _flushCloudSave(showSnackOnError: false);
    }
    final copyBase = '${proj.titlePl} (kopia)';
    final copyTitle = copyBase.length > 120
        ? copyBase.substring(0, 120)
        : copyBase;
    final newId = CloudProjectsService.generatePatternId();
    final err = await _cloudService.saveProject(
      projectId: newId,
      config: proj.config.copyWith(titlePl: copyTitle),
      completedBodyRows: const {},
      completedSleeveRows: const {},
      notes: proj.notes,
    );
    if (!mounted) return;
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      return;
    }
    await _refreshCloudProjects(showLoader: false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Utworzono kopię: „$copyTitle”')),
      );
    }
  }

  Future<void> _deleteCloudPattern(SavedCloudProject proj) async {
    final confirmed = await showDeletePatternConfirmDialog(
      context,
      titlePl: proj.titlePl,
    );
    if (!confirmed || !mounted) return;

    final err = await _cloudService.deleteProject(proj.projectId);
    if (!mounted) return;
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      return;
    }
    await _refreshCloudProjects(showLoader: false);
    final activeDocId = _cloudService.docIdForCurrentUser(_activeProjectId);
    if (proj.projectId == activeDocId) {
      if (_cloudProjects.isNotEmpty) {
        _applyLoadedProject(
          _cloudProjects.first,
          rememberUid: _authService.state.user?.uid,
        );
      } else {
        final starter = builtInPresets['wife_turquoise_cardigan']!;
        setState(() {
          _activeProjectId = CloudProjectsService.generatePatternId();
          _activePresetId = starter.id;
          _config = starter;
          _activeNotes = '';
          _simulateKomin = false;
          _pattern = RaglanEngine.calculatePattern(starter);
          _completedBodyRows = {};
          _completedSleeveRows = {};
          _isCurrentPersistedInCloud = false;
        });
      }
    }
  }

  Future<void> _saveCurrentDraftToCloud() async {
    await _flushCloudSave(showSnackOnError: true);
    await _refreshCloudProjects(showLoader: false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Zapisano wzór: „${_config.titlePl}”')),
      );
    }
  }

  void _openAdminAllowlist() {
    showAdminAllowlistDialog(context: context, authService: _authService);
  }

  @override
  void dispose() {
    _autoSaveTimer?.cancel();
    _authService
      ..removeListener(_onAuthChanged)
      ..dispose();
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
          activePresetId: _activePresetId,
          config: _config,
          pattern: _pattern,
          simulateKomin: _simulateKomin,
          canSyncCloud: _cloudService.canSync,
          isSavingCloud: _isSavingCloud,
          isPersistedInCloud: _isCurrentPersistedInCloud,
          onSelectPreset: _selectPreset,
          onConfigChanged: (next) => _recompute(next),
          onToggleKomin: (v) => _recompute(_config, simKomin: v),
          onCreateNewPattern: _createNewPattern,
          onOpenPatternsList: _openPatternsList,
          onRequestSignIn: auth.cloudConfigured && !auth.isSignedIn
              ? _authService.signInWithGoogle
              : null,
          onJumpToVisualizer: () => setState(() => _tabIndex = 1),
          onJumpToSteps: () => setState(() => _tabIndex = 2),
        ),
        TabVisualizerView(
          pattern: _pattern,
          activeRowNumber: _vizActiveRow,
          onActiveRowChanged: (r) => setState(() => _vizActiveRow = r),
          onSwitchRaglanLineStyle: (style) =>
              _recompute(_config.copyWith(raglanLineStyle: style)),
        ),
        TabStepsView(
          pattern: _pattern,
          completedBodyRows: _completedBodyRows,
          completedSleeveRows: _completedSleeveRows,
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
          canSyncCloud: _cloudService.canSync,
          isSavingCloud: _isSavingCloud,
        ),
        TabVerifierAssistantView(
          pattern: _pattern,
          verifyRowNumber: _verifyRowNumber,
          onVerifyRowChanged: (r) => setState(() => _verifyRowNumber = r),
          authService: _authService,
          geminiService: _geminiService,
          onApplyAiPatch: (patch, summary) {
            final merged = _config.mergePatch(patch);
            _recompute(merged);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Zastosowano odczyt: $summary')),
            );
          },
          onOpenAdminAllowlist: _openAdminAllowlist,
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
      currentUnsavedTitle: _config.titlePl,
      isCurrentPersistedInCloud: _isCurrentPersistedInCloud,
      isLoading: _isLoadingProjects,
      errorPl: _projectsErrorPl,
      onSignIn: _authService.signInWithGoogle,
      onRecheckAccess: _authService.recheckAccess,
      onBackToActivePattern: () => setState(() => _showingPatternsList = false),
      onRefresh: () => _refreshCloudProjects(showLoader: true),
      onCreateNewPattern: _createNewPattern,
      onSaveCurrentDraft: _saveCurrentDraftToCloud,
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
                        if (v == 'logout') _authService.signOut();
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
