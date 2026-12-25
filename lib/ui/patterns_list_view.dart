import 'package:material_ui/material_ui.dart';

import '../services/auth_allowlist_service.dart';
import '../services/cloud_projects_service.dart';
import 'studio_theme.dart';

String formatPolishDateTime(DateTime? dt) {
  if (dt == null) return 'Przed chwilą';
  final local = dt.toLocal();
  String p2(int n) => n.toString().padLeft(2, '0');
  return '${p2(local.day)}.${p2(local.month)}.${local.year}, ${p2(local.hour)}:${p2(local.minute)}';
}

const Map<String, String> _defaultTemplateTitles = {
  'wife_turquoise_cardigan': 'Nowy kardigan raglanowy',
  'cable_pullover': 'Nowy sweter warkoczowy',
  'raglan_hat': 'Nowa czapka raglanowa',
  'duplicate_current': 'Kopia bieżącego wzoru',
};

Future<({String titlePl, String templateId})?> showCreatePatternDialog(
  BuildContext context, {
  required String currentPatternTitle,
}) {
  return showDialog<({String titlePl, String templateId})>(
    context: context,
    builder: (ctx) => _CreatePatternDialog(
      currentPatternTitle: currentPatternTitle,
    ),
  );
}

class _CreatePatternDialog extends StatefulWidget {
  const _CreatePatternDialog({required this.currentPatternTitle});
  final String currentPatternTitle;

  @override
  State<_CreatePatternDialog> createState() => _CreatePatternDialogState();
}

class _CreatePatternDialogState extends State<_CreatePatternDialog> {
  String _templateId = 'wife_turquoise_cardigan';
  late final TextEditingController _titleCtrl;
  String _lastSuggested = _defaultTemplateTitles['wife_turquoise_cardigan']!;
  String? _error;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: _lastSuggested);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    super.dispose();
  }

  void _selectTemplate(String id) {
    final suggested = id == 'duplicate_current'
        ? _boundedCopyTitle(widget.currentPatternTitle)
        : (_defaultTemplateTitles[id] ?? 'Nowy wzór raglanowy');
    setState(() {
      _templateId = id;
      if (_titleCtrl.text.trim().isEmpty ||
          _titleCtrl.text.trim() == _lastSuggested) {
        _titleCtrl.text = suggested;
        _titleCtrl.selection = TextSelection.collapsed(
          offset: suggested.length,
        );
      }
      _lastSuggested = suggested;
      _error = null;
    });
  }

  String _boundedCopyTitle(String original) {
    final base = original.trim().isEmpty ? 'Wzór raglanowy' : original.trim();
    final copy = '$base (kopia)';
    return copy.length > 120 ? copy.substring(0, 120) : copy;
  }

  void _submit() {
    final t = _titleCtrl.text.trim();
    if (t.isEmpty) {
      setState(() => _error = 'Wpisz nazwę wzoru.');
      return;
    }
    if (t.length > 120) {
      setState(() => _error = 'Nazwa może mieć maksymalnie 120 znaków.');
      return;
    }
    Navigator.of(context).pop((titlePl: t, templateId: _templateId));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.add_circle_outline, color: StudioColors.teal),
          SizedBox(width: 8),
          Expanded(child: Text('Nowy wzór')),
        ],
      ),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _titleCtrl,
                autofocus: true,
                maxLength: 120,
                decoration: InputDecoration(
                  labelText: 'Nazwa wzoru',
                  hintText: 'np. „Kardigan wiosenny beżowy”',
                  errorText: _error,
                ),
                onSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 12),
              const Text(
                'Baza startowa:',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('Kardigan (turkus)'),
                    selected: _templateId == 'wife_turquoise_cardigan',
                    onSelected: (_) =>
                        _selectTemplate('wife_turquoise_cardigan'),
                  ),
                  ChoiceChip(
                    label: const Text('Sweter warkoczowy'),
                    selected: _templateId == 'cable_pullover',
                    onSelected: (_) => _selectTemplate('cable_pullover'),
                  ),
                  ChoiceChip(
                    label: const Text('Czapka raglanowa'),
                    selected: _templateId == 'raglan_hat',
                    onSelected: (_) => _selectTemplate('raglan_hat'),
                  ),
                  ChoiceChip(
                    label: const Text('Duplikuj bieżący wzór'),
                    selected: _templateId == 'duplicate_current',
                    onSelected: (_) => _selectTemplate('duplicate_current'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Anuluj'),
        ),
        FilledButton.icon(
          onPressed: _submit,
          icon: const Icon(Icons.check, size: 18),
          label: const Text('Utwórz wzór'),
        ),
      ],
    );
  }
}

Future<String?> showRenamePatternDialog(
  BuildContext context, {
  required String initialTitle,
}) {
  return showDialog<String>(
    context: context,
    builder: (ctx) => _RenamePatternDialog(initialTitle: initialTitle),
  );
}

class _RenamePatternDialog extends StatefulWidget {
  const _RenamePatternDialog({required this.initialTitle});
  final String initialTitle;

  @override
  State<_RenamePatternDialog> createState() => _RenamePatternDialogState();
}

