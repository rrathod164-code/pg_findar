import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/app_user.dart';
import 'firebase_service.dart';

class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  FirebaseAuth get _auth => FirebaseService.auth;
  FirebaseFirestore get _db => FirebaseService.firestore;

  User? get currentUser =>
      FirebaseService.isInitialized ? _auth.currentUser : null;
  String get currentUid => currentUser?.uid ?? '';
  String get currentEmail => currentUser?.email ?? '';

  bool get isDemoOwnerEmail {
    final e = currentEmail.toLowerCase();
    return e == 'owner@pgfindar.com' ||
        e == 'pgowner@pgfindar.com' ||
        e == 'organizer@pgfindar.com';
  }

  AppUser _mapUserDoc(User user, DocumentSnapshot<Map<String, dynamic>> doc) {
    if (doc.exists && doc.data() != null) {
      return AppUser.fromMap(doc.data()!, doc.id);
    }
    return AppUser(
      uid: user.uid,
      name: user.displayName ?? 'User',
      email: user.email ?? '',
      role: _inferRoleFromEmail(user.email ?? ''),
      createdAt: DateTime.now(),
    );
  }

  Future<AppUser?> getCurrentUserProfile() async {
    if (!FirebaseService.isInitialized) return null;
    final user = currentUser;
    if (user == null) return null;
    final doc = await _db.collection('users').doc(user.uid).get();
    return _mapUserDoc(user, doc);
  }

  Stream<AppUser?> streamCurrentUserProfile() {
    if (!FirebaseService.isInitialized) return Stream.value(null);
    final user = currentUser;
    if (user == null) return Stream.value(null);
    return _db
        .collection('users')
        .doc(user.uid)
        .snapshots()
        .map((doc) => _mapUserDoc(user, doc));
  }

  String _inferRoleFromEmail(String email) {
    final lower = email.toLowerCase().trim();
    if (lower == 'admin@pgfindar.com' || lower == 'pgadmin@pgfindar.com') {
      return 'admin';
    }
    if (lower == 'owner@pgfindar.com' ||
        lower == 'pgowner@pgfindar.com' ||
        lower == 'organizer@pgfindar.com') {
      return 'owner';
    }
    return 'user';
  }

  String _normalizeLoginEmail(String input) {
    final lower = input.toLowerCase().trim();
    if (lower == 'admin' || lower == 'admin13') {
      return 'pgadmin@pgfindar.com';
    }
    if (lower == 'owner' || lower == 'owner13' || lower == 'organizer13') {
      return 'pgowner@pgfindar.com';
    }
    if (lower == 'user') {
      return 'user@pgfindar.com';
    }
    if (!lower.contains('@')) {
      return '$lower@pgfindar.com';
    }
    return lower;
  }

  bool _isDemoAccount(String email) {
    final lower = email.toLowerCase().trim();
    return lower == 'admin@pgfindar.com' ||
        lower == 'pgadmin@pgfindar.com' ||
        lower == 'owner@pgfindar.com' ||
        lower == 'pgowner@pgfindar.com' ||
        lower == 'organizer@pgfindar.com' ||
        lower == 'user@gmail.com' ||
        lower == 'user@pgfindar.com';
  }

  Future<AppUser> signIn({
    required String emailOrUsername,
    required String password,
  }) async {
    final email = _normalizeLoginEmail(emailOrUsername);
    UserCredential credential;

    try {
      credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      // Auto-provision built-in demo accounts on a fresh Firebase project
      if (_isDemoAccount(email) &&
          (e.code == 'user-not-found' ||
              e.code == 'invalid-credential' ||
              e.code == 'INVALID_LOGIN_CREDENTIALS')) {
        try {
          credential = await _auth.createUserWithEmailAndPassword(
            email: email,
            password: password,
          );
        } on FirebaseAuthException catch (createErr) {
          if (createErr.code == 'email-already-in-use') {
            throw Exception('Incorrect password for $email.');
          }
          throw Exception(_friendlyAuthError(createErr));
        }
      } else {
        throw Exception(_friendlyAuthError(e));
      }
    }

    final firebaseUser = credential.user!;
    final userRef = _db.collection('users').doc(firebaseUser.uid);
    final doc = await userRef.get();

    AppUser appUser;
    if (!doc.exists || doc.data() == null) {
      final role = _inferRoleFromEmail(email);
      final defaultName = role == 'admin'
          ? 'Admin'
          : (role == 'owner' ? 'Renisha Patel' : 'Devin Shelton');

      appUser = AppUser(
        uid: firebaseUser.uid,
        name: firebaseUser.displayName?.isNotEmpty == true
            ? firebaseUser.displayName!
            : defaultName,
        email: email,
        phone: '+91 98765 43210',
        role: role,
        status: 'Active',
        businessName: role == 'owner' ? 'Renisha Stays & Residences' : '',
        bankAccount: role == 'owner' ? 'HDFC Bank ****4920' : '',
        createdAt: DateTime.now(),
      );
      await userRef.set(appUser.toMap());
      await firebaseUser.updateDisplayName(appUser.name);
    } else {
      appUser = AppUser.fromMap(doc.data()!, doc.id);
    }

    if (appUser.isBlocked) {
      await _auth.signOut();
      throw Exception(
        'Your account has been suspended by Admin. Contact support.',
      );
    }

    return appUser;
  }

  Future<AppUser> signUp({
    required String name,
    required String email,
    required String password,
    required String role,
    String phone = '',
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final firebaseUser = credential.user!;
      await firebaseUser.updateDisplayName(name.trim());

      final appUser = AppUser(
        uid: firebaseUser.uid,
        name: name.trim(),
        email: email.trim().toLowerCase(),
        phone: phone.trim(),
        role: role,
        status: 'Active',
        businessName: role == 'owner' ? '${name.trim()} Stays' : '',
        createdAt: DateTime.now(),
      );

      await _db
          .collection('users')
          .doc(firebaseUser.uid)
          .set(appUser.toMap());
      return appUser;
    } on FirebaseAuthException catch (e) {
      throw Exception(_friendlyAuthError(e));
    }
  }

  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw Exception(_friendlyAuthError(e));
    }
  }

  Future<bool> updateProfile({
    required String name,
    String? email,
    String? phone,
    String? newPassword,
    String? businessName,
    String? bankAccount,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('No authenticated user found.');
    }

    final updates = <String, dynamic>{'name': name.trim()};
    if (phone != null) updates['phone'] = phone.trim();
    if (businessName != null) updates['businessName'] = businessName.trim();
    if (bankAccount != null) updates['bankAccount'] = bankAccount.trim();

    bool verificationEmailSent = false;
    if (email != null &&
        email.trim().isNotEmpty &&
        email.trim().toLowerCase() != (user.email ?? '').toLowerCase()) {
      try {
        await user.verifyBeforeUpdateEmail(email.trim());
        verificationEmailSent = true;
      } on FirebaseAuthException catch (e) {
        throw Exception(_friendlyAuthError(e));
      }
    }

    if (newPassword != null && newPassword.isNotEmpty) {
      try {
        await user.updatePassword(newPassword);
      } on FirebaseAuthException catch (e) {
        throw Exception(_friendlyAuthError(e));
      }
    }

    await _db
        .collection('users')
        .doc(user.uid)
        .set(updates, SetOptions(merge: true));

    if (user.displayName != name.trim()) {
      await user.updateDisplayName(name.trim());
    }
    return verificationEmailSent;
  }

  Future<void> signOut() async {
    if (!FirebaseService.isInitialized) return;
    await _auth.signOut();
  }

  String _friendlyAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
      case 'invalid-credential':
      case 'INVALID_LOGIN_CREDENTIALS':
        return 'Invalid email or password.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'weak-password':
        return 'Password is too weak. Use at least 8 characters.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'requires-recent-login':
        return 'Please sign out and log back in before updating your password.';
      case 'operation-not-allowed':
        return 'Email/Password sign-in is not enabled in Firebase Console.';
      case 'network-request-failed':
        return 'Network error. Please check your internet connection.';
      default:
        return e.message ?? 'Authentication error occurred.';
    }
  }
}
