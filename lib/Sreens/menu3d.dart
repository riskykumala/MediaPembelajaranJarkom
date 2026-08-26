import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

// IMPORT HALAMAN
import 'package:project_mp/Sreens/viewer1.dart';
import 'package:project_mp/Sreens/viewer.dart';
import 'package:project_mp/Sreens/viewer3d.dart';
import 'package:project_mp/Sreens/viewer23d.dart';
import 'package:project_mp/Sreens/viewer4.dart';
import 'package:project_mp/Sreens/viewer5.dart';
import 'package:project_mp/Sreens/viewer6.dart';
import 'package:project_mp/Sreens/viewer7.dart';
import 'package:project_mp/Sreens/webview.dart';
import 'package:project_mp/Sreens/webview1.dart';
import 'package:project_mp/Sreens/webview2.dart';
import 'package:project_mp/Sreens/webview3.dart';
import 'package:project_mp/Sreens/viewer8.dart';
import 'package:project_mp/Sreens/viewer9.dart';
import 'package:project_mp/Sreens/viewer10.dart';
import 'package:project_mp/Sreens/viewer11.dart';
import 'package:project_mp/Sreens/viewer12.dart';
import 'package:project_mp/Sreens/viewer13.dart';

// ─────────────────────────────────────────────
//  KONSTANTA WARNA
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
}

// ─────────────────────────────────────────────
//  NEUMORPHISM HELPER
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
//  HEADER 3D PAINTER
// ─────────────────────────────────────────────
class _HeaderPainter extends CustomPainter {
  final double anim;
  _HeaderPainter(this.anim);

  static const _nodes = [
    _Node3D(0.72, 0.22, 0.9,  0.0,  5.5),
    _Node3D(0.88, 0.52, 0.6,  0.3,  4.0),
    _Node3D(0.82, 0.80, 0.75, 0.6,  5.0),
    _Node3D(0.60, 0.65, 0.5,  0.9,  3.5),
    _Node3D(0.65, 0.38, 0.8,  1.2,  4.5),
    _Node3D(0.78, 0.10, 0.4,  1.5,  3.0),
    _Node3D(0.95, 0.30, 0.65, 1.8,  3.8),
    _Node3D(0.55, 0.85, 0.55, 2.1,  3.2),
  ];

  double _p(double z) => 0.55 + z * 0.45;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final t = anim * math.pi * 2;

    final bgPaint = Paint()..style = PaintingStyle.fill;
    bgPaint.color = Colors.white.withOpacity(0.04);
    canvas.drawCircle(
      Offset(w * 0.9 + math.sin(t * 0.7) * 8, h * 0.15 + math.cos(t * 0.5) * 5),
      h * 1.15, bgPaint,
    );
    bgPaint.color = Colors.white.withOpacity(0.05);
    canvas.drawCircle(
      Offset(w * 0.75 + math.cos(t * 0.4) * 6, h * 0.95 + math.sin(t * 0.6) * 4),
      h * 0.6, bgPaint,
    );

    final List<Offset> positions = [];
    for (int i = 0; i < _nodes.length; i++) {
      final n = _nodes[i];
      final p = _p(n.z);
      final floatX = math.sin(t + n.pulseOffset * 1.3) * 6 * p;
      final floatY = math.cos(t * 0.8 + n.pulseOffset) * 5 * p;
      positions.add(Offset(w * n.x + floatX, h * n.y + floatY));
    }

