import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import 'detail_siswa_page.dart';

// ─────────────────────────────────────────────
//  ASUMSI STRUKTUR FIRESTORE (sesuai data aktual kamu)
//  Collection : 'users'
//  Filter     : field 'role' == 'siswa'
//  Field yang dipakai: 'name', 'email', 'createdAt'
//  Field 'kelas' BELUM ada di Firestore kamu saat ini,
//  jadi akan tampil '-' sampai kamu menambahkan field itu
//  ke setiap dokumen user.
// ─────────────────────────────────────────────

// ─────────────────────────────────────────────
//  KONSTANTA WARNA (selaras dengan GuruPage)
// ─────────────────────────────────────────────
class _C {
  static const bgBase     = Color(0xFFE8EDF5);
  static const accent     = Color(0xFF2356C8);
  static const headerTop  = Color(0xFF0F2460);
  static const headerMid  = Color(0xFF1A3A8F);
  static const headerBot  = Color(0xFF2356C8);
  static const textDark   = Color(0xFF1A237E);
}

// ─────────────────────────────────────────────
//  ICON DATA MODEL (untuk animasi ikon data siswa)
// ─────────────────────────────────────────────
class _IconData {
  final String type; // 'profile' | 'idcard' | 'chart' | 'check'
  final double x, y, size, angle, phase;
  const _IconData(this.type, this.x, this.y, this.size, this.angle, this.phase);
}

// ─────────────────────────────────────────────
//  HEADER PAINTER (Sinyal Scan Data + Ikon Siswa Mengambang)
// ─────────────────────────────────────────────
class _HeaderPainter extends CustomPainter {
  final double anim;
  _HeaderPainter(this.anim);

  static const _icons = [
    _IconData('profile', 0.79, 0.25, 15, -0.2, 0.0),
    _IconData('chart',   0.90, 0.50, 11,  0.4, 0.7),
    _IconData('idcard',  0.85, 0.75, 14,  0.6, 1.4),
    _IconData('profile', 0.94, 0.28, 10,  0.3, 2.1),
    _IconData('chart',   0.82, 0.58,  9, -0.5, 2.8),
    _IconData('idcard',  0.93, 0.85, 12, -0.3, 3.5),
    _IconData('check',   0.96, 0.43, 11, -0.1, 4.2),
    _IconData('chart',   0.87, 0.20, 10,  0.1, 4.9),
    _IconData('profile', 0.75, 0.82,  9,  0.7, 5.6),
    _IconData('check',   0.76, 0.40,  8,  0.9, 6.3),
    _IconData('idcard',  0.68, 0.30, 13,  0.0, 1.0),
    _IconData('check',   0.91, 0.68,  9, -0.4, 3.9),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final t = anim * math.pi * 2;

    // ── Background glow circles ───────────────────────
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

    // ── Scan rings (menggantikan jaringan node 3D) ────
    final scanCenter = Offset(w * 0.80, h * 0.42);
    for (int i = 0; i < 3; i++) {
      final phase = ((anim * 0.6) + i / 3.0) % 1.0;
      final radius = 10 + phase * w * 0.36;
      final ringOpacity = ((1.0 - phase) * 0.16).clamp(0.0, 1.0);
      canvas.drawCircle(
        scanCenter,
        radius,
        Paint()
          ..color = Colors.white.withOpacity(ringOpacity)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
    }
    canvas.save();
    canvas.translate(scanCenter.dx, scanCenter.dy);
    _drawIdCard(canvas, 11, 0.85);
    canvas.restore();

    // ── Floating student-data icons ────────────────────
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
        case 'profile':
          _drawProfile(canvas, ic.size, opacity);
          break;
        case 'idcard':
          _drawIdCard(canvas, ic.size, opacity);
          break;
        case 'chart':
          _drawChart(canvas, ic.size, opacity);
          break;
        case 'check':
          _drawCheck(canvas, ic.size, opacity);
          break;
        default:
          _drawProfile(canvas, ic.size, opacity);
      }

      canvas.restore();
    }

