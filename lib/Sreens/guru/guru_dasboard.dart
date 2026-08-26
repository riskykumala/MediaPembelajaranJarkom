import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:project_mp/Sreens/data_siswa.dart';
import 'package:project_mp/Sreens/guru/latihan_page.dart';
import 'package:project_mp/Sreens/guru/quiz_page.dart';
import 'package:project_mp/Sreens/login.dart';
import 'package:project_mp/Sreens/nilai_siswa.dart';
import 'package:project_mp/Sreens/profil.dart';
// IMPORT HALAMAN GURU
import 'materi_screen.dart';
import 'video_screen.dart';
// IMPORT HALAMAN PROFIL PENGEMBANG (sama dengan yang dipakai di menu_utama.dart)







// ─────────────────────────────────────────────
//  KONSTANTA WARNA — Neumorphism Blue Modern
// ─────────────────────────────────────────────
class _C {
  static const bgBase      = Color(0xFFE8EDF5);
  static const shadowDark  = Color(0xFFC8D0E0);
  static const shadowLight = Color(0xFFFFFFFF);

  static const accent      = Color(0xFF2356C8);
  static const accentLight = Color(0xFF4A7CEB);
  static const accentGlow  = Color(0xFF6B9EFF);

  static const headerTop   = Color(0xFF0F2460);
  static const headerMid   = Color(0xFF1A3A8F);
  static const headerBot   = Color(0xFF2356C8);

  static const textDark    = Color(0xFF1A237E);
  static const textMid     = Color(0xFF455A8A);
  static const textGrey    = Color(0xFF8A9BC0);

  static const statBlue    = Color(0xFF1565C0);
  static const statGreen   = Color(0xFF2E7D32);
  static const statOrange  = Color(0xFFE65100);
  static const statPurple  = Color(0xFF6A1B9A);
}

// ─────────────────────────────────────────────
//  NEUMORPHISM HELPER
// ─────────────────────────────────────────────
class NeumorphBox extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final bool isPressed;
  final Color? color;
  final double blurRadius;
  final double distance;

  const NeumorphBox({
    super.key,
    required this.child,
    this.borderRadius = 20,
    this.padding,
    this.isPressed = false,
    this.color,
    this.blurRadius = 18,
    this.distance = 7,
  });

  @override
  Widget build(BuildContext context) {
    final base = color ?? _C.bgBase;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      padding: padding,
      decoration: BoxDecoration(
        color: base,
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
//  NEUMORPHISM INNER (concave / inset)
// ─────────────────────────────────────────────
class NeumorphInner extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;

  const NeumorphInner({
    super.key,
    required this.child,
    this.borderRadius = 16,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: _C.bgBase,
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: _C.shadowDark.withOpacity(0.5),
            blurRadius: 8,
            offset: const Offset(3, 3),
            spreadRadius: -1,
          ),
          const BoxShadow(
            color: _C.shadowLight,
            blurRadius: 8,
            offset: Offset(-3, -3),
            spreadRadius: -1,
          ),
        ],
      ),
      child: child,
    );
  }
}

// ─────────────────────────────────────────────
//  BANNER PAINTER — Guru Theme
// ─────────────────────────────────────────────
class _GuruBannerPainter extends CustomPainter {
  final double animValue;
  _GuruBannerPainter(this.animValue);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final orbPaint = Paint()..style = PaintingStyle.fill;

    orbPaint.color = Colors.white.withOpacity(0.06);
    canvas.drawCircle(
      Offset(w * 0.82 + math.sin(animValue * math.pi * 2) * 4, h * 0.3),
      h * 0.85,
      orbPaint,
    );

    orbPaint.color = Colors.white.withOpacity(0.09);
    canvas.drawCircle(
      Offset(w * 0.75 + math.cos(animValue * math.pi * 2) * 5, h * 0.7),
      h * 0.55,
      orbPaint,
    );

    orbPaint.color = _C.accentGlow.withOpacity(0.22);
    canvas.drawCircle(
      Offset(
        w * 0.68 + math.sin(animValue * math.pi * 2 + 1) * 3,
        h * 0.35 + math.cos(animValue * math.pi * 2) * 4,
      ),
      h * 0.28,
      orbPaint,
    );

    _drawChalkboard(canvas, Offset(w * 0.79, h * 0.52), h * 0.58, animValue);

