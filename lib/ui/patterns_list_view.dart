import 'package:material_ui/material_ui.dart';

import '../engine/raglan_models.dart';
import '../services/auth_allowlist_service.dart';
import '../services/cloud_projects_service.dart';
import 'access_denied_panel.dart';
import 'studio_theme.dart';

String formatPolishDateTime(DateTime? dt) {
  if (dt == null) return 'Przed chwilą';
  final local = dt.toLocal();
  String p2(int n) => n.toString().padLeft(2, '0');
  return '${p2(local.day)}.${p2(local.month)}.${local.year}, ${p2(local.hour)}:${p2(local.minute)}';
}

enum NewPatternChoice { cardigan, pullover, hat, copyCurrent }

enum ProgressConflictChoice { copyAndApply, resetProgressAndApply, cancel }

enum GuestDraftChoice { saveAsNew, discardAndOpenLast }

const Map<NewPatternChoice, String> _defaultNewPatternTitles = {
  NewPatternChoice.cardigan: 'Nowy kardigan raglanowy',
  NewPatternChoice.pullover: 'Nowy sweter w okrążeniach',
  NewPatternChoice.hat: 'Nowa czapka raglanowa',
};

Future<({String titlePl, NewPatternChoice choice})?> showCreatePatternDialog(
  BuildContext context, {
  required String currentPatternTitle,
}) {
  return showDialog<({String titlePl, NewPatternChoice choice})>(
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
  NewPatternChoice _choice = NewPatternChoice.cardigan;
  late final TextEditingController _titleCtrl;
  String _lastSuggested = _defaultNewPatternTitles[NewPatternChoice.cardigan]!;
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

  void _selectChoice(NewPatternChoice choice) {
    final suggested = choice == NewPatternChoice.copyCurrent
        ? buildBoundedCopyTitle(widget.currentPatternTitle)
        : (_defaultNewPatternTitles[choice] ?? 'Nowy wzór raglanowy');
    setState(() {
      _choice = choice;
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

  void _submit() {
    final t = _titleCtrl.text.trim();
    if (t.isEmpty) {
      setState(() => _error = 'Wpisz nazwę wzoru.');
      return;
    }
    if (t.length > kMaxPatternTitleLength) {
      setState(
        () => _error =
            'Nazwa może mieć maksymalnie $kMaxPatternTitleLength znaków.',
      );
      return;
    }
    Navigator.of(context).pop((titlePl: t, choice: _choice));
  }

  @override
  Widget build(BuildContext context) {
    const btnMin = Size(48, 48);
    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.add_circle_outline, color: StudioColors.teal),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Nowy wzór',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                height: 1.2,
              ),
            ),
          ),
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
                maxLength: kMaxPatternTitleLength,
                decoration: InputDecoration(
                  labelText: 'Nazwa wzoru',
                  hintText: 'np. „Kardigan wiosenny beżowy”',
                  errorText: _error,
                ),
                onSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 16),
              const Text(
                'Rodzaj wzoru:',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('Kardigan'),
                    selected: _choice == NewPatternChoice.cardigan,
                    onSelected: (_) => _selectChoice(NewPatternChoice.cardigan),
                  ),
                  ChoiceChip(
                    label: const Text('Sweter w okrążeniach'),
                    selected: _choice == NewPatternChoice.pullover,
                    onSelected: (_) => _selectChoice(NewPatternChoice.pullover),
                  ),
                  ChoiceChip(
                    label: const Text('Czapka'),
                    selected: _choice == NewPatternChoice.hat,
                    onSelected: (_) => _selectChoice(NewPatternChoice.hat),
                  ),
                  ChoiceChip(
                    label: const Text('Kopia bieżącego wzoru'),
                    selected: _choice == NewPatternChoice.copyCurrent,
                    onSelected: (_) =>
                        _selectChoice(NewPatternChoice.copyCurrent),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          style: TextButton.styleFrom(minimumSize: btnMin),
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Wróć do listy'),
        ),
        FilledButton.icon(
          style: FilledButton.styleFrom(minimumSize: btnMin),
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

/// Otwiera dialog nazwy kopii wzoru (D-10).
/// Kontrakt: przekazuj surowy [initialTitle] (np. `proj.titlePl`) — sufiks
/// ` (kopia)` jest dodawany dokładnie raz wewnątrz tej funkcji.
Future<String?> showCopyPatternNameDialog(
  BuildContext context, {
  required String initialTitle,
}) {
  return showDialog<String>(
    context: context,
    builder: (ctx) => _RenamePatternDialog(
      initialTitle: buildBoundedCopyTitle(initialTitle),
      dialogTitle: 'Duplikuj wzór',
      fieldLabel: 'Nazwa kopii wzoru',
      confirmLabel: 'Utwórz i otwórz kopię',
      cancelLabel: 'Wróć bez kopiowania',
      icon: Icons.copy_outlined,
    ),
  );
}

class _RenamePatternDialog extends StatefulWidget {
  const _RenamePatternDialog({
    required this.initialTitle,
    this.dialogTitle = 'Zmień nazwę wzoru',
    this.fieldLabel = 'Nowa nazwa wzoru',
    this.confirmLabel = 'Zapisz nazwę',
    this.cancelLabel = 'Zachowaj obecną nazwę',
    this.icon = Icons.edit_outlined,
  });

  final String initialTitle;
  final String dialogTitle;
  final String fieldLabel;
  final String confirmLabel;
  final String cancelLabel;
  final IconData icon;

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
    if (t.length > kMaxPatternTitleLength) {
      setState(
        () => _error =
            'Nazwa może mieć maksymalnie $kMaxPatternTitleLength znaków.',
      );
      return;
    }
    Navigator.of(context).pop(t);
  }

  @override
  Widget build(BuildContext context) {
    const btnMin = Size(48, 48);
    return AlertDialog(
      title: Row(
        children: [
          Icon(widget.icon, color: StudioColors.teal),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              widget.dialogTitle,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                height: 1.2,
              ),
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 420,
        child: TextField(
          controller: _ctrl,
          autofocus: true,
          maxLength: kMaxPatternTitleLength,
          decoration: InputDecoration(
            labelText: widget.fieldLabel,
            errorText: _error,
          ),
          onSubmitted: (_) => _submit(),
        ),
      ),
      actions: [
        TextButton(
          style: TextButton.styleFrom(minimumSize: btnMin),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(widget.cancelLabel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: btnMin),
          onPressed: _submit,
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}

Future<ProgressConflictChoice?> showProgressConflictDialog(
  BuildContext context, {
  required int completedRowsCount,
}) {
  return showDialog<ProgressConflictChoice>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text(
        'Wzór ma już zapisany postęp',
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          height: 1.2,
        ),
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Ten wzór ma już ukończone rzędy ($completedRowsCount). '
                'Zmiana parametru konstrukcyjnego wpłynie na obliczenia i kolejność rzędów. '
                'Wybierz, jak chcesz kontynuować:',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                key: const Key('d06_copy_btn'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(48, 48),
                ),
                onPressed: () =>
                    Navigator.of(ctx).pop(ProgressConflictChoice.copyAndApply),
                child: const Text(
                  'Utwórz kopię i nałóż zmianę',
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 8),
              FilledButton(
                key: const Key('d06_reset_btn'),
                style: FilledButton.styleFrom(
                  backgroundColor: StudioColors.crimson,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(48, 48),
                ),
                onPressed: () => Navigator.of(ctx)
                    .pop(ProgressConflictChoice.resetProgressAndApply),
                child: const Text(
                  'Zastosuj i wyzeruj postęp',
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                key: const Key('d06_cancel_btn'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(48, 48),
                ),
                onPressed: () =>
                    Navigator.of(ctx).pop(ProgressConflictChoice.cancel),
                child: const Text(
                  'Zachowaj obecny wzór i postęp',
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

Future<GuestDraftChoice?> showGuestDraftOnSignInDialog(
  BuildContext context, {
  required String draftTitle,
  required String lastAccountTitle,
}) {
  return showDialog<GuestDraftChoice>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => PopScope(
      canPop: false,
      child: AlertDialog(
        title: const Text(
          'Masz niezapisany szkic z trybu gościa',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            height: 1.2,
          ),
        ),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Przed zalogowaniem zmieniono wzór „$draftTitle”. '
                  'Na Twoim koncie czeka już ostatni zapisany wzór „$lastAccountTitle”. '
                  'Wybierz, co chcesz otworzyć:',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  key: const Key('d07_save_draft_btn'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(48, 48),
                  ),
                  onPressed: () =>
                      Navigator.of(ctx).pop(GuestDraftChoice.saveAsNew),
                  child: const Text(
                    'Zapisz bieżący szkic jako nowy wzór',
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  key: const Key('d07_discard_draft_btn'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(48, 48),
                  ),
                  onPressed: () =>
                      Navigator.of(ctx).pop(GuestDraftChoice.discardAndOpenLast),
                  child: const Text(
                    'Odrzuć szkic i otwórz ostatni wzór z konta',
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

Future<bool> showDeletePatternConfirmDialog(
  BuildContext context, {
  required String titlePl,
}) async {
  final res = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text(
        'Usunąć wzór?',
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          height: 1.2,
        ),
      ),
      content: Text(
        'Wzór „$titlePl” oraz zapisany w nim postęp rzędów zostaną trwale usunięte z bazy.',
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          height: 1.5,
        ),
      ),
      actions: [
        TextButton(
          style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text('Zachowaj wzór'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: StudioColors.crimson,
            foregroundColor: Colors.white,
            minimumSize: const Size(48, 48),
          ),
          onPressed: () => Navigator.of(ctx).pop(true),
          child: const Text('Usuń wzór'),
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
    required this.isLoading,
    required this.errorPl,
    required this.onSignIn,
    required this.onSignOut,
    required this.onRecheckAccess,
    required this.onBackToActivePattern,
    required this.onRefresh,
    required this.onCreateNewPattern,
    required this.onOpenProject,
    required this.onRenameProject,
    required this.onDuplicateProject,
    required this.onDeleteProject,
  });

  final AuthSessionState authState;
  final List<SavedCloudProject> projects;
  final String? activeDocId;
  final bool isLoading;
  final String? errorPl;
  final VoidCallback onSignIn;
  final VoidCallback onSignOut;
  final VoidCallback onRecheckAccess;
  final VoidCallback onBackToActivePattern;
  final VoidCallback onRefresh;
  final VoidCallback onCreateNewPattern;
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
                      'Aby przeglądać i zapisywać wiele wzorów na swoim koncie, zaloguj się przez Google. '
                      'Bez logowania kalkulator i instrukcja działają lokalnie w pamięci RAM bez zapisu.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        height: 1.5,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (authState.cloudConfigured) ...[
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(48, 48),
                        ),
                        onPressed: onSignIn,
                        icon: const Icon(Icons.login),
                        label: const Text('Zaloguj przez Google'),
                      ),
                      const SizedBox(height: 8),
                    ],
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(48, 48),
                      ),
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

    if (authState.isCheckingAccess || !authState.isAuthorized) {
      return UnauthorizedAccessPanel(
        authState: authState,
        onRecheckAccess: onRecheckAccess,
        onSignOut: onSignOut,
        onBack: onBackToActivePattern,
      );
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1080),
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Moje wzory',
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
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
                                  fontWeight: FontWeight.w700,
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
                              style: FilledButton.styleFrom(
                                minimumSize: const Size(48, 48),
                              ),
                              onPressed: onCreateNewPattern,
                              icon: const Icon(Icons.add, size: 18),
                              label: const Text('+ Nowy wzór'),
                            ),
                            OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(48, 48),
                              ),
                              onPressed: onBackToActivePattern,
                              icon: const Icon(
                                Icons.arrow_back_rounded,
                                size: 18,
                              ),
                              label: const Text('Wróć do aktualnego wzoru'),
                            ),
                            IconButton(
                              tooltip: 'Odśwież listę',
                              constraints: const BoxConstraints(
                                minWidth: 48,
                                minHeight: 48,
                              ),
                              onPressed: isLoading ? null : onRefresh,
                              icon: const Icon(Icons.refresh),
                            ),
                          ],
                        ),
                      ],
                    ),
                    if (errorPl != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        errorPl!,
                        style: const TextStyle(
                          color: StudioColors.crimson,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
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
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.checkroom_outlined,
                              size: 48,
                              color: StudioColors.teal,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Nie masz jeszcze żadnych zapisanych wzorów',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Utwórz swój pierwszy wzór przyciskiem „+ Utwórz pierwszy wzór”, '
                              'aby zapisywać parametry i postęp rzędów automatycznie na tym koncie.',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                                height: 1.5,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            FilledButton.icon(
                              style: FilledButton.styleFrom(
                                minimumSize: const Size(48, 48),
                              ),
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
              'Ukończone rzędy: ${project.completedRowsCount} z ${project.totalRowsCount}'
              '${project.totalSleeveCount > 0 ? ' · korpus: ${project.completedBodyCount}/${project.totalBodyCount}, rękawy: ${project.completedSleeveCount}/${project.totalSleeveCount}' : ''}',
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.tonalIcon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(48, 48),
                  ),
                  onPressed: onOpen,
                  icon: const Icon(Icons.open_in_new_rounded, size: 17),
                  label: const Text('Otwórz'),
                ),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(48, 48),
                  ),
                  onPressed: onRename,
                  icon: const Icon(Icons.edit_outlined, size: 17),
                  label: const Text('Zmień nazwę'),
                ),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(48, 48),
                  ),
                  onPressed: onDuplicate,
                  icon: const Icon(Icons.copy_outlined, size: 17),
                  label: const Text('Duplikuj'),
                ),
                TextButton.icon(
                  style: TextButton.styleFrom(
                    foregroundColor: StudioColors.crimson,
                    minimumSize: const Size(48, 48),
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
