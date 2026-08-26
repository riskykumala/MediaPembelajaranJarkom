import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:project_mp/Sreens/login.dart';

/// Halaman khusus admin untuk approve / reject pendaftaran akun guru.
///
/// Versi ini menyamakan gaya visual dengan DataSiswaPage: header
/// bergradasi dengan animasi custom painter, search bar, dan kartu
/// list yang senada — tapi tema ikon & warnanya disesuaikan untuk
/// dashboard admin (perisai verifikasi, kartu ID guru, checklist,
/// grafik persetujuan) bukan tema data siswa.
///
/// Fungsi inti TIDAK dihilangkan:
/// - Tab "Menunggu Persetujuan" (approve / reject)
/// - Firestore Rules tetap harus membatasi update role/status hanya
///   untuk admin (lihat firestore.rules kamu).
///
/// CATATAN PERUBAHAN:
/// - Tab "Semua Guru" (monitoring status) telah dihapus sesuai permintaan.
///   Dashboard sekarang hanya menampilkan daftar guru yang menunggu
///   persetujuan, tanpa TabBar/TabController.

// ─────────────────────────────────────────────
//  KONSTANTA WARNA (tema admin: navy → biru admin)
// ─────────────────────────────────────────────
class _C {
  static const bgBase     = Color(0xFFE8EDF5);
  static const accent     = Color(0xFF2356C8);
  static const headerTop  = Color(0xFF13234F);
  static const headerMid  = Color(0xFF1E3C72);
  static const headerBot  = Color(0xFF2A5298);
  static const textBody   = Color(0xFF2D3436);
  
}

// ─────────────────────────────────────────────
//  ICON DATA MODEL (untuk animasi ikon mengambang)
// ─────────────────────────────────────────────
class _FloatIcon {
  final String type; // 'shield' | 'idcard' | 'check' | 'chart'
  final double x, y, size, angle, phase;
  const _FloatIcon(this.type, this.x, this.y, this.size, this.angle, this.phase);
}

// ─────────────────────────────────────────────
//  HEADER PAINTER — tema verifikasi/persetujuan admin
//  Cincin scan berdenyut dari sebuah ikon perisai (shield),
//  dikelilingi ikon kartu ID guru, checklist persetujuan,
//  dan grafik ringkasan status.
// ─────────────────────────────────────────────
class _AdminHeaderPainter extends CustomPainter {
  final double anim;
  _AdminHeaderPainter(this.anim);

