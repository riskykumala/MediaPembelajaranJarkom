import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

// <-- import halaman player (sesuaikan dengan path proyekmu)
import 'package:project_mp/Sreens/video_player.dart';

// ═══════════════════════════════════════════════════════════════
//  MODEL & REPOSITORY
// ═══════════════════════════════════════════════════════════════
class VideoModel {
  final String id;
  final String judulVideo;
  final String deskripsi;
  final String videoUrl;
  final String durasi;
  final int urutan;
  final Timestamp? createdAt;

  const VideoModel({
    required this.id,
    required this.judulVideo,
    required this.deskripsi,
    required this.videoUrl,
    required this.durasi,
    required this.urutan,
    this.createdAt,
  });

  String get resolvedThumbnail {
    final id = extractYoutubeId(videoUrl);
    return id != null ? 'https://img.youtube.com/vi/$id/hqdefault.jpg' : '';
  }

  factory VideoModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? <String, dynamic>{};
    return VideoModel(
      id: doc.id,
      judulVideo: (d['judul_video']?.toString() ?? '').trim(),
      deskripsi: (d['deskripsi']?.toString() ?? '').trim(),
      videoUrl: (d['video_url']?.toString() ?? '').trim(),
      durasi: (d['durasi']?.toString() ?? '').trim(),
      urutan: (d['urutan'] as num?)?.toInt() ?? 0,
      createdAt: d['createdat'] as Timestamp?,
    );
  }
}

String? extractYoutubeId(String url) {
  final patterns = [
    RegExp(r'youtube\.com/watch\?v=([a-zA-Z0-9_-]{11})'),
    RegExp(r'youtu\.be/([a-zA-Z0-9_-]{11})'),
    RegExp(r'youtube\.com/embed/([a-zA-Z0-9_-]{11})'),
    RegExp(r'youtube\.com/shorts/([a-zA-Z0-9_-]{11})'),
  ];
  for (final pattern in patterns) {
    final match = pattern.firstMatch(url);
    if (match != null) return match.group(1);
  }
  return null;
}

class VideoRepository {
  VideoRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _col =>
      _firestore.collection('video');

  Stream<List<VideoModel>> watchVideo() {
    return _col
        .orderBy('urutan')
        .snapshots()
        .map((snap) => snap.docs.map(VideoModel.fromDoc).toList());
  }
}

// ═══════════════════════════════════════════════════════════════
//  KONSTANTA WARNA — Neumorphism Blue Modern
//  (disamakan dengan tampilan MateriSiswaScreen)
// ═══════════════════════════════════════════════════════════════
class _C {
  static const bgBase = Color(0xFFE8EDF5);
  static const shadowDark = Color(0xFFC8D0E0);
  static const shadowLight = Color(0xFFFFFFFF);

  static const accent = Color(0xFF2356C8);
  static const accentGlow = Color(0xFF6B9EFF);

  static const headerTop = Color(0xFF0A1A52);
  static const headerMid = Color(0xFF142B80);
  static const headerBot = Color(0xFF1E4AC4);

  static const textDark = Color(0xFF1A237E);
  static const textMid = Color(0xFF455A8A);
  static const textGrey = Color(0xFF8A9BC0);

  static const List<Color> cardAccents = [
    Color(0xFF2563EB), // blue
    Color(0xFF7C3AED), // purple
    Color(0xFF059669), // emerald
    Color(0xFFF59E0B), // amber
    Color(0xFFEC4899), // pink
    Color(0xFF0891B2), // cyan
    Color(0xFFDC2626), // red
    Color(0xFF65A30D), // lime
  ];

  static const List<String> cardImages = [
    'assets/images/dasar jaringan.png',
    'assets/images/internet.png',
    'assets/images/perangkat.png',
    'assets/images/topologi jaringan.png',
  ];

  static Color accentForIndex(int index) =>
      cardAccents[index % cardAccents.length];

  static String imageForIndex(int index) =>
      cardImages[index % cardImages.length];
}

