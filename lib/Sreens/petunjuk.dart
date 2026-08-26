import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

class _C {
  static const bgBase      = Color(0xFFE8EDF5);
  static const shadowDark  = Color(0xFFC8D0E0);
  static const shadowLight = Color(0xFFFFFFFF);
  static const accent      = Color(0xFF2356C8);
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
  static const iconCyan    = Color(0xFF00838F);
  static const iconIndigo  = Color(0xFF3949AB);
  static const iconGreen   = Color(0xFF2E7D32);
  static const iconOrange  = Color(0xFFEF6C00);
  static const iconAmber   = Color(0xFFF9A825);
  static const iconGrey    = Color(0xFF546E7A);
}

class NeumorphBox extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final bool isPressed;
  final double blurRadius;
  final double distance;

  const NeumorphBox({
    super.key,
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

class _PetunjukBannerPainter extends CustomPainter {
  final double animValue;
  _PetunjukBannerPainter(this.animValue);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    canvas.drawCircle(
      Offset(w * 0.85 + math.sin(animValue * math.pi * 2) * 4, h * 0.3),
      h * 0.9,
      Paint()..color = Colors.white.withOpacity(0.06),
    );
    canvas.drawCircle(
      Offset(w * 0.75 + math.cos(animValue * math.pi * 2) * 4, h * 0.75),
      h * 0.5,
      Paint()..color = Colors.white.withOpacity(0.08),
    );

    _drawPhone(canvas, Offset(w * 0.80, h * 0.48), h * 0.72, animValue);

    _drawSparkle(canvas, Offset(w * 0.60, h * 0.18), 4,
        Colors.white.withOpacity(0.7), animValue);
    _drawSparkle(canvas, Offset(w * 0.93, h * 0.75), 3,
        _C.accentGlow.withOpacity(0.8), animValue + 0.3);
  }

  void _drawPhone(Canvas c, Offset center, double h, double anim) {
    final float = math.sin(anim * math.pi * 2) * 4;
    final w = h * 0.55;

    final shadow = Paint()
      ..color = Colors.black.withOpacity(0.18)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
            center: center + Offset(4, 6 + float), width: w, height: h),
        const Radius.circular(16),
      ),
      shadow,
    );

    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
            center: center + Offset(0, float), width: w, height: h),
        const Radius.circular(16),
      ),
      Paint()..color = Colors.white.withOpacity(0.20),
    );

    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
            center: center + Offset(0, float),
            width: w * 0.82,
            height: h * 0.78),
        const Radius.circular(10),
      ),
      Paint()..color = Colors.white.withOpacity(0.88),
    );

    final cx = center.dx;
    final cy = center.dy + float;
    final lw = w * 0.38;
    final linePaint = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3;

    linePaint.color = const Color(0xFF4A7CEB);
    c.drawLine(Offset(cx - lw, cy - h * 0.27),
        Offset(cx + lw, cy - h * 0.27), linePaint);

    linePaint
      ..color = _C.accentGlow.withOpacity(0.35)
      ..strokeWidth = 2.2;
    for (int i = 0; i < 3; i++) {
      final y = cy - h * 0.16 + i * h * 0.09;
      c.drawLine(
        Offset(cx - lw, y),
        Offset(cx + lw * (i == 2 ? 0.65 : 1.0), y),
        linePaint,
      );
    }

    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
            center: Offset(cx, cy + h * 0.18),
            width: lw * 1.6,
            height: h * 0.10),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0xFFDDE8FB),
    );

    c.drawCircle(
      center + Offset(w * 0.55, -h * 0.22 + float),
      h * 0.13,
      Paint()..color = const Color(0xFFFFD54F),
    );
    final ck = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    final ckPath = Path()
      ..moveTo(center.dx + w * 0.42, center.dy - h * 0.22 + float)
      ..lineTo(center.dx + w * 0.52, center.dy - h * 0.16 + float)
      ..lineTo(center.dx + w * 0.68, center.dy - h * 0.30 + float);
    c.drawPath(ckPath, ck);
  }

  void _drawSparkle(
      Canvas c, Offset center, double r, Color color, double anim) {
    final pulse = 0.7 + 0.3 * math.sin(anim * math.pi * 2);
    final paint = Paint()..color = color;
    final rr = r * pulse;
    for (int i = 0; i < 4; i++) {
      final angle = i * math.pi / 2 + anim * math.pi;
      c.drawCircle(
        center + Offset(math.cos(angle) * rr * 1.6,
            math.sin(angle) * rr * 1.6),
        rr * 0.45,
        paint,
      );
    }
    c.drawCircle(center, rr * 0.6, paint);
  }

  @override
  bool shouldRepaint(_PetunjukBannerPainter old) =>
      old.animValue != animValue;
}

