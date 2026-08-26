import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'login.dart';
import 'kerjakan_latihan.dart';
import 'kerjakan_quiz.dart';

// ─────────────────────────────────────────────
//  KONSTANTA WARNA (selaras dengan Menu3D)
// ─────────────────────────────────────────────
class _C {
  static const bgBase      = Color(0xFFE8EDF5);
  static const shadowDark  = Color(0xFFC8D0E0);
  static const shadowLight = Color(0xFFFFFFFF);
  static const accent      = Color(0xFF2356C8);
  static const accentLight = Color(0xFF4A7CEB);
  static const headerTop   = Color(0xFF0F2460);
  static const headerMid   = Color(0xFF1A3A8F);
  static const headerBot   = Color(0xFF2356C8);
  static const textDark    = Color(0xFF1A237E);
  static const textMid     = Color(0xFF455A8A);
  static const textGrey    = Color(0xFF8A9BC0);
  static const successGreen = Color(0xFF2E7D32);
  static const successBg    = Color(0xFFE0F5E5);
  static const warnOrange   = Color(0xFFD97706);
  static const warnBg       = Color(0xFFFFF3E0);
  // Warna badge tipe kartu (baru): quiz = ungu, latihan = biru accent
  static const quizBadge    = Color(0xFF7C3AED);
}

// ─────────────────────────────────────────────
//  MAPPING ICON & WARNA DARI FIRESTORE
//  Guru cukup simpan 'iconName' & 'colorHex' saat upload latihan,
//  lalu di sini kita ubah jadi IconData & Color asli Flutter.
// ─────────────────────────────────────────────
IconData _iconFromName(String? name) {
  const map = <String, IconData>{
    'calculate': Icons.calculate_rounded,
    'book': Icons.menu_book_rounded,
    'science': Icons.science_rounded,
    'history': Icons.history_edu_rounded,
    'network': Icons.lan_rounded,
    'internet': Icons.wifi_rounded,
    'hardware': Icons.dns_rounded,
    'code': Icons.code_rounded,
    'quiz': Icons.quiz_rounded,
  };
  return map[name] ?? Icons.quiz_rounded;
}

Color _colorFromHex(String? hex) {
  if (hex == null || hex.isEmpty) return _C.accent;
  var cleaned = hex.replaceAll('#', '');
  if (cleaned.length == 6) cleaned = 'FF$cleaned';
  final value = int.tryParse(cleaned, radix: 16);
  if (value == null) return _C.accent;
  return Color(value);
}

Color _bgColorFromHex(String? hex) {
  final base = _colorFromHex(hex);
  return Color.lerp(base, Colors.white, 0.85) ?? base;
}

// ─────────────────────────────────────────────
//  NEUMORPHISM HELPER
// ─────────────────────────────────────────────
class _NeumorphBox extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final bool isPressed;
  final double blurRadius;
  final double distance;

  const _NeumorphBox({
    required this.child,
    this.borderRadius = 20,
    this.padding,
    this.isPressed = false,
    this.blurRadius = 18,
    this.distance = 7,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      padding: padding,
      decoration: BoxDecoration(
        color: _C.bgBase,
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: isPressed
            ? [
                BoxShadow(
                  color: _C.shadowDark.withOpacity(0.6),
                  blurRadius: blurRadius * 0.5,
                  offset: Offset(distance * 0.5, distance * 0.5),
                ),
                BoxShadow(
                  color: _C.shadowLight,
                  blurRadius: blurRadius * 0.5,
                  offset: Offset(-distance * 0.5, -distance * 0.5),
                ),
              ]
            : [
                BoxShadow(
                  color: _C.shadowDark.withOpacity(0.7),
                  blurRadius: blurRadius,
                  offset: Offset(distance, distance),
                ),
                BoxShadow(
                  color: _C.shadowLight,
                  blurRadius: blurRadius,
                  offset: Offset(-distance, -distance),
                ),
              ],
      ),
      child: child,
    );
  }
}

// ─────────────────────────────────────────────
//  NODE 3D MODEL (untuk animasi header)
// ─────────────────────────────────────────────
class _Node3D {
  final double x;
  final double y;
  final double z;
  final double pulseOffset;
  final double size;

  const _Node3D(this.x, this.y, this.z, this.pulseOffset, this.size);
}

// ─────────────────────────────────────────────
//  ICON DATA MODEL (untuk animasi ikon pendidikan)
// ─────────────────────────────────────────────
class _IconData {
  final String type; // 'book' | 'pencil' | 'star' | 'cap'
  final double x, y, size, angle, phase;
  const _IconData(this.type, this.x, this.y, this.size, this.angle, this.phase);
}

// ─────────────────────────────────────────────
//  HEADER PAINTER (Ikon Pendidikan Mengambang)
// ─────────────────────────────────────────────
class _HeaderPainter extends CustomPainter {
  final double anim;
  _HeaderPainter(this.anim);

  static const _icons = [
    _IconData('book',   0.79, 0.25, 18, -0.2, 0.0),
    _IconData('star',   0.90, 0.50, 10,  0.4, 0.7),
    _IconData('pencil', 0.85, 0.75, 16,  0.6, 1.4),
    _IconData('book',   0.94, 0.28, 12,  0.3, 2.1),
    _IconData('star',   0.82, 0.58,  8, -0.5, 2.8),
    _IconData('pencil', 0.93, 0.85, 11, -0.3, 3.5),
    _IconData('cap',    0.96, 0.43, 15, -0.1, 4.2),
    _IconData('star',   0.87, 0.20, 13,  0.1, 4.9),
    _IconData('book',   0.75, 0.82,  9,  0.7, 5.6),
    _IconData('star',   0.76, 0.40,  7,  0.9, 6.3),
  ];

