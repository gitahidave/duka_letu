import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:duka_letu/constants.dart';
import 'package:duka_letu/core/app_exception.dart';
import 'package:duka_letu/models/app_user.dart';
import 'package:firebase_auth/firebase_auth.dart';

abstract class AuthRepository {
  Future<AppUser?> currentUser();
  Future<AppUser> signIn(String email, String password);
  Future<AppUser> register(String name, String email, String password);
  Future<void> signOut();
}

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._auth, this._db);

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection(FirestorePaths.users);

  @override
  Future<AppUser?> currentUser() => guard(() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    return _loadOrCreateProfile(user);
  });

  @override
  Future<AppUser> signIn(String email, String password) => guard(() async {
    final cleanEmail = email.trim();
    final cred = await _auth.signInWithEmailAndPassword(
      email: cleanEmail,
      password: password,
    );
    final user = cred.user;
    if (user == null) {
      throw AppException('Could not complete sign in. Please try again');
    }
    return _loadOrCreateProfile(user);
  });

  @override
  Future<AppUser> register(String name, String email, String password) =>
      guard(() async {
        final cleanName = name.trim();
        final cleanEmail = email.trim();
        final cred = await _auth.createUserWithEmailAndPassword(
          email: cleanEmail,
          password: password,
        );
        final user = cred.user;
        if (user == null) {
          throw AppException('Could not create account. Please try again');
        }

        final profile = AppUser(
          uid: user.uid,
          name: cleanName.isNotEmpty ? cleanName : _fallbackName(cleanEmail),
          email: user.email?.trim().isNotEmpty == true
              ? user.email!.trim()
              : cleanEmail,
          role: UserRole.customer,
        );

        await _users.doc(profile.uid).set({
          ...profile.toMap(),
          'createdAt': FieldValue.serverTimestamp(),
        });
        return profile;
      });

  @override
  Future<void> signOut() => guard(() => _auth.signOut());

  Future<AppUser> _loadOrCreateProfile(User user) async {
    final doc = await _users.doc(user.uid).get();
    final data = doc.data();
    if (doc.exists && data != null) {
      return AppUser.fromMap(user.uid, data);
    }

    final email = (user.email ?? '').trim();
    final profile = AppUser(
      uid: user.uid,
      name: _fallbackName(email),
      email: email,
      role: UserRole.customer,
    );

    await _users.doc(profile.uid).set({
      ...profile.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
    return profile;
  }

  String _fallbackName(String email) {
    if (email.contains('@')) {
      final prefix = email.split('@').first.trim();
      if (prefix.isNotEmpty) return prefix;
    }
    return 'Customer';
  }
}
