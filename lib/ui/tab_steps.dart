import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../engine/raglan_models.dart';
import '../services/auth_allowlist_service.dart';
import 'access_denied_panel.dart';
import 'studio_theme.dart';

class TabStepsView extends StatefulWidget {
  const TabStepsView({
    super.key,
    required this.pattern,
    required this.lastCompletedBodyRow,
    required this.lastCompletedSleeveRow,
    required this.authState,
    required this.onToggleBodyRow,
    required this.onToggleSleeveRow,
    required this.onShowRowIn3D,
    required this.onVerifyRow,
    required this.onResetProgress,
    required this.onOpenPatternsList,
    required this.onRecheckAccess,
    required this.onSignOut,
    this.openFocusToken = 0,
    this.canSyncCloud = false,
    this.isSavingCloud = false,
  });

  final CompiledPattern pattern;
  final int lastCompletedBodyRow;
  final int lastCompletedSleeveRow;
  final AuthSessionState authState;
  final ValueChanged<int> onToggleBodyRow;
  final ValueChanged<int> onToggleSleeveRow;
  final ValueChanged<int> onShowRowIn3D;
  final ValueChanged<int> onVerifyRow;
  final VoidCallback onResetProgress;
  final VoidCallback onOpenPatternsList;
  final VoidCallback onRecheckAccess;
  final VoidCallback onSignOut;
  final int openFocusToken;
  final bool canSyncCloud;
  final bool isSavingCloud;

  @override
  State<TabStepsView> createState() => _TabStepsViewState();
}

class _TabStepsViewState extends State<TabStepsView> {
  String _section = 'body'; // body | sleeves
  String _phaseFilter = 'all';
  bool _hideDone = false;

  final ScrollController _scrollController = ScrollController();
  final GlobalKey _targetRowKey = GlobalKey();
  final GlobalKey _sliverListKey = GlobalKey();
  int _handledFocusToken = 0;
  int _autoScrollGeneration = 0;
  int? _targetRowNumber;
  String _targetSection = 'body';
  bool _showAllDoneBanner = false;

  @override
  void initState() {
    super.initState();
    _syncOpenFocus();
  }