class _StepItem {
  final String number;
  final String title;
  final String desc;
  final IconData icon;
  final Color iconColor;
  final Color iconBg;

  const _StepItem({
    required this.number,
    required this.title,
    required this.desc,
    required this.icon,
    required this.iconColor,
    required this.iconBg,
  });
}

class Petunjuk extends StatefulWidget {
  const Petunjuk({super.key});

  @override
  State<Petunjuk> createState() => _PetunjukState();
}

class _PetunjukState extends State<Petunjuk> with TickerProviderStateMixin {
  late AnimationController _bannerCtrl;
  late AnimationController _pageCtrl;
  late Animation<double>   _pageFade;
  late List<AnimationController> _cardCtrls;
  late List<Animation<Offset>>   _cardSlides;
  late List<Animation<double>>   _cardFades;

  final List<bool> _cardPressed = [];

  late final List<_StepItem> _steps;

  // ════════════════════════════════════════════
  //  RESPONSIVE HELPER
  //  Base lebar acuan 390 (ukuran umum), dengan
  //  clamp supaya tidak terlalu besar/kecil di
  //  perangkat layar besar seperti Pixel 9 Pro XL
  //  (~412-420 dp lebar logis) maupun tablet.
  // ════════════════════════════════════════════
  double _scale(BuildContext context, double value) {
    final width = MediaQuery.of(context).size.width;
    final factor = (width / 390).clamp(0.92, 1.30);
    return value * factor;
  }