    _drawSparkle(canvas, Offset(w * 0.58, h * 0.18), 5,
        Colors.white.withOpacity(0.7), animValue);
    _drawSparkle(canvas, Offset(w * 0.92, h * 0.72), 3.5,
        _C.accentGlow.withOpacity(0.8), animValue + 0.3);
    _drawSparkle(canvas, Offset(w * 0.62, h * 0.78), 4,
        Colors.white.withOpacity(0.5), animValue + 0.6);
  }

  void _drawChalkboard(Canvas c, Offset center, double size, double anim) {
    final float = math.sin(anim * math.pi * 2) * 3;
    final s = size * 0.38;

    // Board body
    final boardPaint = Paint()
      ..color = const Color(0xFF1B5E20).withOpacity(0.85)
      ..style = PaintingStyle.fill;
    final shadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.22)
      ..style = PaintingStyle.fill;

    c.save();
    c.translate(center.dx, center.dy - s * 0.2 + float);

    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: const Offset(3, 3), width: s * 1.6, height: s * 1.1),
        const Radius.circular(6),
      ),
      shadowPaint,
    );

    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: s * 1.6, height: s * 1.1),
        const Radius.circular(6),
      ),
      boardPaint,
    );

    // Frame
    final framePaint = Paint()
      ..color = const Color(0xFF795548)
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.1;
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: s * 1.6, height: s * 1.1),
        const Radius.circular(6),
      ),
      framePaint,
    );

    // Chalk lines (simulating text)
    final chalkPaint = Paint()
      ..color = Colors.white.withOpacity(0.65)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final shortLine = s * 0.5;
    final longLine = s * 0.8;
    c.drawLine(Offset(-longLine / 2, -s * 0.25), Offset(longLine / 2, -s * 0.25), chalkPaint);
    c.drawLine(Offset(-shortLine / 2, 0), Offset(shortLine / 2, 0), chalkPaint);
    c.drawLine(Offset(-longLine / 2 * 0.7, s * 0.25), Offset(longLine / 2 * 0.7, s * 0.25), chalkPaint);

    // Chalk eraser
    final eraserPaint = Paint()
      ..color = const Color(0xFFF5F5F5).withOpacity(0.7)
      ..style = PaintingStyle.fill;
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(s * 0.4, s * 0.7), width: s * 0.55, height: s * 0.22),
        const Radius.circular(3),
      ),
      eraserPaint,
    );

    c.restore();

    // Pencil icon floating above
    _drawPencil(c, center + Offset(s * 0.6, -s * 0.9 + float * 0.8), s * 0.4);
  }

  void _drawPencil(Canvas c, Offset center, double size) {
    c.save();
    c.translate(center.dx, center.dy);
    c.rotate(-0.4);

    final bodyPaint = Paint()
      ..color = const Color(0xFFFFD600)
      ..style = PaintingStyle.fill;
    final tipPaint = Paint()
      ..color = const Color(0xFFBF360C)
      ..style = PaintingStyle.fill;
    final ferrulePaint = Paint()
      ..color = const Color(0xFFB0BEC5)
      ..style = PaintingStyle.fill;

    final h = size * 1.4;
    final w = size * 0.28;

    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(0, -h * 0.15), width: w, height: h * 0.8),
        const Radius.circular(3),
      ),
      bodyPaint,
    );

    final tipPath = Path()
      ..moveTo(-w / 2, h * 0.25)
      ..lineTo(w / 2, h * 0.25)
      ..lineTo(0, h * 0.55)
      ..close();
    c.drawPath(tipPath, tipPaint);

    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(0, -h * 0.58), width: w, height: h * 0.14),
        const Radius.circular(2),
      ),
      ferrulePaint,
    );

    c.restore();
  }

  void _drawSparkle(Canvas c, Offset center, double r, Color color, double anim) {
    final pulse = 0.7 + 0.3 * math.sin(anim * math.pi * 2);
    final paint = Paint()..color = color..style = PaintingStyle.fill;
    final rr = r * pulse;
    for (int i = 0; i < 4; i++) {
      final angle = i * math.pi / 2 + anim * math.pi;
      c.drawCircle(
        center + Offset(math.cos(angle) * rr * 1.6, math.sin(angle) * rr * 1.6),
        rr * 0.45,
        paint,
      );
    }
    c.drawCircle(center, rr * 0.6, paint);
  }

  @override
  bool shouldRepaint(_GuruBannerPainter old) => old.animValue != animValue;
}

// ─────────────────────────────────────────────
//  MODEL MENU ITEM
// ─────────────────────────────────────────────
class _MenuItem {
  final String title;
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final Widget page;
  const _MenuItem({
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.page,
  });
}