class _RenamePatternDialogState extends State<_RenamePatternDialog> {
  late final TextEditingController _ctrl;
  String? _error;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.initialTitle);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _submit() {
    final t = _ctrl.text.trim();
    if (t.isEmpty) {
      setState(() => _error = 'Wpisz nazwę wzoru.');
      return;
    }
    if (t.length > 120) {
      setState(() => _error = 'Nazwa może mieć maksymalnie 120 znaków.');
      return;
    }
    Navigator.of(context).pop(t);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.edit_outlined, color: StudioColors.teal),
          SizedBox(width: 8),
          Expanded(child: Text('Zmień nazwę wzoru')),
        ],
      ),
      content: SizedBox(
        width: 420,
        child: TextField(
          controller: _ctrl,
          autofocus: true,
          maxLength: 120,
          decoration: InputDecoration(
            labelText: 'Nowa nazwa wzoru',
            errorText: _error,
          ),
          onSubmitted: (_) => _submit(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Anuluj'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Zapisz nazwę')),
      ],
    );
  }
}

Future<bool> showDeletePatternConfirmDialog(
  BuildContext context, {
  required String titlePl,
}) async {
  final res = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Usunąć wzór?'),
      content: Text(
        'Wzór „$titlePl” oraz zapisany w nim postęp rzędów zostaną trwale usunięte z bazy.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text('Anuluj'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: StudioColors.crimson),
          onPressed: () => Navigator.of(ctx).pop(true),
          child: const Text('Usuń'),
        ),
      ],
    ),
  );
  return res ?? false;
}

class PatternsListView extends StatelessWidget {
  const PatternsListView({
    super.key,
    required this.authState,
    required this.projects,
    required this.activeDocId,
    required this.currentUnsavedTitle,
    required this.isCurrentPersistedInCloud,
    required this.isLoading,
    required this.errorPl,
    required this.onSignIn,
    required this.onRecheckAccess,
    required this.onBackToActivePattern,
    required this.onRefresh,
    required this.onCreateNewPattern,
    required this.onSaveCurrentDraft,
    required this.onOpenProject,
    required this.onRenameProject,
    required this.onDuplicateProject,
    required this.onDeleteProject,
  });

