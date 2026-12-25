import 'package:material_ui/material_ui.dart';

class StudioColors {
  static const Color teal = Color(0xFF1D8A8A);
  static const Color tealDark = Color(0xFF146666);
  static const Color terracotta = Color(0xFFD6684E);
  static const Color amber = Color(0xFFD97706);
  static const Color sage = Color(0xFF2A7F62);
  static const Color slate = Color(0xFF365985);
  static const Color crimson = Color(0xFFD64545);

  static const Color lightBg = Color(0xFFF7F3EC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFE5DDD1);

  static const Color darkBg = Color(0xFF10161F);
  static const Color darkSurface = Color(0xFF182230);
  static const Color darkBorder = Color(0xFF2A3647);

  static const List<Color> zonePalette = [
    Color(0xFF17A1B5),
    Color(0xFF2A7F62),
    Color(0xFFE76F51),
    Color(0xFF365985),
    Color(0xFFE76F51),
    Color(0xFF1D8A8A),
    Color(0xFFE76F51),
    Color(0xFF365985),
    Color(0xFFE76F51),
    Color(0xFF2A7F62),
    Color(0xFF17A1B5),
  ];
}

class YarnSwatch {
  const YarnSwatch(this.namePl, this.hex, this.color);
  final String namePl;
  final String hex;
  final Color color;
}

const List<YarnSwatch> kYarnPalette = [
  YarnSwatch('Turkus', '#1d8a8a', Color(0xFF1D8A8A)),
  YarnSwatch('Beż wzorcowy', '#cbb59b', Color(0xFFCBB59B)),
  YarnSwatch('Wiśnia', '#7b1e3a', Color(0xFF7B1E3A)),
  YarnSwatch('Butelkowa zieleń', '#264d3f', Color(0xFF264D3F)),
  YarnSwatch('Granat', '#1f334f', Color(0xFF1F334F)),
  YarnSwatch('Krem', '#ece6db', Color(0xFFECE6DB)),
];

class AlertBadgeStyle {
  const AlertBadgeStyle(this.color, this.icon);
  final Color color;
  final IconData icon;
}

AlertBadgeStyle alertStyleFor(String type) {
  return switch (type) {
    'short_row' => const AlertBadgeStyle(StudioColors.amber, Icons.u_turn_left),
    'tier_sync' => const AlertBadgeStyle(StudioColors.sage, Icons.sync_alt),
    'tier_change' => const AlertBadgeStyle(StudioColors.teal, Icons.grid_view),
    'sleeve_pattern_entry' => const AlertBadgeStyle(StudioColors.teal, Icons.call_made),
    'buttonhole' => const AlertBadgeStyle(StudioColors.amber, Icons.radio_button_unchecked),
    'buttonhole_close' => const AlertBadgeStyle(StudioColors.sage, Icons.check_circle_outline),
    'sleeve_rest' => const AlertBadgeStyle(StudioColors.slate, Icons.pause_circle_outline),
    'garter_check' => const AlertBadgeStyle(StudioColors.amber, Icons.swap_vert),
    'underarm_split' => const AlertBadgeStyle(StudioColors.crimson, Icons.call_split),
    'needle_change' => const AlertBadgeStyle(StudioColors.amber, Icons.tune),
    'bind_off' => const AlertBadgeStyle(StudioColors.sage, Icons.verified_outlined),
    'sleeve_pickup' => const AlertBadgeStyle(StudioColors.teal, Icons.south_east),
    'extra_body_inc' => const AlertBadgeStyle(StudioColors.teal, Icons.add_circle_outline),
    'cast_on' => const AlertBadgeStyle(StudioColors.sage, Icons.fiber_manual_record),
    'fold_line' => const AlertBadgeStyle(StudioColors.amber, Icons.flip),
    'crown_start' => const AlertBadgeStyle(StudioColors.terracotta, Icons.change_history),
    'decrease_round' => const AlertBadgeStyle(StudioColors.amber, Icons.trending_down),
    'komin_warning' => const AlertBadgeStyle(StudioColors.crimson, Icons.warning_amber_rounded),
    _ => const AlertBadgeStyle(StudioColors.teal, Icons.info_outline),
  };
}

ThemeData buildStudioTheme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: StudioColors.teal,
    brightness: brightness,
    primary: isDark ? const Color(0xFF4CC3C3) : StudioColors.teal,
    secondary: StudioColors.terracotta,
    surface: isDark ? StudioColors.darkSurface : StudioColors.lightSurface,
  );
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: isDark ? StudioColors.darkBg : StudioColors.lightBg,
    cardTheme: CardThemeData(
      color: isDark ? StudioColors.darkSurface : StudioColors.lightSurface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isDark ? StudioColors.darkBorder : StudioColors.lightBorder,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      isDense: true,
      filled: true,
      fillColor: isDark ? const Color(0xFF121923) : const Color(0xFFFCF9F4),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: isDark ? StudioColors.darkBorder : StudioColors.lightBorder,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: isDark ? StudioColors.darkBorder : StudioColors.lightBorder,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: scheme.primary, width: 1.6),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: isDark ? StudioColors.darkSurface : StudioColors.lightSurface,
      foregroundColor: scheme.onSurface,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      shape: Border(
        bottom: BorderSide(
          color: isDark ? StudioColors.darkBorder : StudioColors.lightBorder,
        ),
      ),
    ),
  );
}

String fmtDec(num v, [int dec = 1]) =>
    v.toStringAsFixed(dec).replaceAll('.', ',');

class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.trailing,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final Widget? trailing;
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 20, color: theme.colorScheme.primary),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                ?trailing,
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}