    // ── Scan line ─────────────────────────────────────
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

    // ── Floating particles ────────────────────────────
    final pPaint = Paint()..style = PaintingStyle.fill;
    for (int i = 0; i < 16; i++) {
      final seed = i * 0.618;
      final px = w * (0.52 + 0.45 * math.sin(seed * 7.3)) +
          math.sin(t * 0.6 + seed * 3) * 12;
      final py = h * ((seed + anim * 0.08) % 1.0);
      final op =
          (0.08 + 0.10 * math.sin(t * 1.2 + seed * 4)).clamp(0.0, 1.0);
      pPaint.color = Colors.white.withOpacity(op);
      canvas.drawCircle(
        Offset(px, py),
        (1.0 + math.sin(seed * 5) * 0.8).clamp(0.4, 2.0),
        pPaint,
      );
    }
  }

  // ── Icon drawing helpers (tema data siswa) ─────────

  void _drawProfile(Canvas canvas, double size, double opacity) {
    final fill = Paint()
      ..color = Colors.white.withOpacity(0.14 * opacity)
      ..style = PaintingStyle.fill;
    final stroke = Paint()
      ..color = Colors.white.withOpacity(0.9 * opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    canvas.drawCircle(Offset.zero, size, stroke);
    canvas.drawCircle(Offset.zero, size, fill);

    final headR = size * 0.42;
    final headCenter = Offset(0, -size * 0.18);
    canvas.drawCircle(
      headCenter,
      headR,
      Paint()..color = Colors.white.withOpacity(0.85 * opacity),
    );

    canvas.save();
    canvas.clipPath(Path()
      ..addOval(Rect.fromCircle(center: Offset.zero, radius: size)));
    final shoulder = Path()
      ..addOval(Rect.fromCenter(
        center: Offset(0, size * 0.85),
        width: size * 1.5,
        height: size * 1.3,
      ));
    canvas.drawPath(
      shoulder,
      Paint()..color = Colors.white.withOpacity(0.85 * opacity),
    );
    canvas.restore();
  }

  void _drawIdCard(Canvas canvas, double size, double opacity) {
    final w = size * 1.7;
    final h = size * 1.15;
    final fill = Paint()
      ..color = Colors.white.withOpacity(0.13 * opacity)
      ..style = PaintingStyle.fill;
    final stroke = Paint()
      ..color = Colors.white.withOpacity(0.9 * opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;

    final cardRect = Rect.fromCenter(center: Offset.zero, width: w, height: h);
    final cardRRect =
        RRect.fromRectAndRadius(cardRect, const Radius.circular(3));
    canvas.drawRRect(cardRRect, fill);
    canvas.drawRRect(cardRRect, stroke);

    final photoCenter = Offset(cardRect.left + w * 0.22, 0);
    canvas.drawCircle(
      photoCenter,
      h * 0.28,
      Paint()..color = Colors.white.withOpacity(0.75 * opacity),
    );

    final linePaint = Paint()
      ..color = Colors.white.withOpacity(0.55 * opacity)
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    for (int li = 0; li < 2; li++) {
      final ly = -h * 0.18 + li * h * 0.32;
      canvas.drawLine(
        Offset(cardRect.left + w * 0.42, ly),
        Offset(cardRect.right - w * 0.10, ly),
        linePaint,
      );
    }
  }

  void _drawChart(Canvas canvas, double size, double opacity) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.85 * opacity)
      ..style = PaintingStyle.fill;
    final heights = [0.45, 0.75, 1.0, 0.6];
    final barW = size * 0.42;
    final gap = size * 0.14;
    final totalW = heights.length * barW + (heights.length - 1) * gap;
    final baseY = size * 0.65;

    for (int i = 0; i < heights.length; i++) {
      final x = -totalW / 2 + i * (barW + gap);
      final barH = size * 1.3 * heights[i];
      final rect = Rect.fromLTWH(x, baseY - barH, barW, barH);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(1.5)),
        paint,
      );
    }
    canvas.drawLine(
      Offset(-totalW / 2 - size * 0.1, baseY),
      Offset(totalW / 2 + size * 0.1, baseY),
      Paint()
        ..color = Colors.white.withOpacity(0.4 * opacity)
        ..strokeWidth = 1.0,
    );
  }

  void _drawCheck(Canvas canvas, double size, double opacity) {
    final stroke = Paint()
      ..color = Colors.white.withOpacity(0.9 * opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final fill = Paint()
      ..color = Colors.white.withOpacity(0.14 * opacity)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset.zero, size, fill);
    canvas.drawCircle(Offset.zero, size, stroke);

    final checkPaint = Paint()
      ..color = Colors.white.withOpacity(0.9 * opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size * 0.24
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path()
      ..moveTo(-size * 0.42, 0)
      ..lineTo(-size * 0.08, size * 0.38)
      ..lineTo(size * 0.48, -size * 0.38);
    canvas.drawPath(path, checkPaint);
  }

  @override
  bool shouldRepaint(_HeaderPainter old) => old.anim != anim;
}

