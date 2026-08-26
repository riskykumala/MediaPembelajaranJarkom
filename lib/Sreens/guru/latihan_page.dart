import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:project_mp/Sreens/buat_latihan.dart';
import 'package:project_mp/Sreens/kelola_soal.dart';

// ─────────────────────────────────────────────
//  KONSTANTA WARNA
// ─────────────────────────────────────────────
class _C {
  static const bgBase      = Color(0xFFE8EDF5);
  static const shadowDark  = Color(0xFFC8D0E0);
  static const shadowLight = Color(0xFFFFFFFF);
  static const accent      = Color(0xFF2356C8);
  static const headerTop   = Color(0xFF0F2460);
  static const headerMid   = Color(0xFF1A3A8F);
  static const headerBot   = Color(0xFF2356C8);
  static const textDark    = Color(0xFF1A237E);
  static const textGrey    = Color(0xFF8A9BC0);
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
//  NODE 3D MODEL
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
//  MAIN WIDGET — GuruLatihanPage (Dashboard Latihan & Soal)
// ─────────────────────────────────────────────
class GuruLatihanPage extends StatefulWidget {
  const GuruLatihanPage({super.key});

  @override
  State<GuruLatihanPage> createState() => _GuruLatihanPageState();
}

class _GuruLatihanPageState extends State<GuruLatihanPage>
    with TickerProviderStateMixin {
  late AnimationController _headerAnim;
  late List<AnimationController> _cardCtrls;
  late List<Animation<Offset>> _cardSlides;
  late List<Animation<double>> _cardFades;
  final List<bool> _cardPressed = [];

  // ─── Data Menu ──────────────────────────────────────────────
  late final List<_MenuData> _menus = [
    const _MenuData(
      icon: Icons.edit_note_rounded,
      label: 'Buat Latihan',
      sub: 'Buat soal baru untuk siswa',
      swatch: _C.accent,
      swatchBg: Color(0xFFDDE8FB),
      page: BuatLatihanPage(),
    ),
    const _MenuData(
      icon: Icons.format_list_bulleted_rounded,
      label: 'Kelola Soal',
      sub: 'Edit & atur bank soal',
      swatch: Color(0xFF0D7377),
      swatchBg: Color(0xFFDDF5F0),
      page: KelolaSoalPage(),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _cardPressed.addAll(List.filled(_menus.length, false));

    _headerAnim = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat();

    _cardCtrls = List.generate(
      _menus.length,
      (_) => AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 450),
      ),
    );
    _cardSlides = _cardCtrls
        .map((c) =>
            Tween<Offset>(begin: const Offset(0, 0.22), end: Offset.zero)
                .animate(CurvedAnimation(parent: c, curve: Curves.easeOutBack)))
        .toList();
    _cardFades = _cardCtrls
        .map((c) => CurvedAnimation(parent: c, curve: Curves.easeOut))
        .toList();

    _startCardAnimations();
  }

  void _startCardAnimations() async {
    for (int i = 0; i < _cardCtrls.length; i++) {
      await Future.delayed(Duration(milliseconds: 60 + i * 70));
      if (mounted) _cardCtrls[i].forward();
    }
  }

  @override
  void dispose() {
    _headerAnim.dispose();
    for (final c in _cardCtrls) {
      c.dispose();
    }
    super.dispose();
  }

  // ─── Helpers ──────────────────────────────────────────────────
  String _getGreetingName(User? user) {
    if (user?.displayName != null && user!.displayName!.isNotEmpty) {
      return user.displayName!;
    }
    if (user?.email != null) {
      final localPart = user!.email!.split('@').first;
      return localPart[0].toUpperCase() + localPart.substring(1);
    }
    return 'Guru';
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

  // ─── Build ────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ));

    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: _C.bgBase,
      body: Column(
        children: [
          _buildHeader(user),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionLabel(),
                  const SizedBox(height: 14),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 0.92,
                    ),
                    itemCount: _menus.length,
                    itemBuilder: (context, i) {
                      return SlideTransition(
                        position: _cardSlides[i],
                        child: FadeTransition(
                          opacity: _cardFades[i],
                          child: _buildMenuCard(_menus[i], i),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Header ─────────────────────────────────────────────────────
  Widget _buildHeader(User? user) {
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
              padding: const EdgeInsets.fromLTRB(22, 14, 22, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Selamat datang,',
                                style: GoogleFonts.poppins(
                                    color: Colors.white.withOpacity(0.65),
                                    fontSize: 11.5)),
                            Text(
                              _getGreetingName(user),
                              style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 17),
                              overflow: TextOverflow.ellipsis,
                            ),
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
                    'Dashboard Latihan & Soal',
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Buat latihan baru dan kelola bank soal untuk siswa.',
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
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Section Label ───────────────────────────────────────────────
  Widget _buildSectionLabel() {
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
          'Menu Latihan & Soal',
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: _C.textDark,
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
          decoration: BoxDecoration(
            color: const Color(0xFFDDE8FB),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text('${_menus.length} menu',
              style: GoogleFonts.poppins(
                  color: _C.accent,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600)),
        ),
      ],
    );
  }

  // ── Menu Card ────────────────────────────────────────────────────
  Widget _buildMenuCard(_MenuData m, int index) {
    return GestureDetector(
      onTapDown: (_) {
        HapticFeedback.lightImpact();
        setState(() => _cardPressed[index] = true);
      },
      onTapUp: (_) {
        setState(() => _cardPressed[index] = false);
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => m.page),
        );
      },
      onTapCancel: () => setState(() => _cardPressed[index] = false),
      child: _NeumorphBox(
        borderRadius: 18,
        isPressed: _cardPressed[index],
        blurRadius: 14,
        distance: 6,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: m.swatchBg,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(m.icon, color: m.swatch, size: 22),
                ),
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: m.swatchBg,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.arrow_outward_rounded,
                      size: 13, color: m.swatch),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              m.label,
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700,
                fontSize: 13.5,
                color: _C.textDark,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              m.sub,
              style: GoogleFonts.poppins(
                fontSize: 10.8,
                fontWeight: FontWeight.w500,
                color: _C.textGrey,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Data Model ───────────────────────────────────────────────────
class _MenuData {
  final IconData icon;
  final String label;
  final String sub;
  final Color swatch;
  final Color swatchBg;
  final Widget page;

  const _MenuData({
    required this.icon,
    required this.label,
    required this.sub,
    required this.swatch,
    required this.swatchBg,
    required this.page,
  });
}