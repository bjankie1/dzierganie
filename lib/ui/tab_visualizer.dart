import 'package:material_ui/material_ui.dart';

import '../engine/raglan_models.dart';
import '../visualizer/garment_3d_view.dart';
import '../visualizer/schematic_2d_view.dart';
import 'studio_theme.dart';

class TabVisualizerView extends StatefulWidget {
  const TabVisualizerView({
    super.key,
    required this.pattern,
    required this.activeRowNumber,
    required this.onActiveRowChanged,
    required this.onSwitchRaglanLineStyle,
  });

  final CompiledPattern pattern;
  final int activeRowNumber; // 0 = off
  final ValueChanged<int> onActiveRowChanged;
  final ValueChanged<RaglanLineStyle> onSwitchRaglanLineStyle;

  @override
  State<TabVisualizerView> createState() => _TabVisualizerViewState();
}

class _TabVisualizerViewState extends State<TabVisualizerView> {
  String _layout = 'split'; // split | 3d | 2d
  bool _xRay = false;
  bool _showButtons = true;
  bool _showSleeves = true;
  bool _autoRotate = true;
  CameraPreset3D _preset = CameraPreset3D.front;
  int _camRev = 0;

  void _setCamera(CameraPreset3D p) {
    setState(() {
      _preset = p;
      _camRev++;
      _autoRotate = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rows = widget.pattern.rows;
    final maxRow = rows.isNotEmpty ? rows.last.rowNumber : 1;
    final clampedRow = widget.activeRowNumber.clamp(0, maxRow);
    final selectedRowObj = clampedRow > 0
        ? rows.where((r) => r.rowNumber == clampedRow).firstOrNull
        : null;
    final activeProgress = selectedRowObj != null ? selectedRowObj.progress : -1.0;

    final isWide = MediaQuery.sizeOf(context).width >= 1040;
    final isHat = widget.pattern.config.garmentType == GarmentType.hat;

    final card3D = SectionCard(
      title: 'Podgląd 3D',
      subtitle: isHat
          ? 'Czapka raglanowa 4 kliny z poświatą moheru'
          : 'Linia raglanu: ${widget.pattern.config.raglanLineStyle.labelPl}',
      icon: Icons.view_in_ar_outlined,
      trailing: !isHat
          ? SegmentedButton<RaglanLineStyle>(
              style: const ButtonStyle(
                visualDensity: VisualDensity.compact,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              segments: const [
                ButtonSegment(
                  value: RaglanLineStyle.straightCyclic,
                  label: Text('Prosta', style: TextStyle(fontSize: 11.5)),
                ),
                ButtonSegment(
                  value: RaglanLineStyle.curvedCompound,
                  label: Text('S-curve', style: TextStyle(fontSize: 11.5)),
                ),
              ],
              selected: {widget.pattern.config.raglanLineStyle},
              onSelectionChanged: (s) => widget.onSwitchRaglanLineStyle(s.first),
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 410,
            child: Garment3DView(
              geometry: widget.pattern.geometry3d,
              xRay: _xRay,
              showButtons: _showButtons,
              showSleeves: _showSleeves,
              autoRotate: _autoRotate,
              activeRowProgress: activeProgress,
              cameraPreset: _preset,
              cameraRevision: _camRev,
              onUserInteract: () {
                if (_autoRotate) setState(() => _autoRotate = false);
              },
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final p in CameraPreset3D.values)
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                  ),
                  onPressed: () => _setCamera(p),
                  child: Text(p.labelPl),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              FilterChip(
                label: const Text('Strefy X-Ray'),
                selected: _xRay,
                onSelected: (v) => setState(() => _xRay = v),
              ),
              if (!isHat) ...[
                FilterChip(
                  label: const Text('Guziki'),
                  selected: _showButtons,
                  onSelected: (v) => setState(() => _showButtons = v),
                ),
                FilterChip(
                  label: const Text('Rękawy'),
                  selected: _showSleeves,
                  onSelected: (v) => setState(() => _showSleeves = v),
                ),
              ],
              FilterChip(
                label: const Text('Auto-obrót'),
                selected: _autoRotate,
                onSelected: (v) => setState(() => _autoRotate = v),
              ),
            ],
          ),
          if (_xRay) ...[
            const SizedBox(height: 10),
            const Wrap(
              spacing: 10,
              runSpacing: 6,
              children: [
                _LegendDot(Color(0xFF17A0B5), 'Korpus'),
                _LegendDot(Color(0xFF365985), 'Rękawy'),
                _LegendDot(Color(0xFFFF6B57), 'Paski raglanowe'),
                _LegendDot(Color(0xFF6BD14B), 'Plisa / patki'),
                _LegendDot(Color(0xFFF4B942), 'Ściągacze'),
                _LegendDot(Color(0xFFFF9F1C), 'Podniesienie karku'),
              ],
            ),
          ],
          const Divider(height: 22),
          Row(
            children: [
              const Icon(Icons.layers_outlined, size: 18),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  clampedRow == 0
                      ? 'Aktywny rząd: wyłączone'
                      : 'Aktywny rząd: $clampedRow / $maxRow',
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (clampedRow > 0)
                TextButton(
                  onPressed: () => widget.onActiveRowChanged(0),
                  child: const Text('Wyczyść'),
                ),
            ],
          ),
          Slider(
            value: clampedRow.toDouble(),
            min: 0,
            max: maxRow.toDouble(),
            divisions: maxRow,
            onChanged: (v) => widget.onActiveRowChanged(v.round()),
          ),
          if (selectedRowObj != null)
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'Rząd ${selectedRowObj.rowNumber} (${selectedRowObj.side}) · ${selectedRowObj.phaseLabelPl} · ${selectedRowObj.totalStitches} o.',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );

    final card2D = SectionCard(
      title: 'Schemat krawiecki 2D',
      subtitle: 'Wymiary w centymetrach, podniesienie karku i mostek pod pachą',
      icon: Icons.draw_outlined,
      child: SizedBox(
        height: 410,
        child: Schematic2DView(pattern: widget.pattern),
      ),
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1380),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'Układ podglądu:',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'split', label: Text('Razem')),
                      ButtonSegment(value: '3d', label: Text('Tylko 3D')),
                      ButtonSegment(value: '2d', label: Text('Tylko 2D')),
                    ],
                    selected: {_layout},
                    onSelectionChanged: (s) => setState(() => _layout = s.first),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (_layout == '3d')
                card3D
              else if (_layout == '2d')
                card2D
              else if (isWide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 6, child: card3D),
                    const SizedBox(width: 16),
                    Expanded(flex: 6, child: card2D),
                  ],
                )
              else
                Column(
                  children: [
                    card3D,
                    const SizedBox(height: 16),
                    card2D,
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot(this.color, this.label);
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 11.5)),
      ],
    );
  }
}
