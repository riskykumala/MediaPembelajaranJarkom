import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'login.dart';

// ─────────────────────────────────────────────
//  WARNA — selaras dengan MenuUtama
// ─────────────────────────────────────────────
class _C {
  static const primary        = Color(0xFF1A3A8F);
  static const primarySurface = Color(0xFFEEF3FF);
  static const teal           = Color(0xFF00796B);
  static const tealLight      = Color(0xFFB2EDE7);
  static const bg             = Color(0xFFF6F8FF);
  static const surface        = Color(0xFFFFFFFF);
  static const outline        = Color(0xFFCAD3F0);
  static const onSurface      = Color(0xFF1B1E2E);
  static const onSurfaceVar   = Color(0xFF424965);
  static const muted          = Color(0xFF8F9BB8);
}

// ─────────────────────────────────────────────
//  MODEL CARD
// ─────────────────────────────────────────────
class _CardData {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final Color decoColor;
  final Color pillBg;
  final Color pillText;
  final Widget page;

  const _CardData({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.decoColor,
    required this.pillBg,
    required this.pillText,
    required this.page,
  });
}

// ─────────────────────────────────────────────
//  PAGE
// ─────────────────────────────────────────────
class MenuLatihanPage extends StatefulWidget {
  const MenuLatihanPage({super.key});

  @override
  State<MenuLatihanPage> createState() => _MenuLatihanPageState();
}