// ═══════════════════════════════════════════════════════════════
//  BREAKPOINTS RESPONSIF
// ═══════════════════════════════════════════════════════════════
class VideoBreakpoints {
  static const double tablet = 600;
  static const double desktop = 1200;
  static const double maxContentWidth = 900;

  static double horizontalPaddingFor(double width) {
    if (width >= desktop) return 32;
    if (width >= tablet) return 24;
    return 20;
  }
}

// ═══════════════════════════════════════════════════════════════
//  NEUMORPHISM HELPERS
// ═══════════════════════════════════════════════════════════════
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

  const _NeumorphInner({
    required this.child,
    this.borderRadius = 16,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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

// ═══════════════════════════════════════════════════════════════
//  FLOAT ICON — ikon melayang di hero banner
// ═══════════════════════════════════════════════════════════════
class _FloatIcon {
  final IconData icon;
  final double delay;
  final double amplitude;
  const _FloatIcon({
    required this.icon,
    required this.delay,
    required this.amplitude,
  });
}

class _AnimatedFloatIcon extends StatefulWidget {
  final _FloatIcon data;
  final double iconSize;
  const _AnimatedFloatIcon({required this.data, this.iconSize = 18});

  @override
  State<_AnimatedFloatIcon> createState() => _AnimatedFloatIconState();
}

class _AnimatedFloatIconState extends State<_AnimatedFloatIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _float;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 2400 + (widget.data.delay * 400).toInt()),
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

// ═══════════════════════════════════════════════════════════════
//  WAVE PAINTER (untuk header) — animasi gelombang
// ═══════════════════════════════════════════════════════════════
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

// ═══════════════════════════════════════════════════════════════
//  ORBIT RING PAINTER (dekorasi hero banner)
// ═══════════════════════════════════════════════════════════════
class _OrbitPainter extends CustomPainter {
  final double angle;
  _OrbitPainter(this.angle);

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width * 0.78;
    final cy = size.height * 0.50;

    canvas.drawCircle(
      Offset(cx, cy),
      46,
      Paint()
        ..color = Colors.white.withOpacity(0.08)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    canvas.drawCircle(
      Offset(cx, cy),
      30,
      Paint()
        ..color = Colors.white.withOpacity(0.06)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    final bx = cx + 46 * math.cos(angle);
    final by = cy + 46 * math.sin(angle);
    canvas.drawCircle(
        Offset(bx, by), 4, Paint()..color = Colors.white.withOpacity(0.55));

    final sx = cx + 30 * math.cos(-angle * 1.4);
    final sy = cy + 30 * math.sin(-angle * 1.4);
    canvas.drawCircle(
        Offset(sx, sy), 2.5, Paint()..color = Colors.white.withOpacity(0.40));
  }

  @override
  bool shouldRepaint(_OrbitPainter old) => old.angle != angle;
}

class _AnimatedOrbit extends StatefulWidget {
  final Widget child;
  const _AnimatedOrbit({required this.child});

  @override
  State<_AnimatedOrbit> createState() => _AnimatedOrbitState();
}

class _AnimatedOrbitState extends State<_AnimatedOrbit>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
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
      builder: (_, child) => CustomPaint(
        painter: _OrbitPainter(_ctrl.value * math.pi * 2),
        child: child,
      ),
      child: widget.child,
    );
  }
}

// ═══════════════════════════════════════════════════════════════
//  STAGGERED ENTRANCE — slide + fade bertahap
//  (sama seperti animasi kartu materi pada MateriSiswaScreen —
//  setiap item muncul dengan jeda berurutan agar terasa hidup)
// ═══════════════════════════════════════════════════════════════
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

// ═══════════════════════════════════════════════════════════════
//  MAIN PAGE
// ═══════════════════════════════════════════════════════════════
class VideoPage extends StatefulWidget {
  const VideoPage({super.key});

  @override
  State<VideoPage> createState() => _VideoPageState();
}

class _VideoPageState extends State<VideoPage> with TickerProviderStateMixin {
  String _searchQuery = '';
  bool _sortDescending = false;
  final TextEditingController _searchController = TextEditingController();