  static const _nodes = [
    _Node3D(0.72, 0.22, 0.9,  0.0, 5.5),
    _Node3D(0.88, 0.52, 0.6,  0.3, 4.0),
    _Node3D(0.82, 0.80, 0.75, 0.6, 5.0),
    _Node3D(0.60, 0.65, 0.5,  0.9, 3.5),
    _Node3D(0.65, 0.38, 0.8,  1.2, 4.5),
    _Node3D(0.78, 0.10, 0.4,  1.5, 3.0),
    _Node3D(0.95, 0.30, 0.65, 1.8, 3.8),
    _Node3D(0.55, 0.85, 0.55, 2.1, 3.2),
  ];

  double _p(double z) => 0.55 + z * 0.45;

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

    // ── Node network ──────────────────────────────────
    final List<Offset> positions = [];
    for (final n in _nodes) {
      final p = _p(n.z);
      positions.add(Offset(
        w * n.x + math.sin(t + n.pulseOffset * 1.3) * 6 * p,
        h * n.y + math.cos(t * 0.8 + n.pulseOffset) * 5 * p,
      ));
    }

    for (int i = 0; i < _nodes.length; i++) {
      for (int j = i + 1; j < _nodes.length; j++) {
        final dist = (positions[i] - positions[j]).distance;
        if (dist > w * 0.45) continue;
        final zAvg = (_nodes[i].z + _nodes[j].z) / 2.0;
        final pulse = 0.5 + 0.5 * math.sin(t + _nodes[i].pulseOffset + _nodes[j].pulseOffset);
        final opacity = ((1.0 - dist / (w * 0.45)) * zAvg * (0.06 + pulse * 0.09)).clamp(0.0, 1.0);
        canvas.drawLine(
          positions[i],
          positions[j],
          Paint()
            ..color = Colors.white.withOpacity(opacity)
            ..strokeWidth = 0.8 + zAvg * 0.7
            ..style = PaintingStyle.stroke,
        );

        // Travelling dot on edge
        if (zAvg > 0.55) {
          final travel = (anim + _nodes[i].pulseOffset * 0.2) % 1.0;
          final dotPos = Offset(
            positions[i].dx + (positions[j].dx - positions[i].dx) * travel,
            positions[i].dy + (positions[j].dy - positions[i].dy) * travel,
          );
          canvas.drawCircle(
            dotPos,
            1.8,
            Paint()
              ..color = const Color(0xFF6B9EFF)
                  .withOpacity((0.55 * zAvg * pulse).clamp(0.0, 1.0))
              ..style = PaintingStyle.fill,
          );
        }
      }
    }

    // Node dots
    for (int i = 0; i < _nodes.length; i++) {
      final n = _nodes[i];
      final p = _p(n.z);
      final pos = positions[i];
      final pulse = 0.75 + 0.25 * math.sin(t + n.pulseOffset);
      final r = n.size * p * pulse;
      if (n.z > 0.6) {
        canvas.drawCircle(
          pos,
          r * 2.8,
          Paint()
            ..color = const Color(0xFF4A7CEB)
                .withOpacity((0.12 * n.z * pulse).clamp(0.0, 1.0))
            ..style = PaintingStyle.fill,
        );
      }
      canvas.drawCircle(
        pos,
        r * 1.9,
        Paint()
          ..color = Colors.white.withOpacity((0.15 * p * pulse).clamp(0.0, 1.0))
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8,
      );
      canvas.drawCircle(
        pos,
        r,
        Paint()
          ..color = Colors.white
              .withOpacity(((0.18 + 0.20 * n.z) * pulse).clamp(0.0, 1.0))
          ..style = PaintingStyle.fill,
      );
      // Specular highlight
      canvas.drawCircle(
        Offset(pos.dx - r * 0.22, pos.dy - r * 0.22),
        r * 0.38,
        Paint()
          ..color = Colors.white
              .withOpacity((0.55 * n.z * pulse).clamp(0.0, 1.0))
          ..style = PaintingStyle.fill,
      );
    }

    // ── Floating education icons ───────────────────────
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
        case 'book':
          _drawBook(canvas, ic.size, opacity);
          break;
        case 'pencil':
          _drawPencil(canvas, ic.size, opacity);
          break;
        case 'cap':
          _drawCap(canvas, ic.size, opacity);
          break;
        default:
          _drawStar(canvas, ic.size, opacity);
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

  // ── Icon drawing helpers ───────────────────────────

