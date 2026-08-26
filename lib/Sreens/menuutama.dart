import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';

// IMPORT HALAMAN
import 'materisiswa.dart';
import 'videoo.dart';
import 'siswapage.dart';
import 'petunjuk.dart';
import 'profil.dart';
import 'menu3d.dart';
import 'simulasi_topologi3d.dart';
import 'login.dart'; // sesuaikan path file LoginPage-mu jika berbeda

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

  static const iconBlue    = Color(0xFF1565C0);
  static const iconRed     = Color(0xFFE53935);
  static const iconPurple  = Color(0xFF7B1FA2);
  static const iconTeal    = Color(0xFF00897B);
  static const iconAmber   = Color(0xFFF57F17);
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
//  BANNER SVG PAINTER
// ─────────────────────────────────────────────
class _BannerPainter extends CustomPainter {
  final double animValue;
  _BannerPainter(this.animValue);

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

    orbPaint.color = _C.accentGlow.withOpacity(0.25);
    canvas.drawCircle(
      Offset(
        w * 0.68 + math.sin(animValue * math.pi * 2 + 1) * 3,
        h * 0.35 + math.cos(animValue * math.pi * 2) * 4,
      ),
      h * 0.28,
      orbPaint,
    );

    _drawBookStack(canvas, Offset(w * 0.78, h * 0.55), h * 0.55, animValue);

    _drawSparkle(canvas, Offset(w * 0.58, h * 0.18), 5,
        Colors.white.withOpacity(0.7), animValue);
    _drawSparkle(canvas, Offset(w * 0.92, h * 0.72), 3.5,
        _C.accentGlow.withOpacity(0.8), animValue + 0.3);
    _drawSparkle(canvas, Offset(w * 0.62, h * 0.78), 4,
        Colors.white.withOpacity(0.5), animValue + 0.6);
  }

  void _drawBookStack(Canvas c, Offset center, double size, double anim) {
    final float = math.sin(anim * math.pi * 2) * 3;
    final s = size * 0.38;

    _drawBook(c, center + Offset(-s * 0.6, -s * 0.15 + float),
        s * 0.55, s * 0.75, const Color(0xFF7C4DFF), -0.18);
    _drawBook(c, center + Offset(-s * 0.1, -s * 0.05 + float * 0.8),
        s * 0.55, s * 0.80, const Color(0xFF2979FF), -0.04);
    _drawBook(c, center + Offset(s * 0.42, s * 0.02 + float * 0.6),
        s * 0.50, s * 0.70, const Color(0xFF00BFA5), 0.10);

    final linePaint = Paint()
      ..color = Colors.white.withOpacity(0.3)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;
    final bx = center.dx + s * 0.42;
    final by = center.dy + s * 0.02 + float * 0.6;
    for (int i = 1; i <= 3; i++) {
      final y = by - s * 0.70 * 0.5 + (s * 0.70 * 0.15 * i);
      c.drawLine(Offset(bx - s * 0.18, y), Offset(bx + s * 0.18, y), linePaint);
    }

    _drawGradCap(c, center + Offset(-s * 0.05, -s * 1.05 + float), s * 0.55);
  }

  void _drawBook(Canvas c, Offset center, double w, double h,
      Color color, double angle) {
    final paint = Paint()..color = color..style = PaintingStyle.fill;
    final shadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.20)
      ..style = PaintingStyle.fill;

    c.save();
    c.translate(center.dx, center.dy);
    c.rotate(angle);

    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: const Offset(3, 4), width: w, height: h),
        const Radius.circular(5),
      ),
      shadowPaint,
    );

    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: w, height: h),
        const Radius.circular(5),
      ),
      paint,
    );

    paint.color = Colors.black.withOpacity(0.18);
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-w / 2, -h / 2, w * 0.12, h),
        const Radius.circular(3),
      ),
      paint,
    );

    c.restore();
  }

  void _drawGradCap(Canvas c, Offset center, double size) {
    final paint = Paint()
      ..color = const Color(0xFFFFD54F)
      ..style = PaintingStyle.fill;

    final path = Path();
    path.moveTo(center.dx, center.dy - size * 0.25);
    path.lineTo(center.dx + size * 0.55, center.dy);
    path.lineTo(center.dx, center.dy + size * 0.18);
    path.lineTo(center.dx - size * 0.55, center.dy);
    path.close();
    c.drawPath(path, paint);

    paint.color = const Color(0xFFFFA000);
    c.drawCircle(center + const Offset(0, -2), size * 0.12, paint);

    final tasselPaint = Paint()
      ..color = const Color(0xFFFFD54F)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    c.drawLine(
      center + Offset(size * 0.5, 0),
      center + Offset(size * 0.5, size * 0.35),
      tasselPaint,
    );
    c.drawCircle(
      center + Offset(size * 0.5, size * 0.38),
      3,
      paint..style = PaintingStyle.fill,
    );
  }

  void _drawSparkle(
      Canvas c, Offset center, double r, Color color, double anim) {
    final pulse = 0.7 + 0.3 * math.sin(anim * math.pi * 2);
    final paint = Paint()..color = color..style = PaintingStyle.fill;
    final rr = r * pulse;
    for (int i = 0; i < 4; i++) {
      final angle = i * math.pi / 2 + anim * math.pi;
      c.drawCircle(
        center +
            Offset(math.cos(angle) * rr * 1.6, math.sin(angle) * rr * 1.6),
        rr * 0.45,
        paint,
      );
    }
    c.drawCircle(center, rr * 0.6, paint);
  }

  @override
  bool shouldRepaint(_BannerPainter old) => old.animValue != animValue;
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
//  ✅ Hanya 2 item: Home & Profil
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
//  MAIN WIDGET
// ─────────────────────────────────────────────
class MenuUtama extends StatefulWidget {
  const MenuUtama({super.key});

