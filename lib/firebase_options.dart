import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show kIsWeb;

/// Konfiguracja aplikacji Firebase dla `pracownia-raglanu-4827`.
///
/// Wartości `apiKey`, `appId` i `messagingSenderId` są wstrzykiwane w czasie
/// kompilacji (`--dart-define`) lub ładowane w przeglądarce z `/firebase-config.json`
/// przez `FirebaseBootstrap` w Fazie 4 po rejestracji aplikacji Web.
class DefaultFirebaseOptions {
  static const String projectId = 'pracownia-raglanu-4827';
  static const String authDomain = '$projectId.firebaseapp.com';
  static const String storageBucket = '$projectId.firebasestorage.app';

  static const String _envApiKey = String.fromEnvironment('FIREBASE_API_KEY');
  static const String _envAppId = String.fromEnvironment('FIREBASE_APP_ID');
  static const String _envSenderId = String.fromEnvironment(
    'FIREBASE_MESSAGING_SENDER_ID',
  );
  static const String _envAuthDomain = String.fromEnvironment(
    'FIREBASE_AUTH_DOMAIN',
  );
  static const String _envStorageBucket = String.fromEnvironment(
    'FIREBASE_STORAGE_BUCKET',
  );
  static const String _envDatabaseId = String.fromEnvironment(
    'FIREBASE_DATABASE_ID',
  );
  static const String _envRecaptchaSiteKey = String.fromEnvironment(
    'FIREBASE_RECAPTCHA_SITE_KEY',
  );

  static String get databaseId =>
      _envDatabaseId.isNotEmpty ? _envDatabaseId : '(default)';

  static String get recaptchaEnterpriseSiteKey => _envRecaptchaSiteKey;

  static bool get hasCompileTimeConfig =>
      _envApiKey.isNotEmpty && _envAppId.isNotEmpty && _envSenderId.isNotEmpty;

  static FirebaseOptions? get currentPlatformOrNull {
    if (!kIsWeb || !hasCompileTimeConfig) return null;
    return const FirebaseOptions(
      apiKey: _envApiKey,
      appId: _envAppId,
      messagingSenderId: _envSenderId,
      projectId: projectId,
      authDomain: _envAuthDomain != '' ? _envAuthDomain : authDomain,
      storageBucket:
          _envStorageBucket != '' ? _envStorageBucket : storageBucket,
    );
  }
}
