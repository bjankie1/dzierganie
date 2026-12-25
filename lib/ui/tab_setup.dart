import 'package:material_ui/material_ui.dart';

import '../engine/raglan_models.dart';
import '../engine/stitch_catalog.dart';
import 'studio_theme.dart';

class _PresetMeta {
  const _PresetMeta(this.id, this.badge, this.title, this.subtitle);
  final String id, badge, title, subtitle;
}

const _presetMetas = [
  _PresetMeta(
    'wife_turquoise_cardigan',
    'Domyślny',
    'Kardigan Żony — Turkus + Moher',
    'Szachownica 3×4 wg beżowego swetra: 97 o. start, GSR z dodawaniami od 1. rzędu, dziurki na plisie francuskiej.',
  ),
  _PresetMeta(
    'cable_pullover',
    'Kompensacja α_w',
    'Sweter warkoczowy w okrążeniach',
    'Warkocze 8-o. (α_w = 0,78): automatyczne +28% oczek na szerokość i wyliczenie cable flare.',
  ),
  _PresetMeta(
    'raglan_hat',
    'Czapka 4 kliny',
    'Czapka raglanowa',
    'Podwójny ściągacz 2×2, ujemny luz 7–9% i płynne zamknięcie denka do 8–12 oczek.',
  ),
];

class TabSetupView extends StatelessWidget {
  const TabSetupView({
    super.key,
    required this.activePresetId,
    required this.config,
    required this.pattern,
    required this.simulateKomin,
    required this.canSyncCloud,
    required this.isSavingCloud,
    required this.isPersistedInCloud,
    required this.onSelectPreset,
    required this.onConfigChanged,
    required this.onToggleKomin,
    required this.onCreateNewPattern,
    required this.onOpenPatternsList,
    this.onRequestSignIn,
    required this.onJumpToVisualizer,
    required this.onJumpToSteps,
  });

  final String activePresetId;
  final RaglanConfig config;
  final CompiledPattern pattern;
  final bool simulateKomin;
  final bool canSyncCloud;
  final bool isSavingCloud;
  final bool isPersistedInCloud;
  final ValueChanged<String> onSelectPreset;
  final ValueChanged<RaglanConfig> onConfigChanged;
  final ValueChanged<bool> onToggleKomin;
  final VoidCallback onCreateNewPattern;
  final VoidCallback onOpenPatternsList;
  final VoidCallback? onRequestSignIn;
  final VoidCallback onJumpToVisualizer;
  final VoidCallback onJumpToSteps;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isWide = MediaQuery.sizeOf(context).width >= 1020;

