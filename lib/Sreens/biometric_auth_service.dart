import 'package:flutter/foundation.dart';
import 'package:local_auth/local_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Service terpusat untuk:
/// 1. Cek apakah perangkat mendukung sidik jari / Face ID.
/// 2. Memicu prompt autentikasi biometrik (mirip m-banking).
/// 3. Menyimpan & membaca kredensial (email/password) secara terenkripsi
///    di Keychain (iOS) / Keystore (Android) lewat flutter_secure_storage,
///    supaya biometrik bisa dipakai untuk auto-login ke Firebase Auth.
///
/// CATATAN KEAMANAN:
/// - flutter_secure_storage menyimpan data di penyimpanan native yang
///   dienkripsi oleh OS (Keychain / EncryptedSharedPreferences+Keystore),
///   BUKAN di SharedPreferences biasa yang plaintext.
/// - Biometrik di sini berfungsi sebagai "kunci" untuk membuka kredensial
///   yang sudah tersimpan, lalu kredensial itu dipakai untuk login ulang
///   ke Firebase Auth -- persis seperti pola m-banking (PIN/OTP pertama
///   kali, lalu sidik jari untuk login berikutnya).
class BiometricAuthService {
  BiometricAuthService._internal();
  static final BiometricAuthService instance = BiometricAuthService._internal();

  final LocalAuthentication _localAuth = LocalAuthentication();
  final FlutterSecureStorage _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  static const _kEmailKey = 'biometric_email';
  static const _kPasswordKey = 'biometric_password';
  static const _kEnabledKey = 'biometric_enabled';

  /// Cek apakah perangkat fisik mendukung biometrik (sidik jari/Face ID)
  /// DAN sudah ada minimal satu sidik jari/wajah terdaftar di perangkat.
  Future<bool> isDeviceSupported() async {
    try {
      final bool canCheck = await _localAuth.canCheckBiometrics;
      final bool isSupported = await _localAuth.isDeviceSupported();
      final List<BiometricType> available =
          await _localAuth.getAvailableBiometrics();
      // ── DEBUG: hapus baris debugPrint ini kalau sudah tidak dibutuhkan ──
      debugPrint(
        '[BIOMETRIC] canCheckBiometrics=$canCheck, '
        'isDeviceSupported=$isSupported, available=$available',
      );
      if (!canCheck || !isSupported) return false;
      return available.isNotEmpty;
    } catch (e) {
      debugPrint('[BIOMETRIC] isDeviceSupported() error: $e');
      return false;
    }
  }

  /// Menampilkan prompt sidik jari / Face ID native (seperti di m-banking).
  /// Mengembalikan true jika berhasil diverifikasi.
  Future<bool> authenticate({
    String reason = 'Verifikasi sidik jari untuk masuk',
  }) async {
    try {
      return await _localAuth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          biometricOnly: true, // paksa sidik jari/wajah, bukan PIN layar kunci
          stickyAuth: true, // tetap jalan walau app sempat ke background
          useErrorDialogs: true,
        ),
      );
    } catch (_) {
      return false;
    }
  }

  /// Apakah user pernah mengaktifkan login sidik jari (ada kredensial
  /// tersimpan) untuk role tertentu.
  Future<bool> isBiometricEnabled() async {
    final value = await _storage.read(key: _kEnabledKey);
    return value == 'true';
  }

  /// Simpan kredensial setelah login password berhasil, lalu tandai
  /// biometrik aktif. Dipanggil setelah user menekan "Ya, aktifkan"
  /// pada dialog konfirmasi pasca-login.
  Future<void> enableBiometricLogin({
    required String email,
    required String password,
  }) async {
    await _storage.write(key: _kEmailKey, value: email);
    await _storage.write(key: _kPasswordKey, value: password);
    await _storage.write(key: _kEnabledKey, value: 'true');
  }

  /// Ambil kredensial tersimpan untuk dipakai signInWithEmailAndPassword
  /// setelah biometrik terverifikasi. Null kalau belum pernah diaktifkan.
  Future<({String email, String password})?> getSavedCredentials() async {
    final email = await _storage.read(key: _kEmailKey);
    final password = await _storage.read(key: _kPasswordKey);
    if (email == null || password == null) return null;
    return (email: email, password: password);
  }

  /// Matikan login sidik jari & hapus kredensial tersimpan
  /// (mis. dari menu "Pengaturan" atau saat logout permanen).
  Future<void> disableBiometricLogin() async {
    await _storage.delete(key: _kEmailKey);
    await _storage.delete(key: _kPasswordKey);
    await _storage.delete(key: _kEnabledKey);
  }
}