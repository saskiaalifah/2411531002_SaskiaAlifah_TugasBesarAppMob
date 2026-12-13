import 'package:firebase_auth/firebase_auth.dart';

/// Membungkus operasi Firebase Authentication agar UI tidak memanggil SDK langsung.
class AuthService {
  AuthService({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  /// Perubahan login/logout dipakai AuthGate untuk menentukan halaman awal.
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Membuat akun email/password dan menyimpan nama tampilan pengguna.
  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    await credential.user?.updateDisplayName(name.trim());
  }

  /// Masuk memakai akun email/password Firebase.
  Future<void> signIn({required String email, required String password}) async {
    await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  /// Keluar dan biarkan AuthGate kembali menampilkan halaman masuk.
  Future<void> signOut() => _auth.signOut();

  /// Mengubah kode kesalahan Firebase menjadi arahan yang mudah dimengerti.
  String messageFor(Object error) {
    if (error is! FirebaseAuthException) {
      return 'Terjadi kendala. Periksa koneksi internet lalu coba lagi.';
    }

    return switch (error.code) {
      'invalid-email' => 'Format email belum benar.',
      'email-already-in-use' => 'Email ini sudah terdaftar. Coba masuk.',
      'weak-password' =>
        'Kata sandi terlalu lemah. Gunakan minimal 6 karakter.',
      'user-not-found' ||
      'wrong-password' ||
      'invalid-credential' => 'Email atau kata sandi tidak cocok.',
      'user-disabled' => 'Akun ini dinonaktifkan.',
      'too-many-requests' => 'Terlalu banyak percobaan. Coba lagi nanti.',
      'network-request-failed' => 'Koneksi internet terputus. Coba lagi.',
      'operation-not-allowed' =>
        'Login email/password belum aktif di Firebase Console.',
      _ => 'Autentikasi gagal (${error.code}). Coba lagi.',
    };
  }
}