  // FIX: FocusNode eksplisit untuk kolom pencarian video — sama seperti
  // pada MateriSiswaScreen. Dengan node sendiri, fokus bisa diminta
  // secara manual saat kotak disentuh, dan tidak ikut "hilang" saat
  // bagian lain di tree dibangun ulang oleh StreamBuilder.
  final FocusNode _searchFocusNode = FocusNode();

  final VideoRepository _repo = VideoRepository();

  // FIX: stream di-cache sekali di initState, bukan dipanggil ulang
  // (_repo.watchVideo()) setiap kali build(). Dengan begitu, dua
  // StreamBuilder di bawah ini berbagi satu listener yang sama, dan
  // widget tidak resubscribe listener baru pada tiap rebuild.
  late final Stream<List<VideoModel>> _videoStream;

  late AnimationController _pageCtrl;
  late Animation<double> _pageFade;

  // Ikon melayang di hero banner (bertema video/belajar)
  static const List<_FloatIcon> _floatIcons = [
    _FloatIcon(icon: Icons.play_circle_fill_rounded, delay: 0.0, amplitude: 5),
    _FloatIcon(icon: Icons.ondemand_video_rounded, delay: 0.9, amplitude: 7),
    _FloatIcon(icon: Icons.smart_display_rounded, delay: 0.5, amplitude: 6),
    _FloatIcon(icon: Icons.subscriptions_rounded, delay: 1.5, amplitude: 5),
    _FloatIcon(icon: Icons.video_library_rounded, delay: 1.1, amplitude: 6),
  ];

  @override
  void initState() {
    super.initState();
    _videoStream = _repo.watchVideo();
    _pageCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _pageFade = CurvedAnimation(parent: _pageCtrl, curve: Curves.easeOut);
    _pageCtrl.forward();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    _pageCtrl.dispose();
    super.dispose();
  }