// ─────────────────────────────────────────────
//  MAIN WIDGET — DataSiswaPage
// ─────────────────────────────────────────────
class DataSiswaPage extends StatefulWidget {
  const DataSiswaPage({super.key});

  @override
  State<DataSiswaPage> createState() => _DataSiswaPageState();
}

class _DataSiswaPageState extends State<DataSiswaPage>
    with TickerProviderStateMixin {
  late final Stream<QuerySnapshot> _siswaStream;
  final TextEditingController _searchCtrl = TextEditingController();
  String _keyword = '';

  late AnimationController _headerAnim;

  // Menyimpan id dokumen yang sedang diproses hapus, supaya kartu itu
  // saja yang menampilkan loading (tidak mengunci seluruh halaman).
  final Set<String> _sedangDihapus = {};

  @override
  void initState() {
    super.initState();
    _siswaStream = FirebaseFirestore.instance
        .collection('users')
        .where('role', isEqualTo: 'siswa')
        .snapshots();

    _searchCtrl.addListener(() {
      setState(() => _keyword = _searchCtrl.text.trim().toLowerCase());
    });

    _headerAnim = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _headerAnim.dispose();
    super.dispose();
  }

  List<QueryDocumentSnapshot> _urutkanNama(List<QueryDocumentSnapshot> docs) {
    final list = List<QueryDocumentSnapshot>.from(docs);
    list.sort((a, b) {
      final na = ((a.data() as Map<String, dynamic>)['name'] ?? '') as String;
      final nb = ((b.data() as Map<String, dynamic>)['name'] ?? '') as String;
      return na.toLowerCase().compareTo(nb.toLowerCase());
    });
    return list;
  }

  String _initials(String nama) {
    final parts = nama.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return parts.first[0].toUpperCase();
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

  DateTime? _parseTanggal(dynamic raw) {
    if (raw is Timestamp) return raw.toDate();
    if (raw is String) return DateTime.tryParse(raw);
    return null;
  }

  String _getTodayString() {
    const days = [
      'Minggu', 'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu'
    ];
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    final now = DateTime.now();
    return '${days[now.weekday % 7]}, ${now.day} ${months[now.month - 1]} ${now.year}';
  }

  // ─────────────────────────────────────────────
  //  HAPUS AKUN SISWA
  //
  //  Catatan penting:
  //  - Ini menghapus dokumen siswa di koleksi Firestore 'users'.
  //  - Ini TIDAK menghapus akun Firebase Authentication milik siswa
  //    tsb (client SDK cuma bisa menghapus akun Auth yang sedang
  //    login sendiri, bukan akun user lain). Kalau butuh benar-benar
  //    menghapus akun login siswa juga, itu perlu Cloud Function
  //    dengan Admin SDK yang dipanggil dari sini (misalnya lewat
  //    package cloud_functions), supaya login siswa tsb ikut mati.
  // ─────────────────────────────────────────────
  Future<void> _konfirmasiHapusSiswa(
    BuildContext context,
    String docId,
    String nama,
  ) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.warning_amber_rounded, color: Colors.red),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Text('Hapus Akun Siswa', style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
        content: Text(
          'Yakin ingin menghapus akun "$nama"?\n\n'
          'Data profil siswa ini akan dihapus permanen dari sistem dan '
          'tidak bisa dikembalikan. Riwayat nilai latihan/quiz siswa ini '
          'tidak otomatis ikut terhapus.',
          style: GoogleFonts.poppins(fontSize: 13, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (konfirmasi != true) return;
    if (!context.mounted) return;

    setState(() => _sedangDihapus.add(docId));
    try {
      await FirebaseFirestore.instance.collection('users').doc(docId).delete();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Akun "$nama" berhasil dihapus.')),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menghapus akun: $e')),
      );
    } finally {
      if (mounted) setState(() => _sedangDihapus.remove(docId));
    }
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ));

    return Scaffold(
      backgroundColor: _C.bgBase,
      body: StreamBuilder<QuerySnapshot>(
        stream: _siswaStream,
        builder: (context, snapshot) {
          List<QueryDocumentSnapshot> semuaSiswa = [];
          List<QueryDocumentSnapshot> siswaTersaring = [];

          if (snapshot.hasData) {
            semuaSiswa = _urutkanNama(snapshot.data!.docs);
            siswaTersaring = _keyword.isEmpty
                ? semuaSiswa
                : semuaSiswa.where((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    final nama = (data['name'] ?? '').toString().toLowerCase();
                    final kelas = (data['kelas'] ?? '').toString().toLowerCase();
                    final email = (data['email'] ?? '').toString().toLowerCase();
                    return nama.contains(_keyword) ||
                        kelas.contains(_keyword) ||
                        email.contains(_keyword);
                  }).toList();
          }

          return Column(
            children: [
              _buildHeader(semuaSiswa.length),
              Expanded(
                child: _buildBody(snapshot, semuaSiswa, siswaTersaring),
              ),
            ],
          );
        },
      ),
    );
  }

  // ── Header animasi (selaras dengan GuruPage) ──────────────────
  Widget _buildHeader(int totalSiswa) {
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
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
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
                            border: Border.all(
                                color: Colors.white.withOpacity(0.22), width: 1),
                          ),
                          child: const Icon(Icons.arrow_back_rounded,
                              color: Colors.white, size: 18),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Data Siswa',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.14),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color: Colors.white.withOpacity(0.22)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.people_alt_rounded,
                                color: Colors.white, size: 13),
                            const SizedBox(width: 6),
                            Text(
                              '$totalSiswa siswa',
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 11.5,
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
                      'Pantau dan cari data siswa terdaftar.',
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
                        hintText: 'Cari nama, kelas, atau email...',
                        hintStyle: GoogleFonts.poppins(
                            color: Colors.grey.shade400, fontSize: 13),
                        prefixIcon:
                            Icon(Icons.search_rounded, color: Colors.grey.shade500),
                        suffixIcon: _keyword.isEmpty
                            ? null
                            : IconButton(
                                icon: Icon(Icons.close_rounded,
                                    color: Colors.grey.shade500),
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
                  const SizedBox(height: 12),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white.withOpacity(0.18)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.calendar_today_rounded,
                            color: Colors.white.withOpacity(0.85), size: 12),
                        const SizedBox(width: 6),
                        Text(
                          _getTodayString(),
                          style: GoogleFonts.poppins(
                            color: Colors.white.withOpacity(0.85),
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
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

  // ── Body: daftar siswa ─────────────────────────────────────────
  Widget _buildBody(
    AsyncSnapshot<QuerySnapshot> snapshot,
    List<QueryDocumentSnapshot> semuaSiswa,
    List<QueryDocumentSnapshot> siswaTersaring,
  ) {
    if (snapshot.hasError) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline_rounded,
                  size: 52, color: Colors.redAccent),
              const SizedBox(height: 12),
              Text(
                'Gagal memuat data siswa.\n${snapshot.error}',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red),
              ),
            ],
          ),
        ),
      );
    }

    if (!snapshot.hasData) {
      return const Center(
        child: CircularProgressIndicator(color: _C.accent),
      );
    }

    if (siswaTersaring.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                semuaSiswa.isEmpty
                    ? Icons.people_outline_rounded
                    : Icons.search_off_rounded,
                size: 56,
                color: Colors.grey.shade400,
              ),
              const SizedBox(height: 14),
              Text(
                semuaSiswa.isEmpty
                    ? 'Belum ada siswa terdaftar'
                    : 'Siswa tidak ditemukan',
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
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      physics: const BouncingScrollPhysics(),
      itemCount: siswaTersaring.length,
      itemBuilder: (context, i) {
        final doc = siswaTersaring[i];
        final docId = doc.id;
        final data = doc.data() as Map<String, dynamic>;
        final nama = (data['name'] ?? 'Tanpa Nama').toString();
        final kelas = (data['kelas'] ?? '-').toString();
        final email = (data['email'] ?? '-').toString();
        final tanggalDaftar = _parseTanggal(data['createdAt']);
        final avatarColor = _colorForInitial(nama);
        final initials = _initials(nama);
        final sedangHapus = _sedangDihapus.contains(docId);

        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            child: Opacity(
              opacity: sedangHapus ? 0.5 : 1,
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: sedangHapus
                    ? null
                    : () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => DetailSiswaPage(
                              nama: nama,
                              email: email,
                              kelas: kelas,
                              tanggalDaftar: tanggalDaftar,
                              avatarColor: avatarColor,
                              initials: initials,
                            ),
                          ),
                        );
                      },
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
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: avatarColor.withOpacity(0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          initials,
                          style: TextStyle(
                            color: avatarColor,
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              nama,
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                                color: _C.textDark,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              email,
                              style: TextStyle(
                                color: Colors.grey.shade500,
                                fontSize: 12,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 9, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: _C.accent.withOpacity(0.08),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    kelas,
                                    style: const TextStyle(
                                      color: _C.accent,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                if (tanggalDaftar != null)
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.calendar_today_outlined,
                                          size: 11, color: Colors.grey.shade400),
                                      const SizedBox(width: 3),
                                      Text(
                                        DateFormat('dd/MM/yy')
                                            .format(tanggalDaftar),
                                        style: TextStyle(
                                          color: Colors.grey.shade500,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      // ── Aksi: menu titik-tiga (Lihat Detail / Hapus) ──
                      if (sedangHapus)
                        const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: Colors.red,
                          ),
                        )
                      else
                        PopupMenuButton<String>(
                          icon: Icon(Icons.more_vert_rounded,
                              color: Colors.grey.shade500),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          onSelected: (value) {
                            if (value == 'detail') {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => DetailSiswaPage(
                                    nama: nama,
                                    email: email,
                                    kelas: kelas,
                                    tanggalDaftar: tanggalDaftar,
                                    avatarColor: avatarColor,
                                    initials: initials,
                                  ),
                                ),
                              );
                            } else if (value == 'hapus') {
                              _konfirmasiHapusSiswa(context, docId, nama);
                            }
                          },
                          itemBuilder: (context) => [
                            const PopupMenuItem(
                              value: 'detail',
                              child: Row(
                                children: [
                                  Icon(Icons.visibility_outlined,
                                      size: 18, color: _C.textDark),
                                  SizedBox(width: 10),
                                  Text('Lihat Detail'),
                                ],
                              ),
                            ),
                            const PopupMenuItem(
                              value: 'hapus',
                              child: Row(
                                children: [
                                  Icon(Icons.delete_outline_rounded,
                                      size: 18, color: Colors.red),
                                  SizedBox(width: 10),
                                  Text('Hapus Akun',
                                      style: TextStyle(color: Colors.red)),
                                ],
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}