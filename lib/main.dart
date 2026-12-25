import 'package:material_ui/material_ui.dart';

import 'services/firebase_bootstrap.dart';
import 'ui/studio_shell.dart';
import 'ui/studio_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseBootstrap.initialize();
  runApp(const PracowniaRaglanuApp());
}

class PracowniaRaglanuApp extends StatefulWidget {
  const PracowniaRaglanuApp({super.key});

  @override
  State<PracowniaRaglanuApp> createState() => _PracowniaRaglanuAppState();
}

class _PracowniaRaglanuAppState extends State<PracowniaRaglanuApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void _toggleTheme() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pracownia Raglanu',
      debugShowCheckedModeBanner: false,
      theme: buildStudioTheme(Brightness.light),
      darkTheme: buildStudioTheme(Brightness.dark),
      themeMode: _themeMode,
      home: StudioShell(
        isDark: _themeMode == ThemeMode.dark,
        onToggleTheme: _toggleTheme,
      ),
    );
  }
}
