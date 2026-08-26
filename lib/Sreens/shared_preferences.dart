import 'dart:convert';
import 'dart:io';

// ─────────────────────────────────────────────
//  IMPLEMENTASI LOKAL PENGGANTI PAKET
//  `package:shared_preferences/shared_preferences.dart`
//
//  Tujuan: menyediakan API yang sama persis dengan yang dipakai
//  pada kode topologi jaringan (SharedPreferences.getInstance(),
//  getString/setString, dsb.) tanpa perlu menambahkan dependency
//  pub.dev. Data disimpan sebagai satu file JSON lokal agar tetap
//  persisten antar sesi aplikasi.
//
//  Catatan: jika proyekmu memang bisa mengakses pub.dev secara
//  normal, sebaiknya tetap gunakan paket resmi
//  `shared_preferences: ^2.x` di pubspec.yaml — implementasi ini
//  hanya pengganti darurat / untuk lingkungan yang membatasi
//  instalasi paket eksternal.
// ─────────────────────────────────────────────

class SharedPreferences {
  SharedPreferences._(this._data);

  final Map<String, Object?> _data;

  static SharedPreferences? _instance;
  static File? _file;

  // ── Resolusi lokasi file penyimpanan ──
  static Future<File> _resolveFile() async {
    if (_file != null) return _file!;

    Directory baseDir;
    try {
      // Coba pakai lokasi yang lebih "permanen" dulu (home / dokumen),
      // baru fallback ke direktori sementara jika tidak tersedia.
      final home = Platform.environment['HOME'] ??
          Platform.environment['USERPROFILE'];
      baseDir = (home != null && home.isNotEmpty)
          ? Directory(home)
          : Directory.systemTemp;
    } catch (_) {
      baseDir = Directory.systemTemp;
    }

    final folder = Directory(
      '${baseDir.path}${Platform.pathSeparator}.app_shared_prefs',
    );
    try {
      if (!await folder.exists()) {
        await folder.create(recursive: true);
      }
    } catch (_) {
      // jika tidak bisa dibuat (mis. read-only), tetap lanjut;
      // operasi baca/tulis file akan gagal dengan aman (silent).
    }

    _file = File(
      '${folder.path}${Platform.pathSeparator}shared_preferences.json',
    );
    return _file!;
  }

  static Future<Map<String, Object?>> _readFromDisk() async {
    try {
      final file = await _resolveFile();
      if (!await file.exists()) return {};
      final content = await file.readAsString();
      if (content.trim().isEmpty) return {};
      final decoded = jsonDecode(content);
      if (decoded is Map) {
        return Map<String, Object?>.from(decoded);
      }
      return {};
    } catch (_) {
      return {};
    }
  }

  static Future<void> _writeToDisk(Map<String, Object?> data) async {
    try {
      final file = await _resolveFile();
      await file.writeAsString(jsonEncode(data));
    } catch (_) {
      // Jika gagal menulis ke disk, data tetap ada di memori untuk
      // sesi berjalan saat ini — tidak melempar error ke pemanggil.
    }
  }

  /// Mendapatkan instance singleton, memuat data yang sudah tersimpan
  /// dari disk (jika ada) saat pertama kali dipanggil.
  static Future<SharedPreferences> getInstance() async {
    if (_instance != null) return _instance!;
    final data = await _readFromDisk();
    _instance = SharedPreferences._(data);
    return _instance!;
  }

  Future<bool> _persist() async {
    await _writeToDisk(_data);
    return true;
  }

  /// Memuat ulang data dari penyimpanan (berguna jika berubah dari luar).
  Future<void> reload() async {
    final data = await _readFromDisk();
    _data
      ..clear()
      ..addAll(data);
  }

  // ── Baca ──
  Set<String> getKeys() => _data.keys.toSet();

  bool containsKey(String key) => _data.containsKey(key);

  Object? get(String key) => _data[key];

  String? getString(String key) => _data[key] as String?;

  bool? getBool(String key) => _data[key] as bool?;

  int? getInt(String key) => _data[key] as int?;

  double? getDouble(String key) => _data[key] as double?;

  List<String>? getStringList(String key) {
    final v = _data[key];
    if (v is List) return List<String>.from(v.map((e) => e.toString()));
    return null;
  }

  // ── Tulis ──
  Future<bool> setString(String key, String value) async {
    _data[key] = value;
    return _persist();
  }

  Future<bool> setBool(String key, bool value) async {
    _data[key] = value;
    return _persist();
  }

  Future<bool> setInt(String key, int value) async {
    _data[key] = value;
    return _persist();
  }

  Future<bool> setDouble(String key, double value) async {
    _data[key] = value;
    return _persist();
  }

  Future<bool> setStringList(String key, List<String> value) async {
    _data[key] = value;
    return _persist();
  }

  Future<bool> remove(String key) async {
    _data.remove(key);
    return _persist();
  }

  Future<bool> clear() async {
    _data.clear();
    return _persist();
  }
}