    for (int i = 0; i < _nodes.length; i++) {
      for (int j = i + 1; j < _nodes.length; j++) {
        final zAvg = (_nodes[i].z + _nodes[j].z) / 2.0;
        final dist = (positions[i] - positions[j]).distance;
        if (dist > w * 0.45) continue;

        final pulse = 0.5 + 0.5 * math.sin(t + _nodes[i].pulseOffset + _nodes[j].pulseOffset);
        final opacityBase = (1.0 - dist / (w * 0.45)) * zAvg;
        final opacity = (opacityBase * (0.06 + pulse * 0.09)).clamp(0.0, 1.0);

        final edgePaint = Paint()
          ..color = Colors.white.withOpacity(opacity)
          ..strokeWidth = 0.8 + zAvg * 0.7
          ..style = PaintingStyle.stroke;
        canvas.drawLine(positions[i], positions[j], edgePaint);

        if (zAvg > 0.55) {
          final travel = (anim + _nodes[i].pulseOffset * 0.2) % 1.0;
          final dotPos = Offset(
            positions[i].dx + (positions[j].dx - positions[i].dx) * travel,
            positions[i].dy + (positions[j].dy - positions[i].dy) * travel,
          );
          canvas.drawCircle(
            dotPos, 1.8,
            Paint()
              ..color = const Color(0xFF6B9EFF)
                  .withOpacity((0.55 * zAvg * pulse).clamp(0.0, 1.0))
              ..style = PaintingStyle.fill,
          );
        }
      }
    }

    for (int i = 0; i < _nodes.length; i++) {
      final n = _nodes[i];
      final p = _p(n.z);
      final pos = positions[i];
      final pulse = 0.75 + 0.25 * math.sin(t + n.pulseOffset);
      final radius = n.size * p * pulse;

      if (n.z > 0.6) {
        canvas.drawCircle(pos, radius * 2.8,
          Paint()
            ..color = const Color(0xFF4A7CEB)
                .withOpacity((0.12 * n.z * pulse).clamp(0.0, 1.0))
            ..style = PaintingStyle.fill);
      }
      canvas.drawCircle(pos, radius * 1.9,
        Paint()
          ..color = Colors.white.withOpacity((0.15 * p * pulse).clamp(0.0, 1.0))
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8);
      canvas.drawCircle(pos, radius,
        Paint()
          ..color = Colors.white.withOpacity(((0.18 + 0.20 * n.z) * pulse).clamp(0.0, 1.0))
          ..style = PaintingStyle.fill);
      canvas.drawCircle(
        Offset(pos.dx - radius * 0.22, pos.dy - radius * 0.22), radius * 0.38,
        Paint()
          ..color = Colors.white.withOpacity((0.55 * n.z * pulse).clamp(0.0, 1.0))
          ..style = PaintingStyle.fill);
    }

    final particlePaint = Paint()..style = PaintingStyle.fill;
    for (int i = 0; i < 12; i++) {
      final seed = i * 0.618;
      final px = w * (0.52 + 0.45 * math.sin(seed * 7.3)) +
          math.sin(t * 0.6 + seed * 3) * 12;
      final py = h * (0.1 + 0.85 * ((seed + anim * 0.08) % 1.0));
      final pOpacity = (0.08 + 0.10 * math.sin(t * 1.2 + seed * 4)).clamp(0.0, 1.0);
      final pSize = 1.0 + math.sin(seed * 5) * 0.8;
      particlePaint.color = Colors.white.withOpacity(pOpacity);
      canvas.drawCircle(Offset(px, py), pSize.clamp(0.4, 2.0), particlePaint);
    }
  }

  @override
  bool shouldRepaint(_HeaderPainter old) => old.anim != anim;
}

// ─────────────────────────────────────────────
//  MODEL KARTU 3D
// ─────────────────────────────────────────────
class _Card3D {
  final String number;
  final String category;
  final String title;
  final String tag;
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final Color accentColor;
  final Widget page;

  const _Card3D({
    required this.number,
    required this.category,
    required this.title,
    required this.tag,
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.accentColor,
    required this.page,
  });
}

// ─────────────────────────────────────────────
//  ITEM INSTRUKSI (untuk bottom sheet sebelum simulasi per-kartu)
// ─────────────────────────────────────────────
class _InstructionItem {
  final IconData icon;
  final String text;
  const _InstructionItem(this.icon, this.text);
}

