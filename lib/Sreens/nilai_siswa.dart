import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:excel/excel.dart' as excel_lib;
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';

/// Jenis aktivitas yang menghasilkan nilai.
enum JenisNilai { latihan, quiz }

/// Model nilai yang sudah diseragamkan, dipakai untuk Latihan MAUPUN Quiz,
/// supaya semua widget (kartu, ringkasan, export) bisa dipakai bersama.
class NilaiEntry {
  final String id;
  final String siswaId;
  final String namaSiswa;
  final String aktivitasId;
  final String namaAktivitas;
  final double nilai;
  final int jumlahBenar;
  final int totalSoal;
  final DateTime tanggalPengerjaan;
  final JenisNilai jenis;

  NilaiEntry({
    required this.id,
    required this.siswaId,
    required this.namaSiswa,
    required this.aktivitasId,
    required this.namaAktivitas,
    required this.nilai,
    required this.jumlahBenar,
    required this.totalSoal,
    required this.tanggalPengerjaan,
    required this.jenis,
  });

  /// Untuk koleksi 'hasil_latihan'.
  /// namaSiswa & namaLatihan TIDAK ada langsung di dokumen ini —
  /// diambil (di-"join") dari koleksi 'users' dan 'latihan' berdasarkan ID.
  factory NilaiEntry.fromHasilLatihan(
    DocumentSnapshot doc,
    Map<String, String> namaSiswaMap,
    Map<String, String> namaLatihanMap,
  ) {
    final map = doc.data() as Map<String, dynamic>;

    final siswaId = map['siswaId']?.toString() ?? '';
    final latihanId = map['latihanId']?.toString() ?? '';

    return NilaiEntry(
      id: doc.id,
      siswaId: siswaId,
      namaSiswa: namaSiswaMap[siswaId] ?? '(siswa: $siswaId)',
      aktivitasId: latihanId,
      namaAktivitas: namaLatihanMap[latihanId] ?? '(latihan: $latihanId)',
      nilai: (map['skor'] as num?)?.toDouble() ?? 0,
      jumlahBenar: (map['jumlahBenar'] as num?)?.toInt() ?? 0,
      totalSoal: (map['totalSoal'] as num?)?.toInt() ?? 0,
      tanggalPengerjaan: _parseTanggal(map['dikerjakanPada']),
      jenis: JenisNilai.latihan,
    );
  }

  /// Untuk koleksi 'hasil_quiz'.
  /// Field 'siswaNama' & 'judulQuiz' SUDAH ada langsung di dokumen ini,
  /// jadi tidak perlu join ke koleksi lain.
  factory NilaiEntry.fromHasilQuiz(DocumentSnapshot doc) {
    final map = doc.data() as Map<String, dynamic>;

    return NilaiEntry(
      id: doc.id,
      siswaId: map['siswaId']?.toString() ?? '',
      namaSiswa: map['siswaNama']?.toString() ?? '(tanpa nama)',
      aktivitasId: map['quizId']?.toString() ?? '',
      namaAktivitas: map['judulQuiz']?.toString() ?? '(quiz)',
      nilai: (map['skor'] as num?)?.toDouble() ?? 0,
      jumlahBenar: (map['benar'] as num?)?.toInt() ?? 0,
      totalSoal: (map['total'] as num?)?.toInt() ?? 0,
      tanggalPengerjaan: _parseTanggal(map['dikerjakanPada']),
      jenis: JenisNilai.quiz,
    );
  }

  static DateTime _parseTanggal(dynamic raw) {
    if (raw is Timestamp) return raw.toDate();
    if (raw is String) return DateTime.tryParse(raw) ?? DateTime.now();
    return DateTime.now();
  }
}

// ─────────────────────────────────────────────
//  KONSTANTA WARNA (selaras dengan DataSiswaPage / GuruPage)
// ─────────────────────────────────────────────
class _C {
  static const bgBase = Color(0xFFE8EDF5);
  static const accent = Color(0xFF2356C8);
  static const headerTop = Color(0xFF0F2460);
  static const headerMid = Color(0xFF1A3A8F);
  static const headerBot = Color(0xFF2356C8);
  static const textDark = Color(0xFF1A237E);
}

// ─────────────────────────────────────────────
//  ICON DATA MODEL (untuk animasi ikon nilai/prestasi)
// ─────────────────────────────────────────────
class _IconData {
  final String type; // 'trophy' | 'medal' | 'trend' | 'percent'
  final double x, y, size, angle, phase;
  const _IconData(this.type, this.x, this.y, this.size, this.angle, this.phase);
}

// ─────────────────────────────────────────────
//  HEADER PAINTER (Cincin Prestasi + Ikon Nilai Mengambang)
// ─────────────────────────────────────────────
class _HeaderPainter extends CustomPainter {
  final double anim;
  _HeaderPainter(this.anim);