  @override
  void didUpdateWidget(covariant TabStepsView oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncOpenFocus();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _syncOpenFocus() {
    if (widget.lastCompletedBodyRow <= 0 &&
        widget.lastCompletedSleeveRow <= 0) {
      _showAllDoneBanner = false;
      _targetRowNumber = null;
      return;
    }
    if (_showAllDoneBanner &&
        !findFirstIncompleteTarget(
          widget.pattern,
          widget.lastCompletedBodyRow,
          widget.lastCompletedSleeveRow,
        ).allDone) {
      _showAllDoneBanner = false;
    }
    if (widget.openFocusToken != _handledFocusToken &&
        widget.openFocusToken > 0) {
      _handledFocusToken = widget.openFocusToken;
      _phaseFilter = 'all';
      _hideDone = false;
      final target = findFirstIncompleteTarget(
        widget.pattern,
        widget.lastCompletedBodyRow,
        widget.lastCompletedSleeveRow,
      );
      _section = target.section;
      _targetSection = target.section;
      _targetRowNumber = target.rowNumber;
      _showAllDoneBanner = target.allDone;
      final token = _handledFocusToken;
      final generation = ++_autoScrollGeneration;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _performAutoScroll(
          target.index,
          token: token,
          generation: generation,
          attempt: 0,
          jumps: 0,
        );
      });
    }
  }

  void _performAutoScroll(
    int targetIdx, {
    required int token,
    required int generation,
    required int attempt,
    required int jumps,
    double? minBoundOffset,
    double? maxBoundOffset,
  }) {
    if (!mounted ||
        token != _handledFocusToken ||
        generation != _autoScrollGeneration ||
        _section != _targetSection) {
      return;
    }
    if (!_scrollController.hasClients) {
      if (attempt < 8) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _performAutoScroll(
            targetIdx,
            token: token,
            generation: generation,
            attempt: attempt + 1,
            jumps: jumps,
            minBoundOffset: minBoundOffset,
            maxBoundOffset: maxBoundOffset,
          );
        });
      }
      return;
    }
    final pos = _scrollController.position;
    if (_showAllDoneBanner) {
      _scrollController.jumpTo(0.0);
      return;
    }
    final ctx = _targetRowKey.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        alignment: 0.12,
        duration: const Duration(milliseconds: 250),
      );
      return;
    }
    if (jumps >= 28) return;

    // Leniwy SliverList.builder nie buduje elementów poza ekranem (Pitfall 6).
    // Mierzymy faktyczną wysokość i numery aktualnie zamontowanych kart,
    // dzięki czemu skok działa niezależnie od realnej wysokości opisu rzędu.
    int? minRow;
    int? maxRow;
    var builtCount = 0;
    var totalHeight = 0.0;
    final listCtx = _sliverListKey.currentContext;
    void inspect(Element el) {
      final w = el.widget;
      int? num;
      if (_targetSection == 'body' && w is _BodyRowCard) {
        num = w.row.rowNumber;
      } else if (_targetSection == 'sleeves' && w is _SleeveRowCard) {
        num = w.row.rowNumber;
      }
      if (num != null) {
        minRow = minRow == null ? num : math.min(minRow!, num);
        maxRow = maxRow == null ? num : math.max(maxRow!, num);
        final ro = el.renderObject;
        if (ro is RenderBox && ro.hasSize) {
          totalHeight += ro.size.height;
          builtCount++;
        }
        return;
      }
      el.visitChildElements(inspect);
    }

    if (listCtx is Element) {
      listCtx.visitChildElements(inspect);
    }

    final cur = pos.pixels;
    var nextMin = minBoundOffset;
    var nextMax = maxBoundOffset;
    double nextOffset;

    final targetNum = _targetRowNumber;
    if (targetNum != null && minRow != null && maxRow != null) {
      final localAvgH = builtCount > 0 ? totalHeight / builtCount : 400.0;
      if (maxRow! < targetNum) {
        nextMin = math.max(nextMin ?? 0.0, cur);
        final est = cur + math.max(pos.viewportDimension * 0.85, (targetNum - maxRow!) * localAvgH);
        nextOffset = nextMax != null
            ? (est > nextMin && est < nextMax ? est : (nextMin + nextMax) / 2.0)
            : est;
      } else if (minRow! > targetNum) {
        nextMax = math.min(nextMax ?? pos.maxScrollExtent, cur);
        final est = cur - math.max(pos.viewportDimension * 0.85, (minRow! - targetNum) * localAvgH);
        nextOffset = nextMin != null
            ? (est > nextMin && est < nextMax ? est : (nextMin + nextMax) / 2.0)
            : est;
      } else {
        // Przedział obejmuje szukany numer, lecz brak jeszcze kontekstu klucza.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _performAutoScroll(
            targetIdx,
            token: token,
            generation: generation,
            attempt: attempt,
            jumps: jumps + 1,
            minBoundOffset: nextMin,
            maxBoundOffset: nextMax,
          );
        });
        return;
      }
    } else {
      nextOffset = 260.0 + targetIdx * 400.0;
    }

    final clamped = nextOffset.clamp(0.0, pos.maxScrollExtent);
    if ((clamped - cur).abs() < 1.0) return;
    _scrollController.jumpTo(clamped);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _performAutoScroll(
        targetIdx,
        token: token,
        generation: generation,
        attempt: attempt,
        jumps: jumps + 1,
        minBoundOffset: nextMin,
        maxBoundOffset: nextMax,
      );
    });
  }

  Future<void> _confirmResetProgress(BuildContext context, int doneCount) async {
    if (doneCount == 0) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(
          'Wyzerować postęp rzędów?',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            height: 1.2,
          ),
        ),
        content: const Text(
          'Wszystkie odhaczone rzędy tego wzoru zostaną odznaczone.',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            key: const Key('reset_progress_cancel_btn'),
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Zachowaj postęp'),
          ),
          FilledButton(
            key: const Key('reset_progress_confirm_btn'),
            style: FilledButton.styleFrom(
              minimumSize: const Size(48, 48),
              backgroundColor: StudioColors.crimson,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Wyzeruj postęp'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      widget.onResetProgress();
    }
  }

  void _jumpToNext() {
    if (_section == 'body') {
      final next = widget.pattern.rows
          .where((r) => r.rowNumber > widget.lastCompletedBodyRow)
          .firstOrNull;
      if (next != null) {
        widget.onShowRowIn3D(next.rowNumber);
      }
    } else {
      final next = widget.pattern.sleeveRows
          .where((r) => r.rowNumber > widget.lastCompletedSleeveRow)
          .firstOrNull;
      if (next != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Następne okrążenie rękawa: ${next.rowNumber} (${next.phaseLabelPl})',
            ),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accentTextColor = isDark
        ? theme.colorScheme.primary
        : StudioColors.tealDark;
    final isHat = widget.pattern.config.garmentType == GarmentType.hat;
    final hasSleeves = !isHat && widget.pattern.sleeveRows.isNotEmpty;
    final splitRow = underarmSplitRowNumber(widget.pattern);
    final sleevesUnlocked = hasSleeves &&
        (splitRow == null || widget.lastCompletedBodyRow >= splitRow);
    final showBody = _section == 'body' || !hasSleeves;
    final isSignedInWithoutAccess = widget.authState.cloudConfigured &&
        widget.authState.isSignedIn &&
        (widget.authState.isCheckingAccess || !widget.authState.isAuthorized);

    final bodyTotal = widget.pattern.rows.length;
    final sleeveTotal = widget.pattern.sleeveRows.length;
    final total = showBody ? bodyTotal : sleeveTotal;
    final bodyDoneCount = widget.pattern.rows
        .where((r) => r.rowNumber <= widget.lastCompletedBodyRow)
        .length;
    final sleeveDoneCount = hasSleeves
        ? widget.pattern.sleeveRows
              .where((r) => r.rowNumber <= widget.lastCompletedSleeveRow)
              .length
        : 0;
    final doneCount = showBody ? bodyDoneCount : sleeveDoneCount;
    final pct = total > 0 ? doneCount / total : 0.0;

    final phases = <String, String>{};
    if (showBody) {
      for (final r in widget.pattern.rows) {
        phases.putIfAbsent(r.phase, () => r.phaseLabelPl);
      }
    } else {
      for (final r in widget.pattern.sleeveRows) {
        phases.putIfAbsent(r.phase, () => r.phaseLabelPl);
      }
    }
    if (_phaseFilter != 'all' && !phases.containsKey(_phaseFilter)) {
      _phaseFilter = 'all';
    }

    final filteredBody = showBody
        ? widget.pattern.rows.where((r) {
            if (_phaseFilter != 'all' && r.phase != _phaseFilter) return false;
            if (_hideDone && r.rowNumber <= widget.lastCompletedBodyRow) {
              return false;
            }
            return true;
          }).toList()
        : const <CompiledRow>[];

    final filteredSleeves = !showBody
        ? widget.pattern.sleeveRows.where((r) {
            if (_phaseFilter != 'all' && r.phase != _phaseFilter) return false;
            if (_hideDone && r.rowNumber <= widget.lastCompletedSleeveRow) {
              return false;
            }
            return true;
          }).toList()
        : const <SleeveRow>[];

    final itemCount = showBody ? filteredBody.length : filteredSleeves.length;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1080),
        child: CustomScrollView(
          controller: _scrollController,
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              sliver: SliverToBoxAdapter(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          alignment: WrapAlignment.spaceBetween,
                          children: [
                            if (hasSleeves)
                              SegmentedButton<String>(
                                segments: [
                                  ButtonSegment(
                                    value: 'body',
                                    label: Text('Karczek i korpus ($bodyTotal)'),
                                  ),
                                  ButtonSegment(
                                    value: 'sleeves',
                                    label: Text('Rękawy ($sleeveTotal)'),
                                  ),
                                ],
                                selected: {showBody ? 'body' : 'sleeves'},
                                onSelectionChanged: (s) {
                                  _autoScrollGeneration++;
                                  setState(() {
                                    _section = s.first;
                                    _phaseFilter = 'all';
                                  });
                                },
                              )
                            else
                              Text(
                                'Instrukcja krok po kroku ($bodyTotal okr.)',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                FilledButton.tonalIcon(
                                  onPressed: _jumpToNext,
                                  icon: const Icon(Icons.play_arrow, size: 18),
                                  label: const Text('Następny rząd'),
                                ),
                                OutlinedButton.icon(
                                  onPressed: widget.onOpenPatternsList,
                                  icon: const Icon(
                                    Icons.view_list_rounded,
                                    size: 18,
                                  ),
                                  label: const Text('Lista wzorów'),
                                ),
                                IconButton(
                                  tooltip: 'Wyzeruj postęp',
                                  constraints: const BoxConstraints(
                                    minWidth: 48,
                                    minHeight: 48,
                                  ),
                                  onPressed: () => _confirmResetProgress(
                                    context,
                                    bodyDoneCount + sleeveDoneCount,
                                  ),
                                  icon: const Icon(Icons.restart_alt),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(999),
                                child: LinearProgressIndicator(
                                  value: pct,
                                  minHeight: 8,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              '$doneCount / $total (${(pct * 100).round()}%)',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                        if (!showBody && !sleevesUnlocked) ...[
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: StudioColors.amber.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: StudioColors.amber.withValues(
                                  alpha: 0.4,
                                ),
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(
                                  Icons.lock_outline,
                                  size: 18,
                                  color: StudioColors.amber,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Rękawy dzierga się po wykonaniu podziału pod pachą (ukończ Rząd $splitRow w sekcji Karczek i korpus, aby odblokować oznaczanie okrążeń rękawów).',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      height: 1.4,
                                      color: theme.colorScheme.onSurface,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        if (_showAllDoneBanner) ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: StudioColors.teal.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: StudioColors.teal.withValues(
                                  alpha: 0.35,
                                ),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.check_circle_outline,
                                  size: 18,
                                  color: accentTextColor,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Wszystkie rzędy tego wzoru są ukończone.',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: accentTextColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            ChoiceChip(
                              label: const Text('Wszystkie fazy'),
                              selected: _phaseFilter == 'all',
                              onSelected: (_) {
                                _autoScrollGeneration++;
                                setState(() => _phaseFilter = 'all');
                              },
                            ),
                            for (final entry in phases.entries)
                              ChoiceChip(
                                label: Text(entry.value),
                                selected: _phaseFilter == entry.key,
                                onSelected: (_) {
                                  _autoScrollGeneration++;
                                  setState(() => _phaseFilter = entry.key);
                                },
                              ),
                            FilterChip(
                              label: const Text('Ukryj ukończone'),
                              selected: _hideDone,
                              onSelected: (v) {
                                _autoScrollGeneration++;
                                setState(() => _hideDone = v);
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'W pełni rozwinięty opis po polsku — bez skrótów z mnożnikami. Ważne przypomnienia pojawiają się zawsze na górze danego rzędu.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (isSignedInWithoutAccess)
                          UnauthorizedAccessPanel(
                            authState: widget.authState,
                            onRecheckAccess: widget.onRecheckAccess,
                            onSignOut: widget.onSignOut,
                            compact: true,
                          )
                        else
                          Row(
                            children: [
                              Icon(
                                widget.isSavingCloud
                                    ? Icons.sync
                                    : (widget.canSyncCloud
                                          ? Icons.cloud_done_outlined
                                          : Icons.info_outline),
                                size: 14,
                                color: widget.canSyncCloud
                                    ? StudioColors.teal
                                    : theme.colorScheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  widget.isSavingCloud
                                      ? 'Zapisywanie zmian...'
                                      : (widget.canSyncCloud
                                            ? 'Postęp zapisywany automatycznie w bazie'
                                            : 'Tryb bez logowania — postęp nie zapisuje się w bazie'),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: widget.canSyncCloud
                                        ? StudioColors.teal
                                        : theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (itemCount == 0)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'Wszystkie rzędy w tym filtrze są ukończone.',
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                sliver: SliverList.builder(
                  key: _sliverListKey,
                  itemCount: itemCount,
                  itemBuilder: (context, idx) {
                    if (showBody) {
                      final r = filteredBody[idx];
                      final done = r.rowNumber <= widget.lastCompletedBodyRow;
                      final isTarget = _targetRowNumber == r.rowNumber &&
                          _targetSection == 'body';
                      return _BodyRowCard(
                        key: isTarget ? _targetRowKey : null,
                        row: r,
                        done: done,
                        onToggle: () => widget.onToggleBodyRow(r.rowNumber),
                        onShow3D: () => widget.onShowRowIn3D(r.rowNumber),
                        onVerify: () => widget.onVerifyRow(r.rowNumber),
                      );
                    }
                    final r = filteredSleeves[idx];
                    final done = r.rowNumber <= widget.lastCompletedSleeveRow;
                    final isTarget = _targetRowNumber == r.rowNumber &&
                        _targetSection == 'sleeves';
                    return _SleeveRowCard(
                      key: isTarget ? _targetRowKey : null,
                      row: r,
                      done: done,
                      locked: !sleevesUnlocked,
                      onToggle: () => widget.onToggleSleeveRow(r.rowNumber),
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

class _BodyRowCard extends StatelessWidget {
  const _BodyRowCard({
    super.key,
    required this.row,
    required this.done,
    required this.onToggle,
    required this.onShow3D,
    required this.onVerify,
  });

  final CompiledRow row;
  final bool done;
  final VoidCallback onToggle;
  final VoidCallback onShow3D;
  final VoidCallback onVerify;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sideColor = row.side == 'PS'
        ? StudioColors.teal
        : (row.side == 'LS' ? StudioColors.slate : StudioColors.sage);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        color: done
            ? theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4)
            : null,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onToggle,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (row.alerts.isNotEmpty) ...[
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final a in row.alerts) _AlertChip(alert: a),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      label: done
                          ? 'Cofnij postęp od rzędu ${row.rowNumber}'
                          : 'Oznacz rzędy do ${row.rowNumber} jako ukończone',
                      checked: done,
                      child: SizedBox(
                        width: 48,
                        height: 48,
                        child: Checkbox(
                          value: done,
                          onChanged: (_) => onToggle(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                row.side == 'OKR'
                                    ? 'Okrążenie ${row.rowNumber}'
                                    : 'Rząd ${row.rowNumber}',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  decoration: done
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                              _Pill(row.side, sideColor),
                              _Pill(
                                row.phaseLabelPl,
                                theme.colorScheme.onSurfaceVariant,
                                outlined: true,
                              ),
                              _Pill(
                                '${row.totalStitches} o.${row.deltaStitches > 0 ? ' (+${row.deltaStitches})' : (row.deltaStitches < 0 ? ' (${row.deltaStitches})' : '')}',
                                row.deltaStitches != 0
                                    ? StudioColors.terracotta
                                    : StudioColors.sage,
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          for (final line in row.instructionsPl)
                            _InstructionStepBlock(
                              rawInstruction: line,
                              dimmed: done,
                            ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                'Wysokość: przód ${fmtDec(row.cumulativeFrontCm)} cm · tył ${fmtDec(row.cumulativeBackCm)} cm',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                              TextButton.icon(
                                style: TextButton.styleFrom(
                                  visualDensity: VisualDensity.compact,
                                ),
                                onPressed: onShow3D,
                                icon: const Icon(
                                  Icons.view_in_ar_outlined,
                                  size: 16,
                                ),
                                label: const Text('Pokaż w 3D'),
                              ),
                              TextButton.icon(
                                style: TextButton.styleFrom(
                                  visualDensity: VisualDensity.compact,
                                ),
                                onPressed: onVerify,
                                icon: const Icon(
                                  Icons.fact_check_outlined,
                                  size: 16,
                                ),
                                label: const Text('Sprawdź oczka'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SleeveRowCard extends StatelessWidget {
  const _SleeveRowCard({
    super.key,
    required this.row,
    required this.done,
    required this.locked,
    required this.onToggle,
  });

  final SleeveRow row;
  final bool done;
  final bool locked;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        color: done
            ? theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4)
            : null,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: locked ? null : onToggle,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (row.alerts.isNotEmpty) ...[
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final a in row.alerts) _AlertChip(alert: a),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      label: locked
                          ? 'Okrążenie rękawa ${row.rowNumber} zablokowane do wykonania podziału pod pachą'
                          : (done
                                ? 'Cofnij postęp od okrążenia rękawa ${row.rowNumber}'
                                : 'Oznacz okrążenia rękawa do ${row.rowNumber} jako ukończone'),
                      checked: done,
                      child: SizedBox(
                        width: 48,
                        height: 48,
                        child: Checkbox(
                          value: done,
                          onChanged: locked ? null : (_) => onToggle(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            children: [
                              Text(
                                'Okrążenie rękawa ${row.rowNumber}',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  decoration: done
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                              _Pill(row.phaseLabelPl, StudioColors.slate, outlined: true),
                              _Pill(
                                '${row.totalStitches} o.${row.deltaStitches != 0 ? ' (${row.deltaStitches > 0 ? '+' : ''}${row.deltaStitches})' : ''}',
                                row.deltaStitches != 0
                                    ? StudioColors.terracotta
                                    : StudioColors.sage,
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          for (final line in row.instructionsPl)
                            _InstructionStepBlock(
                              rawInstruction: line,
                              dimmed: done,
                            ),
                          Text(
                            'Długość od pachy: ${fmtDec(row.cumulativeCm)} cm',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AlertChip extends StatelessWidget {
  const _AlertChip({required this.alert});
  final RowAlert alert;

  @override
  Widget build(BuildContext context) {
    final style = alertStyleFor(alert.type);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: style.color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: style.color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(style.icon, size: 14, color: style.color),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              alert.labelPl,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: style.color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill(this.text, this.color, {this.outlined = false});
  final String text;
  final Color color;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: outlined ? Colors.transparent : color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: outlined ? 0.38 : 0.25)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

class _InstructionStepBlock extends StatelessWidget {
  const _InstructionStepBlock({
    required this.rawInstruction,
    required this.dimmed,
  });

  final String rawInstruction;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lines = rawInstruction
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    if (lines.isEmpty) return const SizedBox.shrink();

    final bgColor = theme.colorScheme.surfaceContainerHighest.withValues(
      alpha: dimmed ? 0.25 : 0.45,
    );
    final barColor =
        dimmed ? theme.colorScheme.outlineVariant : StudioColors.teal;
    final zoneColor = dimmed
        ? theme.colorScheme.onSurfaceVariant
        : theme.colorScheme.onSurface;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final line in lines)
          Builder(
            builder: (_) {
              final colonIdx = line.indexOf(':');
              final hasZone = colonIdx > 0 &&
                  colonIdx <= 68 &&
                  !line.substring(0, colonIdx).contains('->');
              final zoneHeader =
                  hasZone ? line.substring(0, colonIdx).trim() : null;
              final bodyText =
                  hasZone ? line.substring(colonIdx + 1).trim() : line;
              final parts = bodyText
                  .split(' -> ')
                  .map((p) => p.trim())
                  .where((p) => p.isNotEmpty)
                  .toList();

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(10, 7, 10, 7),
                    decoration: BoxDecoration(
                      color: bgColor,
                      border: Border(
                        left: BorderSide(color: barColor, width: 3),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (zoneHeader != null && zoneHeader.isNotEmpty) ...[
                          Text(
                            zoneHeader,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                              height: 1.3,
                              color: zoneColor,
                            ),
                          ),
                          const SizedBox(height: 3),
                        ],
                        if (parts.length >= 2)
                          for (var i = 0; i < parts.length; i++)
                            Padding(
                              padding: EdgeInsets.only(
                                bottom: i == parts.length - 1 ? 0 : 3,
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '• ',
                                    style:
                                        theme.textTheme.bodyMedium?.copyWith(
                                      height: 1.5,
                                      fontWeight: FontWeight.w700,
                                      color: zoneColor,
                                    ),
                                  ),
                                  Expanded(
                                    child: _HighlightedInstructionText(
                                      text: parts[i],
                                      dimmed: dimmed,
                                    ),
                                  ),
                                ],
                              ),
                            )
                        else
                          _HighlightedInstructionText(
                            text: parts.length == 1 ? parts.first : bodyText,
                            dimmed: dimmed,
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}

class _HighlightedInstructionText extends StatelessWidget {
  const _HighlightedInstructionText({
    required this.text,
    required this.dimmed,
  });
  final String text;
  final bool dimmed;

  static final _tokenRe = RegExp(r'\b(M1R|M1L|P1|P2|M[1-8]|DS|GSR)\b');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final baseStyle = theme.textTheme.bodyMedium!.copyWith(
      height: 1.5,
      color: dimmed
          ? theme.colorScheme.onSurfaceVariant
          : theme.colorScheme.onSurface,
    );

    final spans = <InlineSpan>[];
    var cursor = 0;
    for (final m in _tokenRe.allMatches(text)) {
      if (m.start > cursor) {
        spans.add(TextSpan(text: text.substring(cursor, m.start)));
      }
      final tok = m.group(0)!;
      final tokCol = (tok == 'M1R' || tok == 'M1L')
          ? StudioColors.terracotta
          : (tok == 'DS' || tok == 'GSR')
          ? StudioColors.amber
          : StudioColors.teal;
      spans.add(
        TextSpan(
          text: tok,
          style: baseStyle.copyWith(
            fontWeight: FontWeight.w800,
            color: dimmed ? theme.colorScheme.onSurfaceVariant : tokCol,
            backgroundColor: dimmed
                ? null
                : tokCol.withValues(alpha: 0.12),
          ),
        ),
      );
      cursor = m.end;
    }
    if (cursor < text.length) {
      spans.add(TextSpan(text: text.substring(cursor)));
    }
    return Text.rich(TextSpan(style: baseStyle, children: spans));
  }
}