  void _drawBook(Canvas canvas, double size, double opacity) {
    final bw = size * 1.2;
    final bh = size * 1.5;
    final fill = Paint()
      ..color = Colors.white.withOpacity(0.12 * opacity)
      ..style = PaintingStyle.fill;
    final stroke = Paint()
      ..color = Colors.white.withOpacity(0.9 * opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final rrect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: bw, height: bh),
      const Radius.circular(2),
    );
    canvas.drawRRect(rrect, fill);
    canvas.drawRRect(rrect, stroke);
    // Spine
    canvas.drawLine(
      Offset(-bw / 2 + bw * 0.18, -bh / 2 + 2),
      Offset(-bw / 2 + bw * 0.18, bh / 2 - 2),
      stroke,
    );
    // Page lines
    final linePaint = Paint()
      ..color = Colors.white.withOpacity(0.45 * opacity)
      ..strokeWidth = 0.8;
    for (int li = 0; li < 3; li++) {
      final ly = -bh / 2 + bh * (0.3 + li * 0.2);
      canvas.drawLine(
        Offset(-bw / 2 + bw * 0.28, ly),
        Offset(bw / 2 - 2, ly),
        linePaint,
      );
    }
  }

  void _drawPencil(Canvas canvas, double size, double opacity) {
    final len = size * 2.5;
    final bw = size * 0.45;
    final bodyLen = len * 0.75;
    final fill = Paint()
      ..color = Colors.white.withOpacity(0.15 * opacity)
      ..style = PaintingStyle.fill;
    final stroke = Paint()
      ..color = Colors.white.withOpacity(0.9 * opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    // Body
    final bodyRect = Rect.fromLTWH(-bw / 2, -len / 2, bw, bodyLen);
    canvas.drawRect(bodyRect, fill);
    canvas.drawRect(bodyRect, stroke);
    // Tip
    final tip = Path()
      ..moveTo(-bw / 2, -len / 2 + bodyLen)
      ..lineTo(bw / 2, -len / 2 + bodyLen)
      ..lineTo(0, len / 2)
      ..close();
    canvas.drawPath(tip, fill);
    canvas.drawPath(tip, stroke);
    // Eraser
    final eraserRect =
        Rect.fromLTWH(-bw / 2, len / 2 - size * 0.4, bw, size * 0.4);
    canvas.drawRect(
      eraserRect,
      Paint()
        ..color = const Color(0xFFFFB4B4).withOpacity(0.5 * opacity)
        ..style = PaintingStyle.fill,
    );
    canvas.drawRect(eraserRect, stroke);
  }

  void _drawStar(Canvas canvas, double size, double opacity) {
    final fill = Paint()
      ..color = Colors.white.withOpacity(opacity)
      ..style = PaintingStyle.fill;
    final path = Path();
    for (int i = 0; i < 5; i++) {
      final outer = -math.pi / 2 + i * 4 * math.pi / 5;
      final inner = outer + 2 * math.pi / 5;
      if (i == 0) {
        path.moveTo(size * math.cos(outer), size * math.sin(outer));
      } else {
        path.lineTo(size * math.cos(outer), size * math.sin(outer));
      }
      path.lineTo(
          size * 0.4 * math.cos(inner), size * 0.4 * math.sin(inner));
    }
    path.close();
    canvas.drawPath(path, fill);
  }

  void _drawCap(Canvas canvas, double size, double opacity) {
    final stroke = Paint()
      ..color = Colors.white.withOpacity(0.9 * opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final fill = Paint()
      ..color = Colors.white.withOpacity(0.12 * opacity)
      ..style = PaintingStyle.fill;
    // Board (ellipse)
    final boardRect = Rect.fromCenter(
        center: Offset.zero, width: size * 2.6, height: size * 0.7);
    canvas.drawOval(boardRect, fill);
    canvas.drawOval(boardRect, stroke);
    // Top pyramid
    final top = Path()
      ..moveTo(-size * 1.3, 0)
      ..lineTo(0, -size * 0.9)
      ..lineTo(size * 1.3, 0)
      ..close();
    canvas.drawPath(top, fill);
    canvas.drawPath(top, stroke);
    // Tassel
    canvas.drawLine(
        Offset(size * 0.3, -size * 0.1), Offset(size * 0.3, size * 0.6), stroke);
    canvas.drawCircle(Offset(size * 0.3, size * 0.6), size * 0.18, stroke);
  }

  @override
  bool shouldRepaint(_HeaderPainter old) => old.anim != anim;
}

// ─────────────────────────────────────────────
//  ANIMASI MASUK KARTU BERDASARKAN KEY
// ─────────────────────────────────────────────
class _CardEntrance extends StatefulWidget {
  final Widget child;
  final int index;
  const _CardEntrance({required super.key, required this.child, required this.index});

  @override
  State<_CardEntrance> createState() => _CardEntranceState();
}

class _CardEntranceState extends State<_CardEntrance> {
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: 60 + widget.index * 70), () {
      if (mounted) setState(() => _visible = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSlide(
      offset: _visible ? Offset.zero : const Offset(0, 0.22),
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutBack,
      child: AnimatedOpacity(
        opacity: _visible ? 1 : 0,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  MAIN WIDGET — SiswaPage (Dashboard Latihan & Quiz Siswa)
//  Sekarang dipisah jadi 2 TAB (Latihan / Quiz) memakai TabController,
//  mengikuti pola yang sama seperti NilaiSiswaPage.
// ─────────────────────────────────────────────
class SiswaPage extends StatefulWidget {
  const SiswaPage({super.key});

  @override
  State<SiswaPage> createState() => _SiswaPageState();
}

class _SiswaPageState extends State<SiswaPage> with TickerProviderStateMixin {
  late AnimationController _headerAnim;
  late AnimationController _pulseCtrl;
  late TabController _tabController;
  final Map<String, bool> _cardPressed = {};

  // ─── Stream Firestore ──────────────────────────────────────────
  late final Stream<QuerySnapshot> _latihanStream;
  late final Stream<QuerySnapshot> _quizStream;
  late final Stream<QuerySnapshot> _hasilStream;
  late final Stream<QuerySnapshot> _hasilQuizStream;

  // Cache hasil hitung jumlah soal per latihan (dari sub-collection 'soal')
  final Map<String, Future<AggregateQuerySnapshot>> _soalCountFutures = {};

  Future<AggregateQuerySnapshot> _getSoalCountFuture(String latihanId) {
    return _soalCountFutures.putIfAbsent(
      latihanId,
      () => FirebaseFirestore.instance
          .collection('latihan')
          .doc(latihanId)
          .collection('soal')
          .count()
          .get(),
    );
  }

  @override
  void initState() {
    super.initState();

    // Tab 0 = Latihan, Tab 1 = Quiz.
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) setState(() {});
    });

    _headerAnim = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat();

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _latihanStream = FirebaseFirestore.instance
        .collection('latihan')
        .orderBy('createdAt', descending: true)
        .snapshots();

    _quizStream = FirebaseFirestore.instance
        .collection('quiz')
        .orderBy('dibuatPada', descending: true)
        .snapshots();

    final uid = FirebaseAuth.instance.currentUser?.uid;
    _hasilStream = (uid == null)
        ? const Stream<QuerySnapshot>.empty()
        : FirebaseFirestore.instance
            .collection('hasil_latihan')
            .where('siswaId', isEqualTo: uid)
            .snapshots();

    _hasilQuizStream = (uid == null)
        ? const Stream<QuerySnapshot>.empty()
        : FirebaseFirestore.instance
            .collection('hasil_quiz')
            .where('siswaId', isEqualTo: uid)
            .snapshots();
  }

  @override
  void dispose() {
    _headerAnim.dispose();
    _pulseCtrl.dispose();
    _tabController.dispose();
    super.dispose();
  }

  // ─── Helpers ──────────────────────────────────────────────────
  // ignore: unused_element
  Future<void> _logout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: _C.bgBase,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Keluar Akun',
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: _C.textDark)),
              const SizedBox(height: 8),
              Text('Yakin ingin keluar dari akun ini?',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(color: _C.textGrey, fontSize: 12.5)),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        backgroundColor: _C.bgBase,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text('Batal',
                          style: GoogleFonts.poppins(
                              color: _C.textMid, fontWeight: FontWeight.w600)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _C.accent,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () => Navigator.pop(ctx, true),
                      child: Text('Keluar',
                          style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (confirm == true) {
      await FirebaseAuth.instance.signOut();
      if (context.mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const LoginPage()),
        );
      }
    }
  }

  // Jumlah item (dalam SATU daftar — latihan saja atau quiz saja) yang
  // statusnya sudah 'selesai'.
  int _totalSelesai(List<Map<String, dynamic>> daftar) =>
      daftar.where((l) => l['status'] == 'selesai').length;

  // Rata-rata nilai dalam SATU daftar (latihan saja atau quiz saja).
  double _rataRata(List<Map<String, dynamic>> daftar) {
    final nilaiList = daftar
        .where((l) => l['nilai'] != null)
        .map((l) => l['nilai'] as int)
        .toList();
    if (nilaiList.isEmpty) return 0;
    return nilaiList.reduce((a, b) => a + b) / nilaiList.length;
  }

  // Gabungan (dipakai khusus untuk progress bar total di header).
  int _totalSelesaiGabungan(
    List<Map<String, dynamic>> daftarLatihan,
    List<Map<String, dynamic>> daftarQuiz,
  ) =>
      _totalSelesai(daftarLatihan) + _totalSelesai(daftarQuiz);

  String _initials(String? displayName, String? email) {
    final name = displayName ?? email ?? '?';
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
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

  void _mulaiLatihan(Map<String, dynamic> latihan) {
    if (latihan['status'] == 'selesai') {
      _showHasilDialog(latihan);
      return;
    }
    _showMulaiDialog(latihan);
  }

  void _mulaiQuiz(Map<String, dynamic> quiz) {
    if (quiz['status'] == 'selesai') {
      _showHasilDialog(quiz);
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => KerjakanQuizPage(quizId: quiz['id'] as String),
      ),
    );
  }

  void _showHasilDialog(Map<String, dynamic> latihan) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'hasil',
      barrierColor: Colors.black.withOpacity(0.45),
      transitionDuration: const Duration(milliseconds: 280),
      pageBuilder: (ctx, _, __) => const SizedBox.shrink(),
      transitionBuilder: (ctx, animation, _, __) {
        final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutBack);
        return Transform.scale(
          scale: curved.value.clamp(0.0, 1.2),
          child: Opacity(
            opacity: animation.value.clamp(0.0, 1.0),
            child: Dialog(
              backgroundColor: _C.bgBase,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: 1),
                      duration: const Duration(milliseconds: 600),
                      curve: Curves.elasticOut,
                      builder: (context, value, child) => Transform.scale(
                        scale: value,
                        child: child,
                      ),
                      child: Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: _C.successBg,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: _C.shadowDark.withOpacity(0.5),
                              blurRadius: 8,
                              offset: const Offset(3, 3),
                            ),
                            const BoxShadow(
                              color: _C.shadowLight,
                              blurRadius: 8,
                              offset: Offset(-3, -3),
                            ),
                          ],
                        ),
                        child: const Icon(Icons.verified_rounded,
                            color: _C.successGreen, size: 32),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(latihan['judul'],
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                            color: _C.textDark)),
                    const SizedBox(height: 20),
                    Text('Nilai Akhir',
                        style: GoogleFonts.poppins(color: _C.textGrey, fontSize: 11.5)),
                    const SizedBox(height: 6),
                    TweenAnimationBuilder<int>(
                      tween: IntTween(begin: 0, end: latihan['nilai'] as int),
                      duration: const Duration(milliseconds: 900),
                      curve: Curves.easeOutCubic,
                      builder: (context, value, _) => Text('$value',
                          style: GoogleFonts.poppins(
                              fontSize: 46,
                              fontWeight: FontWeight.w700,
                              color: _C.accent,
                              height: 1)),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                      decoration: BoxDecoration(
                        color: _C.successBg,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text('Selesai Dikerjakan',
                          style: GoogleFonts.poppins(
                              color: _C.successGreen,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600)),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _C.accent,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () => Navigator.pop(ctx),
                        child: Text('Tutup',
                            style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _showMulaiDialog(Map<String, dynamic> latihan) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'mulai',
      barrierColor: Colors.black.withOpacity(0.45),
      transitionDuration: const Duration(milliseconds: 280),
      pageBuilder: (ctx, _, __) => const SizedBox.shrink(),
      transitionBuilder: (ctx, animation, _, __) {
        final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
        return Opacity(
          opacity: animation.value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, (1 - curved.value) * 30),
            child: Dialog(
              backgroundColor: _C.bgBase,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
              child: Padding(
                padding: const EdgeInsets.all(26),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: latihan['colorBg'] as Color,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(latihan['icon'] as IconData,
                              color: latihan['colorSwatch'] as Color, size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(latihan['judul'],
                              style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                  color: _C.textDark)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Divider(color: _C.shadowDark.withOpacity(0.5), height: 1),
                    const SizedBox(height: 20),
                    FutureBuilder<AggregateQuerySnapshot>(
                      future: _getSoalCountFuture(latihan['id'] as String),
                      builder: (context, snap) {
                        final jumlahSoal = snap.data?.count ?? 0;
                        return _dialogInfoRow(
                          Icons.help_outline_rounded,
                          'Jumlah Soal',
                          '$jumlahSoal soal',
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: _C.warnBg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: _C.warnOrange.withOpacity(0.3)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.info_outline_rounded,
                              color: _C.warnOrange, size: 16),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Latihan hanya bisa dikerjakan satu kali.',
                              style: GoogleFonts.poppins(
                                  color: _C.warnOrange, fontSize: 11.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: TextButton(
                            style: TextButton.styleFrom(
                              backgroundColor: _C.bgBase,
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                            ),
                            onPressed: () => Navigator.pop(ctx),
                            child: Text('Batal',
                                style: GoogleFonts.poppins(
                                    color: _C.textMid, fontWeight: FontWeight.w600)),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _C.accent,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                            ),
                            onPressed: () {
                              Navigator.pop(ctx);
                              Navigator.push(
                                context,
                                PageRouteBuilder(
                                  transitionDuration:
                                      const Duration(milliseconds: 350),
                                  pageBuilder: (_, __, ___) => KerjakanLatihanPage(
                                    latihanId: latihan['id'] as String,
                                  ),
                                  transitionsBuilder:
                                      (_, animation, __, child) {
                                    final curved = CurvedAnimation(
                                        parent: animation,
                                        curve: Curves.easeOutCubic);
                                    return FadeTransition(
                                      opacity: curved,
                                      child: SlideTransition(
                                        position: Tween<Offset>(
                                          begin: const Offset(0, 0.06),
                                          end: Offset.zero,
                                        ).animate(curved),
                                        child: child,
                                      ),
                                    );
                                  },
                                ),
                              );
                            },
                            child: Text('Mulai Latihan',
                                style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _dialogInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: _C.textGrey),
        const SizedBox(width: 8),
        Text('$label  ',
            style: GoogleFonts.poppins(color: _C.textGrey, fontSize: 12.5)),
        const Spacer(),
        Text(value,
            style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                fontSize: 12.5,
                color: _C.textDark)),
      ],
    );
  }

  // ─── Build ────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ));

    final user = FirebaseAuth.instance.currentUser;
    final initials = _initials(user?.displayName, user?.email);

    return Scaffold(
      backgroundColor: _C.bgBase,
      body: StreamBuilder<QuerySnapshot>(
        stream: _hasilStream,
        builder: (context, hasilSnap) {
          final Map<String, Map<String, dynamic>> hasilMap = {};
          if (hasilSnap.hasData) {
            for (final doc in hasilSnap.data!.docs) {
              final data = doc.data() as Map<String, dynamic>;
              final latihanId = data['latihanId'] as String?;
              if (latihanId != null) hasilMap[latihanId] = data;
            }
          }

          return StreamBuilder<QuerySnapshot>(
            stream: _hasilQuizStream,
            builder: (context, hasilQuizSnap) {
              final Map<String, Map<String, dynamic>> hasilQuizMap = {};
              if (hasilQuizSnap.hasData) {
                for (final doc in hasilQuizSnap.data!.docs) {
                  final data = doc.data() as Map<String, dynamic>;
                  final quizId = data['quizId'] as String?;
                  if (quizId != null) hasilQuizMap[quizId] = data;
                }
              }

              return StreamBuilder<QuerySnapshot>(
                stream: _latihanStream,
                builder: (context, latihanSnap) {
                  return StreamBuilder<QuerySnapshot>(
                    stream: _quizStream,
                    builder: (context, quizSnap) {
                      if (latihanSnap.hasError) {
                        return Column(
                          children: [
                            _buildHeader(user, initials, const [], const []),
                            Expanded(
                              child: Center(
                                child: Text('Gagal memuat latihan.\n${latihanSnap.error}',
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.poppins(color: _C.textGrey)),
                              ),
                            ),
                          ],
                        );
                      }

                      if (!latihanSnap.hasData || !quizSnap.hasData) {
                        return Column(
                          children: [
                            _buildHeader(user, initials, const [], const []),
                            const Expanded(
                              child: Center(child: CircularProgressIndicator(color: _C.accent)),
                            ),
                          ],
                        );
                      }

                      final daftarLatihan = latihanSnap.data!.docs.map((doc) {
                        final data = doc.data() as Map<String, dynamic>;
                        final hasil = hasilMap[doc.id];
                        final colorHex = data['colorHex'] as String?;
                        return {
                          'id': doc.id,
                          'judul': data['judul'] ?? 'Tanpa Judul',
                          'jumlahSoal': data['jumlahSoal'] ?? 0,
                          'status': hasil != null ? 'selesai' : 'belum',
                          'nilai': hasil != null ? (hasil['skor'] as num).round() : null,
                          'icon': _iconFromName(data['iconName'] as String?),
                          'colorSwatch': _colorFromHex(colorHex),
                          'colorBg': _bgColorFromHex(colorHex),
                        };
                      }).toList();

                      final daftarQuiz = quizSnap.data!.docs.map((doc) {
                        final data = doc.data() as Map<String, dynamic>;
                        final hasil = hasilQuizMap[doc.id];
                        return {
                          'id': doc.id,
                          'judul': data['judul'] ?? 'Quiz',
                          'deskripsi': (data['deskripsi'] ?? '').toString().isNotEmpty
                              ? data['deskripsi']
                              : 'Uji pemahamanmu',
                          'jumlahSoal': data['jumlahSoal'] ?? 0,
                          'durasiMenit': data['durasiMenit'] ?? 0,
                          'status': hasil != null ? 'selesai' : 'belum',
                          'nilai': hasil != null ? (hasil['skor'] as num).round() : null,
                          'icon': Icons.quiz_rounded,
                          'colorSwatch': _C.accent,
                          'colorBg': const Color(0xFFDDE8FB),
                        };
                      }).toList();

                      // ── Konten sekarang dipecah jadi 2 TAB (Latihan / Quiz)
                      // memakai TabBarView, bukan satu grid gabungan lagi. ──
                      return Column(
                        children: [
                          _buildHeader(user, initials, daftarLatihan, daftarQuiz),
                          Expanded(
                            child: TabBarView(
                              controller: _tabController,
                              children: [
                                _buildTabBody(daftarLatihan, isQuiz: false),
                                _buildTabBody(daftarQuiz, isQuiz: true),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  // ── Isi satu tab (Latihan ATAU Quiz) ─────────────────────────────
  Widget _buildTabBody(List<Map<String, dynamic>> daftar, {required bool isQuiz}) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStatsRow(daftar, isQuiz: isQuiz),
          const SizedBox(height: 22),
          if (daftar.isEmpty)
            _buildEmptyState(isQuiz: isQuiz)
          else ...[
            _buildSectionLabel(daftar.length, isQuiz: isQuiz),
            const SizedBox(height: 14),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 0.78,
              ),
              itemCount: daftar.length,
              itemBuilder: (context, i) {
                final item = daftar[i];
                final key = isQuiz ? 'quiz_${item['id']}' : item['id'] as String;
                return _CardEntrance(
                  key: ValueKey(key),
                  index: i,
                  child: isQuiz ? _buildQuizCard(item) : _buildLatihanCard(item, i),
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEmptyState({required bool isQuiz}) {
    final label = isQuiz ? 'quiz' : 'latihan';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.inbox_rounded, size: 56, color: _C.textGrey.withOpacity(0.6)),
          const SizedBox(height: 14),
          Text('Belum ada $label',
              style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w700, fontSize: 15, color: _C.textDark)),
          const SizedBox(height: 6),
          Text(
              '${isQuiz ? 'Quiz' : 'Latihan'} yang diupload guru akan muncul di sini secara otomatis.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(color: _C.textGrey, fontSize: 12)),
        ],
      ),
    );
  }

  // ── Header ─────────────────────────────────────────────────────
  Widget _buildHeader(User? user, String initials,
      List<Map<String, dynamic>> daftarLatihan, List<Map<String, dynamic>> daftarQuiz) {
    // Progress header tetap menggabungkan Latihan + Quiz supaya siswa
    // tetap lihat progres belajarnya secara keseluruhan, walau daftarnya
    // sekarang ditampilkan terpisah lewat tab di bawah.
    final totalItem = daftarLatihan.length + daftarQuiz.length;
    final totalSelesai = _totalSelesaiGabungan(daftarLatihan, daftarQuiz);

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
              padding: const EdgeInsets.fromLTRB(22, 14, 22, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.14),
                          border: Border.all(
                              color: Colors.white.withOpacity(0.25), width: 2),
                        ),
                        child: Center(
                          child: Text(initials,
                              style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontSize: 19,
                                  fontWeight: FontWeight.w700)),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Selamat datang,',
                                style: GoogleFonts.poppins(
                                    color: Colors.white.withOpacity(0.65),
                                    fontSize: 11.5)),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.maybePop(context),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(13),
                            color: Colors.white.withOpacity(0.14),
                            border: Border.all(
                                color: Colors.white.withOpacity(0.22), width: 1),
                          ),
                          child: const Icon(Icons.arrow_forward_rounded,
                              color: Colors.white, size: 18),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Dashboard Latihan & Quiz',
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Kerjakan latihan & Quiz untuk mengukur pemahamanmu.',
                    style: GoogleFonts.poppins(
                      color: Colors.white.withOpacity(0.70),
                      fontSize: 11.5,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: Colors.white.withOpacity(0.18)),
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
                              fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Progress Keseluruhan',
                          style: GoogleFonts.poppins(
                              color: Colors.white.withOpacity(0.75),
                              fontSize: 11.5)),
                      Text('$totalSelesai/$totalItem selesai',
                          style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TweenAnimationBuilder<double>(
                    tween: Tween<double>(
                      begin: 0,
                      end: totalItem == 0 ? 0 : totalSelesai / totalItem,
                    ),
                    duration: const Duration(milliseconds: 1100),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) => ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: value,
                        minHeight: 6,
                        backgroundColor: Colors.white.withOpacity(0.18),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                            Color(0xFF6B9EFF)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // ── TabBar pemilih Latihan / Quiz (pola sama seperti
                  // NilaiSiswaPage) — inilah yang memisahkan tampilan
                  // daftar Latihan & Quiz menjadi dua halaman berbeda. ──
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
                      labelStyle:
                          GoogleFonts.poppins(fontSize: 12.5, fontWeight: FontWeight.w700),
                      unselectedLabelStyle:
                          GoogleFonts.poppins(fontSize: 12.5, fontWeight: FontWeight.w600),
                      tabs: [
                        Tab(text: 'Latihan (${daftarLatihan.length})', height: 38),
                        Tab(text: 'Quiz (${daftarQuiz.length})', height: 38),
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

  // ── Stats Row (sekarang per-tab, bukan gabungan) ─────────────────
  Widget _buildStatsRow(List<Map<String, dynamic>> daftar, {required bool isQuiz}) {
    final label = isQuiz ? 'quiz' : 'latihan';
    return Row(
      children: [
        Expanded(
          child: _statCard(
            label: 'Selesai',
            targetValue: _totalSelesai(daftar).toDouble(),
            sub: 'dari ${daftar.length} $label',
            icon: Icons.check_circle_outline_rounded,
            iconColor: _C.successGreen,
            iconBg: _C.successBg,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: _statCard(
            label: 'Rata-rata Nilai',
            targetValue: _rataRata(daftar),
            isDecimal: true,
            sub: 'dari $label yang selesai',
            icon: Icons.bar_chart_rounded,
            iconColor: _C.accent,
            iconBg: const Color(0xFFDDE8FB),
          ),
        ),
      ],
    );
  }

  Widget _statCard({
    required String label,
    required double targetValue,
    required String sub,
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    bool isDecimal = false,
  }) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutBack,
      builder: (context, entrance, child) => Opacity(
        opacity: entrance.clamp(0.0, 1.0),
        child: Transform.scale(scale: 0.85 + 0.15 * entrance, child: child),
      ),
      child: _NeumorphBox(
        borderRadius: 16,
        blurRadius: 12,
        distance: 5,
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
              child: Icon(icon, color: iconColor, size: 19),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: targetValue),
                    duration: const Duration(milliseconds: 900),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) {
                      final text = targetValue == 0
                          ? '—'
                          : (isDecimal
                              ? value.toStringAsFixed(1)
                              : value.toInt().toString());
                      return Text(text,
                          style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w700,
                              fontSize: 18,
                              color: _C.textDark));
                    },
                  ),
                  Text(label,
                      style: GoogleFonts.poppins(
                          color: _C.textGrey, fontSize: 10.5)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Section Label ───────────────────────────────────────────────
  Widget _buildSectionLabel(int totalItem, {required bool isQuiz}) {
    final judul = isQuiz ? 'Daftar Quiz' : 'Daftar Latihan';
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            color: _C.accent,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          judul,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: _C.textDark,
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
          decoration: BoxDecoration(
            color: const Color(0xFFDDE8FB),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text('$totalItem item',
              style: GoogleFonts.poppins(
                  color: _C.accent,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600)),
        ),
      ],
    );
  }

  // ── Badge tipe kartu: membedakan visual Quiz vs Latihan ──
  Widget _buildTypeBadge({required bool isQuiz}) {
    final color = isQuiz ? _C.quizBadge : _C.accent;
    final icon = isQuiz ? Icons.bolt_rounded : Icons.edit_note_rounded;
    final label = isQuiz ? 'QUIZ' : 'LATIHAN';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: color),
          const SizedBox(width: 3),
          Text(
            label,
            style: GoogleFonts.poppins(
              color: color,
              fontSize: 9,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }

  // ── Quiz Card (dinamis dari Firestore, tampilan identik card latihan) ──
  Widget _buildQuizCard(Map<String, dynamic> quiz) {
    final String id = 'quiz_${quiz['id']}';
    final bool pressed = _cardPressed[id] ?? false;
    final bool selesai = quiz['status'] == 'selesai';
    final Color swatch = quiz['colorSwatch'] as Color;
    final Color swatchBg = quiz['colorBg'] as Color;

    return GestureDetector(
      onTapDown: (_) {
        HapticFeedback.lightImpact();
        setState(() => _cardPressed[id] = true);
      },
      onTapUp: (_) {
        setState(() => _cardPressed[id] = false);
        _mulaiQuiz(quiz);
      },
      onTapCancel: () => setState(() => _cardPressed[id] = false),
      child: AnimatedScale(
        scale: pressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: _NeumorphBox(
          borderRadius: 18,
          isPressed: pressed,
          blurRadius: 14,
          distance: 6,
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: swatchBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(quiz['icon'] as IconData, color: swatch, size: 21),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: selesai ? _C.successBg : _C.warnBg,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: selesai
                            ? _C.successGreen.withOpacity(0.3)
                            : _C.warnOrange.withOpacity(0.3),
                      ),
                    ),
                    child: Text(
                      selesai ? 'Selesai' : 'Belum',
                      style: GoogleFonts.poppins(
                        color: selesai ? _C.successGreen : _C.warnOrange,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _buildTypeBadge(isQuiz: true),
              const SizedBox(height: 8),
              Text(quiz['judul'] as String,
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: _C.textDark,
                      height: 1.3),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis),
              const Spacer(),
              Row(
                children: [
                  const Icon(Icons.help_outline_rounded, size: 12, color: _C.textGrey),
                  const SizedBox(width: 4),
                  Text('${quiz['jumlahSoal']} soal',
                      style: GoogleFonts.poppins(
                          color: _C.textGrey, fontSize: 10.5)),
                  const SizedBox(width: 8),
                  const Icon(Icons.timer_outlined, size: 12, color: _C.textGrey),
                  const SizedBox(width: 4),
                  Text('${quiz['durasiMenit']}m',
                      style: GoogleFonts.poppins(
                          color: _C.textGrey, fontSize: 10.5)),
                ],
              ),
              const SizedBox(height: 10),
              if (selesai)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [_C.accentLight, _C.accent],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: _C.accent.withOpacity(0.30),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      'Nilai: ${quiz['nilai']}',
                      style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 11.5),
                    ),
                  ),
                )
              else
                AnimatedBuilder(
                  animation: _pulseCtrl,
                  builder: (context, child) {
                    final glow = 0.15 + _pulseCtrl.value * 0.15;
                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDDE8FB),
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: _C.accent.withOpacity(glow),
                            blurRadius: 10,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          'Mulai →',
                          style: GoogleFonts.poppins(
                              color: _C.accent,
                              fontWeight: FontWeight.w700,
                              fontSize: 11.5),
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Latihan Card ────────────────────────────────────────────────
  Widget _buildLatihanCard(Map<String, dynamic> latihan, int index) {
    final String id = latihan['id'] as String;
    final bool selesai = latihan['status'] == 'selesai';
    final Color swatch = latihan['colorSwatch'] as Color;
    final Color swatchBg = latihan['colorBg'] as Color;
    final bool pressed = _cardPressed[id] ?? false;

    return GestureDetector(
      onTapDown: (_) {
        HapticFeedback.lightImpact();
        setState(() => _cardPressed[id] = true);
      },
      onTapUp: (_) {
        setState(() => _cardPressed[id] = false);
        _mulaiLatihan(latihan);
      },
      onTapCancel: () => setState(() => _cardPressed[id] = false),
      child: AnimatedScale(
        scale: pressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: _NeumorphBox(
          borderRadius: 18,
          isPressed: pressed,
          blurRadius: 14,
          distance: 6,
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: swatchBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(latihan['icon'] as IconData,
                        color: swatch, size: 21),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: selesai ? _C.successBg : _C.warnBg,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: selesai
                            ? _C.successGreen.withOpacity(0.3)
                            : _C.warnOrange.withOpacity(0.3),
                      ),
                    ),
                    child: Text(
                      selesai ? 'Selesai' : 'Belum',
                      style: GoogleFonts.poppins(
                        color: selesai ? _C.successGreen : _C.warnOrange,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _buildTypeBadge(isQuiz: false),
              const SizedBox(height: 8),
              Text(latihan['judul'],
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: _C.textDark,
                      height: 1.3),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis),
              const Spacer(),
              FutureBuilder<AggregateQuerySnapshot>(
                future: _getSoalCountFuture(id),
                builder: (context, snap) {
                  final jumlahSoal = snap.data?.count ?? 0;
                  return Row(
                    children: [
                      const Icon(Icons.quiz_outlined, size: 12, color: _C.textGrey),
                      const SizedBox(width: 4),
                      Text('$jumlahSoal soal',
                          style: GoogleFonts.poppins(
                              color: _C.textGrey, fontSize: 10.5)),
                    ],
                  );
                },
              ),
              const SizedBox(height: 10),
              if (selesai)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [_C.accentLight, _C.accent],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: _C.accent.withOpacity(0.30),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      'Nilai: ${latihan['nilai']}',
                      style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 11.5),
                    ),
                  ),
                )
              else
                AnimatedBuilder(
                  animation: _pulseCtrl,
                  builder: (context, child) {
                    final glow = 0.15 + _pulseCtrl.value * 0.15;
                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDDE8FB),
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: _C.accent.withOpacity(glow),
                            blurRadius: 10,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          'Kerjakan →',
                          style: GoogleFonts.poppins(
                              color: _C.accent,
                              fontWeight: FontWeight.w700,
                              fontSize: 11.5),
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}