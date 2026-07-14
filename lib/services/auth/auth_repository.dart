import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthRepository {
  AuthRepository({
    FirebaseAuth? firebaseAuth,
    FlutterSecureStorage? storage,
    GoogleSignIn? googleSignIn,
  }) : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
       _storage = storage ?? const FlutterSecureStorage(),
       _googleSignIn = googleSignIn ?? GoogleSignIn(scopes: ['email']);

  final FirebaseAuth _firebaseAuth;
  final FlutterSecureStorage _storage;
  final GoogleSignIn _googleSignIn;

  static const _tokenKey = 'access_token';
  static const _guestKey = 'is_guest';
  static const _emailKey = 'google_email';
  static const _nameKey = 'google_name';

  Future<String?> readToken() async {
    final user = _firebaseAuth.currentUser;
    if (user != null) {
      return _storage.read(key: _tokenKey);
    }

    return null;
  }

  Future<void> clearSession() async {
    await _firebaseAuth.signOut();
    if (!kIsWeb) {
      await _googleSignIn.signOut();
    }
    await _storage.delete(key: _guestKey);
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _emailKey);
    await _storage.delete(key: _nameKey);
  }

  Future<String> signInWithGoogle() async {
    if (kIsWeb) {
      return _signInWithGoogleWeb();
    }

    await _googleSignIn.signOut();
    final account = await _googleSignIn.signIn();
    if (account == null) {
      throw Exception('Login Google dibatalkan.');
    }

    final auth = await account.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: auth.accessToken,
      idToken: auth.idToken,
    );
    final userCredential = await _firebaseAuth.signInWithCredential(credential);
    final firebaseToken = await userCredential.user?.getIdToken();
    final token = firebaseToken ?? auth.idToken ?? auth.accessToken;
    if (token == null || token.isEmpty) {
      throw Exception('Token Firebase tidak tersedia.');
    }

    await _storage.write(key: _tokenKey, value: token);
    await _storage.delete(key: _guestKey);
    await _storage.write(key: _emailKey, value: account.email);
    await _storage.write(key: _nameKey, value: account.displayName ?? '');
    return token;
  }

  Future<String> _signInWithGoogleWeb() async {
    final provider = GoogleAuthProvider()..addScope('email');
    final userCredential = await _firebaseAuth.signInWithPopup(provider);
    final user = userCredential.user;
    final token = await user?.getIdToken();
    if (token == null || token.isEmpty) {
      throw Exception('Token Firebase tidak tersedia.');
    }

    await _storage.write(key: _tokenKey, value: token);
    await _storage.delete(key: _guestKey);
    await _storage.write(key: _emailKey, value: user?.email ?? '');
    await _storage.write(key: _nameKey, value: user?.displayName ?? '');
    return token;
  }
}