  @override
  void initState() {
    super.initState();

    _steps = const [
      _StepItem(
        number: '1',
        title: 'Home',
        desc: 'Kembali ke halaman utama aplikasi untuk melihat ringkasan dan akses cepat ke semua menu.',
        icon: Icons.home_rounded,
        iconColor: _C.iconGreen,
        iconBg: Color(0xFFDDF5DE),
      ),
      _StepItem(
        number: '2',
        title: 'Materi',
        desc: 'Pelajari konsep mendalam dengan teks dan gambar.',
        icon: Icons.library_books_rounded,
        iconColor: _C.iconBlue,
        iconBg: Color(0xFFDDE8FB),
      ),
      _StepItem(
        number: '3',
        title: 'Video',
        desc: 'Visualisasikan teori melalui penjelasan video.',
        icon: Icons.play_circle_fill_rounded,
        iconColor: _C.iconRed,
        iconBg: Color(0xFFFBDDDD),
      ),
      _StepItem(
        number: '4',
        title: 'Perangkat 3D',
        desc: 'Eksplorasi model 3D interaktif jaringan komputer.',
        icon: Icons.view_in_ar_rounded,
        iconColor: _C.iconPurple,
        iconBg: Color(0xFFEDDDFB),
      ),
      _StepItem(
        number: '5',
        title: 'Topologi Jaringan',
        desc: 'Rancang dan simulasikan berbagai topologi jaringan komputer.',
        icon: Icons.hub_rounded,
        iconColor: _C.iconIndigo,
        iconBg: Color(0xFFDEE1FB),
      ),
      _StepItem(
        number: '6',
        title: 'Evaluasi',
        desc: 'Uji pemahamanmu tentang materi jaringan komputer melalui kuis dan latihan soal.',
        icon: Icons.edit_document,
        iconColor: _C.iconTeal,
        iconBg: Color(0xFFDDF5F0),
      ),
      _StepItem(
        number: '7',
        title: 'Login',
        desc: 'Masuk dengan akunmu untuk menyimpan progres belajar dan mengakses fitur pribadi.',
        icon: Icons.login_rounded,
        iconColor: _C.iconOrange,
        iconBg: Color(0xFFFDEBDD),
      ),
      _StepItem(
        number: '8',
        title: 'Logout',
        desc: 'Keluar dari akun yang sedang digunakan untuk menjaga keamanan data pribadimu.',
        icon: Icons.logout_rounded,
        iconColor: _C.iconAmber,
        iconBg: Color(0xFFFEF6DD),
      ),
      _StepItem(
        number: '9',
        title: 'Tombol Kembali',
        desc: 'Ketuk ikon panah di pojok kiri atas untuk kembali ke halaman sebelumnya.',
        icon: Icons.arrow_back_ios_new_rounded,
        iconColor: _C.iconGrey,
        iconBg: Color(0xFFE3E8ED),
      ),
      _StepItem(
        number: '10',
        title: 'Profil Pengembang',
        desc: 'Lihat informasi lengkap tentang pembuat aplikasi ini, termasuk kontak dan media sosial.',
        icon: Icons.badge_rounded,
        iconColor: _C.iconCyan,
        iconBg: Color(0xFFDDF4F6),
      ),
    ];

    _cardPressed.addAll(List.filled(_steps.length, false));

    _bannerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    _pageCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
    _pageFade = CurvedAnimation(parent: _pageCtrl, curve: Curves.easeOut);

    _cardCtrls = List.generate(
      _steps.length,
      (_) => AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 450),
      ),
    );
    _cardSlides = _cardCtrls.map((c) =>
      Tween<Offset>(begin: const Offset(0, 0.22), end: Offset.zero)
          .animate(CurvedAnimation(parent: c, curve: Curves.easeOutBack)),
    ).toList();
    _cardFades = _cardCtrls.map((c) =>
      CurvedAnimation(parent: c, curve: Curves.easeOut),
    ).toList();

    _startCardAnimations();
  }

  void _startCardAnimations() async {
    for (int i = 0; i < _cardCtrls.length; i++) {
      _cardCtrls[i].reset();
      await Future.delayed(Duration(milliseconds: 80 + i * 80));
      if (mounted) _cardCtrls[i].forward();
    }
  }

  @override
  void dispose() {
    _bannerCtrl.dispose();
    _pageCtrl.dispose();
    for (final c in _cardCtrls) {
      c.dispose();
    }
    super.dispose();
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
          _buildHeader(context),
          Expanded(
            child: FadeTransition(
              opacity: _pageFade,
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  _scale(context, 20),
                  18,
                  _scale(context, 20),
                  30,
                ),
                child: Center(
                  child: ConstrainedBox(
                    // Batas lebar maksimum agar konten tidak terlalu
                    // melebar / renggang di layar besar seperti
                    // Pixel 9 Pro XL, sambil tetap responsif di layar kecil.
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildBanner(),
                        SizedBox(height: _scale(context, 24)),
                        _buildSectionLabel(),
                        SizedBox(height: _scale(context, 14)),
                        ..._buildStepList(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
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
        left: _scale(context, 22),
        right: _scale(context, 22),
        bottom: _scale(context, 24),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.maybePop(context),
            child: Container(
              width: _scale(context, 44),
              height: _scale(context, 44),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: Colors.white.withOpacity(0.14),
                border: Border.all(
                  color: Colors.white.withOpacity(0.25),
                  width: 1,
                ),
              ),
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.white,
                size: _scale(context, 18),
              ),
            ),
          ),
          SizedBox(width: _scale(context, 16)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Panduan Aplikasi",
                  style: GoogleFonts.poppins(
                    color: Colors.white.withOpacity(0.70),
                    fontSize: _scale(context, 11.5),
                    fontWeight: FontWeight.w400,
                  ),
                ),
                Text(
                  "Petunjuk",
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: _scale(context, 22),
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: _scale(context, 12),
              vertical: _scale(context, 6),
            ),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.16),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.white.withOpacity(0.22),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.lightbulb_rounded,
                    color: Colors.white, size: _scale(context, 13)),
                SizedBox(width: _scale(context, 5)),
                Text(
                  "${_steps.length} Menu",
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: _scale(context, 11),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ════════════════════════════════════════════
  //  BANNER — tinggi & teks menyesuaikan lebar layar
  // ════════════════════════════════════════════
  Widget _buildBanner() {
    final screenWidth = MediaQuery.of(context).size.width;
    final bannerHeight = (screenWidth * 0.38).clamp(148.0, 210.0);

    return NeumorphBox(
      borderRadius: 24,
      blurRadius: 20,
      distance: 8,
      child: Container(
        height: bannerHeight,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0F2460),
              Color(0xFF1A3A8F),
              Color(0xFF2B5BE8),
            ],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        clipBehavior: Clip.hardEdge,
        child: Stack(
          children: [
            // Animated painter (dekorasi kanan)
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _bannerCtrl,
                builder: (_, __) => CustomPaint(
                  painter: _PetunjukBannerPainter(_bannerCtrl.value),
                ),
              ),
            ),

            // ── Teks rata KIRI ──────────────────────────────
            Positioned.fill(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: _scale(context, 20),
                  vertical: _scale(context, 18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Badge label
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: _scale(context, 10),
                        vertical: _scale(context, 4),
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.18),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.touch_app_rounded,
                              color: Colors.white, size: _scale(context, 12)),
                          SizedBox(width: _scale(context, 5)),
                          Text(
                            "PANDUAN APP",
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: _scale(context, 9.5),
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1.1,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: _scale(context, 10)),

                    // Judul utama — rata kiri
                    Text(
                      "Kenali Semua Menu\ndi Aplikasi Ini 👆",
                      textAlign: TextAlign.left,
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: _scale(context, 17),
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                      ),
                    ),
                    SizedBox(height: _scale(context, 6)),

                    // Subtitle — rata kiri
                    Text(
                      "Pelajari menu di bawah untuk mulai belajar.",
                      textAlign: TextAlign.left,
                      style: GoogleFonts.poppins(
                        color: Colors.white.withOpacity(0.78),
                        fontSize: _scale(context, 10.5),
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

  Widget _buildSectionLabel() {
    return Row(
      children: [
        Container(
          width: 4,
          height: _scale(context, 18),
          decoration: BoxDecoration(
            color: _C.accent,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        SizedBox(width: _scale(context, 10)),
        Text(
          "Menu Petunjuk",
          style: GoogleFonts.poppins(
            fontSize: _scale(context, 13),
            fontWeight: FontWeight.w700,
            color: _C.textDark,
          ),
        ),
        SizedBox(width: _scale(context, 8)),
        Text(
          "— penjelasan setiap menu",
          style: GoogleFonts.poppins(
            fontSize: _scale(context, 11),
            color: _C.textGrey,
          ),
        ),
      ],
    );
  }

  List<Widget> _buildStepList() {
    final result = <Widget>[];
    for (int i = 0; i < _steps.length; i++) {
      result.add(
        SlideTransition(
          position: _cardSlides[i],
          child: FadeTransition(
            opacity: _cardFades[i],
            child: _buildStepTile(i, _steps[i]),
          ),
        ),
      );
      if (i < _steps.length - 1) {
        result.add(_buildConnector());
      }
    }
    return result;
  }

  Widget _buildConnector() {
    return Padding(
      padding: EdgeInsets.only(left: _scale(context, 38), top: 2, bottom: 2),
      child: Row(
        children: [
          Container(
            width: 2,
            height: _scale(context, 20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  _C.accent.withOpacity(0.35),
                  _C.accentGlow.withOpacity(0.10),
                ],
              ),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepTile(int i, _StepItem step) {
    final isSimulasi3D = step.number == '4';

    // Ukuran-ukuran responsif untuk tile
    final numberBox   = _scale(context, 32);
    final iconOuter    = _scale(context, 56);
    final iconInner    = _scale(context, 42);
    final iconSize     = _scale(context, 22);
    final titleSize    = _scale(context, 13.5);
    final descSize     = _scale(context, 11);
    final numberSize   = _scale(context, 13);

    // Item ini bersifat informatif saja (bagian dari
    // "Petunjuk"/panduan aplikasi). Ditekan hanya memberi efek
    // visual (press feedback) tanpa berpindah ke halaman lain —
    // fungsi navigasi ke halaman tujuan telah dihilangkan.
    // Tombol panah "next" di sisi kanan tile juga telah dihilangkan.
    return GestureDetector(
      onTapDown: (_) {
        HapticFeedback.lightImpact();
        setState(() => _cardPressed[i] = true);
      },
      onTapUp: (_) {
        setState(() => _cardPressed[i] = false);
      },
      onTapCancel: () => setState(() => _cardPressed[i] = false),
      child: NeumorphBox(
        borderRadius: 20,
        isPressed: _cardPressed[i],
        blurRadius: 16,
        distance: 7,
        child: Padding(
          padding: EdgeInsets.all(_scale(context, 14)),
          child: Row(
            children: [
              NeumorphInner(
                borderRadius: 12,
                child: SizedBox(
                  width: numberBox,
                  height: numberBox,
                  child: Center(
                    child: Text(
                      step.number,
                      style: GoogleFonts.poppins(
                        fontSize: numberSize,
                        fontWeight: FontWeight.w800,
                        color: _C.accent,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: _scale(context, 12)),

              NeumorphInner(
                borderRadius: 16,
                child: SizedBox(
                  width: iconOuter,
                  height: iconOuter,
                  child: Center(
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: iconInner,
                          height: iconInner,
                          decoration: BoxDecoration(
                            color: step.iconBg,
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Icon(
                            step.icon,
                            color: step.iconColor,
                            size: iconSize,
                          ),
                        ),
                        if (isSimulasi3D)
                          Positioned(
                            top: 2,
                            right: 2,
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: _scale(context, 4),
                                vertical: _scale(context, 1),
                              ),
                              decoration: BoxDecoration(
                                color: _C.iconPurple,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                "3D",
                                style: GoogleFonts.poppins(
                                  fontSize: _scale(context, 7),
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(width: _scale(context, 14)),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            step.title,
                            style: GoogleFonts.poppins(
                              fontSize: titleSize,
                              fontWeight: FontWeight.w700,
                              color: _C.textDark,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (isSimulasi3D) ...[
                          SizedBox(width: _scale(context, 6)),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: _scale(context, 7),
                              vertical: _scale(context, 2),
                            ),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  Color(0xFF7B1FA2),
                                  Color(0xFF4A7CEB),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ],
                      ],
                    ),
                    SizedBox(height: _scale(context, 3)),
                    Text(
                      step.desc,
                      style: GoogleFonts.poppins(
                        fontSize: descSize,
                        color: _C.textMid,
                        height: 1.5,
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