class _MenuLatihanPageState extends State<MenuLatihanPage>
    with TickerProviderStateMixin {

  late AnimationController _floatCtrl;
  late AnimationController _cardCtrl;
  late Animation<double>   _floatAnim;
  late Animation<double>   _card1Anim;
  late Animation<double>   _card2Anim;
  late Animation<Offset>   _headerSlide;
  late AnimationController _headerCtrl;

  static const List<_CardData> _cards = [
    _CardData(
      title:     'Latihan',
      subtitle:  'Pelajari materi terlebih dahulu',
      icon:      Icons.library_books_rounded,
      iconColor: Color(0xFF2356C8),
      iconBg:    Color(0xFFDEE8FF),
      decoColor: Color(0xFF2356C8),
      pillBg:    Color(0xFFDEE8FF),
      pillText:  Color(0xFF1A3A8F),
      page:      LoginPage(),
    ),
    _CardData(
      title:     'Quiz',
      subtitle:  'Uji kemampuan kamu',
      icon:      Icons.quiz_rounded,
      iconColor: Color(0xFF00796B),
      iconBg:    Color(0xFFE0F5F3),
      decoColor: Color(0xFF00796B),
      pillBg:    Color(0xFFE0F5F3),
      pillText:  Color(0xFF00695C),
      page:      LoginPage(),
    ),
  ];

  @override
  void initState() {
    super.initState();

    // Header slide-in
    _headerCtrl = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 520),
    );
    _headerSlide = Tween<Offset>(
      begin: const Offset(0, -0.06), end: Offset.zero,
    ).animate(CurvedAnimation(parent: _headerCtrl, curve: Curves.easeOutCubic));
    _headerCtrl.forward();

    // Floating illustration
    _floatCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..repeat(reverse: true);

    _floatAnim = Tween<double>(begin: 0, end: -7).animate(
      CurvedAnimation(parent: _floatCtrl, curve: Curves.easeInOut),
    );

    // Card entrance
    _cardCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();

    _card1Anim = CurvedAnimation(
      parent: _cardCtrl,
      curve: const Interval(0.0, 0.70, curve: Curves.easeOutCubic),
    );
    _card2Anim = CurvedAnimation(
      parent: _cardCtrl,
      curve: const Interval(0.22, 1.0, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _headerCtrl.dispose();
    _floatCtrl.dispose();
    _cardCtrl.dispose();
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

    final anims = [_card1Anim, _card2Anim];

    return Scaffold(
      backgroundColor: _C.bg,
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionLabel("Pilih Mode"),
                  const SizedBox(height: 12),
                  ...List.generate(_cards.length, (i) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _buildAnimatedCard(
                      animation: anims[i],
                      child: _buildCard(_cards[i]),
                    ),
                  )),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════
  //  HEADER
  // ═══════════════════════════════════════════
  Widget _buildHeader() {
    return SlideTransition(
      position: _headerSlide,
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0D2770), Color(0xFF1A3FA8), Color(0xFF2058D8)],
          ),
        ),
        child: Stack(
          children: [
            // Teal blob kanan atas
            Positioned(
              right: -28, top: -28,
              child: Container(
                width: 120, height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _C.teal.withOpacity(0.18),
                ),
              ),
            ),
            // Blob kiri bawah
            Positioned(
              left: -14, bottom: -18,
              child: Container(
                width: 80, height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.05),
                ),
              ),
            ),

            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
                child: Column(
                  children: [
                    // ── Top bar ──
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _circleBtn(Icons.arrow_back_ios_new_rounded, 16,
                            () => Navigator.pop(context)),
                        Text(
                          'Latihan & Quiz',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.2,
                          ),
                        ),
                        _circleBtn(Icons.notifications_none_rounded, 18, () {}),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // ── Hero row ──
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Greeting chip
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: _C.teal.withOpacity(0.28),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: _C.tealLight.withOpacity(0.28),
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 6, height: 6,
                                      decoration: const BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Color(0xFF80CBC4),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'BELAJAR HARI INI',
                                      style: GoogleFonts.poppins(
                                        color: const Color(0xFFB2EBE8),
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 9),
                              Text(
                                'Halo,\nSemangat Belajar! 👋',
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  height: 1.2,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Pilih mode latihan untuk\ntingkatkan pemahamanmu',
                                style: GoogleFonts.poppins(
                                  color: Colors.white.withOpacity(0.65),
                                  fontSize: 11,
                                  height: 1.55,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Floating illustration
                        AnimatedBuilder(
                          animation: _floatAnim,
                          builder: (_, child) => Transform.translate(
                            offset: Offset(0, _floatAnim.value),
                            child: child,
                          ),
                          child: _buildIllustration(),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Wave bawah
            Positioned(
              bottom: 0, left: 0, right: 0,
              child: CustomPaint(
                size: const Size(double.infinity, 20),
                painter: _WavePainter(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Circle button helper ──
  Widget _circleBtn(IconData icon, double size, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36, height: 36,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withOpacity(0.18),
        ),
        child: Icon(icon, color: Colors.white, size: size),
      ),
    );
  }

  // ═══════════════════════════════════════════
  //  ILLUSTRATION
  // ═══════════════════════════════════════════
  Widget _buildIllustration() {
    return SizedBox(
      width: 108,
      height: 108,
      child: CustomPaint(painter: _IllustrationPainter()),
    );
  }

  // ═══════════════════════════════════════════
  //  SECTION LABEL
  // ═══════════════════════════════════════════
  Widget _buildSectionLabel(String text) {
    return Row(
      children: [
        Container(
          width: 4, height: 18,
          decoration: BoxDecoration(
            color: _C.teal,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          text,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: _C.onSurface,
            letterSpacing: -0.1,
          ),
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════
  //  ANIMATED CARD WRAPPER
  // ═══════════════════════════════════════════
  Widget _buildAnimatedCard({
    required Animation<double> animation,
    required Widget child,
  }) {
    return AnimatedBuilder(
      animation: animation,
      builder: (_, __) => Opacity(
        opacity: animation.value.clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(0, 22 * (1 - animation.value)),
          child: child,
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════
  //  CARD
  // ═══════════════════════════════════════════
  Widget _buildCard(_CardData d) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          HapticFeedback.lightImpact();
          Navigator.push(
            context,
            PageRouteBuilder(
              transitionDuration: const Duration(milliseconds: 280),
              pageBuilder: (_, __, ___) => d.page,
              transitionsBuilder: (_, anim, __, child) => FadeTransition(
                opacity: CurvedAnimation(parent: anim, curve: Curves.easeOut),
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0.04, 0), end: Offset.zero,
                  ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
                  child: child,
                ),
              ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(20),
        splashColor: d.iconBg,
        highlightColor: d.iconBg.withOpacity(0.5),
        child: Ink(
          decoration: BoxDecoration(
            color: _C.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: _C.outline.withOpacity(0.55), width: 1),
            boxShadow: [
              BoxShadow(
                color: _C.primary.withOpacity(0.07),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Stack(
            children: [
              // Deco circle sudut kanan atas
              Positioned(
                top: -22, right: -22,
                child: Container(
                  width: 72, height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: d.decoColor.withOpacity(0.07),
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    // Icon
                    Container(
                      width: 58, height: 58,
                      decoration: BoxDecoration(
                        color: d.iconBg,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(d.icon, color: d.iconColor, size: 28),
                    ),
                    const SizedBox(width: 14),

                    // Text
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            d.title,
                            style: GoogleFonts.poppins(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                              color: _C.onSurface,
                              letterSpacing: -0.2,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            d.subtitle,
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: _C.muted,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 8),

                    // Chevron
                    Container(
                      width: 30, height: 30,
                      decoration: BoxDecoration(
                        color: _C.primarySurface,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: const Icon(
  Icons.arrow_forward_ios_rounded,
  size: 13,
  color: _C.onSurfaceVar,
),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  WAVE PAINTER
// ─────────────────────────────────────────────
class _WavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * 0.4)
      ..quadraticBezierTo(
        size.width * 0.25, 0,
        size.width * 0.5,  size.height * 0.5,
      )
      ..quadraticBezierTo(
        size.width * 0.75, size.height,
        size.width,        size.height * 0.3,
      )
      ..lineTo(size.width, size.height)
      ..close();

    canvas.drawPath(path, Paint()
      ..color = const Color(0xFFF6F8FF)
      ..style = PaintingStyle.fill);
  }

  @override
  bool shouldRepaint(_WavePainter _) => false;
}

// ─────────────────────────────────────────────
//  ILLUSTRATION PAINTER
// ─────────────────────────────────────────────
class _IllustrationPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    // Background circle
    canvas.drawCircle(
      Offset(cx, cy), 50,
      Paint()..color = Colors.white.withOpacity(0.12),
    );

    // Book body
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(18, 20, 42, 54),
        const Radius.circular(7),
      ),
      Paint()..color = Colors.white.withOpacity(0.93),
    );

    // Book lines
    final lp = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3;

    lp.color = const Color(0xFF2356C8);
    canvas.drawLine(const Offset(24, 31), const Offset(54, 31), lp);
    lp.color = const Color(0xFFB0BEC5);
    canvas.drawLine(const Offset(24, 40), const Offset(48, 40), lp);
    canvas.drawLine(const Offset(24, 49), const Offset(51, 49), lp);
    canvas.drawLine(const Offset(24, 58), const Offset(43, 58), lp);

    // Yellow badge circle
    canvas.drawCircle(
      const Offset(72, 28), 14,
      Paint()..color = const Color(0xFFFFD54F),
    );
    // Checkmark
    final cp = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    final ck = Path()
      ..moveTo(66, 28) ..lineTo(70, 32) ..lineTo(78, 24);
    canvas.drawPath(ck, cp);

    // Teal dot (bottom left)
    canvas.drawCircle(
      const Offset(30, 82), 8,
      Paint()..color = const Color(0xFF00897B).withOpacity(0.9),
    );
    final sp = Paint()
      ..color = Colors.white ..strokeWidth = 2
      ..strokeCap = StrokeCap.round ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    canvas.drawPath(
      Path()..moveTo(27, 82)..lineTo(29.5, 84.5)..lineTo(34, 79), sp,
    );

    // Blue dot (bottom right)
    canvas.drawCircle(
      const Offset(80, 70), 6,
      Paint()..color = const Color(0xFF2356C8).withOpacity(0.85),
    );
    final pp = Paint()
      ..color = Colors.white ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round ..style = PaintingStyle.stroke;
    canvas.drawLine(const Offset(77, 70), const Offset(83, 70), pp);
    canvas.drawLine(const Offset(80, 67), const Offset(80, 73), pp);
  }

  @override
  bool shouldRepaint(_IllustrationPainter _) => false;
}