import 'dart:convert';

import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../firebase_options.dart';

class FirebaseBootstrapResult {
  const FirebaseBootstrapResult({
    required this.isConfigured,
    required this.databaseId,
    this.projectId = DefaultFirebaseOptions.projectId,
    this.statusMessagePl,
  });

  final bool isConfigured;
  final String databaseId;
  final String projectId;
  final String? statusMessagePl;
}

class FirebaseBootstrap {
  FirebaseBootstrap._();

  static FirebaseBootstrapResult _state = const FirebaseBootstrapResult(
    isConfigured: false,
    databaseId: '(default)',
  );

  static FirebaseBootstrapResult get state => _state;
  static bool get isConfigured => _state.isConfigured;
  static String get databaseId => _state.databaseId;

  static Future<void> _activateWebAppCheck(String siteKey) async {
    if (!kIsWeb || siteKey.isEmpty) return;
    try {
      await FirebaseAppCheck.instance.activate(
        providerWeb: ReCaptchaEnterpriseProvider(siteKey),
      );
    } catch (e) {
      debugPrint('FirebaseAppCheck activation warning: $e');
    }
  }

  static Future<FirebaseBootstrapResult> initialize() async {
    if (Firebase.apps.isNotEmpty) {
      _state = FirebaseBootstrapResult(
        isConfigured: true,
        databaseId: _state.databaseId,
        projectId: Firebase.app().options.projectId,
      );
      return _state;
    }

    // 1. Compile-time --dart-define configuration
    final compileOpts = DefaultFirebaseOptions.currentPlatformOrNull;
    if (compileOpts != null) {
      try {
        await Firebase.initializeApp(options: compileOpts);
        await _activateWebAppCheck(
          DefaultFirebaseOptions.recaptchaEnterpriseSiteKey,
        );
        _state = FirebaseBootstrapResult(
          isConfigured: true,
          databaseId: DefaultFirebaseOptions.databaseId,
          projectId: compileOpts.projectId,
        );
        return _state;
      } catch (e) {
        _state = FirebaseBootstrapResult(
          isConfigured: false,
          databaseId: DefaultFirebaseOptions.databaseId,
          statusMessagePl: 'Nie udało się uruchomić połączenia z chmurą: $e',
        );
        return _state;
      }
    }

    // 2. Runtime Web config at /firebase-config.json (populated after Phase 4 provisioning)
    if (kIsWeb) {
      try {
        final uri = Uri.base.resolve('firebase-config.json');
        final res = await http.get(uri).timeout(const Duration(seconds: 4));
        if (res.statusCode == 200 && res.body.trim().startsWith('{')) {
          final raw = jsonDecode(res.body);
          if (raw is Map<String, dynamic>) {
            final apiKey = (raw['apiKey'] as String? ?? '').trim();
            final appId = (raw['appId'] as String? ?? '').trim();
            final senderId = (raw['messagingSenderId'] as String? ?? '').trim();
            final projectId = (raw['projectId'] as String? ?? DefaultFirebaseOptions.projectId).trim();
            final dbId = (raw['databaseId'] as String? ?? '(default)').trim();
            final recaptchaSiteKey = (raw['recaptchaEnterpriseSiteKey'] as String? ??
                    DefaultFirebaseOptions.recaptchaEnterpriseSiteKey)
                .trim();
            if (apiKey.isNotEmpty && appId.isNotEmpty && senderId.isNotEmpty) {
              await Firebase.initializeApp(
                options: FirebaseOptions(
                  apiKey: apiKey,
                  appId: appId,
                  messagingSenderId: senderId,
                  projectId: projectId,
                  authDomain: (raw['authDomain'] as String? ?? '$projectId.firebaseapp.com').trim(),
                  storageBucket: (raw['storageBucket'] as String? ?? '$projectId.firebasestorage.app').trim(),
                ),
              );
              await _activateWebAppCheck(recaptchaSiteKey);
              _state = FirebaseBootstrapResult(
                isConfigured: true,
                databaseId: dbId.isEmpty ? '(default)' : dbId,
                projectId: projectId,
              );
              return _state;
            }
          }
        }
      } catch (_) {
        // Offline or not yet provisioned — fall back cleanly to local mode.
      }
    }

    _state = const FirebaseBootstrapResult(
      isConfigured: false,
      databaseId: '(default)',
      statusMessagePl:
          'Tryb lokalny aktywny. Funkcje chmurowe i asystent będą dostępne po zakończeniu konfiguracji usługi.',
    );
    return _state;
  }
}
