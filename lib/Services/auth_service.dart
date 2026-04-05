// lib/services/auth_service.dart
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Lấy user hiện tại
  User? get currentUser => _auth.currentUser;

  // Stream trạng thái đăng nhập
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Đăng nhập
  Future<UserCredential> dangNhap(String email, String matkhau) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: matkhau.trim(),
      );
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'user-not-found':
          throw Exception('Tài khoản không tồn tại.');
        case 'wrong-password':
          throw Exception('Mật khẩu không đúng.');
        case 'invalid-email':
          throw Exception('Email không hợp lệ.');
        case 'user-disabled':
          throw Exception('Tài khoản đã bị vô hiệu hóa.');
        default:
          throw Exception('Đăng nhập thất bại: ${e.message}');
      }
    }
  }

  // Đăng ký
  Future<UserCredential> dangKy(String email, String matkhau) async {
    try {
      return await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: matkhau.trim(),
      );
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'email-already-in-use':
          throw Exception('Email đã được sử dụng.');
        case 'weak-password':
          throw Exception('Mật khẩu phải có ít nhất 6 ký tự.');
        case 'invalid-email':
          throw Exception('Email không hợp lệ.');
        default:
          throw Exception('Đăng ký thất bại: ${e.message}');
      }
    }
  }

  // Đăng xuất
  Future<void> dangXuat() async {
    await _auth.signOut();
  }

  // Đổi mật khẩu
  Future<void> doiMatKhau(String matkhauMoi) async {
    await _auth.currentUser?.updatePassword(matkhauMoi);
  }

  // Quên mật khẩu
  Future<void> quenMatKhau(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }
}