import 'package:duka_letu/core/app_exception.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Firebase Authentication errors', () {
    test('explains when email/password sign-in is not enabled', () {
      final error = FirebaseAuthException(code: 'operation-not-allowed');

      expect(
        friendlyError(error),
        'Email/password sign-in is not enabled. Enable it in Firebase Console under Authentication > Sign-in method.',
      );
    });

    test('explains when Authentication is not configured', () {
      final error = FirebaseAuthException(code: 'configuration-not-found');

      expect(
        friendlyError(error),
        'Firebase Authentication is not configured for this project. Finish setup in Firebase Console under Authentication, then enable Email/Password.',
      );
    });
  });
}
