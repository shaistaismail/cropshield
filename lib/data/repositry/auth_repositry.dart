import 'package:firebase_auth/firebase_auth.dart';

import '../../core/constant/firestore.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/firestore_service.dart';
import '../models/user_model.dart';

class AuthRepository {
  final AuthService _auth = AuthService();
  final FirestoreService _db = FirestoreService();

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authChanges => _auth.authChanges;

  Future<UserModel> login(String email, String password) async {
    final cred = await _auth.signInWithEmail(email, password);
    final profile = await getProfile(cred.user!.uid);
    return profile ??
        UserModel(uid: cred.user!.uid, name: 'Farmer', email: email);
  }

  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
    String phone = '',
    String city = '',
  }) async {
    final cred = await _auth.registerWithEmail(email, password);
    final user = UserModel(
      uid: cred.user!.uid,
      name: name,
      email: email,
      phone: phone,
      city: city,
    );
    await _db.set(FirestorePaths.users, user.uid, user.toMap());
    return user;
  }

  Future<void> sendOtp({
    required String phone,
    required void Function(String) onCodeSent,
    required void Function(String) onError,
  }) =>
      _auth.sendOtp(phone: phone, onCodeSent: onCodeSent, onError: onError);

  Future<UserModel> verifyOtp({
    required String verificationId,
    required String code,
    String name = 'Farmer',
  }) async {
    final cred = await _auth.verifyOtp(verificationId, code);
    final uid = cred.user!.uid;
    final existing = await getProfile(uid);
    if (existing != null) return existing;

    final user = UserModel(
      uid: uid,
      name: name,
      phone: cred.user!.phoneNumber ?? '',
    );
    await _db.set(FirestorePaths.users, uid, user.toMap());
    return user;
  }

  Future<UserModel?> getProfile(String uid) async {
    final doc = await _db.get(FirestorePaths.users, uid);
    if (!doc.exists) return null;
    return UserModel.fromMap(doc.id, doc.data()!);
  }

  Future<void> updateProfile(UserModel user) =>
      _db.set(FirestorePaths.users, user.uid, user.toMap());

  Future<void> logout() => _auth.signOut();
}