  static const _icons = [
    _FloatIcon('idcard', 0.79, 0.25, 15, -0.2, 0.0),
    _FloatIcon('chart',  0.90, 0.50, 11,  0.4, 0.7),
    _FloatIcon('shield', 0.85, 0.78, 13,  0.5, 1.4),
    _FloatIcon('idcard', 0.94, 0.28, 10,  0.3, 2.1),
    _FloatIcon('check',  0.82, 0.58,  9, -0.5, 2.8),
    _FloatIcon('idcard', 0.93, 0.85, 12, -0.3, 3.5),
    _FloatIcon('check',  0.96, 0.43, 11, -0.1, 4.2),
    _FloatIcon('chart',  0.87, 0.20, 10,  0.1, 4.9),
    _FloatIcon('shield', 0.75, 0.82,  9,  0.7, 5.6),
    _FloatIcon('check',  0.76, 0.40,  8,  0.9, 6.3),
    _FloatIcon('idcard', 0.68, 0.30, 13,  0.0, 1.0),
    _FloatIcon('chart',  0.91, 0.68,  9, -0.4, 3.9),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final t = anim * math.pi * 2;

    // ── Background glow ──────────────────────────────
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

    // ── Scan rings dari ikon perisai (verifikasi) ─────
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
    _drawShield(canvas, 12, 0.9);
    canvas.restore();

    // ── Ikon mengambang ───────────────────────────────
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
        case 'idcard':
          _drawIdCard(canvas, ic.size, opacity);
          break;
        case 'chart':
          _drawChart(canvas, ic.size, opacity);
          break;
        case 'check':
          _drawCheck(canvas, ic.size, opacity);
          break;
        case 'shield':
          _drawShield(canvas, ic.size, opacity);
          break;
        default:
          _drawIdCard(canvas, ic.size, opacity);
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

    // ── Partikel mengambang ───────────────────────────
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

  // ── Icon drawing helpers ──────────────────────────

  void _drawShield(Canvas canvas, double size, double opacity) {
    final fill = Paint()
      ..color = Colors.white.withOpacity(0.14 * opacity)
      ..style = PaintingStyle.fill;
    final stroke = Paint()
      ..color = Colors.white.withOpacity(0.9 * opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final path = Path()
      ..moveTo(0, -size)
      ..quadraticBezierTo(size * 0.9, -size * 0.65, size * 0.85, -size * 0.1)
      ..quadraticBezierTo(size * 0.8, size * 0.75, 0, size)
      ..quadraticBezierTo(-size * 0.8, size * 0.75, -size * 0.85, -size * 0.1)
      ..quadraticBezierTo(-size * 0.9, -size * 0.65, 0, -size)
      ..close();

    canvas.drawPath(path, fill);
    canvas.drawPath(path, stroke);

    final checkPaint = Paint()
      ..color = Colors.white.withOpacity(0.9 * opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size * 0.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final check = Path()
      ..moveTo(-size * 0.34, 0)
      ..lineTo(-size * 0.05, size * 0.3)
      ..lineTo(size * 0.4, -size * 0.28);
    canvas.drawPath(check, checkPaint);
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
  bool shouldRepaint(_AdminHeaderPainter old) => old.anim != anim;
}

// ─────────────────────────────────────────────
//  MAIN WIDGET — AdminDashboard
// ─────────────────────────────────────────────
class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard>
    with TickerProviderStateMixin {
  late final AnimationController _headerAnim;
  final TextEditingController _searchCtrl = TextEditingController();
  String _keyword = '';

  @override
  void initState() {
    super.initState();
    _headerAnim = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat();
    _searchCtrl.addListener(() {
      setState(() => _keyword = _searchCtrl.text.trim().toLowerCase());
    });
  }

  @override
  void dispose() {
    _headerAnim.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _updateStatus({
    required String uid,
    required String newStatus,
    required String name,
  }) async {
    try {
      await FirebaseFirestore.instance.collection('users').doc(uid).update({
        'status': newStatus,
      });

      if (!mounted) return;
      final message = newStatus == 'approved'
          ? '$name berhasil disetujui sebagai guru.'
          : '$name ditolak sebagai guru.';
      final color = newStatus == 'approved' ? Colors.green : Colors.red;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: color,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          margin: const EdgeInsets.all(16),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memperbarui status: $e'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _confirmReject(String uid, String name) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Tolak Pendaftaran?'),
        content: Text(
          'Kamu akan menolak pendaftaran guru atas nama "$name". '
          'Aksi ini bisa diubah lagi nanti lewat halaman ini.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Tolak', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _updateStatus(uid: uid, newStatus: 'rejected', name: name);
    }
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Keluar dari Akun?'),
        content: const Text('Kamu akan keluar dari Panel Admin.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: _C.accent),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Keluar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await FirebaseAuth.instance.signOut();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal keluar: $e'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ));

    return Scaffold(
      backgroundColor: _C.bgBase,
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: _PendingTeachersList(
              keyword: _keyword,
              onApprove: (uid, name) =>
                  _updateStatus(uid: uid, newStatus: 'approved', name: name),
              onReject: _confirmReject,
            ),
          ),
        ],
      ),
    );
  }

  // ── Header animasi bertema admin/verifikasi ───────────────────
  Widget _buildHeader() {
    final pendingStream = FirebaseFirestore.instance
        .collection('users')
        .where('role', isEqualTo: 'guru')
        .where('status', isEqualTo: 'pending')
        .snapshots();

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
                  painter: _AdminHeaderPainter(_headerAnim.value),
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
                      Container(
                        width: 38,
                        height: 38,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: Colors.white.withOpacity(0.14),
                          border: Border.all(
                              color: Colors.white.withOpacity(0.22), width: 1),
                        ),
                        child: const Icon(Icons.admin_panel_settings_rounded,
                            color: Colors.white, size: 19),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Panel Admin',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      StreamBuilder<QuerySnapshot>(
                        stream: pendingStream,
                        builder: (context, snap) {
                          final count = snap.data?.docs.length ?? 0;
                          return Container(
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
                                const Icon(Icons.hourglass_top_rounded,
                                    color: Colors.white, size: 12),
                                const SizedBox(width: 6),
                                Text(
                                  '$count menunggu',
                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: _logout,
                        child: Container(
                          width: 38,
                          height: 38,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: Colors.white.withOpacity(0.14),
                            border: Border.all(
                                color: Colors.white.withOpacity(0.22),
                                width: 1),
                          ),
                          child: const Icon(Icons.logout_rounded,
                              color: Colors.white, size: 18),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Padding(
                    padding: const EdgeInsets.only(left: 50),
                    child: Text(
                      'Kelola persetujuan akun guru di sini.',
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
                        hintText: 'Cari nama atau email guru...',
                        hintStyle: GoogleFonts.poppins(
                            color: Colors.grey.shade400, fontSize: 13),
                        prefixIcon: Icon(Icons.search_rounded,
                            color: Colors.grey.shade500),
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
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 12),
                      ),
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
}

// ─────────────────────────────────────────────
//  Guru dengan status "pending"
// ─────────────────────────────────────────────
class _PendingTeachersList extends StatelessWidget {
  final String keyword;
  final void Function(String uid, String name) onApprove;
  final void Function(String uid, String name) onReject;

  const _PendingTeachersList({
    required this.keyword,
    required this.onApprove,
    required this.onReject,
  });

  List<QueryDocumentSnapshot> _filter(List<QueryDocumentSnapshot> docs) {
    if (keyword.isEmpty) return docs;
    return docs.where((doc) {
      final data = doc.data() as Map<String, dynamic>;
      final name = (data['name'] ?? '').toString().toLowerCase();
      final email = (data['email'] ?? '').toString().toLowerCase();
      return name.contains(keyword) || email.contains(keyword);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final query = FirebaseFirestore.instance
        .collection('users')
        .where('role', isEqualTo: 'guru')
        .where('status', isEqualTo: 'pending')
        .orderBy('createdAt', descending: true);

    return StreamBuilder<QuerySnapshot>(
      stream: query.snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _ErrorState(message: '${snapshot.error}');
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
              child: CircularProgressIndicator(color: _C.accent));
        }

        final allDocs = snapshot.data?.docs ?? [];
        final docs = _filter(allDocs);

        if (docs.isEmpty) {
          return _EmptyState(
            icon: allDocs.isEmpty
                ? Icons.task_alt_rounded
                : Icons.search_off_rounded,
            title: allDocs.isEmpty
                ? 'Tidak Ada yang Menunggu'
                : 'Guru tidak ditemukan',
            subtitle: allDocs.isEmpty
                ? 'Semua pendaftaran guru sudah diproses.'
                : 'Coba kata kunci pencarian lain.',
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          physics: const BouncingScrollPhysics(),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final doc = docs[index];
            final data = doc.data() as Map<String, dynamic>;
            final name = (data['name'] ?? '(Tanpa nama)').toString();
            final email = (data['email'] ?? '-').toString();
            final createdAt = data['createdAt'] as Timestamp?;

            return _PendingTeacherCard(
              name: name,
              email: email,
              createdAt: createdAt,
              onApprove: () => onApprove(doc.id, name),
              onReject: () => onReject(doc.id, name),
            );
          },
        );
      },
    );
  }
}

class _PendingTeacherCard extends StatelessWidget {
  final String name;
  final String email;
  final Timestamp? createdAt;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  const _PendingTeacherCard({
    required this.name,
    required this.email,
    required this.createdAt,
    required this.onApprove,
    required this.onReject,
  });

  String _formatDate(Timestamp? ts) {
    if (ts == null) return '';
    final date = ts.toDate();
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: _C.accent.withOpacity(0.1),
                child: Text(
                  name.isNotEmpty ? name[0].toUpperCase() : '?',
                  style: const TextStyle(
                    color: _C.accent,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: _C.textBody,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      email,
                      style:
                          TextStyle(fontSize: 13, color: Colors.grey.shade600),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.orange.shade200),
                ),
                child: Text(
                  'Pending',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Colors.orange.shade800,
                  ),
                ),
              ),
            ],
          ),
          if (createdAt != null) ...[
            const SizedBox(height: 8),
            Text(
              'Mendaftar pada ${_formatDate(createdAt)}',
              style: TextStyle(fontSize: 11.5, color: Colors.grey.shade400),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onReject,
                  icon:
                      const Icon(Icons.close_rounded, size: 18, color: Colors.red),
                  label:
                      const Text('Tolak', style: TextStyle(color: Colors.red)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.red),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onApprove,
                  icon: const Icon(Icons.check_rounded,
                      size: 18, color: Colors.white),
                  label: const Text('Setujui',
                      style: TextStyle(color: Colors.white)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  State kosong & error
// ─────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _EmptyState({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            Text(
              title,
              style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  color: _C.textBody),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                  fontSize: 13, color: Colors.grey.shade500),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  const _ErrorState({required this.message});

  @override
  Widget build(BuildContext context) {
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
              'Terjadi kesalahan memuat data.\n$message',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red),
            ),
          ],
        ),
      ),
    );
  }
}