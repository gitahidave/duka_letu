import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class AppException implements Exception {
  AppException(this.message, {this.code, this.detail});

  final String message;
  final String? code;
  final String? detail;

  @override
  String toString() => detail == null ? message : '$message ($detail)';
}

/// Runs an operation and converts Firebase or unexpected errors into [AppException].
Future<T> guard<T>(Future<T> Function() action) async {
  try {
    return await action();
  } on FirebaseException catch (e, st) {
    debugPrint(
      'FirebaseException [${e.plugin}/${e.code}]: ${e.message}\n$st',
    );
    final mapped = _messageFor(e.code);
    final message = mapped == 'Something went wrong. Please try again'
        ? 'Firebase error [${e.code}]: ${e.message ?? 'no message'}'
        : mapped;
    throw AppException(message, code: e.code, detail: e.message);
  } catch (e, st) {
    debugPrint('Unexpected error in guard: ${e.runtimeType}: $e\n$st');
    throw AppException(
      'Unexpected (${e.runtimeType}): $e',
      detail: '$e',
    );
  }
}

/// Turns any error (including stream errors) into user-friendly text.
String friendlyError(Object error) {
  if (error is AppException) return error.message;
  if (error is FirebaseException) {
    final mapped = _messageFor(error.code);
    return mapped == 'Something went wrong. Please try again'
        ? 'Firebase error [${error.code}]: ${error.message ?? ''}'
        : mapped;
  }
  return 'Error (${error.runtimeType}): $error';
}

String _messageFor(String code) {
  switch (code) {
    case 'invalid-credential':
    case 'invalid-login-credentials':
    case 'user-not-found':
    case 'wrong-password':
      return 'Wrong email or password';
    case 'invalid-email':
      return 'That email address is not valid';
    case 'email-already-in-use':
      return 'An account with that email already exists';
    case 'weak-password':
      return 'Choose a stronger password';
    case 'operation-not-allowed':
      return 'Email/password sign-in is not enabled. Enable it in Firebase Console under Authentication > Sign-in method.';
    case 'configuration-not-found':
      return 'Firebase Authentication is not configured for this project. Finish setup in Firebase Console under Authentication, then enable Email/Password.';
    case 'user-disabled':
      return 'This account has been disabled';
    case 'too-many-requests':
      return 'Too many attempts. Try again later';
    case 'network-request-failed':
    case 'unavailable':
      return 'No internet connection';
    case 'permission-denied':
      return 'You do not have permission to do that';
    case 'not-found':
      return 'Item not found';
    default:
      return 'Something went wrong. Please try again';
  }
}