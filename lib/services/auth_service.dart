import '../models/user_profile.dart';

/// Mock service. استبدل الـ Future.delayed بنداءات الـ API الحقيقية.
class AuthService {
  AuthService._();
  static final instance = AuthService._();

  UserProfile? user;
  bool get isGuest => user == null;

  Future<void> _wait() => Future.delayed(const Duration(milliseconds: 700));

  Future<void> login(String phone, String password) async {
    await _wait();
    user = UserProfile(name: 'مسافر ونيس', phone: phone);
  }

  Future<void> register(
      {required String name,
      required String phone,
      String? email,
      required String password}) async {
    await _wait();
    user = UserProfile(name: name, phone: phone, email: email);
  }

  Future<void> sendOtp(String phone) => _wait();

  Future<bool> verifyOtp(String code) async {
    await _wait();
    return code.length == 4; // mock
  }

  Future<void> sendResetCode(String phone) => _wait();

  Future<void> resetPassword(String code, String newPassword) async {
    await _wait();
    user ??= UserProfile(name: 'مسافر ونيس', phone: '');
  }

  void continueAsGuest() => user = null;
  void logout() => user = null;
}
