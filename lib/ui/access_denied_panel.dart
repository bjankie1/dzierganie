import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/auth_allowlist_service.dart';
import 'studio_theme.dart';

class UnauthorizedAccessPanel extends StatelessWidget {
  const UnauthorizedAccessPanel({
    super.key,
    required this.authState,
    required this.onRecheckAccess,
    required this.onSignOut,
    this.onBack,
    this.compact = false,
    this.contextNotePl,
  });

  final AuthSessionState authState;
  final VoidCallback onRecheckAccess;
  final VoidCallback onSignOut;
  final VoidCallback? onBack;
  final bool compact;
  final String? contextNotePl;

  static const String _defaultDeniedPl =
      'To konto Google nie znajduje się na liście uprawnionych do zapisu i odczytu w bazie.';
  static const String _defaultRamNotePl =
      'Kalkulator, podgląd 3D/2D, instrukcja krok po kroku i weryfikator oczek nadal działają w pamięci RAM — zablokowane są wyłącznie zapis i odczyt wzorów w bazie oraz Asystent AI.';

  Future<void> _copyAdminEmail(BuildContext context) async {
    await Clipboard.setData(const ClipboardData(text: kAdminEmailLower));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Skopiowano adres e-mail: $kAdminEmailLower'),
        ),
      );
    }
  }

  Future<void> _handleMailto(BuildContext context) async {
    final mailUri = Uri(scheme: 'mailto', path: kAdminEmailLower);
    var launched = false;
    try {
      launched = await launchUrl(mailUri);
    } catch (_) {
      launched = false;
    }
    if (!launched) {
      await Clipboard.setData(const ClipboardData(text: kAdminEmailLower));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Skopiowano adres e-mail: $kAdminEmailLower'),
          ),
        );
      }
    }
  }

  Widget _buildCheckingContent(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(
          width: 32,
          height: 32,
          child: CircularProgressIndicator(),
        ),
        const SizedBox(height: 16),
        Text(
          'Sprawdzam uprawnienia konta...',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            height: 1.5,
            color: theme.colorScheme.onSurface,
          ),
        ),
      ],
    );
  }

  Widget _buildDeniedContent(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final borderColor =
        isDark ? StudioColors.darkBorder : StudioColors.lightBorder;
    final linkColor = isDark ? scheme.primary : StudioColors.tealDark;
    final secondaryBtnStyle = OutlinedButton.styleFrom(
      minimumSize: const Size(48, 48),
      foregroundColor: scheme.onSurface,
    );
    final primaryBtnStyle = FilledButton.styleFrom(
      minimumSize: const Size(48, 48),
    );
    final mailtoBtnStyle = OutlinedButton.styleFrom(
      minimumSize: const Size(48, 48),
      foregroundColor: linkColor,
      side: BorderSide(color: linkColor),
    );

    final primaryMessage = authState.errorPl ?? _defaultDeniedPl;
    final ramNote = contextNotePl ?? _defaultRamNotePl;
    final textAlign = compact ? TextAlign.start : TextAlign.center;
    final crossAlign =
        compact ? CrossAxisAlignment.start : CrossAxisAlignment.center;
    final wrapAlign = compact ? WrapAlignment.start : WrapAlignment.center;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: crossAlign,
      children: [
        if (compact)
          Row(
            children: [
              const Icon(
                Icons.block_rounded,
                size: 24,
                color: StudioColors.amber,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Brak dostępu do bazy wzorów',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                    color: scheme.onSurface,
                  ),
                ),
              ),
            ],
          )
        else ...[
          const Icon(
            Icons.block_rounded,
            size: 32,
            color: StudioColors.amber,
          ),
          const SizedBox(height: 16),
          Text(
            'Brak dostępu do bazy wzorów',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              height: 1.2,
              color: scheme.onSurface,
            ),
          ),
        ],
        const SizedBox(height: 8),
        Text(
          primaryMessage,
          textAlign: textAlign,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            height: 1.5,
            color: scheme.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          ramNote,
          textAlign: textAlign,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            height: 1.5,
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          width: compact ? double.infinity : null,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: isDark ? StudioColors.darkBg : StudioColors.lightBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            crossAxisAlignment: crossAlign,
            children: [
              Text(
                'Adres administratora',
                textAlign: textAlign,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  height: 1.3,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              SelectableText(
                kAdminEmailLower,
                textAlign: textAlign,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  height: 1.5,
                  color: linkColor,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: compact ? null : double.infinity,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: wrapAlign,
            children: [
              OutlinedButton.icon(
                key: const Key('access_denied_mailto_btn'),
                style: mailtoBtnStyle,
                onPressed: () => _handleMailto(context),
                icon: const Icon(Icons.mail_outline_rounded),
                label: const Text(
                  'Napisz do administratora ($kAdminEmailLower)',
                  softWrap: true,
                ),
              ),
              OutlinedButton.icon(
                key: const Key('access_denied_copy_email_btn'),
                style: secondaryBtnStyle,
                onPressed: () => _copyAdminEmail(context),
                icon: const Icon(Icons.copy_rounded),
                label: const Text('Kopiuj adres'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: compact ? null : double.infinity,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: wrapAlign,
            children: [
              FilledButton.icon(
                key: const Key('access_denied_recheck_btn'),
                style: primaryBtnStyle,
                onPressed: onRecheckAccess,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Sprawdź ponownie'),
              ),
              OutlinedButton.icon(
                key: const Key('access_denied_signout_btn'),
                style: secondaryBtnStyle,
                onPressed: onSignOut,
                icon: const Icon(Icons.logout_rounded),
                label: const Text('Wyloguj'),
              ),
              if (onBack != null)
                OutlinedButton.icon(
                  style: secondaryBtnStyle,
                  onPressed: onBack,
                  icon: const Icon(Icons.arrow_back_rounded),
                  label: const Text('Wróć do aktualnego wzoru'),
                ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final content = authState.isCheckingAccess
        ? _buildCheckingContent(context)
        : _buildDeniedContent(context);

    if (compact) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? StudioColors.darkSurface : StudioColors.lightSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? StudioColors.darkBorder : StudioColors.lightBorder,
          ),
        ),
        child: authState.isCheckingAccess ? Center(child: content) : content,
      );
    }

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}
