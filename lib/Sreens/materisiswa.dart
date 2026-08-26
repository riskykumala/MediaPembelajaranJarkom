import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'materi_webview_screen.dart';

// ─────────────────────────────────────────────
//  KONSTANTA WARNA — Neumorphism Blue Modern
//  (disamakan dengan tampilan MateriPage)
// ─────────────────────────────────────────────
class _C {
  static const bgBase      = Color(0xFFE8EDF5);
  static const shadowDark  = Color(0xFFC8D0E0);
  static const shadowLight = Color(0xFFFFFFFF);

  static const accent      = Color(0xFF2356C8);
  static const accentGlow  = Color(0xFF6B9EFF);

  static const headerTop   = Color(0xFF0A1A52);
  static const headerMid   = Color(0xFF142B80);
  static const headerBot   = Color(0xFF1E4AC4);

  static const textDark    = Color(0xFF1A237E);
  static const textMid     = Color(0xFF455A8A);
  static const textGrey    = Color(0xFF8A9BC0);
}

// ─────────────────────────────────────────────
//  NEUMORPHISM HELPERS
// ─────────────────────────────────────────────
class _NeumorphBox extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final bool isPressed;
  final double blurRadius;
  final double distance;

  const _NeumorphBox({
    required this.child,
    this.borderRadius = 20,
    this.isPressed = false,
    this.blurRadius = 18,
    this.distance = 7,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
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

class _NeumorphInner extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;

  const _NeumorphInner({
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
//  FLOAT ICON RIGHT — ikon melayang di hero banner
// ─────────────────────────────────────────────
class _FloatIconRight {
  final IconData icon;
  final double delay;
  final double amplitude;
  const _FloatIconRight({
    required this.icon,
    required this.delay,
    required this.amplitude,
  });
}

class _AnimatedFloatIconRight extends StatefulWidget {
  final _FloatIconRight data;
  final double iconSize;
  const _AnimatedFloatIconRight({required this.data, this.iconSize = 18});

  @override
  State<_AnimatedFloatIconRight> createState() =>
      _AnimatedFloatIconRightState();
}

class _AnimatedFloatIconRightState extends State<_AnimatedFloatIconRight>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _float;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration:
          Duration(milliseconds: 2400 + (widget.data.delay * 400).toInt()),
    );
    _float = Tween<double>(begin: -1.0, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
    Future.delayed(
      Duration(milliseconds: (widget.data.delay * 300).toInt()),
      () {
        if (mounted) _ctrl.repeat(reverse: true);
      },
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final boxSize = widget.iconSize + 16.0;
    return AnimatedBuilder(
      animation: _float,
      builder: (_, __) => Transform.translate(
        offset: Offset(0, _float.value * widget.data.amplitude),
        child: Transform.rotate(
          angle: _float.value * 0.05,
          child: Container(
            width: boxSize,
            height: boxSize,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.10),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.white.withOpacity(0.20),
                width: 1,
              ),
            ),
            child: Center(
              child: Icon(
                widget.data.icon,
                size: widget.iconSize,
                color: Colors.white.withOpacity(0.80),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  SHIMMER WAVE PAINTER (untuk header)
// ─────────────────────────────────────────────
class _WavePainter extends CustomPainter {
  final double phase;
  _WavePainter(this.phase);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.05)
      ..style = PaintingStyle.fill;

    for (int w = 0; w < 3; w++) {
      final path = Path();
      final amplitude = 10.0 - w * 2.5;
      final freq = 0.012 + w * 0.004;
      final phaseOffset = phase + w * math.pi / 1.5;
      path.moveTo(0, size.height * (0.55 + w * 0.10));
      for (double x = 0; x <= size.width; x++) {
        final y = size.height * (0.55 + w * 0.10) +
            math.sin(x * freq + phaseOffset) * amplitude;
        path.lineTo(x, y);
      }
      path.lineTo(size.width, size.height);
      path.lineTo(0, size.height);
      path.close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_WavePainter old) => old.phase != phase;
}

class _AnimatedHeaderWave extends StatefulWidget {
  final Widget child;
  const _AnimatedHeaderWave({required this.child});

  @override
  State<_AnimatedHeaderWave> createState() => _AnimatedHeaderWaveState();
}

class _AnimatedHeaderWaveState extends State<_AnimatedHeaderWave>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, child) {
        return CustomPaint(
          painter: _WavePainter(_ctrl.value * math.pi * 2),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

// ─────────────────────────────────────────────
//  MATERI BANNER PAINTER — glow + sparkle animasi
//  (gaya sama seperti _PetunjukBannerPainter pada
//  halaman Petunjuk: lingkaran cahaya lembut yang
//  "bernapas" + partikel sparkle yang berkedip)
// ─────────────────────────────────────────────
class _MateriBannerPainter extends CustomPainter {
  final double animValue;
  _MateriBannerPainter(this.animValue);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Lingkaran cahaya besar yang melayang pelan
    canvas.drawCircle(
      Offset(w * 0.90 + math.sin(animValue * math.pi * 2) * 5, h * 0.25),
      h * 0.85,
      Paint()..color = Colors.white.withOpacity(0.05),
    );
    canvas.drawCircle(
      Offset(w * 0.72 + math.cos(animValue * math.pi * 2) * 5, h * 0.80),
      h * 0.45,
      Paint()..color = Colors.white.withOpacity(0.07),
    );

    // Partikel sparkle berkedip di beberapa titik
    _drawSparkle(canvas, Offset(w * 0.55, h * 0.20), 4,
        Colors.white.withOpacity(0.65), animValue);
    _drawSparkle(canvas, Offset(w * 0.92, h * 0.68), 3,
        _C.accentGlow.withOpacity(0.75), animValue + 0.35);
    _drawSparkle(canvas, Offset(w * 0.66, h * 0.85), 2.5,
        Colors.white.withOpacity(0.5), animValue + 0.6);
  }

  void _drawSparkle(
      Canvas c, Offset center, double r, Color color, double anim) {
    final pulse = 0.7 + 0.3 * math.sin(anim * math.pi * 2);
    final paint = Paint()..color = color;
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
  bool shouldRepaint(_MateriBannerPainter old) => old.animValue != animValue;
}

// ─────────────────────────────────────────────
//  STAGGERED ENTRANCE — slide + fade bertahap
//  (gaya sama seperti animasi kartu langkah pada
//  halaman Petunjuk: setiap item muncul dengan
//  jeda berurutan agar terasa hidup)
// ─────────────────────────────────────────────
class _StaggeredEntrance extends StatefulWidget {
  final int index;
  final Widget child;
  const _StaggeredEntrance({
    super.key,
    required this.index,
    required this.child,
  });

  @override
  State<_StaggeredEntrance> createState() => _StaggeredEntranceState();
}

class _StaggeredEntranceState extends State<_StaggeredEntrance>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<Offset> _slide;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _slide = Tween<Offset>(begin: const Offset(0, 0.20), end: Offset.zero)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutBack));
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);

    Future.delayed(
      Duration(milliseconds: 60 + widget.index * 70),
      () {
        if (mounted) _ctrl.forward();
      },
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: _slide,
      child: FadeTransition(
        opacity: _fade,
        child: widget.child,
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  MAIN SCREEN
// ─────────────────────────────────────────────
class MateriSiswaScreen extends StatefulWidget {
  const MateriSiswaScreen({super.key});

  @override
  State<MateriSiswaScreen> createState() => _MateriSiswaScreenState();
}

class _MateriSiswaScreenState extends State<MateriSiswaScreen>
    with TickerProviderStateMixin {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final TextEditingController searchController = TextEditingController();

  // FIX: FocusNode eksplisit untuk kolom pencarian.
  // Dengan FocusNode sendiri, kita bisa memastikan fokus diminta secara
  // manual saat kotak disentuh, dan node ini tidak ikut "dibuang" saat
  // widget lain di atasnya dibangun ulang oleh StreamBuilder.
  final FocusNode searchFocusNode = FocusNode();

  String keyword = "";

  late AnimationController _pageCtrl;
  late Animation<double> _pageFade;

  // Controller animasi glow/sparkle pada hero banner
  // (setara dengan _bannerCtrl pada halaman Petunjuk)
  late AnimationController _bannerCtrl;

  // Ikon melayang di hero banner
  static const List<_FloatIconRight> _floatIconsRight = [
    _FloatIconRight(icon: Icons.menu_book_rounded,     delay: 0.0, amplitude: 5),
    _FloatIconRight(icon: Icons.description_rounded,   delay: 0.9, amplitude: 7),
    _FloatIconRight(icon: Icons.class_rounded,         delay: 0.5, amplitude: 6),
    _FloatIconRight(icon: Icons.library_books_rounded, delay: 1.5, amplitude: 5),
    _FloatIconRight(icon: Icons.school_rounded,         delay: 1.1, amplitude: 6),
  ];

  CollectionReference<Map<String, dynamic>> get materiCollection =>
      firestore.collection('materi');

  @override
  void initState() {
    super.initState();
    _pageCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _pageFade = CurvedAnimation(parent: _pageCtrl, curve: Curves.easeOut);
    _pageCtrl.forward();

    _bannerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    searchController.dispose();
    searchFocusNode.dispose();
    _pageCtrl.dispose();
    _bannerCtrl.dispose();
    super.dispose();
  }

  String _formatTanggal(dynamic value) {
    if (value == null) return '';
    if (value is Timestamp) {
      final dt = value.toDate();
      return "${dt.day.toString().padLeft(2, '0')}/"
          "${dt.month.toString().padLeft(2, '0')}/"
          "${dt.year}";
    }
    return value.toString();
  }

  // Navigasi ke halaman WebView internal (tetap di dalam aplikasi)
  void _bukaLink(String url, String judul) {
    if (url.isEmpty) return;
    final uri = Uri.tryParse(url);
    if (uri == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Link materi tidak valid")),
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MateriWebViewScreen(url: url, title: judul),
      ),
    );
  }

  void _lihatDetail(Map<String, dynamic> data) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: _C.bgBase,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        final link = data['link_materi']?.toString() ?? '';
        final judul = data['judul_materi']?.toString() ?? '';

        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 14,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Drag handle
                Center(
                  child: Container(
                    width: 42,
                    height: 5,
                    margin: const EdgeInsets.only(bottom: 18),
                    decoration: BoxDecoration(
                      color: _C.textGrey.withOpacity(0.4),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                Text(
                  judul,
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: _C.textDark,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.calendar_today_rounded,
                        size: 12, color: _C.textGrey),
                    const SizedBox(width: 6),
                    Text(
                      _formatTanggal(data['created_at']),
                      style: GoogleFonts.poppins(
                        color: _C.textGrey,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _NeumorphInner(
                  borderRadius: 16,
                  padding: const EdgeInsets.all(14),
                  child: Text(
                    data['deskripsi']?.toString() ?? '',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      height: 1.6,
                      color: _C.textMid,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                if (link.isNotEmpty)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context); // tutup bottom sheet dulu
                        _bukaLink(link, judul);
                      },
                      icon: const Icon(Icons.open_in_new_rounded, size: 18),
                      label: Text(
                        "Buka Materi",
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _C.accent,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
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
      resizeToAvoidBottomInset: true,
      body: Column(
        children: [
          _buildHeader(context),
          Expanded(
            child: FadeTransition(
              opacity: _pageFade,
              // FIX: SingleChildScrollView + search field sekarang berada
              // DI LUAR builder milik StreamBuilder. Sebelumnya, seluruh
              // kolom pencarian ikut dibangun ulang setiap kali Firestore
              // mengirim snapshot baru (termasuk saat status masih
              // ConnectionState.waiting → tampilan diganti total menjadi
              // CircularProgressIndicator). Itu berisiko membuat elemen
              // TextField sempat "hilang" dari tree tepat saat disentuh,
              // sehingga permintaan fokus/keyboard tidak pernah sampai.
              // Sekarang search field selalu ada & stabil di tree; yang
              // dibungkus StreamBuilder hanya bagian yang memang butuh
              // data (hero banner & daftar materi).
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                      stream: materiCollection.snapshots(),
                      builder: (context, snapshot) {
                        final total = snapshot.data?.docs.length ?? 0;
                        return _buildHeroBanner(total);
                      },
                    ),
                    const SizedBox(height: 22),
                    _buildSearchField(),
                    const SizedBox(height: 22),
                    StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                      stream: materiCollection.orderBy('urutan').snapshots(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                                ConnectionState.waiting &&
                            !snapshot.hasData) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 60),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }

                        if (snapshot.hasError) {
                          return Center(
                            child: Text(
                              "Terjadi kesalahan: ${snapshot.error}",
                              style: GoogleFonts.poppins(color: _C.textMid),
                            ),
                          );
                        }

                        final docs = snapshot.data?.docs ?? [];

                        final filtered = docs.where((doc) {
                          final data = doc.data();
                          final judul = (data['judul_materi'] ?? '')
                              .toString()
                              .toLowerCase();
                          return judul.contains(keyword);
                        }).toList();

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildSectionLabel(docs.length),
                            const SizedBox(height: 14),
                            if (docs.isEmpty)
                              _buildEmptyState("Belum ada materi")
                            else if (filtered.isEmpty)
                              _buildEmptyState("Materi tidak ditemukan")
                            else
                              ..._buildMateriList(filtered),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ════════════════════════════════════════════
  //  HEADER — dengan wave animasi
  // ════════════════════════════════════════════
  Widget _buildHeader(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_C.headerTop, _C.headerMid, _C.headerBot],
          stops: [0.0, 0.45, 1.0],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(36),
          bottomRight: Radius.circular(36),
        ),
      ),
      child: _AnimatedHeaderWave(
        child: Padding(
          padding: EdgeInsets.only(
            top: topPad + 18,
            left: 22,
            right: 22,
            bottom: 26,
          ),
          child: Row(
            children: [
              // Back button
              GestureDetector(
                onTap: () => Navigator.maybePop(context),
                child: Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    color: Colors.white.withOpacity(0.13),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.22),
                      width: 1,
                    ),
                  ),
                  child: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Materi Pembelajaran",
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.22),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.menu_book_rounded,
                        color: Colors.white, size: 13),
                    const SizedBox(width: 5),
                    StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                      stream: materiCollection.snapshots(),
                      builder: (context, snapshot) {
                        final count = snapshot.data?.docs.length ?? 0;
                        return Text(
                          "$count Materi",
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        );
                      },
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

  // ════════════════════════════════════════════
  //  HERO BANNER — glow/sparkle painter (gaya
  //  Petunjuk) + ikon melayang di sisi kanan
  // ════════════════════════════════════════════
  Widget _buildHeroBanner(int total) {
    return _NeumorphBox(
      borderRadius: 28,
      blurRadius: 22,
      distance: 9,
      child: Container(
        height: 148,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0A1A52),
              Color(0xFF132870),
              Color(0xFF1E48C8),
              Color(0xFF2B62E8),
            ],
            stops: [0.0, 0.35, 0.70, 1.0],
          ),
        ),
        clipBehavior: Clip.hardEdge,
        child: Stack(
          children: [
            // ── Latar glow + sparkle animasi (gaya Petunjuk)
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _bannerCtrl,
                builder: (_, __) => CustomPaint(
                  painter: _MateriBannerPainter(_bannerCtrl.value),
                ),
              ),
            ),

            // ── Layout utama: teks kiri + grid ikon kanan
            Positioned.fill(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // ── Sisi kiri: teks
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(
                          left: 20, top: 20, bottom: 20),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.16),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.school_rounded,
                                    color: Colors.white, size: 11),
                                const SizedBox(width: 5),
                                Text(
                                  "$total MATERI  •  TERSEDIA",
                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.0,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            "Belajar\nJadi Mudah",
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                              height: 1.15,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            "Pilih materi & mulai belajar.",
                            style: GoogleFonts.poppins(
                              color: Colors.white.withOpacity(0.68),
                              fontSize: 10.5,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // ── Sisi kanan: grid 2×2 + 1 tengah
                  Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: SizedBox(
                      width: 110,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Baris atas: 2 ikon
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _AnimatedFloatIconRight(
                                data: _floatIconsRight[0],
                                iconSize: 17,
                              ),
                              _AnimatedFloatIconRight(
                                data: _floatIconsRight[1],
                                iconSize: 17,
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          // Baris tengah: 1 ikon besar (tengah)
                          Center(
                            child: _AnimatedFloatIconRight(
                              data: _floatIconsRight[4],
                              iconSize: 22,
                            ),
                          ),
                          const SizedBox(height: 6),
                          // Baris bawah: 2 ikon
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _AnimatedFloatIconRight(
                                data: _floatIconsRight[2],
                                iconSize: 17,
                              ),
                              _AnimatedFloatIconRight(
                                data: _floatIconsRight[3],
                                iconSize: 17,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ════════════════════════════════════════════
  //  SEARCH FIELD — bergaya neumorphism
  // ════════════════════════════════════════════
  Widget _buildSearchField() {
    return _NeumorphBox(
      borderRadius: 18,
      blurRadius: 14,
      distance: 6,
      child: GestureDetector(
        // FIX: behavior opaque memastikan seluruh area kotak (termasuk
        // padding di sekitar teks) dianggap "solid" untuk sentuhan, lalu
        // kita panggil requestFocus secara eksplisit ke FocusNode milik
        // TextField. Ini jaring pengaman tambahan di luar tap bawaan
        // TextField itu sendiri.
        behavior: HitTestBehavior.opaque,
        onTap: () {
          if (!searchFocusNode.hasFocus) {
            searchFocusNode.requestFocus();
          }
        },
        child: TextField(
          key: const ValueKey('search_materi_field'),
          controller: searchController,
          focusNode: searchFocusNode,
          onChanged: (value) {
            setState(() {
              keyword = value.toLowerCase();
            });
          },
          style: GoogleFonts.poppins(fontSize: 13.5, color: _C.textDark),
          decoration: InputDecoration(
            hintText: "Cari materi...",
            hintStyle: GoogleFonts.poppins(color: _C.textGrey, fontSize: 13.5),
            prefixIcon: const Icon(Icons.search_rounded, color: _C.textGrey),
            suffixIcon: keyword.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.close_rounded,
                        color: _C.textGrey, size: 18),
                    onPressed: () {
                      searchController.clear();
                      setState(() => keyword = "");
                      searchFocusNode.requestFocus();
                    },
                  )
                : null,
            filled: true,
            fillColor: Colors.transparent,
            contentPadding:
                const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ),
    );
  }

  // ════════════════════════════════════════════
  //  SECTION LABEL
  // ════════════════════════════════════════════
  Widget _buildSectionLabel(int total) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [_C.accentGlow, _C.accent],
            ),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          "Daftar Materi",
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: _C.textDark,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          "— $total tersedia",
          style: GoogleFonts.poppins(
            fontSize: 11,
            color: _C.textGrey,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(String message) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 60),
      child: Center(
        child: Column(
          children: [
            const Icon(Icons.menu_book_outlined, size: 42, color: _C.textGrey),
            const SizedBox(height: 12),
            Text(
              message,
              style: GoogleFonts.poppins(color: _C.textGrey, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  // ════════════════════════════════════════════
  //  MATERI LIST — setiap tile muncul dengan animasi
  //  slide + fade bertahap (gaya sama seperti kartu
  //  langkah pada halaman Petunjuk)
  // ════════════════════════════════════════════
  List<Widget> _buildMateriList(
      List<QueryDocumentSnapshot<Map<String, dynamic>>> filtered) {
    return List.generate(filtered.length, (i) {
      final doc = filtered[i];
      final data = doc.data();
      final link = data['link_materi']?.toString() ?? '';

      return Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: _StaggeredEntrance(
          key: ValueKey('materi_entrance_${doc.id}'),
          index: i,
          child: _MateriTile(
            judul: data['judul_materi']?.toString() ?? '',
            deskripsi: data['deskripsi']?.toString() ?? '',
            hasLink: link.isNotEmpty,
            onTap: () => _lihatDetail(data),
          ),
        ),
      );
    });
  }
}

// ─────────────────────────────────────────────
//  KARTU MATERI — dengan efek pressed neumorphism
// ─────────────────────────────────────────────
class _MateriTile extends StatefulWidget {
  final String judul;
  final String deskripsi;
  final bool hasLink;
  final VoidCallback onTap;

  const _MateriTile({
    required this.judul,
    required this.deskripsi,
    required this.hasLink,
    required this.onTap,
  });

  @override
  State<_MateriTile> createState() => _MateriTileState();
}

class _MateriTileState extends State<_MateriTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        HapticFeedback.lightImpact();
        setState(() => _pressed = true);
      },
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: _NeumorphBox(
        borderRadius: 22,
        isPressed: _pressed,
        blurRadius: 16,
        distance: 7,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              _NeumorphInner(
                borderRadius: 16,
                child: SizedBox(
                  width: 56,
                  height: 56,
                  child: Center(
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: _C.accent.withOpacity(0.10),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.menu_book_rounded,
                        color: _C.accent,
                        size: 22,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.judul,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: _C.textDark,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      widget.deskripsi,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 11.5,
                        color: _C.textMid,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (widget.hasLink)
                const _NeumorphInner(
                  borderRadius: 12,
                  child: SizedBox(
                    width: 36,
                    height: 36,
                    child: Icon(
                      Icons.link_rounded,
                      size: 16,
                      color: _C.textGrey,
                    ),
                  ),
                )
              else
                const _NeumorphInner(
                  borderRadius: 12,
                  child: SizedBox(
                    width: 36,
                    height: 36,
                    child: Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 14,
                      color: _C.textGrey,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}