  final AuthSessionState authState;
  final List<SavedCloudProject> projects;
  final String? activeDocId;
  final String currentUnsavedTitle;
  final bool isCurrentPersistedInCloud;
  final bool isLoading;
  final String? errorPl;
  final VoidCallback onSignIn;
  final VoidCallback onRecheckAccess;
  final VoidCallback onBackToActivePattern;
  final VoidCallback onRefresh;
  final VoidCallback onCreateNewPattern;
  final VoidCallback onSaveCurrentDraft;
  final ValueChanged<SavedCloudProject> onOpenProject;
  final ValueChanged<SavedCloudProject> onRenameProject;
  final ValueChanged<SavedCloudProject> onDuplicateProject;
  final ValueChanged<SavedCloudProject> onDeleteProject;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (!authState.isSignedIn || !authState.cloudConfigured) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(
                      Icons.lock_outline_rounded,
                      size: 40,
                      color: StudioColors.teal,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Lista wzorów — wymagane logowanie',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Dostęp do listy zapisanych wzorów w bazie wymaga zalogowania przez Google. '
                      'Bez logowania możesz swobodnie tworzyć, nazywać i przeliczać wzór oraz '
                      'oglądać podgląd 3D i instrukcje — jednak nic nie zapisuje się do bazy.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        height: 1.45,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (authState.cloudConfigured) ...[
                      FilledButton.icon(
                        onPressed: onSignIn,
                        icon: const Icon(Icons.login),
                        label: const Text('Zaloguj przez Google'),
                      ),
                      const SizedBox(height: 10),
                    ],
                    OutlinedButton.icon(
                      onPressed: onBackToActivePattern,
                      icon: const Icon(Icons.arrow_back_rounded),
                      label: const Text('Wróć do aktualnego wzoru'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    if (!authState.isAuthorized) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (authState.isCheckingAccess) ...[
                      const Center(child: CircularProgressIndicator()),
                      const SizedBox(height: 14),
                      const Text(
                        'Sprawdzam uprawnienia konta...',
                        textAlign: TextAlign.center,
                      ),
                    ] else ...[
                      const Icon(
                        Icons.hourglass_top_rounded,
                        size: 38,
                        color: StudioColors.amber,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        authState.errorPl ??
                            'To konto oczekuje na dodanie przez administratora do listy uprawnionych.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 18),
                      FilledButton.icon(
                        onPressed: onRecheckAccess,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Sprawdź ponownie'),
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: onBackToActivePattern,
                        icon: const Icon(Icons.arrow_back_rounded),
                        label: const Text('Wróć do aktualnego wzoru'),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1080),
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Moje wzory',
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: StudioColors.teal.withValues(
                                  alpha: 0.14,
                                ),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '${projects.length}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: StudioColors.teal,
                                ),
                              ),
                            ),
                          ],
                        ),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            FilledButton.icon(
                              onPressed: onCreateNewPattern,
                              icon: const Icon(Icons.add, size: 18),
                              label: const Text('+ Nowy wzór'),
                            ),
                            OutlinedButton.icon(
                              onPressed: onBackToActivePattern,
                              icon: const Icon(
                                Icons.arrow_back_rounded,
                                size: 18,
                              ),
                              label: const Text('Wróć do aktualnego wzoru'),
                            ),
                            IconButton(
                              tooltip: 'Odśwież listę',
                              onPressed: isLoading ? null : onRefresh,
                              icon: const Icon(Icons.refresh),
                            ),
                          ],
                        ),
                      ],
                    ),
                    if (!isCurrentPersistedInCloud) ...[
                      const SizedBox(height: 12),
                      Card(
                        color: StudioColors.teal.withValues(alpha: 0.08),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Wrap(
                            spacing: 12,
                            runSpacing: 8,
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.info_outline,
                                    color: StudioColors.teal,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      'Masz niezapisany bieżący wzór: „$currentUnsavedTitle”.',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              FilledButton.tonalIcon(
                                onPressed: onSaveCurrentDraft,
                                icon: const Icon(Icons.save_outlined, size: 18),
                                label: const Text(
                                  'Zapisz bieżący wzór w bazie',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    if (errorPl != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        errorPl!,
                        style: const TextStyle(
                          color: StudioColors.crimson,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (isLoading)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: CircularProgressIndicator()),
              )
            else if (projects.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(28),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.checkroom_outlined,
                              size: 40,
                              color: StudioColors.teal,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Nie masz jeszcze żadnych zapisanych wzorów',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 14),
                            FilledButton.icon(
                              onPressed: onCreateNewPattern,
                              icon: const Icon(Icons.add),
                              label: const Text('+ Utwórz pierwszy wzór'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                sliver: SliverList.builder(
                  itemCount: projects.length,
                  itemBuilder: (context, idx) {
                    final p = projects[idx];
                    final isCurrent = p.projectId == activeDocId;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _PatternListCard(
                        project: p,
                        isCurrent: isCurrent,
                        onOpen: () => onOpenProject(p),
                        onRename: () => onRenameProject(p),
                        onDuplicate: () => onDuplicateProject(p),
                        onDelete: () => onDeleteProject(p),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PatternListCard extends StatelessWidget {
  const _PatternListCard({
    required this.project,
    required this.isCurrent,
    required this.onOpen,
    required this.onRename,
    required this.onDuplicate,
    required this.onDelete,
  });

  final SavedCloudProject project;
  final bool isCurrent;
  final VoidCallback onOpen;
  final VoidCallback onRename;
  final VoidCallback onDuplicate;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pct = project.totalRowsCount > 0
        ? (project.completedRowsCount / project.totalRowsCount).clamp(0.0, 1.0)
        : 0.0;

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isCurrent
              ? StudioColors.teal
              : (theme.brightness == Brightness.dark
                    ? StudioColors.darkBorder
                    : StudioColors.lightBorder),
          width: isCurrent ? 1.8 : 1.0,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  project.titlePl,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (isCurrent)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: StudioColors.teal.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      'Ostatnio otwarty',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: StudioColors.teal,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${project.garmentType.labelPl} · próbka ${fmtDec(project.config.gaugeSts)}×${fmtDec(project.config.gaugeRows)} / 10 cm',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 16,
              runSpacing: 4,
              children: [
                _MetaDateText(
                  icon: Icons.calendar_today_outlined,
                  text: 'Utworzono: ${formatPolishDateTime(project.createdAt)}',
                ),
                _MetaDateText(
                  icon: Icons.update_outlined,
                  text:
                      'Ostatnia zmiana: ${formatPolishDateTime(project.updatedAt)}',
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(value: pct, minHeight: 8),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  '${(pct * 100).round()}%',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Postęp: ${project.completedRowsCount} skończonych rzędów (z ${project.totalRowsCount} rz.)'
              '${project.totalSleeveCount > 0 ? ' · korpus: ${project.completedBodyCount}/${project.totalBodyCount}, rękawy: ${project.completedSleeveCount}/${project.totalSleeveCount}' : ''}',
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.tonalIcon(
                  onPressed: onOpen,
                  icon: const Icon(Icons.open_in_new_rounded, size: 17),
                  label: const Text('Otwórz'),
                ),
                OutlinedButton.icon(
                  onPressed: onRename,
                  icon: const Icon(Icons.edit_outlined, size: 17),
                  label: const Text('Zmień nazwę'),
                ),
                OutlinedButton.icon(
                  onPressed: onDuplicate,
                  icon: const Icon(Icons.copy_outlined, size: 17),
                  label: const Text('Duplikuj'),
                ),
                TextButton.icon(
                  style: TextButton.styleFrom(
                    foregroundColor: StudioColors.crimson,
                  ),
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline, size: 17),
                  label: const Text('Usuń'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetaDateText extends StatelessWidget {
  const _MetaDateText({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 5),
        Text(text, style: TextStyle(fontSize: 12, color: color)),
      ],
    );
  }
}