  void _putarVideo(BuildContext context, String url, String judul) {
    final videoId = extractYoutubeId(url);

    if (videoId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Link video tidak valid: $judul'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.red.shade400,
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => VideoPlayerScreen(videoId: videoId, judulVideo: judul),
      ),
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
              // FIX: LayoutBuilder + SingleChildScrollView + hero banner +
              // search/sort bar sekarang berada DI LUAR builder milik
              // StreamBuilder. Sebelumnya, seluruh isi halaman (termasuk
              // TextField pencarian) ada di dalam builder StreamBuilder,
              // sehingga saat status masih ConnectionState.waiting atau
              // error, tampilan diganti total menjadi shimmer/error state
              // yang TIDAK memiliki search field sama sekali. Itu berisiko
              // membuat elemen TextField sempat "hilang" dari tree tepat
              // saat disentuh, sehingga permintaan fokus/keyboard tidak
              // pernah sampai. Sekarang search field selalu ada & stabil
              // di tree; yang dibungkus StreamBuilder hanya bagian yang
              // memang butuh data (hero banner & daftar video).
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;
                  final hPad = VideoBreakpoints.horizontalPaddingFor(width);

                  return SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: EdgeInsets.fromLTRB(hPad, 20, hPad, 32),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: VideoBreakpoints.maxContentWidth,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            StreamBuilder<List<VideoModel>>(
                              stream: _videoStream,
                              builder: (context, snapshot) {
                                final total = snapshot.data?.length ?? 0;
                                return _buildHeroBanner(total);
                              },
                            ),
                            const SizedBox(height: 22),
                            _buildSearchAndSortBar(),
                            const SizedBox(height: 22),
                            StreamBuilder<List<VideoModel>>(
                              stream: _videoStream,
                              builder: (context, snapshot) {
                                if (snapshot.connectionState ==
                                        ConnectionState.waiting &&
                                    !snapshot.hasData) {
                                  return _buildShimmerList();
                                }
                                if (snapshot.hasError) {
                                  return _buildErrorState();
                                }

                                final videos = snapshot.data ?? [];

                                var filteredVideos = _searchQuery.isEmpty
                                    ? videos
                                    : videos.where((v) {
                                        final judul =
                                            v.judulVideo.toLowerCase();
                                        final deskripsi =
                                            v.deskripsi.toLowerCase();
                                        final q = _searchQuery.toLowerCase();
                                        return judul.contains(q) ||
                                            deskripsi.contains(q);
                                      }).toList();

                                if (_sortDescending) {
                                  filteredVideos =
                                      filteredVideos.reversed.toList();
                                }

                                return Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    _buildSectionLabel(filteredVideos.length),
                                    const SizedBox(height: 14),
                                    if (videos.isEmpty)
                                      _buildEmptyState(
                                          'Belum ada video tersedia')
                                    else if (filteredVideos.isEmpty)
                                      _buildEmptyState(
                                          'Video tidak ditemukan',
                                          isSearch: true)
                                    else
                                      ..._buildVideoList(filteredVideos),
                                  ],
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  //  HEADER — navy gradient + animasi wave (sama seperti MateriSiswa)
  // ═══════════════════════════════════════════════════════════════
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
                      "Video Pembelajaran",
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
              StreamBuilder<List<VideoModel>>(
                stream: _videoStream,
                builder: (context, snapshot) {
                  final count = snapshot.hasData ? snapshot.data!.length : 0;
                  return Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 13, vertical: 7),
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
                        const Icon(Icons.video_library_rounded,
                            color: Colors.white, size: 13),
                        const SizedBox(width: 5),
                        Text(
                          "$count Video",
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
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

  // ═══════════════════════════════════════════════════════════════
  //  HERO BANNER — ikon melayang + orbit animasi (bertema video)
  // ═══════════════════════════════════════════════════════════════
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
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            const Positioned.fill(
              child: _AnimatedOrbit(child: SizedBox.expand()),
            ),
            Positioned.fill(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Padding(
                      padding:
                          const EdgeInsets.only(left: 20, top: 20, bottom: 20),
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
                                const Icon(Icons.play_circle_fill_rounded,
                                    color: Colors.white, size: 11),
                                const SizedBox(width: 5),
                                Text(
                                  "$total VIDEO  •  TERSEDIA",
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
                            "Tonton &\nPahami Materi",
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
                            "Pilih video & mulai belajar.",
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
                  Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: SizedBox(
                      width: 110,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _AnimatedFloatIcon(
                                data: _floatIcons[0],
                                iconSize: 17,
                              ),
                              _AnimatedFloatIcon(
                                data: _floatIcons[1],
                                iconSize: 17,
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Center(
                            child: _AnimatedFloatIcon(
                              data: _floatIcons[4],
                              iconSize: 22,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _AnimatedFloatIcon(
                                data: _floatIcons[2],
                                iconSize: 17,
                              ),
                              _AnimatedFloatIcon(
                                data: _floatIcons[3],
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

  // ═══════════════════════════════════════════════════════════════
  //  SEARCH & SORT BAR
  // ═══════════════════════════════════════════════════════════════
  Widget _buildSearchAndSortBar() {
    return Row(
      children: [
        Expanded(
          child: _NeumorphBox(
            borderRadius: 18,
            blurRadius: 14,
            distance: 6,
            child: GestureDetector(
              // FIX: sama seperti MateriSiswaScreen — behavior opaque
              // memastikan seluruh area kotak dianggap solid untuk
              // sentuhan, lalu memaksa permintaan fokus ke FocusNode
              // milik TextField sebagai jaring pengaman tambahan.
              behavior: HitTestBehavior.opaque,
              onTap: () {
                if (!_searchFocusNode.hasFocus) {
                  _searchFocusNode.requestFocus();
                }
              },
              child: TextField(
                key: const ValueKey('search_video_field'),
                controller: _searchController,
                focusNode: _searchFocusNode,
                onChanged: (value) => setState(() => _searchQuery = value),
                style: GoogleFonts.poppins(fontSize: 13.5, color: _C.textDark),
                decoration: InputDecoration(
                  hintText: "Cari video...",
                  hintStyle:
                      GoogleFonts.poppins(color: _C.textGrey, fontSize: 13.5),
                  prefixIcon:
                      const Icon(Icons.search_rounded, color: _C.textGrey),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close_rounded,
                              color: _C.textGrey, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                            _searchFocusNode.requestFocus();
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: Colors.transparent,
                  contentPadding: const EdgeInsets.symmetric(
                      vertical: 14, horizontal: 4),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        _buildSortToggle(),
      ],
    );
  }

  Widget _buildSortToggle() {
    return Tooltip(
      message: _sortDescending
          ? 'Urutan: Terbaru ke Awal'
          : 'Urutan: Awal ke Terbaru',
      child: GestureDetector(
        onTap: () {
          HapticFeedback.lightImpact();
          setState(() => _sortDescending = !_sortDescending);
        },
        child: _NeumorphBox(
          borderRadius: 18,
          blurRadius: 14,
          distance: 6,
          child: SizedBox(
            height: 52,
            width: 52,
            child: AnimatedRotation(
              duration: const Duration(milliseconds: 250),
              turns: _sortDescending ? 0.5 : 0,
              child: const Icon(
                Icons.swap_vert_rounded,
                color: _C.accent,
                size: 22,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  //  SECTION LABEL
  // ═══════════════════════════════════════════════════════════════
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
          "Daftar Video",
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

  // ═══════════════════════════════════════════════════════════════
  //  EMPTY / ERROR STATES
  // ═══════════════════════════════════════════════════════════════
  Widget _buildEmptyState(String message, {bool isSearch = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 60),
      child: Center(
        child: Column(
          children: [
            Icon(
              isSearch
                  ? Icons.search_off_rounded
                  : Icons.video_library_outlined,
              size: 42,
              color: _C.textGrey,
            ),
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

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline_rounded, color: Colors.red.shade300, size: 48),
          const SizedBox(height: 12),
          Text(
            'Gagal memuat video',
            style: GoogleFonts.poppins(color: _C.textGrey, fontSize: 15),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => setState(() {}),
            child: Text(
              'Coba Lagi',
              style: GoogleFonts.poppins(color: _C.accent),
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  //  SHIMMER (skeleton loading)
  //  FIX: sekarang hanya mengembalikan daftar tile shimmer (Column),
  //  tanpa LayoutBuilder/Center/ConstrainedBox sendiri — karena posisi
  //  pemanggilannya sekarang sudah berada di dalam LayoutBuilder +
  //  ConstrainedBox milik build() utama. Ini mencegah padding/constraint
  //  dobel seperti pada versi sebelumnya.
  // ═══════════════════════════════════════════════════════════════
  Widget _buildShimmerList() {
    return Column(
      children: List.generate(
        5,
        (index) => const Padding(
          padding: EdgeInsets.only(bottom: 14),
          child: _ShimmerTile(),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  //  VIDEO LIST
  //  FIX: setiap tile sekarang dibungkus _StaggeredEntrance — animasi
  //  slide + fade bertahap yang sama seperti pada daftar materi di
  //  MateriSiswaScreen. Setiap item muncul dengan jeda berurutan
  //  berdasarkan index-nya, sehingga terasa hidup saat halaman video
  //  pertama kali dibuka atau saat hasil pencarian/urutan berubah.
  // ═══════════════════════════════════════════════════════════════
  List<Widget> _buildVideoList(List<VideoModel> videos) {
    return List.generate(videos.length, (index) {
      final video = videos[index];
      final accent = _C.accentForIndex(index);
      final imageAsset = _C.imageForIndex(index);
      final heroTag = 'video-thumb-${video.id}';

      return Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: _StaggeredEntrance(
          key: ValueKey('video_entrance_${video.id}'),
          index: index,
          child: _VideoTile(
            video: video,
            accent: accent,
            imageAsset: imageAsset,
            heroTag: heroTag,
            onTap: () =>
                _putarVideo(context, video.videoUrl, video.judulVideo),
          ),
        ),
      );
    });
  }
}

// ═══════════════════════════════════════════════════════════════
//  SHIMMER TILE
// ═══════════════════════════════════════════════════════════════
class _ShimmerTile extends StatefulWidget {
  const _ShimmerTile();

  @override
  State<_ShimmerTile> createState() => _ShimmerTileState();
}

class _ShimmerTileState extends State<_ShimmerTile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _bar({double? width, double height = 12}) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _controller.value;
        return ShaderMask(
          shaderCallback: (bounds) {
            return LinearGradient(
              begin: Alignment(-1 + 3 * t, 0),
              end: Alignment(0 + 3 * t, 0),
              colors: [
                Colors.grey.shade200,
                Colors.grey.shade100,
                Colors.grey.shade200,
              ],
              stops: const [0.35, 0.5, 0.65],
            ).createShader(bounds);
          },
          child: child,
        );
      },
      child: _NeumorphBox(
        borderRadius: 22,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 92,
                height: 92,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        _bar(width: 70, height: 16),
                        const Spacer(),
                        _bar(width: 30, height: 30),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _bar(width: double.infinity, height: 14),
                    const SizedBox(height: 6),
                    _bar(width: 120, height: 14),
                    const SizedBox(height: 10),
                    _bar(width: 90, height: 18),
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

// ═══════════════════════════════════════════════════════════════
//  VIDEO TILE (LIST VERSION) — kartu neumorphism dengan efek pressed
// ═══════════════════════════════════════════════════════════════
class _VideoTile extends StatefulWidget {
  final VideoModel video;
  final Color accent;
  final String imageAsset;
  final String heroTag;
  final VoidCallback onTap;

  const _VideoTile({
    required this.video,
    required this.accent,
    required this.imageAsset,
    required this.heroTag,
    required this.onTap,
  });

  @override
  State<_VideoTile> createState() => _VideoTileState();
}

class _VideoTileState extends State<_VideoTile> {
  bool _isPressed = false;

  Widget _buildImageFallback(Color accent) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [accent.withOpacity(0.65), accent],
        ),
      ),
      child: Icon(
        Icons.play_lesson_rounded,
        color: Colors.white.withOpacity(0.4),
        size: 30,
      ),
    );
  }

  Widget _chip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: color),
          const SizedBox(width: 3),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 9,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final video = widget.video;
    final accent = widget.accent;

    return GestureDetector(
      onTapDown: (_) {
        HapticFeedback.lightImpact();
        setState(() => _isPressed = true);
      },
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.onTap,
      child: _NeumorphBox(
        borderRadius: 22,
        isPressed: _isPressed,
        blurRadius: 16,
        distance: 7,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Thumbnail persegi seragam
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Hero(
                  tag: widget.heroTag,
                  child: Material(
                    color: Colors.transparent,
                    child: SizedBox(
                      width: 92,
                      height: 92,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.asset(
                            widget.imageAsset,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stack) =>
                                _buildImageFallback(accent),
                          ),
                          Positioned.fill(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.transparent,
                                    Colors.black.withOpacity(0.45),
                                  ],
                                  stops: const [0.5, 1.0],
                                ),
                              ),
                            ),
                          ),
                          Center(
                            child: Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white,
                                boxShadow: [
                                  BoxShadow(
                                    color: accent.withOpacity(0.35),
                                    blurRadius: 10,
                                    spreadRadius: 1,
                                  ),
                                ],
                              ),
                              child: Icon(
                                Icons.play_arrow_rounded,
                                color: accent,
                                size: 16,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              // Info video
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: accent.withOpacity(0.10),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            '#${video.urutan}',
                            style: GoogleFonts.poppins(
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              color: accent,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ),
                        const Spacer(),
                        _NeumorphInner(
                          borderRadius: 10,
                          child: SizedBox(
                            width: 30,
                            height: 30,
                            child: Icon(
                              Icons.play_arrow_rounded,
                              size: 17,
                              color: accent,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      video.judulVideo,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: _C.textDark,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      video.deskripsi,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 10.5,
                        color: _C.textMid,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _chip(Icons.smart_display_rounded, 'VIDEO', accent),
                        if (video.durasi.isNotEmpty) ...[
                          const SizedBox(width: 6),
                          _chip(
                            Icons.access_time_rounded,
                            video.durasi,
                            _C.textGrey,
                          ),
                        ],
                      ],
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