const List<_InstructionItem> _defaultInstructions = [
  _InstructionItem(Icons.touch_app_rounded,
      'Gunakan satu jari untuk memutar (rotate) objek 3D ke segala arah.'),
  _InstructionItem(Icons.zoom_in_rounded,
      'Cubit dua jari (pinch) untuk memperbesar atau memperkecil tampilan.'),
  _InstructionItem(Icons.ads_click_rounded,
      'Tap bagian tertentu pada objek untuk melihat keterangan komponennya.'),
  _InstructionItem(Icons.wifi_rounded,
      'Pastikan koneksi internet stabil agar model 3D dimuat dengan lancar.'),
  _InstructionItem(Icons.arrow_back_ios_new_rounded,
      'Tekan tombol kembali kapan saja untuk keluar dari simulasi.'),
];

// ─────────────────────────────────────────────
//  MAIN WIDGET
// ─────────────────────────────────────────────
class Menu3D extends StatefulWidget {
  const Menu3D({super.key});

  @override
  State<Menu3D> createState() => _Menu3DState();
}

class _Menu3DState extends State<Menu3D> with TickerProviderStateMixin {
  late AnimationController _headerAnim;
  late List<AnimationController> _cardCtrls;
  late List<Animation<Offset>> _cardSlides;
  late List<Animation<double>> _cardFades;
  final List<bool> _cardPressed = [];

  late PageController _pageController;
  int _currentPage = 0;