  static const _icons = [
    _IconData('trophy',  0.79, 0.25, 15, -0.2, 0.0),
    _IconData('trend',   0.90, 0.50, 12,  0.4, 0.7),
    _IconData('medal',   0.85, 0.75, 13,  0.6, 1.4),
    _IconData('trophy',  0.94, 0.28, 10,  0.3, 2.1),
    _IconData('trend',   0.82, 0.58, 10, -0.5, 2.8),
    _IconData('medal',   0.93, 0.85, 11, -0.3, 3.5),
    _IconData('percent', 0.96, 0.43, 11, -0.1, 4.2),
    _IconData('trend',   0.87, 0.20, 10,  0.1, 4.9),
    _IconData('trophy',  0.75, 0.82,  9,  0.7, 5.6),
    _IconData('percent', 0.76, 0.40,  9,  0.9, 6.3),
    _IconData('medal',   0.68, 0.30, 12,  0.0, 1.0),
    _IconData('percent', 0.91, 0.68,  9, -0.4, 3.9),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final t = anim * math.pi * 2;

    final bgPaint = Paint()..style = PaintingStyle.fill;
    bgPaint.color = Colors.white.withOpacity(0.04);
    canvas.drawCircle(
      Offset(w * 0.9 + math.sin(t * 0.7) * 8, h * 0.15 + math.cos(t * 0.5) * 5),
      h * 1.15,
      bgPaint,
    );
    bgPaint.color = Colors.white.withOpacity(0.03);
    canvas.drawCircle(
      Offset(w * 0.75 + math.cos(t * 0.4) * 6, h * 0.95 + math.sin(t * 0.6) * 4),
      h * 0.6,
      bgPaint,
    );

    final ringCenter = Offset(w * 0.80, h * 0.42);
    for (int i = 0; i < 3; i++) {
      final phase = ((anim * 0.6) + i / 3.0) % 1.0;
      final radius = 10 + phase * w * 0.36;
      final ringOpacity = ((1.0 - phase) * 0.16).clamp(0.0, 1.0);
      canvas.drawCircle(
        ringCenter,
        radius,
        Paint()
          ..color = Colors.white.withOpacity(ringOpacity)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
    }
    canvas.save();
    canvas.translate(ringCenter.dx, ringCenter.dy);
    _drawTrophy(canvas, 11, 0.9);
    canvas.restore();

    for (int i = 0; i < _icons.length; i++) {
      final ic = _icons[i];
      final floatX = w * ic.x + math.cos(t * 0.35 + ic.phase) * 3;
      final floatY = h * ic.y + math.sin(t * 0.5 + ic.phase) * 5;
      final rotAngle = ic.angle + math.sin(t * 0.3 + ic.phase * 1.1) * 0.12;
      final pulse = 0.65 + 0.35 * math.sin(t * 0.6 + i * 0.9);
      final opacity = (pulse * 0.75).clamp(0.0, 1.0);

      canvas.save();
      canvas.translate(floatX, floatY);
      canvas.rotate(rotAngle);

      switch (ic.type) {
        case 'trophy':
          _drawTrophy(canvas, ic.size, opacity);
          break;
        case 'medal':
          _drawMedal(canvas, ic.size, opacity);
          break;
        case 'trend':
          _drawTrend(canvas, ic.size, opacity);
          break;
        case 'percent':
          _drawPercent(canvas, ic.size, opacity);
          break;
        default:
          _drawTrophy(canvas, ic.size, opacity);
      }

      canvas.restore();
    }

    final scanY = ((anim * 0.4) % 1.0) * h;
    final scanPaint = Paint()
      ..shader = ui.Gradient.linear(
        Offset(0, scanY - 10),
        Offset(0, scanY + 10),
        [
          Colors.transparent,
          Colors.white.withOpacity(0.025),
          Colors.transparent,
        ],
      );
    canvas.drawRect(
      Rect.fromLTWH(w * 0.5, scanY - 10, w * 0.5, 20),
      scanPaint,
    );

    final pPaint = Paint()..style = PaintingStyle.fill;
    for (int i = 0; i < 16; i++) {
      final seed = i * 0.618;
      final px = w * (0.52 + 0.45 * math.sin(seed * 7.3)) + math.sin(t * 0.6 + seed * 3) * 12;
      final py = h * ((seed + anim * 0.08) % 1.0);
      final op = (0.08 + 0.10 * math.sin(t * 1.2 + seed * 4)).clamp(0.0, 1.0);
      pPaint.color = Colors.white.withOpacity(op);
      canvas.drawCircle(
        Offset(px, py),
        (1.0 + math.sin(seed * 5) * 0.8).clamp(0.4, 2.0),
        pPaint,
      );
    }
  }

  void _drawTrophy(Canvas canvas, double size, double opacity) {
    final fill = Paint()
      ..color = Colors.white.withOpacity(0.16 * opacity)
      ..style = PaintingStyle.fill;
    final stroke = Paint()
      ..color = Colors.white.withOpacity(0.9 * opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;

    final cupRect = Rect.fromCenter(
      center: Offset(0, -size * 0.15),
      width: size * 1.3,
      height: size * 1.0,
    );
    final cupPath = Path()
      ..moveTo(cupRect.left, cupRect.top)
      ..lineTo(cupRect.right, cupRect.top)
      ..lineTo(cupRect.right - size * 0.18, cupRect.bottom)
      ..lineTo(cupRect.left + size * 0.18, cupRect.bottom)
      ..close();
    canvas.drawPath(cupPath, fill);
    canvas.drawPath(cupPath, stroke);

    canvas.drawArc(
      Rect.fromCenter(
          center: Offset(cupRect.left - size * 0.02, cupRect.top + size * 0.22),
          width: size * 0.5,
          height: size * 0.5),
      -math.pi * 0.85,
      math.pi * 1.5,
      false,
      stroke,
    );
    canvas.drawArc(
      Rect.fromCenter(
          center: Offset(cupRect.right + size * 0.02, cupRect.top + size * 0.22),
          width: size * 0.5,
          height: size * 0.5),
      math.pi * -0.65,
      -math.pi * 1.5,
      false,
      stroke,
    );

    canvas.drawLine(
      Offset(0, cupRect.bottom),
      Offset(0, cupRect.bottom + size * 0.32),
      stroke,
    );
    final baseRect = Rect.fromCenter(
      center: Offset(0, cupRect.bottom + size * 0.42),
      width: size * 0.75,
      height: size * 0.2,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(baseRect, const Radius.circular(2)),
      fill,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(baseRect, const Radius.circular(2)),
      stroke,
    );

    _drawMiniStar(canvas, Offset(0, -size * 0.15), size * 0.28, opacity);
  }

  void _drawMiniStar(Canvas canvas, Offset center, double size, double opacity) {
    final fill = Paint()
      ..color = Colors.white.withOpacity(0.85 * opacity)
      ..style = PaintingStyle.fill;
    final path = Path();
    for (int i = 0; i < 5; i++) {
      final outer = -math.pi / 2 + i * 4 * math.pi / 5;
      final inner = outer + 2 * math.pi / 5;
      final ox = center.dx + size * math.cos(outer);
      final oy = center.dy + size * math.sin(outer);
      if (i == 0) {
        path.moveTo(ox, oy);
      } else {
        path.lineTo(ox, oy);
      }
      path.lineTo(
        center.dx + size * 0.4 * math.cos(inner),
        center.dy + size * 0.4 * math.sin(inner),
      );
    }
    path.close();
    canvas.drawPath(path, fill);
  }

  void _drawMedal(Canvas canvas, double size, double opacity) {
    final fill = Paint()
      ..color = Colors.white.withOpacity(0.14 * opacity)
      ..style = PaintingStyle.fill;
    final stroke = Paint()
      ..color = Colors.white.withOpacity(0.9 * opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;

    final ribbonPaint = Paint()
      ..color = Colors.white.withOpacity(0.55 * opacity)
      ..style = PaintingStyle.fill;
    final ribbonL = Path()
      ..moveTo(-size * 0.32, -size * 1.15)
      ..lineTo(-size * 0.06, -size * 0.35)
      ..lineTo(-size * 0.42, -size * 0.35)
      ..close();
    final ribbonR = Path()
      ..moveTo(size * 0.32, -size * 1.15)
      ..lineTo(size * 0.06, -size * 0.35)
      ..lineTo(size * 0.42, -size * 0.35)
      ..close();
    canvas.drawPath(ribbonL, ribbonPaint);
    canvas.drawPath(ribbonR, ribbonPaint);

    canvas.drawCircle(Offset.zero, size * 0.62, fill);
    canvas.drawCircle(Offset.zero, size * 0.62, stroke);
    canvas.drawCircle(
      Offset.zero,
      size * 0.62,
      Paint()
        ..color = Colors.white.withOpacity(0.4 * opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8,
    );
    _drawMiniStar(canvas, Offset.zero, size * 0.32, opacity);
  }

  void _drawTrend(Canvas canvas, double size, double opacity) {
    final linePaint = Paint()
      ..color = Colors.white.withOpacity(0.9 * opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size * 0.16
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()
      ..moveTo(-size * 1.1, size * 0.5)
      ..lineTo(-size * 0.45, -size * 0.05)
      ..lineTo(0, size * 0.25)
      ..lineTo(size * 0.7, -size * 0.65)
      ..lineTo(size * 1.1, -size * 0.95);
    canvas.drawPath(path, linePaint);

    final arrow = Path()
      ..moveTo(size * 1.1, -size * 0.95)
      ..lineTo(size * 0.72, -size * 0.92)
      ..moveTo(size * 1.1, -size * 0.95)
      ..lineTo(size * 1.05, -size * 0.56);
    canvas.drawPath(arrow, linePaint);
  }

  void _drawPercent(Canvas canvas, double size, double opacity) {
    final fill = Paint()
      ..color = Colors.white.withOpacity(0.14 * opacity)
      ..style = PaintingStyle.fill;
    final stroke = Paint()
      ..color = Colors.white.withOpacity(0.9 * opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;

    canvas.drawCircle(Offset.zero, size, fill);
    canvas.drawCircle(Offset.zero, size, stroke);

    canvas.drawCircle(
      Offset(-size * 0.32, -size * 0.32),
      size * 0.18,
      Paint()
        ..color = Colors.white.withOpacity(0.9 * opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = size * 0.16,
    );
    canvas.drawCircle(
      Offset(size * 0.32, size * 0.32),
      size * 0.18,
      Paint()
        ..color = Colors.white.withOpacity(0.9 * opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = size * 0.16,
    );
    canvas.drawLine(
      Offset(-size * 0.42, size * 0.42),
      Offset(size * 0.42, -size * 0.42),
      Paint()
        ..color = Colors.white.withOpacity(0.9 * opacity)
        ..strokeWidth = size * 0.14
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_HeaderPainter old) => old.anim != anim;
}

// ─────────────────────────────────────────────
//  MAIN WIDGET — NilaiSiswaPage
// ─────────────────────────────────────────────
class NilaiSiswaPage extends StatefulWidget {
  const NilaiSiswaPage({super.key});

  @override
  State<NilaiSiswaPage> createState() => _NilaiSiswaPageState();
}

class _NilaiSiswaPageState extends State<NilaiSiswaPage> with TickerProviderStateMixin {
  static const String _namaKoleksiHasilLatihan = 'hasil_latihan';
  static const String _namaKoleksiHasilQuiz = 'hasil_quiz';
  static const String _namaKoleksiUsers = 'users';
  static const String _namaKoleksiLatihan = 'latihan';

  static const String _fieldNamaSiswa = 'name';
  static const String _fieldJudulLatihan = 'judul';

  late final TabController _tabController;
  late AnimationController _headerAnim;

  final Map<String, String> _cacheNamaSiswa = {};
  final Map<String, String> _cacheNamaLatihan = {};

  late final Stream<List<NilaiEntry>> _latihanStream = FirebaseFirestore
      .instance
      .collection(_namaKoleksiHasilLatihan)
      .snapshots()
      .asyncMap(_resolveDocsLatihan);

  late final Stream<List<NilaiEntry>> _quizStream = FirebaseFirestore.instance
      .collection(_namaKoleksiHasilQuiz)
      .snapshots()
      .map(_resolveDocsQuiz);

  final TextEditingController _searchCtrl = TextEditingController();
  String _kataKunci = '';
  bool _isExporting = false;

  List<NilaiEntry> _nilaiTerbaruLatihan = [];
  List<NilaiEntry> _nilaiTerbaruQuiz = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) setState(() {});
    });
    _searchCtrl.addListener(() {
      setState(() => _kataKunci = _searchCtrl.text.trim().toLowerCase());
    });
    _headerAnim = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchCtrl.dispose();
    _headerAnim.dispose();
    super.dispose();
  }

  Future<List<NilaiEntry>> _resolveDocsLatihan(QuerySnapshot snapshot) async {
    final docs = snapshot.docs;

    final siswaIds = <String>{};
    final latihanIds = <String>{};
    for (final doc in docs) {
      final map = doc.data() as Map<String, dynamic>;
      final sId = map['siswaId']?.toString();
      final lId = map['latihanId']?.toString();
      if (sId != null && sId.isNotEmpty && !_cacheNamaSiswa.containsKey(sId)) {
        siswaIds.add(sId);
      }
      if (lId != null && lId.isNotEmpty && !_cacheNamaLatihan.containsKey(lId)) {
        latihanIds.add(lId);
      }
    }

    await Future.wait([
      _isiCacheDariId(
        _namaKoleksiUsers,
        siswaIds,
        _fieldNamaSiswa,
        _cacheNamaSiswa,
        fieldFallbackId: 'uid',
      ),
      _isiCacheDariId(_namaKoleksiLatihan, latihanIds, _fieldJudulLatihan, _cacheNamaLatihan),
    ]);

    final hasil = docs
        .map((doc) => NilaiEntry.fromHasilLatihan(doc, _cacheNamaSiswa, _cacheNamaLatihan))
        .toList()
      ..sort((a, b) => b.tanggalPengerjaan.compareTo(a.tanggalPengerjaan));

    return hasil;
  }

  List<NilaiEntry> _resolveDocsQuiz(QuerySnapshot snapshot) {
    final hasil = snapshot.docs.map((doc) => NilaiEntry.fromHasilQuiz(doc)).toList()
      ..sort((a, b) => b.tanggalPengerjaan.compareTo(a.tanggalPengerjaan));
    return hasil;
  }

  Future<void> _isiCacheDariId(
    String collection,
    Set<String> ids,
    String field,
    Map<String, String> cache, {
    String? fieldFallbackId,
  }) async {
    if (ids.isEmpty) return;
    final idList = ids.toList();
    final belumKetemu = <String>{...idList};

    for (var i = 0; i < idList.length; i += 10) {
      final chunk = idList.sublist(i, i + 10 > idList.length ? idList.length : i + 10);
      try {
        final snap = await FirebaseFirestore.instance
            .collection(collection)
            .where(FieldPath.documentId, whereIn: chunk)
            .get();
        for (final doc in snap.docs) {
          final data = doc.data();
          cache[doc.id] = data[field]?.toString() ?? doc.id;
          belumKetemu.remove(doc.id);
        }
      } catch (_) {}
    }

    if (belumKetemu.isEmpty || fieldFallbackId == null) return;

    final sisaList = belumKetemu.toList();
    for (var i = 0; i < sisaList.length; i += 10) {
      final chunk = sisaList.sublist(i, i + 10 > sisaList.length ? sisaList.length : i + 10);
      try {
        final snap = await FirebaseFirestore.instance
            .collection(collection)
            .where(fieldFallbackId, whereIn: chunk)
            .get();
        for (final doc in snap.docs) {
          final data = doc.data();
          final aslinya = data[fieldFallbackId]?.toString();
          if (aslinya != null) {
            cache[aslinya] = data[field]?.toString() ?? aslinya;
          }
        }
      } catch (_) {}
    }
  }

  List<NilaiEntry> _terapkanFilter(List<NilaiEntry> data) {
    if (_kataKunci.isEmpty) return data;
    final q = _kataKunci.toLowerCase();
    return data
        .where((n) => n.namaSiswa.toLowerCase().contains(q) || n.namaAktivitas.toLowerCase().contains(q))
        .toList();
  }

  double _hitungRataRata(List<NilaiEntry> list) {
    if (list.isEmpty) return 0;
    return list.map((e) => e.nilai).reduce((a, b) => a + b) / list.length;
  }

  double _hitungTertinggi(List<NilaiEntry> list) {
    if (list.isEmpty) return 0;
    return list.map((e) => e.nilai).reduce((a, b) => a > b ? a : b);
  }

  double _hitungTerendah(List<NilaiEntry> list) {
    if (list.isEmpty) return 0;
    return list.map((e) => e.nilai).reduce((a, b) => a < b ? a : b);
  }

  String _inisial(String nama) {
    final bersih = nama.trim();
    if (bersih.isEmpty) return '?';
    final parts = bersih.split(RegExp(r'\s+'));
    if (parts.length == 1) {
      return parts[0].substring(0, parts[0].length >= 2 ? 2 : 1).toUpperCase();
    }
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  Color _colorForInitial(String seed) {
    const palette = [
      Color(0xFF2356C8),
      Color(0xFF0D7377),
      Color(0xFFC2185B),
      Color(0xFFD97706),
      Color(0xFF2E7D32),
      Color(0xFF00838F),
    ];
    final idx = seed.isEmpty ? 0 : seed.codeUnitAt(0) % palette.length;
    return palette[idx];
  }

  String _getTodayString() {
    const days = ['Minggu', 'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu'];
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    final now = DateTime.now();
    return '${days[now.weekday % 7]}, ${now.day} ${months[now.month - 1]} ${now.year}';
  }

  bool get _isTabQuiz => _tabController.index == 1;

  String get _labelAktivitas => _isTabQuiz ? 'Quiz' : 'Latihan';

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ));

    // Ambil ukuran layar & scale factor teks perangkat, supaya semua
    // ukuran (padding, font, tinggi kartu) menyesuaikan otomatis di
    // berbagai ukuran HP Android (kecil/besar) dan pengaturan font
    // pengguna (Setelan > Ukuran Font), agar tidak overflow lagi.
    final mq = MediaQuery.of(context);
    final screenWidth = mq.size.width;
    final textScale = mq.textScaler.scale(1.0).clamp(0.85, 1.25);
    // Layar sempit (<360 lp, HP kecil) dapat sedikit lebih rapat.
    final isNarrow = screenWidth < 360;

    return Scaffold(
      backgroundColor: _C.bgBase,
      body: Column(
        children: [
          _buildHeader(),
          if (_isExporting) const LinearProgressIndicator(minHeight: 3, color: _C.accent),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildTabContent(_latihanStream, JenisNilai.latihan, isNarrow, textScale),
                _buildTabContent(_quizStream, JenisNilai.quiz, isNarrow, textScale),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: _C.accent,
        onPressed: _isExporting ? null : _showExportMenu,
        child: _isExporting
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.4),
              )
            : const Icon(Icons.file_download_outlined, color: Colors.white),
      ),
    );
  }

  // ── Header animasi (selaras dengan DataSiswaPage) ──────────────
  Widget _buildHeader() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_C.headerTop, _C.headerMid, _C.headerBot],
          stops: [0.0, 0.5, 1.0],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(32),
                bottomRight: Radius.circular(32),
              ),
              child: AnimatedBuilder(
                animation: _headerAnim,
                builder: (_, __) => CustomPaint(
                  painter: _HeaderPainter(_headerAnim.value),
                ),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.of(context).maybePop(),
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: Colors.white.withOpacity(0.14),
                            border: Border.all(color: Colors.white.withOpacity(0.22), width: 1),
                          ),
                          child: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 18),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Nilai Siswa',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.14),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white.withOpacity(0.22)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.calendar_today_rounded, color: Colors.white, size: 12),
                            const SizedBox(width: 6),
                            Text(
                              _getTodayString(),
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Padding(
                    padding: const EdgeInsets.only(left: 50),
                    child: Text(
                      'Pantau nilai latihan dan quiz siswa.',
                      style: GoogleFonts.poppins(
                        color: Colors.white.withOpacity(0.70),
                        fontSize: 11.5,
                        height: 1.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Pencarian
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: _searchCtrl,
                      style: GoogleFonts.poppins(fontSize: 13.5),
                      decoration: InputDecoration(
                        hintText: 'Cari nama siswa atau judul...',
                        hintStyle: GoogleFonts.poppins(color: Colors.grey.shade400, fontSize: 13),
                        prefixIcon: Icon(Icons.search_rounded, color: Colors.grey.shade500),
                        suffixIcon: _kataKunci.isEmpty
                            ? null
                            : IconButton(
                                icon: Icon(Icons.close_rounded, color: Colors.grey.shade500),
                                onPressed: () => _searchCtrl.clear(),
                              ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Tab pemilih Latihan / Quiz
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.14),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.white.withOpacity(0.18)),
                    ),
                    child: TabBar(
                      controller: _tabController,
                      indicator: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      indicatorSize: TabBarIndicatorSize.tab,
                      dividerColor: Colors.transparent,
                      labelColor: _C.accent,
                      unselectedLabelColor: Colors.white,
                      labelStyle: GoogleFonts.poppins(fontSize: 12.5, fontWeight: FontWeight.w700),
                      unselectedLabelStyle: GoogleFonts.poppins(fontSize: 12.5, fontWeight: FontWeight.w600),
                      tabs: const [
                        Tab(text: 'Latihan', height: 38),
                        Tab(text: 'Quiz', height: 38),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabContent(
    Stream<List<NilaiEntry>> stream,
    JenisNilai jenis,
    bool isNarrow,
    double textScale,
  ) {
    return StreamBuilder<List<NilaiEntry>>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _buildErrorState(snapshot.error.toString());
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: _C.accent),
          );
        }

        final semuaNilai = snapshot.data ?? [];
        final list = _terapkanFilter(semuaNilai);

        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          if (jenis == JenisNilai.latihan) {
            _nilaiTerbaruLatihan = list;
          } else {
            _nilaiTerbaruQuiz = list;
          }
        });

        return Column(
          children: [
            _buildRingkasan(list, isNarrow, textScale),
            Expanded(child: _buildDaftar(list, semuaNilai.length)),
          ],
        );
      },
    );
  }

  /// Membungkus konten "kosong"/"error" (biasanya di tengah layar) supaya
  /// TIDAK overflow ketika ruang vertikal yang tersedia menyempit drastis
  /// — misalnya saat keyboard muncul, atau di HP dengan layar pendek.
  ///
  /// Kalau ruang cukup, konten tetap tampil di tengah seperti biasa
  /// (karena ConstrainedBox memaksa minHeight = tinggi area). Kalau ruang
  /// TIDAK cukup, area ini otomatis jadi bisa di-scroll sedikit alih-alih
  /// memaksa Column melebihi tinggi yang tersedia (BOTTOM OVERFLOWED).
  Widget _scrollableCenter(Widget child) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(child: child),
          ),
        );
      },
    );
  }

  Widget _buildErrorState(String pesan) {
    return _scrollableCenter(
      Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline_rounded, size: 52, color: Colors.redAccent),
            const SizedBox(height: 12),
            Text(
              'Gagal memuat data nilai.\n$pesan',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRingkasan(List<NilaiEntry> list, bool isNarrow, double textScale) {
    return Padding(
      padding: EdgeInsets.fromLTRB(isNarrow ? 12 : 16, 16, isNarrow ? 12 : 16, 8),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _kartuRingkasan(
              'Rata-rata',
              _hitungRataRata(list).toStringAsFixed(1),
              Icons.bar_chart_rounded,
              const Color(0xFF2E86DE),
              isNarrow,
              textScale,
            ),
            SizedBox(width: isNarrow ? 8 : 10),
            _kartuRingkasan(
              'Tertinggi',
              _hitungTertinggi(list).toStringAsFixed(0),
              Icons.emoji_events_rounded,
              const Color(0xFF27AE60),
              isNarrow,
              textScale,
            ),
            SizedBox(width: isNarrow ? 8 : 10),
            _kartuRingkasan(
              'Terendah',
              _hitungTerendah(list).toStringAsFixed(0),
              Icons.trending_down_rounded,
              const Color(0xFFE67E22),
              isNarrow,
              textScale,
            ),
          ],
        ),
      ),
    );
  }

  /// Kartu ringkasan (Rata-rata / Tertinggi / Terendah).
  ///
  /// Diperbaiki agar TIDAK overflow di HP ukuran apa pun:
  /// - Tinggi kartu tidak lagi fixed dari jumlah children, melainkan
  ///   mengikuti tinggi alami konten (Column mainAxisSize.min) sehingga
  ///   otomatis menyesuaikan dengan lebar layar & ukuran font perangkat.
  /// - Padding & ukuran ikon sedikit lebih kecil di layar sempit (isNarrow).
  /// - Nilai & label dibungkus FittedBox supaya kalau pengguna memperbesar
  ///   ukuran font sistem, teks mengecil otomatis (scale down) alih-alih
  ///   memaksa Column jadi lebih tinggi dari kontainer & overflow.
  Widget _kartuRingkasan(
    String label,
    String value,
    IconData icon,
    Color color,
    bool isNarrow,
    double textScale,
  ) {
    final vPad = isNarrow ? 10.0 : 14.0;
    final hPad = isNarrow ? 6.0 : 8.0;
    final iconPad = isNarrow ? 6.0 : 8.0;
    final iconSize = isNarrow ? 16.0 : 18.0;
    final valueSize = isNarrow ? 16.0 : 18.0;
    final labelSize = isNarrow ? 10.0 : 11.0;

    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: vPad, horizontal: hPad),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(iconPad),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: iconSize),
            ),
            SizedBox(height: isNarrow ? 6 : 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                maxLines: 1,
                style: GoogleFonts.poppins(
                  fontSize: valueSize,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: GoogleFonts.poppins(
                  fontSize: labelSize,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDaftar(List<NilaiEntry> list, int totalSebelumFilter) {
    if (list.isEmpty) {
      final pesan = totalSebelumFilter == 0
          ? 'Belum ada data nilai $_labelAktivitas'
          : 'Data tidak ditemukan';
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                totalSebelumFilter == 0 ? Icons.folder_open_rounded : Icons.search_off_rounded,
                size: 56,
                color: Colors.grey.shade400,
              ),
              const SizedBox(height: 14),
              Text(
                pesan,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Colors.grey.shade700,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
      physics: const BouncingScrollPhysics(),
      itemCount: list.length,
      itemBuilder: (context, index) => _buildKartuSiswa(list[index]),
    );
  }

  Widget _buildKartuSiswa(NilaiEntry n) {
    final lulus = n.nilai >= 75;
    final warnaSkor = lulus ? const Color(0xFF27AE60) : const Color(0xFFB91C1C);
    final avatarColor = _colorForInitial(n.namaSiswa);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: avatarColor.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  _inisial(n.namaSiswa),
                  style: TextStyle(color: avatarColor, fontWeight: FontWeight.w700, fontSize: 14),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      n.namaSiswa,
                      style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: _C.textDark),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      n.namaAktivitas,
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade500, fontWeight: FontWeight.w600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    // Dibungkus Wrap supaya kalau layar sempit atau font
                    // sistem diperbesar, badge & tanggal turun ke baris
                    // baru alih-alih memaksa Row melebar dan overflow
                    // ke samping (RIGHT OVERFLOWED).
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                          decoration: BoxDecoration(
                            color: _C.accent.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${n.jumlahBenar}/${n.totalSoal} benar',
                            style: const TextStyle(color: _C.accent, fontSize: 11, fontWeight: FontWeight.w700),
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.calendar_today_outlined, size: 11, color: Colors.grey.shade400),
                            const SizedBox(width: 3),
                            Text(
                              DateFormat('dd/MM/yy').format(n.tanggalPengerjaan),
                              style: TextStyle(color: Colors.grey.shade500, fontSize: 11),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: warnaSkor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  n.nilai.toStringAsFixed(0),
                  style: TextStyle(fontWeight: FontWeight.w800, color: warnaSkor, fontSize: 15),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showExportMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      // Supaya menu bottom sheet aman juga di HP dengan navigation bar
      // gestur/tombol yang tinggi (tidak ketutupan / overflow di bawah).
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: Container(
            padding: EdgeInsets.fromLTRB(
              16,
              20,
              16,
              16 + MediaQuery.of(context).padding.bottom,
            ),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.black12,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                Text(
                  'Export Data Nilai $_labelAktivitas',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w800, fontSize: 16),
                ),
                const SizedBox(height: 16),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.picture_as_pdf_rounded, color: Colors.redAccent),
                  ),
                  title: Text(
                    'Export ke PDF',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w800, fontSize: 15),
                  ),
                  subtitle: Text(
                    'Simpan laporan dalam format PDF',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 12.5),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    _exportToPdf(_nilaiTerbuka(), _labelAktivitas);
                  },
                ),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.grid_on_rounded, color: Colors.green),
                  ),
                  title: Text(
                    'Export ke Excel',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w800, fontSize: 15),
                  ),
                  subtitle: Text(
                    'Simpan laporan dalam format Excel',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 12.5),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    _exportToExcel(_nilaiTerbuka(), _labelAktivitas);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  List<NilaiEntry> _nilaiTerbuka() => _isTabQuiz ? _nilaiTerbaruQuiz : _nilaiTerbaruLatihan;

  Future<void> _exportToPdf(List<NilaiEntry> data, String label) async {
    if (data.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak ada data untuk di-export.')),
      );
      return;
    }
    setState(() => _isExporting = true);
    try {
      final pdf = pw.Document();

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          build: (context) => [
            pw.Header(
              level: 0,
              child: pw.Text(
                'Laporan Nilai Siswa - $label',
                style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
              ),
            ),
            pw.Text('Tanggal cetak: ${DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now())}'),
            pw.SizedBox(height: 12),
            pw.TableHelper.fromTextArray(
              headers: ['Nama Siswa', label, 'Skor', 'Benar', 'Tanggal'],
              data: data
                  .map((n) => [
                        n.namaSiswa,
                        n.namaAktivitas,
                        n.nilai.toStringAsFixed(0),
                        '${n.jumlahBenar}/${n.totalSoal}',
                        DateFormat('dd/MM/yyyy').format(n.tanggalPengerjaan),
                      ])
                  .toList(),
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
              headerDecoration: const pw.BoxDecoration(color: PdfColor.fromInt(0xFF2356C8)),
              cellAlignment: pw.Alignment.centerLeft,
              cellHeight: 28,
            ),
            pw.SizedBox(height: 16),
            pw.Text(
              'Rata-rata: ${_hitungRataRata(data).toStringAsFixed(1)}   '
              'Tertinggi: ${_hitungTertinggi(data).toStringAsFixed(0)}   '
              'Terendah: ${_hitungTerendah(data).toStringAsFixed(0)}',
            ),
          ],
        ),
      );

      final dir = await getApplicationDocumentsDirectory();
      final namaFile = label.toLowerCase();
      final path = '${dir.path}/nilai_${namaFile}_${DateTime.now().millisecondsSinceEpoch}.pdf';
      final file = File(path);
      await file.writeAsBytes(await pdf.save());

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('PDF disimpan di: $path')),
        );
      }
      await OpenFile.open(path);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal export PDF: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  Future<void> _exportToExcel(List<NilaiEntry> data, String label) async {
    if (data.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak ada data untuk di-export.')),
      );
      return;
    }
    setState(() => _isExporting = true);
    try {
      final workbook = excel_lib.Excel.createExcel();
      final namaSheet = 'Nilai $label';
      final sheet = workbook[namaSheet];
      workbook.setDefaultSheet(namaSheet);

      final headers = ['Nama Siswa', label, 'Skor', 'Benar', 'Total Soal', 'Tanggal'];
      sheet.appendRow(headers.map((h) => excel_lib.TextCellValue(h)).toList());

      for (final n in data) {
        sheet.appendRow([
          excel_lib.TextCellValue(n.namaSiswa),
          excel_lib.TextCellValue(n.namaAktivitas),
          excel_lib.DoubleCellValue(n.nilai),
          excel_lib.IntCellValue(n.jumlahBenar),
          excel_lib.IntCellValue(n.totalSoal),
          excel_lib.TextCellValue(DateFormat('dd/MM/yyyy').format(n.tanggalPengerjaan)),
        ]);
      }

      final bytes = workbook.save();
      if (bytes == null) throw Exception('Gagal membuat file Excel');

      final dir = await getApplicationDocumentsDirectory();
      final namaFile = label.toLowerCase();
      final path = '${dir.path}/nilai_${namaFile}_${DateTime.now().millisecondsSinceEpoch}.xlsx';
      final file = File(path);
      await file.writeAsBytes(bytes);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Excel disimpan di: $path')),
        );
      }
      await OpenFile.open(path);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal export Excel: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }
}