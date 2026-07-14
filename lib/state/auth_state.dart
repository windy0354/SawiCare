import 'package:flutter/foundation.dart';

import '../services/auth/auth_repository.dart';

class AuthState extends ChangeNotifier {
  AuthState({AuthRepository? repository})
    : _repository = repository ?? AuthRepository();

  final AuthRepository _repository;

  bool isLoading = true;
  bool isAuthenticated = false;

  Future<void> init() async {
    isLoading = true;

    try {
      final token = await _repository.readToken().timeout(
        const Duration(seconds: 5),
      );
      isAuthenticated = token != null && token.isNotEmpty;
    } catch (_) {
      isAuthenticated = false;
    }

    isLoading = false;
    notifyListeners();
  }

  Future<void> signInWithGoogle() async {
    isLoading = true;
    notifyListeners();
    await _repository.signInWithGoogle();
    isAuthenticated = true;
    isLoading = false;
    notifyListeners();
  }

  Future<void> logout() async {
    await _repository.clearSession();
    isAuthenticated = false;
    notifyListeners();
  }
}