  // ── 18 KARTU — slide 1: 01–06, slide 2: 07–12, slide 3: 13–18 ──
  static final _cards = [
    // ── SLIDE 1 ──────────────────────────────────
    const _Card3D(
      number: '01',
      category: 'ROUTING',
      title: 'Router 3D',
      tag: 'Jaringan',
      icon: Icons.router_rounded,
      iconColor: Color(0xFF1565C0),
      iconBg: Color(0xFFDDE8FB),
      accentColor: Color(0xFF2356C8),
      page: Viewer3D(),
    ),
    const _Card3D(
      number: '02',
      category: 'HARDWARE',
      title: 'NIC 3D',
      tag: 'Perangkat',
      icon: Icons.memory_rounded,
      iconColor: Color(0xFF00897B),
      iconBg: Color(0xFFDDF5F0),
      accentColor: Color(0xFF00897B),
      page: Viewer23d(),
    ),
    const _Card3D(
      number: '03',
      category: 'KONEKSI',
      title: 'Modem 3D',
      tag: 'Internet',
      icon: Icons.wifi_tethering_rounded,
      iconColor: Color(0xFF7B1FA2),
      iconBg: Color(0xFFEDDDFB),
      accentColor: Color(0xFF7B1FA2),
      page: Viewer(),
    ),
    const _Card3D(
      number: '04',
      category: 'TRANSMISI',
      title: 'Fiber Optic 3D',
      tag: 'Kabel',
      icon: Icons.cable_rounded,
      iconColor: Color(0xFF558B2F),
      iconBg: Color(0xFFE8F5E0),
      accentColor: Color(0xFF558B2F),
      page: Viewer4(),
    ),
    const _Card3D(
      number: '05',
      category: 'HOSTING',
      title: 'Server 3D',
      tag: 'Pusat Data',
      icon: Icons.dns_rounded,
      iconColor: Color(0xFFE53935),
      iconBg: Color(0xFFFBDDDD),
      accentColor: Color(0xFFE53935),
      page: Viewer5(),
    ),
    const _Card3D(
      number: '06',
      category: 'KONEKTOR',
      title: 'RJ45 3D',
      tag: 'Kabel LAN',
      icon: Icons.settings_input_component_rounded,
      iconColor: Color(0xFFF57F17),
      iconBg: Color(0xFFFBF3DD),
      accentColor: Color(0xFFF57F17),
      page: Viewer6(),
    ),
    // ── SLIDE 2 ──────────────────────────────────
    const _Card3D(
      number: '07',
      category: 'SWITCHING',
      title: 'Firewall 3D',
      tag: 'Jaringan',
      icon: Icons.device_hub_rounded,
      iconColor: Color(0xFF0277BD),
      iconBg: Color(0xFFDDF0FB),
      accentColor: Color(0xFF0277BD),
      page: Viewer7(),
    ),
    const _Card3D(
      number: '08',
      category: 'WIRELESS',
      title: 'Access Point 3D',
      tag: 'Wi-Fi',
      icon: Icons.settings_input_antenna_rounded,
      iconColor: Color(0xFF00838F),
      iconBg: Color(0xFFDDF6F8),
      accentColor: Color(0xFF00838F),
      page: Webview1(),
    ),
    const _Card3D(
      number: '09',
      category: 'KEAMANAN',
      title: 'WIfi Repeater 3D',
      tag: 'Jaringan',
      icon: Icons.wifi_tethering_error_rounded,
      iconColor: Color(0xFFC62828),
      iconBg: Color(0xFFFBDDDD),
      accentColor: Color(0xFFC62828),
      page: Webview(),
    ),
    const _Card3D(
      number: '10',
      category: 'TRANSMISI',
      title: 'Kabel UTP 3D',
      tag: 'Kabel',
      icon: Icons.settings_ethernet_rounded,
      iconColor: Color(0xFF6A1B9A),
      iconBg: Color(0xFFF3DDFB),
      accentColor: Color(0xFF6A1B9A),
      page: Webview2(),
    ),
    const _Card3D(
      number: '11',
      category: 'TRANSMISI',
      title: 'Konektor Sc 3D',
      tag: 'Perangkat',
      icon: Icons.usb_rounded,
      iconColor: Color(0xFF2E7D32),
      iconBg: Color(0xFFDDF5E0),
      accentColor: Color(0xFF2E7D32),
      page: Webview3(),
    ),
    const _Card3D(
      number: '12',
      category: 'MANAJEMEN',
      title: 'Patch Panel 3D',
      tag: 'Perangkat',
      icon: Icons.grid_view_rounded,
      iconColor: Color(0xFF4527A0),
      iconBg: Color(0xFFEDE7F6),
      accentColor: Color(0xFF4527A0),
      page: Viewer1(), // ganti dengan halaman yang sesuai jika tersedia
    ),
    // ── SLIDE 3 ──────────────────────────────────
    const _Card3D(
      number: '13',
      category: 'SWITCHING',
      title: 'Switch 8 Port',
      tag: 'Jaringan',
      icon: Icons.lan_rounded,
      iconColor: Color(0xFF00695C),
      iconBg: Color(0xFFDDF3F0),
      accentColor: Color(0xFF00695C),
      page: Viewer8(),
    ),
    const _Card3D(
      number: '14',
      category: 'SWITCHING',
      title: 'Switch 24 Port',
      tag: 'Jaringan',
      icon: Icons.account_tree_rounded,
      iconColor: Color(0xFF1565C0),
      iconBg: Color(0xFFDDE8FB),
      accentColor: Color(0xFF1565C0),
      page: Viewer9(),
    ),
    const _Card3D(
      number: '15',
      category: 'SWITCHING',
      title: 'Switch 48 Port',
      tag: 'Enterprise',
      icon: Icons.hub_rounded,
      iconColor: Color(0xFF6A1B9A),
      iconBg: Color(0xFFF3DDFB),
      accentColor: Color(0xFF6A1B9A),
      page: Viewer10(),
    ),
    const _Card3D(
      number: '16',
      category: 'SWITCHING',
      title: 'Managed Switch',
      tag: 'Manajemen',
      icon: Icons.settings_applications_rounded,
      iconColor: Color(0xFFBF360C),
      iconBg: Color(0xFFFBE9E7),
      accentColor: Color(0xFFBF360C),
      page: Viewer12(),
    ),
    const _Card3D(
      number: '17',
      category: 'KONEKSI',
      title: 'Modem USB 3D',
      tag: 'Internet',
      icon: Icons.usb_outlined,
      iconColor: Color(0xFF37474F),
      iconBg: Color(0xFFECEFF1),
      accentColor: Color(0xFF37474F),
      page: Viewer11(),
    ),
    const _Card3D(
      number: '18',
      category: 'ROUTING',
      title: 'Dual Band Router',
      tag: 'Wi-Fi',
      icon: Icons.router_outlined,
      iconColor: Color(0xFFE65100),
      iconBg: Color(0xFFFBE9E7),
      accentColor: Color(0xFFE65100),
      page: Viewer13(),
    ),
  ];