    final leftColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildPatternIdentityCard(theme),
        const SizedBox(height: 16),
        _buildPresets(theme),
        const SizedBox(height: 16),
        _buildModeAndRaglanStyle(theme),
        const SizedBox(height: 16),
        if (config.sizingMode == SizingMode.normalize &&
            config.garmentType != GarmentType.hat) ...[
          _buildOriginalPatternCard(),
          const SizedBox(height: 16),
        ],
        _buildGaugeAndStitchCard(theme),
        const SizedBox(height: 16),
        _buildDimensionsAndDetailsCard(theme),
        const SizedBox(height: 16),
        _buildYarnCard(theme),
      ],
    );

    final rightColumn = _buildLiveSummaryColumn(context, theme);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1320),
          child: isWide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 7, child: leftColumn),
                    const SizedBox(width: 16),
                    Expanded(flex: 4, child: rightColumn),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    rightColumn,
                    const SizedBox(height: 16),
                    leftColumn,
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildPatternIdentityCard(ThemeData theme) {
    final statusText = isSavingCloud
        ? 'Zapisywanie zmian w bazie...'
        : (canSyncCloud
              ? (isPersistedInCloud
                    ? 'Wszystkie parametry i postęp zapisują się automatycznie w bazie.'
                    : 'Wzór zostanie zapisany w bazie po pierwszej zmianie lub ręcznym kliknięciu „Lista wzorów”.')
              : 'Tryb bez logowania — możesz swobodnie tworzyć wzór, ale nic nie zapisuje się do bazy.');

    return SectionCard(
      title: 'Nazwa i zarządzanie wzorem',
      subtitle: 'Każdy wzór ma własną nazwę, parametry i postęp rzędów',
      icon: Icons.edit_note_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _PatternTitleField(
            value: config.titlePl,
            onChanged: (val) => onConfigChanged(config.copyWith(titlePl: val)),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                isSavingCloud
                    ? Icons.sync
                    : (canSyncCloud
                          ? Icons.cloud_done_outlined
                          : Icons.info_outline),
                size: 16,
                color: canSyncCloud
                    ? StudioColors.teal
                    : theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  statusText,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: canSyncCloud
                        ? StudioColors.teal
                        : theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.tonalIcon(
                onPressed: onCreateNewPattern,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('+ Nowy wzór'),
              ),
              OutlinedButton.icon(
                onPressed: onOpenPatternsList,
                icon: const Icon(Icons.view_list_rounded, size: 18),
                label: const Text('Lista wzorów'),
              ),
              if (!canSyncCloud && onRequestSignIn != null)
                FilledButton.icon(
                  onPressed: onRequestSignIn,
                  icon: const Icon(Icons.login, size: 18),
                  label: const Text('Zaloguj, aby zapisywać'),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPresets(ThemeData theme) {
    return SectionCard(
      title: 'Gotowe projekty startowe',
      subtitle: 'Wybierz bazę — wszystkie liczby przeliczają się natychmiast',
      icon: Icons.auto_awesome_outlined,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final cols = constraints.maxWidth >= 660 ? 3 : 1;
          final w = cols == 1
              ? constraints.maxWidth
              : (constraints.maxWidth - (cols - 1) * 10) / cols;
          return Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final meta in _presetMetas)
                SizedBox(
                  width: w,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => onSelectPreset(meta.id),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        color: activePresetId == meta.id
                            ? theme.colorScheme.primary.withValues(alpha: 0.11)
                            : theme.colorScheme.surface,
                        border: Border.all(
                          color: activePresetId == meta.id
                              ? theme.colorScheme.primary
                              : theme.dividerColor.withValues(alpha: 0.4),
                          width: activePresetId == meta.id ? 1.8 : 1.0,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: activePresetId == meta.id
                                  ? theme.colorScheme.primary
                                  : theme.colorScheme.primary.withValues(
                                      alpha: 0.14,
                                    ),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              meta.badge,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: activePresetId == meta.id
                                    ? theme.colorScheme.onPrimary
                                    : theme.colorScheme.primary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            meta.title,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            meta.subtitle,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildModeAndRaglanStyle(ThemeData theme) {
    return SectionCard(
      title: 'Konstrukcja i geometria linii raglanu',
      subtitle: 'Wybierz typ wyrobu, sposób wyliczania i przebieg skosu',
      icon: Icons.architecture_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Typ wyrobu',
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          SegmentedButton<GarmentType>(
            segments: const [
              ButtonSegment(
                value: GarmentType.cardigan,
                label: Text('Kardigan'),
              ),
              ButtonSegment(
                value: GarmentType.pullover,
                label: Text('Sweter'),
              ),
              ButtonSegment(
                value: GarmentType.hat,
                label: Text('Czapka'),
              ),
            ],
            selected: {config.garmentType},
            onSelectionChanged: (set) {
              onConfigChanged(config.copyWith(garmentType: set.first));
            },
          ),
          if (config.garmentType != GarmentType.hat) ...[
            const SizedBox(height: 14),
            Text(
              'Tryb przeliczenia',
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            SegmentedButton<SizingMode>(
              segments: const [
                ButtonSegment(
                  value: SizingMode.dimensions,
                  label: Text('Wymiary docelowe (cm)'),
                ),
                ButtonSegment(
                  value: SizingMode.normalize,
                  label: Text('Normalizacja wzoru'),
                ),
              ],
              selected: {config.sizingMode},
              onSelectionChanged: (set) {
                onConfigChanged(config.copyWith(sizingMode: set.first));
              },
            ),
            const SizedBox(height: 14),
            Text(
              'Geometria linii raglanu',
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            SegmentedButton<RaglanLineStyle>(
              segments: const [
                ButtonSegment(
                  value: RaglanLineStyle.straightCyclic,
                  label: Text('Prosta (cykliczna)'),
                ),
                ButtonSegment(
                  value: RaglanLineStyle.curvedCompound,
                  label: Text('Łuk S-curve (2 fazy)'),
                ),
              ],
              selected: {config.raglanLineStyle},
              onSelectionChanged: (set) {
                onConfigChanged(config.copyWith(raglanLineStyle: set.first));
              },
            ),
            const SizedBox(height: 6),
            Text(
              config.raglanLineStyle.descriptionPl,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildOriginalPatternCard() {
    return SectionCard(
      title: 'Parametry wzoru źródłowego (z książki)',
      subtitle: 'Przeliczenie przeskaluje oczka do Twojej próbki po praniu',
      icon: Icons.menu_book_outlined,
      child: _FieldWrap(
        children: [
          _NumField(
            label: 'Próbka wzoru (o./10 cm)',
            value: config.origGaugeSts,
            onChanged: (v) => onConfigChanged(config.copyWith(origGaugeSts: v)),
          ),
          _NumField(
            label: 'Próbka wzoru (rz./10 cm)',
            value: config.origGaugeRows,
            onChanged: (v) => onConfigChanged(config.copyWith(origGaugeRows: v)),
          ),
          _IntField(
            label: 'Oczka dekoltu wzoru',
            value: config.origNeckSts,
            onChanged: (v) => onConfigChanged(config.copyWith(origNeckSts: v)),
          ),
          _IntField(
            label: 'Oczka klatki wzoru',
            value: config.origChestSts,
            onChanged: (v) => onConfigChanged(config.copyWith(origChestSts: v)),
          ),
          _IntField(
            label: 'Oczka rękawa wzoru',
            value: config.origSleeveSts,
            onChanged: (v) => onConfigChanged(config.copyWith(origSleeveSts: v)),
          ),
          _IntField(
            label: 'Rzędy karczka wzoru',
            value: config.origYokeRows,
            onChanged: (v) => onConfigChanged(config.copyWith(origYokeRows: v)),
          ),
        ],
      ),
    );
  }

  Widget _buildGaugeAndStitchCard(ThemeData theme) {
    final spec = getStitch(config.mainStitch);
    return SectionCard(
      title: 'Twoja próbka po praniu i ścieg',
      subtitle:
          'Współczynnik ściągania: α_w = ${fmtDec(spec.widthFactor, 2)} · α_h = ${fmtDec(spec.heightFactor, 2)}',
      icon: Icons.straighten_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _FieldWrap(
            children: [
              _NumField(
                label: 'Oczka na 10 cm',
                value: config.gaugeSts,
                min: 6,
                max: 50,
                onChanged: (v) => onConfigChanged(config.copyWith(gaugeSts: v)),
              ),
              _NumField(
                label: 'Rzędy na 10 cm',
                value: config.gaugeRows,
                min: 8,
                max: 70,
                onChanged: (v) => onConfigChanged(config.copyWith(gaugeRows: v)),
              ),
              _NumField(
                label: 'Druty główne (mm)',
                value: config.needleMm,
                min: 2,
                max: 15,
                onChanged: (v) => onConfigChanged(config.copyWith(needleMm: v)),
              ),
              _NumField(
                label: 'Druty do ściągacza (mm)',
                value: config.ribNeedleMm,
                min: 2,
                max: 12,
                onChanged: (v) =>
                    onConfigChanged(config.copyWith(ribNeedleMm: v)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _FieldWrap(
            children: [
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: stitchCatalog.containsKey(config.mainStitch)
                    ? config.mainStitch
                    : 'checkerboard',
                decoration: const InputDecoration(labelText: 'Ścieg główny'),
                items: stitchCatalog.values
                    .map(
                      (s) => DropdownMenuItem(
                        value: s.id,
                        child: Text(
                          '${s.namePl} (α_w=${fmtDec(s.widthFactor, 2)})',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v == null) return;
                  final st = getStitch(v);
                  onConfigChanged(
                    config.copyWith(
                      mainStitch: v,
                      motifW: st.motifW,
                      motifH: st.motifH,
                    ),
                  );
                },
              ),
              if (config.garmentType != GarmentType.hat)
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: stitchCatalog.containsKey(config.sleeveStitch)
                      ? config.sleeveStitch
                      : config.mainStitch,
                  decoration: const InputDecoration(labelText: 'Ścieg rękawa'),
                  items: stitchCatalog.values
                      .map(
                        (s) => DropdownMenuItem(
                          value: s.id,
                          child: Text(s.namePl, overflow: TextOverflow.ellipsis),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) {
                      onConfigChanged(config.copyWith(sleeveStitch: v));
                    }
                  },
                ),
              if (config.mainStitch == 'checkerboard') ...[
                _IntField(
                  label: 'Szerokość kwadratu (W)',
                  value: config.motifW,
                  min: 1,
                  max: 16,
                  onChanged: (v) => onConfigChanged(config.copyWith(motifW: v)),
                ),
                _IntField(
                  label: 'Wysokość kwadratu (H)',
                  value: config.motifH,
                  min: 1,
                  max: 20,
                  onChanged: (v) => onConfigChanged(config.copyWith(motifH: v)),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Text(
            spec.descriptionPl,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDimensionsAndDetailsCard(ThemeData theme) {
    if (config.garmentType == GarmentType.hat) {
      return SectionCard(
        title: 'Wymiary czapki raglanowej',
        icon: Icons.accessibility_new_outlined,
        child: Column(
          children: [
            _FieldWrap(
              children: [
                _NumField(
                  label: 'Obwód głowy (cm)',
                  value: config.hatHeadCircCm,
                  min: 38,
                  max: 68,
                  onChanged: (v) =>
                      onConfigChanged(config.copyWith(hatHeadCircCm: v)),
                ),
                _NumField(
                  label: 'Ujemny luz (%)',
                  value: config.hatNegativeEasePct,
                  min: 0,
                  max: 20,
                  onChanged: (v) =>
                      onConfigChanged(config.copyWith(hatNegativeEasePct: v)),
                ),
                _NumField(
                  label: 'Wysokość czapki (cm)',
                  value: config.hatHeightCm,
                  min: 14,
                  max: 32,
                  onChanged: (v) =>
                      onConfigChanged(config.copyWith(hatHeightCm: v)),
                ),
                _IntField(
                  label: 'Pasek raglanowy (o.)',
                  value: config.raglanStripSts,
                  min: 1,
                  max: 6,
                  onChanged: (v) =>
                      onConfigChanged(config.copyWith(raglanStripSts: v)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Podwójnie wywijany brzeg (ściągacz)'),
              value: config.hatFoldedBrim,
              onChanged: (v) =>
                  onConfigChanged(config.copyWith(hatFoldedBrim: v)),
            ),
          ],
        ),
      );
    }

    return SectionCard(
      title: 'Wymiary docelowe i detale wykończenia',
      subtitle: 'Bezszwowy podział po karczku na 3 obwody (1 korpus + 2 rękawy)',
      icon: Icons.checkroom_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _FieldWrap(
            children: [
              _NumField(
                label: 'Obwód dekoltu (cm)',
                value: config.neckCircCm,
                min: 30,
                max: 75,
                onChanged: (v) =>
                    onConfigChanged(config.copyWith(neckCircCm: v)),
              ),
              _NumField(
                label: 'Podniesienie karku GSR (cm)',
                value: config.backDropCm,
                min: 0,
                max: 8,
                onChanged: (v) =>
                    onConfigChanged(config.copyWith(backDropCm: v)),
              ),
              _NumField(
                label: 'Głębokość karczka (cm)',
                value: config.yokeDepthCm,
                min: 10,
                max: 36,
                onChanged: (v) =>
                    onConfigChanged(config.copyWith(yokeDepthCm: v)),
              ),
              _NumField(
                label: 'Obwód klatki (cm)',
                value: config.chestCircCm,
                min: 50,
                max: 160,
                onChanged: (v) =>
                    onConfigChanged(config.copyWith(chestCircCm: v)),
              ),
              _NumField(
                label: 'Biceps / góra rękawa (cm)',
                value: config.bicepCircCm,
                min: 20,
                max: 65,
                onChanged: (v) =>
                    onConfigChanged(config.copyWith(bicepCircCm: v)),
              ),
              _NumField(
                label: 'Mankiet (cm)',
                value: config.cuffCircCm,
                min: 14,
                max: 40,
                onChanged: (v) =>
                    onConfigChanged(config.copyWith(cuffCircCm: v)),
              ),
              _NumField(
                label: 'Długość korpusu od pachy (cm)',
                value: config.totalLengthCm,
                min: 18,
                max: 95,
                onChanged: (v) =>
                    onConfigChanged(config.copyWith(totalLengthCm: v)),
              ),
              _NumField(
                label: 'Wysokość ściągacza (cm)',
                value: config.ribLengthCm,
                min: 2,
                max: 18,
                onChanged: (v) =>
                    onConfigChanged(config.copyWith(ribLengthCm: v)),
              ),
              _NumField(
                label: 'Długość rękawa (cm)',
                value: config.sleeveLengthCm,
                min: 10,
                max: 75,
                onChanged: (v) =>
                    onConfigChanged(config.copyWith(sleeveLengthCm: v)),
              ),
              _IntField(
                label: 'Pasek raglanowy (o.)',
                value: config.raglanStripSts,
                min: 1,
                max: 6,
                onChanged: (v) =>
                    onConfigChanged(config.copyWith(raglanStripSts: v)),
              ),
              if (config.garmentType == GarmentType.cardigan) ...[
                _IntField(
                  label: 'Szerokość plisy (o.)',
                  value: config.bandSts,
                  min: 0,
                  max: 16,
                  onChanged: (v) =>
                      onConfigChanged(config.copyWith(bandSts: v)),
                ),
                _IntField(
                  label: 'Pierwsza dziurka (rząd)',
                  value: config.buttonholeStartRow,
                  min: 0,
                  max: 40,
                  onChanged: (v) =>
                      onConfigChanged(config.copyWith(buttonholeStartRow: v)),
                ),
                _IntField(
                  label: 'Odstęp dziurek (rz.)',
                  value: config.buttonholeSpacingRows,
                  min: 0,
                  max: 40,
                  onChanged: (v) => onConfigChanged(
                    config.copyWith(buttonholeSpacingRows: v),
                  ),
                ),
              ],
            ],
          ),
          const Divider(height: 20),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              if (config.garmentType == GarmentType.cardigan)
                FilterChip(
                  label: const Text('Stójka na guzik z boku'),
                  selected: config.hasCollarTab,
                  onSelected: (v) =>
                      onConfigChanged(config.copyWith(hasCollarTab: v)),
                ),
              FilterChip(
                label: const Text('Kieszenie typu bomberka'),
                selected: config.hasBomberPockets,
                onSelected: (v) =>
                    onConfigChanged(config.copyWith(hasBomberPockets: v)),
              ),
              FilterChip(
                label: const Text('Podwójny mankiet (bezszwowo na drutach)'),
                selected: config.foldedCuff,
                onSelected: (v) =>
                    onConfigChanged(config.copyWith(foldedCuff: v)),
              ),
              FilterChip(
                label: const Text('Symuluj błąd „komin” (16 rz. bez M1)'),
                selected: simulateKomin,
                selectedColor: StudioColors.crimson.withValues(alpha: 0.2),
                onSelected: onToggleKomin,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildYarnCard(ThemeData theme) {
    return SectionCard(
      title: 'Kolor włóczki, moher i zapas motków',
      icon: Icons.palette_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final sw in kYarnPalette)
                InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: () => onConfigChanged(
                    config.copyWith(yarnPrimaryColor: sw.hex),
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: config.yarnPrimaryColor.toLowerCase() ==
                                sw.hex.toLowerCase()
                            ? theme.colorScheme.primary
                            : theme.dividerColor.withValues(alpha: 0.5),
                        width: config.yarnPrimaryColor.toLowerCase() ==
                                sw.hex.toLowerCase()
                            ? 2.0
                            : 1.0,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            color: sw.color,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.black.withValues(alpha: 0.16),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(sw.namePl, style: const TextStyle(fontSize: 12)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Text(
                'Poświata moheru:',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
              Expanded(
                child: Slider(
                  value: config.mohairFuzz,
                  min: 0,
                  max: 1,
                  divisions: 20,
                  label: '${(config.mohairFuzz * 100).round()}%',
                  onChanged: (v) =>
                      onConfigChanged(config.copyWith(mohairFuzz: v)),
                ),
              ),
              Text('${(config.mohairFuzz * 100).round()}%'),
            ],
          ),
          const SizedBox(height: 8),
          _FieldWrap(
            children: [
              _IntField(
                label: 'Motki główne (posiadane)',
                value: config.primarySkeinsAvailable,
                min: 0,
                max: 60,
                onChanged: (v) =>
                    onConfigChanged(config.copyWith(primarySkeinsAvailable: v)),
              ),
              _IntField(
                label: 'Metraż główny (m/motek)',
                value: config.primaryMetersPerSkein,
                min: 20,
                max: 1000,
                onChanged: (v) =>
                    onConfigChanged(config.copyWith(primaryMetersPerSkein: v)),
              ),
              _IntField(
                label: 'Motki moheru (posiadane)',
                value: config.secondarySkeinsAvailable,
                min: 0,
                max: 60,
                onChanged: (v) => onConfigChanged(
                  config.copyWith(secondarySkeinsAvailable: v),
                ),
              ),
              _IntField(
                label: 'Metraż moheru (m/motek)',
                value: config.secondaryMetersPerSkein,
                min: 20,
                max: 1000,
                onChanged: (v) => onConfigChanged(
                  config.copyWith(secondaryMetersPerSkein: v),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLiveSummaryColumn(BuildContext context, ThemeData theme) {
    final s = pattern.summary;
    final y = s.yarnEstimate;
    final allOk = pattern.invariants.allPassed;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionCard(
          title: 'Podsumowanie przeliczenia',
          subtitle: s.titlePl,
          icon: Icons.calculate_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _MetricTile('Start (nabranie)', '${s.castOnTotal} o.'),
                  if (config.garmentType == GarmentType.hat) ...[
                    _MetricTile('Finał denka', '${s.hatFinalStitches ?? 8} o.'),
                    _MetricTile('Ujemny luz', '${fmtDec(s.hatNegativeEasePct ?? 9, 1)}%'),
                    _MetricTile('Rzędy denka', '${s.hatCrownRows ?? 0} rz.'),
                  ] else ...[
                    _MetricTile(
                      'Dekolt',
                      '${fmtDec(s.effectiveNeckCircCm)} cm',
                      hint: 'cel ${fmtDec(s.targetNeckCircCm)}',
                    ),
                    _MetricTile(
                      'Klatka',
                      '${fmtDec(s.buttonedChestCircCm)} cm',
                      hint: 'cel ${fmtDec(s.targetChestCircCm)}',
                    ),
                    _MetricTile(
                      'Rękaw góra',
                      '${fmtDec(s.bicepCircCm)} cm',
                      hint: 'mostek ${s.underarmCastOnEach} o.',
                    ),
                    _MetricTile(
                      'Karczek',
                      '${s.totalYokeRows} rz.',
                      hint: '${fmtDec(s.yokeDepthCm)} cm',
                    ),
                    _MetricTile(
                      'Podniesienie karku',
                      '${s.backDropRows} rz.',
                      hint: '+${fmtDec(s.backDropCm)} cm',
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  s.castOnBreakdownPl,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (s.sleeveRestRows.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  'Odpoczynki rękawów (${s.raglanLineStyle.labelPl}): rzędy ${s.sleeveRestRows.join(', ')}',
                  style: theme.textTheme.bodySmall,
                ),
              ],
              if (s.drawInAdjustments.isNotEmpty) ...[
                const SizedBox(height: 10),
                for (final adj in s.drawInAdjustments)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      '• ${adj.notePl}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.secondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: onJumpToVisualizer,
                      icon: const Icon(Icons.view_in_ar_outlined, size: 18),
                      label: const Text('Model 3D'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onJumpToSteps,
                      icon: const Icon(Icons.checklist_outlined, size: 18),
                      label: const Text('Instrukcja'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SectionCard(
          title: 'Zapotrzebowanie na włóczkę',
          subtitle: 'Szacowane zużycie: ok. ${y.totalMeters} m',
          icon: Icons.inventory_2_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _YarnStatusRow(
                label: config.primaryYarnName,
                needed: y.primaryNeededSkeins,
                available: y.primaryAvailable,
                ok: y.primaryOk,
              ),
              const SizedBox(height: 6),
              _YarnStatusRow(
                label: config.secondaryYarnName,
                needed: y.secondaryNeededSkeins,
                available: y.secondaryAvailable,
                ok: y.secondaryOk,
              ),
              const SizedBox(height: 8),
              Text(
                y.notePl,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SectionCard(
          title: 'Kontrola jakości wzoru (7 reguł)',
          icon: allOk ? Icons.verified_rounded : Icons.warning_amber_rounded,
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: (allOk ? StudioColors.sage : StudioColors.crimson)
                  .withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              allOk ? '7/7 OK' : 'Uwaga!',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: allOk ? StudioColors.sage : StudioColors.crimson,
              ),
            ),
          ),
          child: Column(
            children: [
              for (final chk in pattern.invariants.checks)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        chk.passed ? Icons.check_circle : Icons.error,
                        size: 17,
                        color: chk.passed
                            ? StudioColors.sage
                            : StudioColors.crimson,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              chk.labelPl,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              chk.detailPl,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile(this.label, this.value, {this.hint});
  final String label, value;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: 128,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          if (hint != null)
            Text(
              hint!,
              style: TextStyle(
                fontSize: 10.5,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}

class _YarnStatusRow extends StatelessWidget {
  const _YarnStatusRow({
    required this.label,
    required this.needed,
    required this.available,
    required this.ok,
  });

  final String label;
  final int needed, available;
  final bool ok;

  @override
  Widget build(BuildContext context) {
    final color = ok ? StudioColors.sage : StudioColors.crimson;
    return Row(
      children: [
        Icon(ok ? Icons.check_circle_outline : Icons.warning_amber, size: 17, color: color),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Text(
          '$needed / $available mot.',
          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: color),
        ),
      ],
    );
  }
}

class _FieldWrap extends StatelessWidget {
  const _FieldWrap({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final cols = c.maxWidth >= 600 ? 2 : 1;
        final w = cols == 1 ? c.maxWidth : (c.maxWidth - 12) / 2;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [for (final ch in children) SizedBox(width: w, child: ch)],
        );
      },
    );
  }
}

class _NumField extends StatefulWidget {
  const _NumField({
    required this.label,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 200,
  });

  final String label;
  final double value;
  final double min, max;
  final ValueChanged<double> onChanged;

  @override
  State<_NumField> createState() => _NumFieldState();
}

class _NumFieldState extends State<_NumField> {
  late final TextEditingController _ctrl;
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: _fmt(widget.value));
  }

  String _fmt(double v) =>
      v == v.roundToDouble() ? v.round().toString() : fmtDec(v, 1);

  @override
  void didUpdateWidget(covariant _NumField old) {
    super.didUpdateWidget(old);
    if (!_focus.hasFocus && (old.value - widget.value).abs() > 1e-4) {
      _ctrl.text = _fmt(widget.value);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _ctrl,
      focusNode: _focus,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(labelText: widget.label),
      onChanged: (raw) {
        final v = double.tryParse(raw.trim().replaceAll(',', '.'));
        if (v != null && v >= widget.min && v <= widget.max) {
          widget.onChanged(v);
        }
      },
    );
  }
}

class _IntField extends StatefulWidget {
  const _IntField({
    required this.label,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 999,
  });

  final String label;
  final int value;
  final int min, max;
  final ValueChanged<int> onChanged;

  @override
  State<_IntField> createState() => _IntFieldState();
}

class _IntFieldState extends State<_IntField> {
  late final TextEditingController _ctrl;
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.value.toString());
  }

  @override
  void didUpdateWidget(covariant _IntField old) {
    super.didUpdateWidget(old);
    if (!_focus.hasFocus && old.value != widget.value) {
      _ctrl.text = widget.value.toString();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _ctrl,
      focusNode: _focus,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(labelText: widget.label),
      onChanged: (raw) {
        final v = int.tryParse(raw.trim());
        if (v != null && v >= widget.min && v <= widget.max) {
          widget.onChanged(v);
        }
      },
    );
  }
}

class _PatternTitleField extends StatefulWidget {
  const _PatternTitleField({
    required this.value,
    required this.onChanged,
  });

  final String value;
  final ValueChanged<String> onChanged;

  @override
  State<_PatternTitleField> createState() => _PatternTitleFieldState();
}

class _PatternTitleFieldState extends State<_PatternTitleField> {
  late final TextEditingController _ctrl;
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.value);
  }

  @override
  void didUpdateWidget(covariant _PatternTitleField old) {
    super.didUpdateWidget(old);
    if (!_focus.hasFocus && old.value != widget.value) {
      _ctrl.text = widget.value;
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _ctrl,
      focusNode: _focus,
      maxLength: 120,
      decoration: const InputDecoration(
        labelText: 'Nazwa wzoru',
        hintText: 'np. „Kardigan turkusowy z szachownicą”',
      ),
      onChanged: (raw) {
        final trimmed = raw.trim();
        if (trimmed.isNotEmpty) {
          widget.onChanged(trimmed);
        }
      },
    );
  }
}