// ─────────────────────────────────────────────
//  MODEL NAV ITEM
// ─────────────────────────────────────────────
class _NavItem {
  final IconData icon;
  final IconData iconActive;
  final String label;
  const _NavItem({
    required this.icon,
    required this.iconActive,
    required this.label,
  });
}

// ─────────────────────────────────────────────
//  MAIN WIDGET — GURU DASHBOARD
// ─────────────────────────────────────────────
class GuruDashboard extends StatefulWidget {
  const GuruDashboard({super.key});

  @override
  State<GuruDashboard> createState() => _GuruDashboardState();
}

class _GuruDashboardState extends State<GuruDashboard>
    with TickerProviderStateMixin {
  int _selectedIndex = 0;

  late AnimationController _pageCtrl;
  late Animation<double> _pageFade;

  late List<AnimationController> _cardCtrls;
  late List<Animation<Offset>> _cardSlides;
  late List<Animation<double>> _cardFades;

  late AnimationController _bannerCtrl;

  final List<bool> _cardPressed = [];

  static const String _namaGuru = "Bapak / Ibu Guru";

  // ✅ Navigation disederhanakan: hanya Dashboard & Profil
  static const List<_NavItem> _navItems = [
    _NavItem(
      icon: Icons.dashboard_outlined,
      iconActive: Icons.dashboard_rounded,
      label: "Dashboard",
    ),
    _NavItem(
      icon: Icons.person_outline_rounded,
      iconActive: Icons.person_rounded,
      label: "Profil",
    ),
  ];

  late final List<_MenuItem> _menuItems;

  @override
  void initState() {
    super.initState();

    _menuItems = const [
      _MenuItem(
        title: "Kelola Materi",
        icon: Icons.menu_book_rounded,
        iconColor: _C.statBlue,
        iconBg:  Color(0xFFDDE8FB),
        page:  MateriScreen(),
      ),
      _MenuItem(
        title: "Kelola Video",
        icon: Icons.video_library_rounded,
        iconColor: Color(0xFFB71C1C),
        iconBg:  Color(0xFFFBDDDD),
        page:  KelolaVideoPage(),
      ),
      _MenuItem(
        title: "Kelola Kuis",
        icon: Icons.quiz_rounded,
        iconColor: _C.statPurple,
        iconBg:  Color(0xFFEDDDFB),
        page:  GuruQuizPage(),
      ),
      _MenuItem(
        title: "Kelola Latihan",
        icon: Icons.assignment_rounded,
        iconColor: _C.statGreen,
        iconBg:  Color(0xFFDDF5E5),
        page:  GuruLatihanPage(),
      ),
      _MenuItem(
        title: "Data Siswa",
        icon: Icons.people_rounded,
        iconColor: _C.statOrange,
        iconBg:  Color(0xFFFBEDDD),
        page:  DataSiswaPage(),
      ),
      _MenuItem(
        title: "Nilai Siswa",
        icon: Icons.bar_chart_rounded,
        iconColor: Color(0xFF283593),
        iconBg:  Color(0xFFDDE2FB),
        page:  NilaiSiswaPage(),
      ),
    ];

    _cardPressed.addAll(List.filled(_menuItems.length, false));

    _pageCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _pageFade = CurvedAnimation(parent: _pageCtrl, curve: Curves.easeOut);
    _pageCtrl.forward();

    _cardCtrls = List.generate(
      _menuItems.length,
      (_) => AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 450),
      ),
    );
    _cardSlides = _cardCtrls
        .map((c) => Tween<Offset>(
              begin: const Offset(0, 0.22),
              end: Offset.zero,
            ).animate(CurvedAnimation(parent: c, curve: Curves.easeOutBack)))
        .toList();
    _cardFades = _cardCtrls
        .map((c) => CurvedAnimation(parent: c, curve: Curves.easeOut))
        .toList();

    _bannerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    _startCardAnimations();
  }

  void _startCardAnimations() async {
    for (int i = 0; i < _cardCtrls.length; i++) {
      _cardCtrls[i].reset();
      await Future.delayed(Duration(milliseconds: 60 + i * 70));
      if (mounted) _cardCtrls[i].forward();
    }
  }

  @override
