import 'package:material_ui/material_ui.dart';

import '../services/auth_allowlist_service.dart';
import 'studio_theme.dart';

Future<void> showAdminAllowlistDialog({
  required BuildContext context,
  required AuthAllowlistService authService,
}) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => _AdminAllowlistDialog(authService: authService),
  );
}

class _AdminAllowlistDialog extends StatefulWidget {
  const _AdminAllowlistDialog({required this.authService});
  final AuthAllowlistService authService;

  @override
  State<_AdminAllowlistDialog> createState() => _AdminAllowlistDialogState();
}

class _AdminAllowlistDialogState extends State<_AdminAllowlistDialog> {
  final _emailCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  List<AllowedUserRecord> _users = const [];
  bool _loading = true;
  String? _status;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final rows = await widget.authService.listAllowedUsers();
      if (!mounted) return;
      setState(() => _users = rows);
    } catch (e) {
      if (!mounted) return;
      setState(() => _status = 'Błąd odczytu listy: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _add() async {
    final err = await widget.authService.addAllowedUser(
      rawEmail: _emailCtrl.text,
      displayName: _nameCtrl.text,
    );
    if (!mounted) return;
    setState(() {
      _status = err ?? 'Dodano konto do listy zaproszonych.';
      if (err == null) {
        _emailCtrl.clear();
        _nameCtrl.clear();
      }
    });
    if (err == null) await _load();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.admin_panel_settings_outlined, color: StudioColors.teal),
          SizedBox(width: 8),
          Expanded(child: Text('Lista uprawnionych kont')),
        ],
      ),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Adres e-mail Google',
                  hintText: 'np. malgosia@gmail.com',
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Imię lub opis',
                  hintText: 'np. Małgosia',
                ),
              ),
              const SizedBox(height: 10),
              FilledButton.icon(
                onPressed: _add,
                icon: const Icon(Icons.person_add_alt_1),
                label: const Text('Dodaj do listy'),
              ),
              if (_status != null) ...[
                const SizedBox(height: 8),
                Text(
                  _status!,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: StudioColors.teal,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const Divider(height: 24),
              const Text(
                'Administrator (zawsze uprawniony): $kAdminEmailLower',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              if (_loading)
                const Center(child: CircularProgressIndicator())
              else if (_users.isEmpty)
                const Text('Brak dodatkowych kont na liście.')
              else
                for (final u in _users)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.person_outline),
                    title: Text(u.email),
                    subtitle: Text(
                      '${u.displayName.isEmpty ? 'Członek' : u.displayName} · ${u.role}',
                    ),
                    trailing: IconButton(
                      tooltip: 'Usuń dostęp',
                      onPressed: () async {
                        final err = await widget.authService.removeAllowedUser(
                          u.email,
                        );
                        if (!mounted) return;
                        if (err != null) {
                          setState(() => _status = err);
                        } else {
                          await _load();
                        }
                      },
                      icon: const Icon(Icons.remove_circle_outline),
                    ),
                  ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Zamknij'),
        ),
      ],
    );
  }
}
