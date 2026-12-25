import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import 'firebase_bootstrap.dart';

const String kAdminEmailLower = 'bartosz.jankiewicz@gmail.com';

class AllowedUserRecord {
  const AllowedUserRecord({
    required this.email,
    required this.displayName,
    required this.role,
    required this.addedBy,
    this.createdAt,
  });

  final String email;
  final String displayName;
  final String role;
  final String addedBy;
  final DateTime? createdAt;
}

class AuthSessionState {
  const AuthSessionState({
    required this.cloudConfigured,
    this.user,
    this.isCheckingAccess = false,
    this.isAdmin = false,
    this.isAuthorized = false,
    this.errorPl,
  });

  final bool cloudConfigured;
  final User? user;
  final bool isCheckingAccess;
  final bool isAdmin;
  final bool isAuthorized;
  final String? errorPl;

  bool get isSignedIn => user != null;
  String? get emailLower => user?.email?.trim().toLowerCase();
}

class AuthAllowlistService extends ChangeNotifier {
  AuthAllowlistService() {
    _init();
  }

  StreamSubscription<User?>? _authSub;
  AuthSessionState _state = AuthSessionState(
    cloudConfigured: FirebaseBootstrap.isConfigured,
  );

  AuthSessionState get state => _state;

  FirebaseAuth? get _auth =>
      FirebaseBootstrap.isConfigured && Firebase.apps.isNotEmpty
          ? FirebaseAuth.instance
          : null;

  FirebaseFirestore? get _db =>
      FirebaseBootstrap.isConfigured && Firebase.apps.isNotEmpty
          ? FirebaseFirestore.instanceFor(
              app: Firebase.app(),
              databaseId: FirebaseBootstrap.databaseId,
            )
          : null;

  void _init() {
    final auth = _auth;
    if (auth == null) return;
    _authSub = auth.authStateChanges().listen((user) {
      _evaluateUser(user);
    });
  }

  Future<void> _evaluateUser(User? user) async {
    if (user == null) {
      _state = const AuthSessionState(cloudConfigured: true);
      notifyListeners();
      return;
    }

    final emailLower = user.email?.trim().toLowerCase() ?? '';
    final verified = user.emailVerified;
    final isAdmin = verified && emailLower == kAdminEmailLower;

    if (isAdmin) {
      _state = AuthSessionState(
        cloudConfigured: true,
        user: user,
        isAdmin: true,
        isAuthorized: true,
      );
      notifyListeners();
      return;
    }

    if (!verified || emailLower.isEmpty) {
      _state = AuthSessionState(
        cloudConfigured: true,
        user: user,
        errorPl: 'Twój adres e-mail nie został jeszcze zweryfikowany przez Google.',
      );
      notifyListeners();
      return;
    }

    _state = AuthSessionState(
      cloudConfigured: true,
      user: user,
      isCheckingAccess: true,
    );
    notifyListeners();

    try {
      final db = _db;
      if (db == null) throw StateError('Brak połączenia z bazą.');
      final snap = await db.collection('allowed_users').doc(emailLower).get();
      if (_auth?.currentUser?.uid != user.uid) return;
      _state = AuthSessionState(
        cloudConfigured: true,
        user: user,
        isAuthorized: snap.exists,
        errorPl: snap.exists
            ? null
            : 'To konto nie znajduje się jeszcze na liście zaproszonych użytkowników. Poproś administratora o dodanie adresu $emailLower.',
      );
    } catch (_) {
      if (_auth?.currentUser?.uid != user.uid) return;
      _state = AuthSessionState(
        cloudConfigured: true,
        user: user,
        errorPl:
            'Nie udało się potwierdzić dostępu dla konta $emailLower. Spróbuj ponownie za chwilę.',
      );
    }
    notifyListeners();
  }

