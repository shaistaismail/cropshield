import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../../core/services/notification_service.dart';
import '../../../data/models/user_model.dart';
import '../../data/repositry/auth_repositry.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository _repo = AuthRepository();

  UserModel? user;
  bool isLoading = false;
  bool codeSent = false;
  String? error;
  String? _verificationId;

  bool get isLoggedIn => _repo.currentUser != null;

  String get uid => _repo.currentUser?.uid ?? '';

  /// Home/Profile par dikhane ke liye naam (khali ho to 'Farmer')
  String get displayName =>
      (user?.name.trim().isNotEmpty ?? false) ? user!.name : 'Farmer';

  /// Profile ya photo badalne ke baad poori app mein update
  void setUser(UserModel u) {
    user = u;
    notifyListeners();
  }

  Future<void> loadUser() async {
    final u = _repo.currentUser;
    if (u == null) return;
    user = await _repo.getProfile(u.uid);
    NotificationService().init(u.uid);
    notifyListeners();
  }

  void _setLoading(bool v) {
    isLoading = v;
    notifyListeners();
  }

  String _msg(Object e) =>
      e is FirebaseAuthException ? (e.message ?? 'Auth error') : e.toString();

  Future<bool> login(String email, String password) async {
    _setLoading(true);
    error = null;
    try {
      user = await _repo.login(email.trim(), password);
      NotificationService().init(user!.uid);
      _setLoading(false);
      return true;
    } catch (e) {
      error = _msg(e);
      _setLoading(false);
      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    String phone = '',
    String city = '',
  }) async {
    _setLoading(true);
    error = null;
    try {
      user = await _repo.register(
        name: name.trim(),
        email: email.trim(),
        password: password,
        phone: phone.trim(),
        city: city.trim(),
      );
      NotificationService().init(user!.uid);
      _setLoading(false);
      return true;
    } catch (e) {
      error = _msg(e);
      _setLoading(false);
      return false;
    }
  }

  Future<void> sendOtp(String phone) async {
    _setLoading(true);
    error = null;
    await _repo.sendOtp(
      phone: phone.trim(),
      onCodeSent: (id) {
        _verificationId = id;
        codeSent = true;
        _setLoading(false);
      },
      onError: (e) {
        error = e;
        _setLoading(false);
      },
    );
  }

  Future<bool> verifyOtp(String code) async {
    if (_verificationId == null) return false;
    _setLoading(true);
    error = null;
    try {
      user = await _repo.verifyOtp(
          verificationId: _verificationId!, code: code.trim());
      NotificationService().init(user!.uid);
      codeSent = false;
      _setLoading(false);
      return true;
    } catch (e) {
      error = _msg(e);
      _setLoading(false);
      return false;
    }
  }

  void resetOtp() {
    codeSent = false;
    error = null;
    notifyListeners();
  }

  Future<void> logout() async {
    await _repo.logout();
    user = null;
    notifyListeners();
  }
}