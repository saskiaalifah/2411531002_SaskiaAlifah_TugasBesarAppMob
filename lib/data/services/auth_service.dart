import 'package:firebase_auth/firebase_auth.dart';

/// Kontrak auth yang bisa diganti fake saat halaman diuji tanpa jaringan.
abstract interface class AuthOperations {
  Stream<User?> get authStateChanges;
  Future<void> register({
    required String name,
    required String email,
    required String password,
  });
  Future<void> signIn({required String email, required String password});
  Future<void> signOut();
  String messageFor(Object error);
}

/// Membungkus operasi Firebase Authentication agar UI tidak memanggil SDK langsung.
class AuthService implements AuthOperations {
  AuthService({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  /// Perubahan login/logout dipakai AuthGate untuk menentukan halaman awal.
  @override
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Membuat akun email/password dan menyimpan nama tampilan pengguna.
  @override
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
  @override
  Future<void> signIn({required String email, required String password}) async {
    await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  /// Keluar dan biarkan AuthGate kembali menampilkan halaman masuk.
  @override
  Future<void> signOut() => _auth.signOut();

  /// Mengubah kode kesalahan Firebase menjadi arahan yang mudah dimengerti.
  @override
  String messageFor(Object error) {
    if (error is! FirebaseAuthException) {
      return 'Something went wrong. Check your internet connection and try again.';
    }

    return switch (error.code) {
      'invalid-email' => 'Enter a valid email address.',
      'email-already-in-use' =>
        'This email is already registered. Try signing in.',
      'weak-password' =>
        'This password is too weak. Use at least 6 characters.',
      'user-not-found' ||
      'wrong-password' ||
      'invalid-credential' => 'The email or password is incorrect.',
      'user-disabled' => 'This account has been disabled.',
      'too-many-requests' => 'Too many attempts. Try again later.',
      'network-request-failed' =>
        'Connection lost. Check your internet and try again.',
      'operation-not-allowed' =>
        'Email/password sign-in is not enabled in Firebase Console.',
      _ => 'Sign-in failed (${error.code}). Try again.',
    };
  }
}