  Future<void> signInWithGoogle() async {
    final auth = _auth;
    if (auth == null) {
      _state = const AuthSessionState(
        cloudConfigured: false,
        errorPl: 'Logowanie wymaga uruchomionej wersji sieciowej aplikacji.',
      );
      notifyListeners();
      return;
    }
    try {
      final provider = GoogleAuthProvider();
      provider.setCustomParameters({'prompt': 'select_account'});
      if (kIsWeb) {
        // On Web use signInWithPopup directly (avoids DWDS hang in google_sign_in).
        await auth.signInWithPopup(provider);
      } else {
        await auth.signInWithProvider(provider);
      }
    } on FirebaseAuthException catch (e) {
      if (e.code == 'popup-closed-by-user' ||
          e.code == 'cancelled-popup-request') {
        return;
      }
      _state = AuthSessionState(
        cloudConfigured: true,
        user: auth.currentUser,
        errorPl: 'Nie udało się zalogować przez Google (${e.code}).',
      );
      notifyListeners();
    } catch (_) {
      _state = AuthSessionState(
        cloudConfigured: true,
        user: auth.currentUser,
        errorPl: 'Nie udało się zalogować przez Google. Spróbuj ponownie.',
      );
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    final auth = _auth;
    if (auth == null) return;
    await auth.signOut();
  }

  Future<void> recheckAccess() async {
    await _evaluateUser(_auth?.currentUser);
  }

  Future<List<AllowedUserRecord>> listAllowedUsers() async {
    final db = _db;
    if (!_state.isAdmin || db == null) return const [];
    final snap = await db.collection('allowed_users').get();
    final rows = snap.docs.map((doc) {
      final d = doc.data();
      final ts = d['createdAt'];
      return AllowedUserRecord(
        email: (d['email'] as String? ?? doc.id).toLowerCase(),
        displayName: (d['displayName'] as String? ?? '').trim(),
        role: (d['role'] as String? ?? 'member').trim(),
        addedBy: (d['addedBy'] as String? ?? '').trim(),
        createdAt: ts is Timestamp ? ts.toDate() : null,
      );
    }).toList();
    rows.sort((a, b) => a.email.compareTo(b.email));
    return rows;
  }

  Future<String?> addAllowedUser({
    required String rawEmail,
    required String displayName,
  }) async {
    final db = _db;
    final adminEmail = _state.emailLower;
    if (!_state.isAdmin || db == null || adminEmail == null) {
      return 'Tylko administrator może zarządzać listą dostępu.';
    }
    final email = rawEmail.trim().toLowerCase();
    final emailRe = RegExp(r'^[a-z0-9._%+\-]+@[a-z0-9.\-]+\.[a-z]{2,}$');
    if (email.length < 5 || email.length > 128 || !emailRe.hasMatch(email)) {
      return 'Podaj poprawny adres e-mail.';
    }
    final cleanName = displayName.trim();
    if (cleanName.length > 100) {
      return 'Nazwa może mieć maksymalnie 100 znaków.';
    }
    try {
      final ref = db.collection('allowed_users').doc(email);
      final existing = await ref.get();
      if (existing.exists) {
        await ref.update({
          'displayName': cleanName,
          'role': email == kAdminEmailLower ? 'admin' : 'member',
          'addedBy': adminEmail,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      } else {
        await ref.set({
          'email': email,
          'displayName': cleanName,
          'role': email == kAdminEmailLower ? 'admin' : 'member',
          'addedBy': adminEmail,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
      return null;
    } catch (e) {
      return 'Nie udało się zapisać konta: $e';
    }
  }

  Future<String?> removeAllowedUser(String emailLower) async {
    final db = _db;
    if (!_state.isAdmin || db == null) {
      return 'Tylko administrator może usuwać konta z listy.';
    }
    try {
      await db
          .collection('allowed_users')
          .doc(emailLower.trim().toLowerCase())
          .delete();
      return null;
    } catch (e) {
      return 'Nie udało się usunąć konta: $e';
    }
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}