  // ── 6 kartu per slide, 3 slide ──
  static const int _cardsPerPage = 6;
  static const int _totalPages   = 3;

  @override
  void initState() {
    super.initState();
    _cardPressed.addAll(List.filled(_cards.length, false));
    _pageController = PageController();

    _headerAnim = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat();

    _cardCtrls = List.generate(
      _cards.length,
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

    _startCardAnimations(page: 0);

    // ── tampilkan petunjuk penggunaan halaman saat pertama kali dibuka ──
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _showPageInstructionsDialog(showOnStart: true);
    });
  }

  void _startCardAnimations({required int page}) async {
    final start = page * _cardsPerPage;
    final end   = (start + _cardsPerPage).clamp(0, _cards.length);
    for (int i = start; i < end; i++) {
      _cardCtrls[i].reset();
    }
    for (int i = start; i < end; i++) {
      await Future.delayed(Duration(milliseconds: 60 + (i - start) * 70));
      if (mounted) _cardCtrls[i].forward();
    }
  }

  @override
  void dispose() {
    _headerAnim.dispose();
    _pageController.dispose();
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

    return Scaffold(
      backgroundColor: _C.bgBase,
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
                  child: _buildSectionLabel(),
                ),
                const SizedBox(height: 14),
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _totalPages,
                    onPageChanged: (page) {
                      setState(() => _currentPage = page);
                      _startCardAnimations(page: page);
                    },
                    itemBuilder: (context, pageIndex) {
                      final start = pageIndex * _cardsPerPage;
                      final end   = (start + _cardsPerPage).clamp(0, _cards.length);
                      final pageCards = _cards.sublist(start, end);

                      return SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(18, 0, 18, 28),
                        child: GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                            childAspectRatio: 0.82,
                          ),
                          itemCount: pageCards.length,
                          itemBuilder: (context, i) {
                            final globalIndex = start + i;
                            return SlideTransition(
                              position: _cardSlides[globalIndex],
                              child: FadeTransition(
                                opacity: _cardFades[globalIndex],
                                child: _buildCard(globalIndex),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
                _buildPageIndicator(),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════
  //  PAGE INDICATOR
  // ═══════════════════════════════════════════
  Widget _buildPageIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        GestureDetector(
          onTap: _currentPage > 0
              ? () => _pageController.previousPage(
                    duration: const Duration(milliseconds: 350),
                    curve: Curves.easeInOut,
                  )
              : null,
          child: _NeumorphBox(
            borderRadius: 14,
            blurRadius: 10,
            distance: 4,
            child: Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              child: Icon(
                Icons.chevron_left_rounded,
                color: _currentPage > 0 ? _C.accent : _C.textGrey,
                size: 22,
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        ...List.generate(_totalPages, (index) {
          final isActive = index == _currentPage;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            margin: const EdgeInsets.symmetric(horizontal: 5),
            width: isActive ? 28 : 10,
            height: 10,
            decoration: BoxDecoration(
              color: isActive ? _C.accent : _C.textGrey.withOpacity(0.4),
              borderRadius: BorderRadius.circular(5),
              boxShadow: isActive
                  ? [
                      BoxShadow(
                        color: _C.accent.withOpacity(0.35),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      )
                    ]
                  : null,
            ),
          );
        }),
        const SizedBox(width: 16),
        GestureDetector(
          onTap: _currentPage < _totalPages - 1
              ? () => _pageController.nextPage(
                    duration: const Duration(milliseconds: 350),
                    curve: Curves.easeInOut,
                  )
              : null,
          child: _NeumorphBox(
            borderRadius: 14,
            blurRadius: 10,
            distance: 4,
            child: Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              child: Icon(
                Icons.chevron_right_rounded,
                color: _currentPage < _totalPages - 1 ? _C.accent : _C.textGrey,
                size: 22,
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
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(13),
                            color: Colors.white.withOpacity(0.14),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.22),
                              width: 1,
                            ),
                          ),
                          child: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: Colors.white,
                            size: 17,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Media Pembelajaran',
                              style: GoogleFonts.poppins(
                                color: Colors.white.withOpacity(0.65),
                                fontSize: 11,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            Text(
                              'Simulasi 3D',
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
                      // ── tombol bantuan / petunjuk penggunaan ──
                      GestureDetector(
                        onTap: () => _showPageInstructionsDialog(showOnStart: false),
                        child: Container(
                          width: 36,
                          height: 36,
                          margin: const EdgeInsets.only(right: 8),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: Colors.white.withOpacity(0.14),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.22),
                              width: 1,
                            ),
                          ),
                          child: const Icon(
                            Icons.help_outline_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 11, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.14),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.22),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.view_in_ar_rounded,
                                color: Colors.white, size: 13),
                            const SizedBox(width: 5),
                            Text(
                              '18 Model',
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Eksplorasi perangkat jaringan secara\ninteraktif dan visual.',
                    style: GoogleFonts.poppins(
                      color: Colors.white.withOpacity(0.70),
                      fontSize: 11.5,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      _buildStatPill(Icons.view_in_ar_rounded, '18 Model 3D'),
                      const SizedBox(width: 8),
                      _buildStatPill(Icons.school_rounded, 'Interaktif'),
                      const SizedBox(width: 8),
                      _buildStatPill(Icons.offline_bolt_rounded, 'Online'),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatPill(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.18), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: Colors.white.withOpacity(0.80)),
          const SizedBox(width: 5),
          Text(
            label,
            style: GoogleFonts.poppins(
              color: Colors.white.withOpacity(0.85),
              fontSize: 10.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════
  //  SECTION LABEL
  // ═══════════════════════════════════════════
  Widget _buildSectionLabel() {
    final pageLabel = 'Halaman ${_currentPage + 1} / $_totalPages';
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
          'Pilih Perangkat',
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: _C.textDark,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '— 18 item tersedia',
          style: GoogleFonts.poppins(fontSize: 11, color: _C.textGrey),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: _C.bgBase,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: _C.shadowDark.withOpacity(0.45),
                blurRadius: 6,
                offset: const Offset(2, 2),
              ),
              const BoxShadow(
                color: _C.shadowLight,
                blurRadius: 6,
                offset: Offset(-2, -2),
              ),
            ],
          ),
          child: Text(
            pageLabel,
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: _C.accent,
            ),
          ),
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════
  //  KARTU
  // ═══════════════════════════════════════════
  Widget _buildCard(int i) {
    final card = _cards[i];
    return GestureDetector(
      onTapDown: (_) {
        HapticFeedback.lightImpact();
        setState(() => _cardPressed[i] = true);
      },
      onTapUp: (_) {
        setState(() => _cardPressed[i] = false);
        Future.delayed(const Duration(milliseconds: 100), () {
          if (!mounted) return; // ✅ guard BuildContext setelah async gap
          _showInstructionSheet(context, card);
        });
      },
      onTapCancel: () => setState(() => _cardPressed[i] = false),
      child: _NeumorphBox(
        borderRadius: 22,
        isPressed: _cardPressed[i],
        blurRadius: 16,
        distance: 7,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: _C.bgBase,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: _C.shadowDark.withOpacity(0.55),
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
                    child: Center(
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: card.iconBg,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(card.icon, color: card.iconColor, size: 20),
                      ),
                    ),
                  ),
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: _C.bgBase,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: _C.shadowDark.withOpacity(0.50),
                          blurRadius: 6,
                          offset: const Offset(2, 2),
                        ),
                        const BoxShadow(
                          color: _C.shadowLight,
                          blurRadius: 6,
                          offset: Offset(-2, -2),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        card.number,
                        style: GoogleFonts.poppins(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          color: _C.accent,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                card.category,
                style: GoogleFonts.poppins(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: card.accentColor,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                card.title,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: _C.textDark,
                  height: 1.25,
                ),
              ),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: _C.bgBase,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: _C.shadowDark.withOpacity(0.40),
                          blurRadius: 5,
                          offset: const Offset(2, 2),
                        ),
                        const BoxShadow(
                          color: _C.shadowLight,
                          blurRadius: 5,
                          offset: Offset(-2, -2),
                        ),
                      ],
                    ),
                    child: Text(
                      card.tag,
                      style: GoogleFonts.poppins(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w600,
                        color: _C.textMid,
                      ),
                    ),
                  ),
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [_C.accentLight, _C.accent],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: _C.accent.withOpacity(0.38),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.arrow_forward_rounded,
                      size: 15,
                      color: Colors.white,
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

  // ═══════════════════════════════════════════
  //  DIALOG INSTRUKSI / PETUNJUK PENGGUNAAN HALAMAN MENU 3D
  // ═══════════════════════════════════════════
  void _showPageInstructionsDialog({bool showOnStart = false}) {
    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withOpacity(0.45),
      builder: (context) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 32),
          backgroundColor: Colors.transparent,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.82,
              maxWidth: 460,
            ),
            child: Container(
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(26),
                boxShadow: [
                  BoxShadow(
                    color: _C.shadowDark.withOpacity(0.6),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Judul ──
                  Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [_C.headerMid, _C.headerBot],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.menu_book_rounded,
                            color: Colors.white, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Sebelum Memulai',
                              style: GoogleFonts.poppins(
                                fontSize: 11.5,
                                color: _C.textMid,
                              ),
                            ),
                            Text(
                              'Cara Menggunakan Halaman Ini',
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: _C.textDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // ── Isi instruksi (scrollable) ──
                  Flexible(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _instructionSectionTitle(
                            icon: Icons.view_in_ar_rounded,
                            title: 'Menjelajahi Daftar Perangkat',
                          ),
                          const SizedBox(height: 8),
                          _instructionStep(1,
                              'Halaman ini berisi 18 model 3D perangkat jaringan yang dibagi menjadi 3 halaman (6 kartu tiap halaman).'),
                          _instructionStep(2,
                              'Geser (swipe) ke kiri atau kanan pada area kartu, atau ketuk tombol panah di bagian bawah, untuk berpindah antar halaman.'),
                          _instructionStep(3,
                              'Perhatikan titik indikator di bawah untuk mengetahui posisi halaman yang sedang aktif.'),
                          _instructionStep(4,
                              'Setiap kartu menampilkan nomor urut, kategori, nama perangkat, dan tag jenisnya.'),
                          const SizedBox(height: 14),

                          _instructionSectionTitle(
                            icon: Icons.touch_app_rounded,
                            title: 'Membuka Simulasi 3D',
                          ),
                          const SizedBox(height: 8),
                          _instructionStep(1,
                              'Ketuk salah satu kartu perangkat yang ingin dipelajari.'),
                          _instructionStep(2,
                              'Sebuah lembar (bottom sheet) petunjuk penggunaan akan muncul, menjelaskan cara berinteraksi dengan model 3D sebelum simulasi dimulai.'),
                          _instructionStep(3,
                              'Tekan tombol "Mulai Simulasi" untuk membuka model 3D, atau "Batal" untuk kembali ke daftar perangkat.'),
                          _instructionStep(4,
                              'Di dalam simulasi, gunakan satu jari untuk memutar objek dan dua jari (cubit) untuk memperbesar/memperkecil tampilan.'),
                          _instructionStep(5,
                              'Tap bagian tertentu pada objek 3D untuk melihat keterangan komponen (jika tersedia pada model tersebut).'),
                          const SizedBox(height: 4),

                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: _C.accent.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Icons.lightbulb_outline_rounded,
                                    size: 16, color: _C.accent),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Pastikan koneksi internet stabil agar setiap model 3D dapat '
                                    'dimuat dengan lancar. Tekan tombol kembali kapan saja untuk '
                                    'keluar dari simulasi.',
                                    style: GoogleFonts.poppins(
                                      fontSize: 11.5,
                                      color: _C.textMid,
                                      height: 1.45,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // ── Tombol tutup ──
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _C.accent,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        showOnStart ? 'Mengerti, Mulai Jelajahi' : 'Tutup',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _instructionSectionTitle({required IconData icon, required String title}) {
    return Row(
      children: [
        Icon(icon, size: 16, color: _C.accent),
        const SizedBox(width: 6),
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: _C.textDark,
          ),
        ),
      ],
    );
  }

  Widget _instructionStep(int number, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 18,
            height: 18,
            margin: const EdgeInsets.only(top: 1),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: _C.accent.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Text(
              '$number',
              style: GoogleFonts.poppins(
                fontSize: 9.5,
                fontWeight: FontWeight.w700,
                color: _C.accent,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.poppins(
                fontSize: 11.5,
                color: _C.textMid,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════
  //  BOTTOM SHEET INSTRUKSI SEBELUM SIMULASI (per kartu)
  // ═══════════════════════════════════════════
  void _showInstructionSheet(BuildContext context, _Card3D card) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        return DraggableScrollableSheet(
          initialChildSize: 0.62,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return Container(
              decoration: const BoxDecoration(
                color: _C.bgBase,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(28),
                  topRight: Radius.circular(28),
                ),
              ),
              child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(22, 14, 22, 24),
                children: [
                  // handle bar
                  Center(
                    child: Container(
                      width: 42,
                      height: 5,
                      margin: const EdgeInsets.only(bottom: 18),
                      decoration: BoxDecoration(
                        color: _C.textGrey.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),

                  // icon + judul
                  Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: card.iconBg,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(card.icon, color: card.iconColor, size: 26),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Sebelum Memulai',
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: card.accentColor,
                                letterSpacing: 0.6,
                              ),
                            ),
                            Text(
                              card.title,
                              style: GoogleFonts.poppins(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: _C.textDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  Text(
                    'Petunjuk Penggunaan',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: _C.textDark,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // daftar instruksi
                  ..._defaultInstructions.map((item) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: _C.bgBase,
                                borderRadius: BorderRadius.circular(10),
                                boxShadow: [
                                  BoxShadow(
                                    color: _C.shadowDark.withOpacity(0.5),
                                    blurRadius: 6,
                                    offset: const Offset(2, 2),
                                  ),
                                  const BoxShadow(
                                    color: _C.shadowLight,
                                    blurRadius: 6,
                                    offset: Offset(-2, -2),
                                  ),
                                ],
                              ),
                              child: Icon(item.icon, size: 16, color: _C.accent),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(
                                  item.text,
                                  style: GoogleFonts.poppins(
                                    fontSize: 11.5,
                                    height: 1.5,
                                    color: _C.textMid,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      )),

                  const SizedBox(height: 8),

                  // tombol aksi
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            side: BorderSide(color: _C.textGrey.withOpacity(0.4)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          onPressed: () => Navigator.pop(sheetContext),
                          child: Text(
                            'Batal',
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: _C.textMid,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _C.accent,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          onPressed: () {
                            Navigator.pop(sheetContext); // tutup sheet dulu
                            _openSimulation(context, card);
                          },
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.play_arrow_rounded,
                                  color: Colors.white, size: 18),
                              const SizedBox(width: 6),
                              Text(
                                'Mulai Simulasi',
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // ═══════════════════════════════════════════
  //  NAVIGASI KE HALAMAN SIMULASI
  // ═══════════════════════════════════════════
  void _openSimulation(BuildContext context, _Card3D card) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, anim, __) => card.page,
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