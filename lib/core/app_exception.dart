import 'package:firebase_core/firebase_core.dart';

class AppException implements Exception {
  AppException(this.message, {this.code});

  final String message;
  final String? code;

  @override
  String toString() => message;
}

/// Runs an operation and converts Firebase or unexpected errors into [AppException].
Future<T> guard<T>(Future<T> Function() action) async {
  try {
    return await action();
  } on FirebaseException catch (e) {
    throw AppException(_messageFor(e.code), code: e.code);
  } catch (_) {
    throw AppException('Something went wrong. Please try again');
  }
}

/// Turns any error (including stream errors) into user-friendly text.
String friendlyError(Object error) {
  if (error is AppException) return error.message;
  if (error is FirebaseException) return _messageFor(error.code);
  return 'Something went wrong. Please try again';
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