  @override
  State<MenuUtama> createState() => _MenuUtamaState();
}

class _MenuUtamaState extends State<MenuUtama> with TickerProviderStateMixin {
  int _selectedIndex = 0;

  late AnimationController _pageCtrl;
  late Animation<double> _pageFade;

  late List<AnimationController> _cardCtrls;
  late List<Animation<Offset>> _cardSlides;
  late List<Animation<double>> _cardFades;

  late AnimationController _bannerCtrl;

  final List<bool> _cardPressed = [];

  final String _namaUser = "Pelajar";

  late final List<_MenuItem> _menuItems;

  // ✅ NAVIGASI BAWAH — hanya Home & Profil
  static const List<_NavItem> _navItems = [
    _NavItem(
      icon: Icons.home_outlined,
      iconActive: Icons.home_rounded,
      label: "Home",
    ),
    _NavItem(
      icon: Icons.badge_outlined,
      iconActive: Icons.badge_rounded,
      label: "Profil",
    ),
  ];

  @override
  void initState() {
    super.initState();

    _menuItems = const [
  _MenuItem(
    title: "Materi",
    icon: Icons.library_books_rounded,
    iconColor: _C.iconBlue,
    iconBg: Color(0xFFDDE8FB),
    page: MateriSiswaScreen(),
  ),
  _MenuItem(
    title: "Video",
    icon: Icons.play_circle_fill_rounded,
    iconColor: _C.iconRed,
    iconBg: Color(0xFFFBDDDD),
    page: VideoPage(),
  ),
  _MenuItem(
    title: "Perangkat 3D",
    icon: Icons.view_in_ar_rounded,
    iconColor: _C.iconPurple,
    iconBg: Color(0xFFEDDDFB),
    page: Menu3D(),
  ),
  _MenuItem(
    title: "Topologi Jaringan",
    icon: Icons.device_hub_rounded,
    iconColor: Color(0xFF6A1B9A),
    iconBg: Color(0xFFF3E5F5),
    page: SimulasiTopologiPage(),
  ),
  _MenuItem(
    title: "Evaluasi",
    icon: Icons.edit_document,
    iconColor: _C.iconTeal,
    iconBg: Color(0xFFDDF5F0),
    page: SiswaPage(),
  ),
  _MenuItem(
    title: "Petunjuk",
    icon: Icons.lightbulb_rounded,
    iconColor: _C.iconAmber,
    iconBg: Color(0xFFFBF3DD),
    page: Petunjuk(),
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

    // ✅ Hanya 2 halaman: Beranda & Profil
    final List<Widget> pages = [
      _buildBeranda(),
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
  //  BERANDA
  // ═══════════════════════════════════════════
  Widget _buildBeranda() {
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
                  _buildSectionLabel(),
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
          // ── Avatar profil ──────────────────
          GestureDetector(
            onTap: () => _navigate(const Profil()),
            child: Container(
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
                Icons.person_rounded,
                color: Colors.white,
                size: 24,
              ),
            ),
          ),

          const SizedBox(width: 14),

          // ── Greeting + nama ────────────────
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
                  _namaUser,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),

          // ── LOGO SMK (full logo, tanpa background putih, sejajar avatar) ──
          Container(
            width: 82,
            height: 82,
            alignment: Alignment.center,
            child: Image.asset(
              'assets/images/logo_smk.png',
              fit: BoxFit.contain,
            ),
          ),

          const SizedBox(width: 6),

          // ── Tombol Logout ──────────────────
          GestureDetector(
            onTap: _showLogoutDialog,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.14),
                border: Border.all(
                  color: Colors.white.withOpacity(0.30),
                  width: 1.5,
                ),
              ),
              child: const Icon(
                Icons.logout_rounded,
                color: Colors.white,
                size: 19,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════
  //  LOGOUT
  //  ✅ Dialog disamakan gayanya dengan GuruDashboard,
  //  namun tetap memanggil _performLogout() agar
  //  FirebaseAuth.signOut() tetap berjalan sebelum
  //  berpindah ke halaman Login.
  // ═══════════════════════════════════════════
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
                "Kamu yakin mau keluar?\nSesi belajar kamu akan berakhir.",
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
                        Navigator.pop(ctx);
                        _performLogout();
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

  Future<void> _performLogout() async {
    try {
      await FirebaseAuth.instance.signOut();
    } catch (_) {
      // Abaikan error sign out, tetap arahkan ke halaman login
    }

    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  // ═══════════════════════════════════════════
  //  BANNER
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
                  painter: _BannerPainter(_bannerCtrl.value),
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
                          const Icon(Icons.school_rounded,
                              color: Colors.white, size: 12),
                          const SizedBox(width: 5),
                          Text(
                            "SELAMAT BELAJAR",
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
                      "Yuk Semangat! 🔥",
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "Masa depanmu dimulai\ndari belajar hari ini.",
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
          "Menu Utama",
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: _C.textDark,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          "— pilih untuk mulai",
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
  // ═══════════════════════════════════════════
  Widget _buildMenuGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 18,
        crossAxisSpacing: 18,
        // ✅ Rasio disesuaikan agar tinggi card cukup untuk 2 baris teks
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
  //  ✅ Hanya 2 item: Home & Profil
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

}