void dispose() {
  _pageCtrl.dispose();
  _bannerCtrl.dispose();
  for (final c in _cardCtrls) {
    c.dispose();
  }
  super.dispose();
}

  // ═══════════════════════════════════════════
  //  BUILD
  // ═══════════════════════════════════════════
  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ));

    // ✅ Hanya 2 halaman: Dashboard & Profil
    // Halaman Profil memakai widget `Profil` yang sama dengan menu_utama.dart
    // (Profil Pengembang), supaya navigasi konsisten di seluruh aplikasi.
    final List<Widget> pages = [
      _buildDashboard(),
      const Profil(),
    ];

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: _C.bgBase,
        extendBody: true,
        body: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          switchInCurve: Curves.easeOut,
          switchOutCurve: Curves.easeIn,
          transitionBuilder: (child, anim) => FadeTransition(
            opacity: anim,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.03, 0),
                end: Offset.zero,
              ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOut)),
              child: child,
            ),
          ),
          child: KeyedSubtree(
            key: ValueKey(_selectedIndex),
            child: pages[_selectedIndex],
          ),
        ),
        bottomNavigationBar: _buildFloatingNav(),
      ),
    );
  }

  // ═══════════════════════════════════════════
  //  DASHBOARD
  // ═══════════════════════════════════════════
  Widget _buildDashboard() {
    return Column(
      children: [
        _buildHeader(),
        Expanded(
          child: FadeTransition(
            opacity: _pageFade,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 110),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildBanner(),
                  const SizedBox(height: 22),
                  _buildSectionLabel(
                    "Menu Guru",
                    "— pilih untuk kelola",
                  ),
                  const SizedBox(height: 14),
                  _buildMenuGrid(),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════
  //  HEADER
  // ═══════════════════════════════════════════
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
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 16,
        left: 22,
        right: 22,
        bottom: 24,
      ),
      child: Row(
        children: [
          // Avatar guru
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF3B6EE8), Color(0xFF1A3A8F)],
              ),
              border: Border.all(
                color: Colors.white.withOpacity(0.35),
                width: 2.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.25),
                  blurRadius: 12,
                  offset: const Offset(3, 4),
                ),
                BoxShadow(
                  color: Colors.white.withOpacity(0.12),
                  blurRadius: 10,
                  offset: const Offset(-3, -3),
                ),
              ],
            ),
            child: const Icon(
              Icons.school_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 14),
          // Greeting
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Selamat datang 👋",
                  style: GoogleFonts.poppins(
                    color: Colors.white.withOpacity(0.75),
                    fontSize: 11.5,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                Text(
                  _namaGuru,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
          // Role badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.white.withOpacity(0.25),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.verified_rounded,
                    color: Colors.white, size: 13),
                const SizedBox(width: 5),
                Text(
                  "GURU",
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // Logout button
          GestureDetector(
            onTap: _showLogoutDialog,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Colors.white.withOpacity(0.12),
                border: Border.all(
                  color: Colors.white.withOpacity(0.20),
                  width: 1,
                ),
              ),
              child: const Icon(
                Icons.logout_rounded,
                color: Colors.white,
                size: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════
  //  BANNER GURU
  // ═══════════════════════════════════════════
  Widget _buildBanner() {
    return NeumorphBox(
      borderRadius: 24,
      blurRadius: 20,
      distance: 8,
      child: Container(
        height: 148,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1A3A8F), Color(0xFF2B5BE8), Color(0xFF4A7CEB)],
            stops: [0.0, 0.55, 1.0],
          ),
        ),
        clipBehavior: Clip.hardEdge,
        child: Stack(
          children: [
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _bannerCtrl,
                builder: (_, __) => CustomPaint(
                  painter: _GuruBannerPainter(_bannerCtrl.value),
                ),
              ),
            ),
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 130, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.18),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.cast_for_education_rounded,
                              color: Colors.white, size: 12),
                          const SizedBox(width: 5),
                          Text(
                            "PANEL GURU",
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1.1,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "Ayo Mengajar! 📚",
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "Kelola konten & pantau\nperkembangan siswa.",
                      style: GoogleFonts.poppins(
                        color: Colors.white.withOpacity(0.78),
                        fontSize: 10.5,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════
  //  SECTION LABEL
  // ═══════════════════════════════════════════
  Widget _buildSectionLabel(String title, String sub) {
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
          title,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: _C.textDark,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          sub,
          style: GoogleFonts.poppins(
            fontSize: 11,
            color: _C.textGrey,
          ),
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════
  //  MENU GRID
  //  ✅ Disesuaikan dengan menu utama (childAspectRatio 0.74)
  // ═══════════════════════════════════════════
  Widget _buildMenuGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 18,
        crossAxisSpacing: 18,
        childAspectRatio: 0.74,
      ),
      itemCount: _menuItems.length,
      itemBuilder: (context, i) => SlideTransition(
        position: _cardSlides[i],
        child: FadeTransition(
          opacity: _cardFades[i],
          child: _buildMenuTile(i),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════
  //  MENU TILE
  //  ✅ Ukuran ikon & teks disamakan dengan menu utama
  // ═══════════════════════════════════════════
  Widget _buildMenuTile(int i) {
    final item = _menuItems[i];
    return GestureDetector(
      onTapDown: (_) {
        HapticFeedback.lightImpact();
        setState(() => _cardPressed[i] = true);
      },
      onTapUp: (_) {
        setState(() => _cardPressed[i] = false);
        Future.delayed(const Duration(milliseconds: 100), () {
          _navigate(item.page);
        });
      },
      onTapCancel: () => setState(() => _cardPressed[i] = false),
      child: NeumorphBox(
        borderRadius: 20,
        isPressed: _cardPressed[i],
        blurRadius: 16,
        distance: 7,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Icon container
              SizedBox(
                width: 60,
                height: 60,
                child: Center(
                  child: NeumorphInner(
                    borderRadius: 16,
                    child: SizedBox(
                      width: 56,
                      height: 56,
                      child: Center(
                        child: Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: item.iconBg,
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Icon(item.icon,
                              color: item.iconColor, size: 25),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              // Teks judul
              SizedBox(
                height: 32,
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Text(
                    item.title,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: _C.textDark,
                      height: 1.2,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════
  //  FLOATING BOTTOM NAV
  //  ✅ Hanya berisi Dashboard & Profil
  // ═══════════════════════════════════════════
  Widget _buildFloatingNav() {
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        bottom: MediaQuery.of(context).padding.bottom + 14,
        top: 0,
      ),
      child: NeumorphBox(
        borderRadius: 36,
        blurRadius: 20,
        distance: 8,
        child: Container(
          height: 64,
          decoration: BoxDecoration(
            color: _C.bgBase,
            borderRadius: BorderRadius.circular(36),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(_navItems.length, (i) {
              final isActive = _selectedIndex == i;
              return GestureDetector(
                onTap: () {
                  HapticFeedback.mediumImpact();
                  setState(() => _selectedIndex = i);
                  if (i == 0) {
                    _pageCtrl.reset();
                    _pageCtrl.forward();
                    _startCardAnimations();
                  }
                },
                behavior: HitTestBehavior.opaque,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOutCubic,
                  padding: EdgeInsets.symmetric(
                    horizontal: isActive ? 20 : 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    gradient: isActive
                        ? const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [_C.accentLight, _C.accent],
                          )
                        : null,
                    boxShadow: isActive
                        ? [
                            BoxShadow(
                              color: _C.accent.withOpacity(0.40),
                              blurRadius: 14,
                              offset: const Offset(0, 5),
                            ),
                          ]
                        : null,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isActive
                            ? _navItems[i].iconActive
                            : _navItems[i].icon,
                        size: 22,
                        color: isActive ? Colors.white : _C.textGrey,
                      ),
                      AnimatedSize(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOutCubic,
                        child: isActive
                            ? Row(
                                children: [
                                  const SizedBox(width: 6),
                                  Text(
                                    _navItems[i].label,
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              )
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════
  //  HELPERS
  // ═══════════════════════════════════════════
  void _navigate(Widget page) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, anim, __) => page,
        transitionsBuilder: (_, anim, __, child) => FadeTransition(
          opacity: CurvedAnimation(parent: anim, curve: Curves.easeOut),
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.04, 0),
              end: Offset.zero,
            ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOut)),
            child: child,
          ),
        ),
        transitionDuration: const Duration(milliseconds: 280),
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: _C.bgBase,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
        ),
        child: Padding(
          padding: const EdgeInsets.all(26),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              NeumorphBox(
                borderRadius: 50,
                blurRadius: 14,
                distance: 6,
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: const BoxDecoration(shape: BoxShape.circle),
                  child: const Icon(
                    Icons.logout_rounded,
                    color: Colors.redAccent,
                    size: 26,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                "Keluar dari Aplikasi?",
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: _C.textDark,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Kamu yakin mau keluar?\nSesi mengajar kamu akan berakhir.",
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: _C.textGrey,
                  height: 1.55,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.pop(ctx),
                      child: NeumorphBox(
                        borderRadius: 14,
                        blurRadius: 10,
                        distance: 5,
                        child: Container(
                          height: 46,
                          alignment: Alignment.center,
                          child: Text(
                            "Batal",
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: _C.textMid,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const LoginPage(),
                          ),
                          (route) => false,
                        );
                      },
                      child: Container(
                        height: 46,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Colors.redAccent, Color(0xFFD32F2F)],
                          ),
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.redAccent.withOpacity(0.40),
                              blurRadius: 12,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          "Keluar",
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}