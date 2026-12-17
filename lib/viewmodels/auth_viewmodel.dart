import 'package:duka_letu/core/app_exception.dart';
import 'package:duka_letu/models/app_user.dart';
import 'package:duka_letu/repositories/auth_repository.dart';
import 'package:flutter/foundation.dart';

enum AuthStatus { loading, unauthenticated, authenticated }

class AuthViewModel extends ChangeNotifier {
  AuthViewModel(this._repository);

  final AuthRepository _repository;

  AuthStatus _status = AuthStatus.loading;
  AppUser? _user;
  bool _busy = false;
  String? _errorMessage;
  bool _disposed = false;

  AuthStatus get status => _status;
  AppUser? get user => _user;
  bool get busy => _busy;
  String? get errorMessage => _errorMessage;
  bool get isAdmin => _user?.isAdmin ?? false;

  /// Restores the session when the app starts.
  Future<void> init() async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    _safeNotify();

    try {
      _user = await _repository.currentUser();
    } on AppException catch (e) {
      _user = null;
      _errorMessage = e.message;
    }

    _status =
        _user == null ? AuthStatus.unauthenticated : AuthStatus.authenticated;
    _safeNotify();
  }

  Future<bool> signIn(String email, String password) =>
      _runAuthAction(() => _repository.signIn(email, password));

  Future<bool> register(String name, String email, String password) =>
      _runAuthAction(() => _repository.register(name, email, password));

  Future<bool> signOut() async {
    _busy = true;
    _errorMessage = null;
    _safeNotify();

    try {
      await _repository.signOut();
      _user = null;
      _status = AuthStatus.unauthenticated;
      return true;
    } on AppException catch (e) {
      _errorMessage = e.message;
      return false;
    } finally {
      _busy = false;
      _safeNotify();
    }
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    _safeNotify();
  }

  Future<bool> _runAuthAction(Future<AppUser> Function() action) async {
    _busy = true;
    _errorMessage = null;
    _safeNotify();

    try {
      _user = await action();
      _status = AuthStatus.authenticated;
      return true;
    } on AppException catch (e) {
      _errorMessage = e.message;
      return false;
    } finally {
      _busy = false;
      _safeNotify();
    }
  }

  void _safeNotify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}