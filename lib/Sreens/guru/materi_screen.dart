import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:url_launcher/url_launcher.dart';

// ─────────────────────────────────────────────
//  KONSTANTA WARNA (disamakan dengan GuruPage)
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
  static const textGrey    = Color(0xFF5A6B94);
  static const danger      = Color(0xFFE53935);
  static const successBg   = Color(0xFFDDF5F0);
  static const successFg   = Color(0xFF0D7377);
}

// ─────────────────────────────────────────────
//  HELPER: deteksi tipe link materi
// ─────────────────────────────────────────────
/// Mengecek apakah sebuah URL mengarah ke file PDF.
/// Menangani juga link Google Drive (viewer/share link) dengan
/// mengonversinya menjadi direct-download link yang bisa dibaca
/// oleh SfPdfViewer.network.
class _LinkUtil {
  static bool isPdf(String url) {
    final lower = url.toLowerCase();
    if (lower.contains('.pdf')) return true;
    // Google Drive share link biasanya tidak mengandung ".pdf" secara eksplisit,
    // namun kita anggap sebagai kandidat PDF karena banyak materi diunggah lewat Drive.
    if (lower.contains('drive.google.com')) return true;
    return false;
  }

  /// Mengubah link Google Drive "view" menjadi link direct-download
  /// agar bisa dibaca langsung oleh SfPdfViewer.network.
  /// Contoh input : https://drive.google.com/file/d/FILE_ID/view?usp=sharing
  /// Contoh output: https://drive.google.com/uc?export=download&id=FILE_ID
  static String toDirectUrl(String url) {
    if (url.contains('drive.google.com') && url.contains('/d/')) {
      final start = url.indexOf('/d/') + 3;
      final end = url.indexOf('/', start);
      final fileId = end == -1 ? url.substring(start) : url.substring(start, end);
      return 'https://drive.google.com/uc?export=download&id=$fileId';
    }
    return url;
  }
}

// ─────────────────────────────────────────────
//  NEUMORPHISM HELPER (sama gaya dengan GuruPage)
// ─────────────────────────────────────────────
class _NeumorphBox extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final double blurRadius;
  final double distance;

  const _NeumorphBox({
    required this.child,
    this.borderRadius = 18,
    this.padding,
    this.blurRadius = 14,
    this.distance = 6,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      padding: padding,
      decoration: BoxDecoration(
        color: _C.bgBase,
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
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
//  ICON DATA MODEL (untuk animasi ikon mengambang)
// ─────────────────────────────────────────────
class _IconData {
  final String type; // 'book' | 'file' | 'folder' | 'play' | 'link' | 'star' | 'bulb'
  final double x, y, size, angle, phase;
  const _IconData(this.type, this.x, this.y, this.size, this.angle, this.phase);
}

// ─────────────────────────────────────────────
//  HEADER PAINTER (Ikon Materi Mengambang + Ambient Glow)
// ─────────────────────────────────────────────
class _HeaderPainter extends CustomPainter {
  final double anim;
  _HeaderPainter(this.anim);

  static const _icons = [
    _IconData('file',   0.79, 0.25, 18, -0.2, 0.0),
    _IconData('star',   0.90, 0.50, 10,  0.4, 0.7),
    _IconData('folder', 0.85, 0.75, 16,  0.15, 1.4),
    _IconData('book',   0.94, 0.28, 12,  0.3, 2.1),
    _IconData('star',   0.82, 0.58,  8, -0.5, 2.8),
    _IconData('play',   0.93, 0.85, 11, -0.1, 3.5),
    _IconData('link',   0.96, 0.43, 13, -0.1, 4.2),
    _IconData('star',   0.87, 0.20, 13,  0.1, 4.9),
    _IconData('file',   0.75, 0.82,  9,  0.2, 5.6),
    _IconData('star',   0.76, 0.40,  7,  0.9, 6.3),
    _IconData('bulb',   0.68, 0.30, 14,  0.0, 1.0),
    _IconData('bulb',   0.91, 0.68, 10, -0.4, 3.9),
  ];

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
    bgPaint.color = const Color(0xFF2EE6C4)
        .withOpacity((0.05 + 0.03 * math.sin(t * 0.3)).clamp(0.0, 1.0));
    canvas.drawCircle(
      Offset(w * 0.30 + math.sin(t * 0.25) * 14, h * 0.75 + math.cos(t * 0.2) * 10),
      h * 0.5,
      bgPaint,
    );

    // ── Floating materi icons ───────────────────────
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
        case 'file':
          _drawFile(canvas, ic.size, opacity);
          break;
        case 'folder':
          _drawFolder(canvas, ic.size, opacity);
          break;
        case 'play':
          _drawPlay(canvas, ic.size, opacity);
          break;
        case 'link':
          _drawLinkIcon(canvas, ic.size, opacity);
          break;
        case 'bulb':
          _drawBulb(canvas, ic.size, opacity);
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

    // ── Diagonal shimmer sweep ─────────────────────────
    final sweepProgress = (anim * 0.5) % 1.0;
    final sweepX = -w * 0.3 + sweepProgress * (w * 1.6);
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, 0, w, h));
    final sweepPaint = Paint()
      ..shader = ui.Gradient.linear(
        Offset(sweepX, 0),
        Offset(sweepX + w * 0.28, h),
        [
          Colors.transparent,
          Colors.white.withOpacity(0.05),
          Colors.transparent,
        ],
        [0.0, 0.5, 1.0],
      );
    final sweepPath = Path()
      ..moveTo(sweepX - h * 0.35, 0)
      ..lineTo(sweepX + w * 0.28 - h * 0.35, 0)
      ..lineTo(sweepX + w * 0.28 + h * 0.35, h)
      ..lineTo(sweepX + h * 0.35, h)
      ..close();
    canvas.drawPath(sweepPath, sweepPaint);
    canvas.restore();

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
    canvas.drawLine(
      Offset(-bw / 2 + bw * 0.18, -bh / 2 + 2),
      Offset(-bw / 2 + bw * 0.18, bh / 2 - 2),
      stroke,
    );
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

  void _drawFile(Canvas canvas, double size, double opacity) {
    final fw = size * 1.15;
    final fh = size * 1.5;
    final fold = size * 0.4;
    final fill = Paint()
      ..color = Colors.white.withOpacity(0.14 * opacity)
      ..style = PaintingStyle.fill;
    final stroke = Paint()
      ..color = Colors.white.withOpacity(0.9 * opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..strokeJoin = StrokeJoin.round;

    final path = Path()
      ..moveTo(-fw / 2, -fh / 2)
      ..lineTo(fw / 2 - fold, -fh / 2)
      ..lineTo(fw / 2, -fh / 2 + fold)
      ..lineTo(fw / 2, fh / 2)
      ..lineTo(-fw / 2, fh / 2)
      ..close();
    canvas.drawPath(path, fill);
    canvas.drawPath(path, stroke);

    final corner = Path()
      ..moveTo(fw / 2 - fold, -fh / 2)
      ..lineTo(fw / 2 - fold, -fh / 2 + fold)
      ..lineTo(fw / 2, -fh / 2 + fold);
    canvas.drawPath(
      corner,
      Paint()
        ..color = Colors.white.withOpacity(0.5 * opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    final linePaint = Paint()
      ..color = Colors.white.withOpacity(0.45 * opacity)
      ..strokeWidth = 0.8;
    for (int li = 0; li < 3; li++) {
      final ly = -fh / 2 + fh * (0.42 + li * 0.19);
      canvas.drawLine(
        Offset(-fw / 2 + fw * 0.18, ly),
        Offset(fw / 2 - fw * 0.18 - (li == 2 ? fw * 0.25 : 0), ly),
        linePaint,
      );
    }
  }

  void _drawFolder(Canvas canvas, double size, double opacity) {
    final fw = size * 1.7;
    final fh = size * 1.2;
    final tabW = fw * 0.45;
    final fill = Paint()
      ..color = Colors.white.withOpacity(0.13 * opacity)
      ..style = PaintingStyle.fill;
    final stroke = Paint()
      ..color = Colors.white.withOpacity(0.9 * opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..strokeJoin = StrokeJoin.round;

    final top = -fh / 2 - size * 0.18;
    final path = Path()
      ..moveTo(-fw / 2, top + size * 0.22)
      ..lineTo(-fw / 2 + tabW * 0.25, top)
      ..lineTo(-fw / 2 + tabW, top)
      ..lineTo(-fw / 2 + tabW + size * 0.16, top + size * 0.22)
      ..lineTo(fw / 2, top + size * 0.22)
      ..lineTo(fw / 2, fh / 2)
      ..lineTo(-fw / 2, fh / 2)
      ..close();
    canvas.drawPath(path, fill);
    canvas.drawPath(path, stroke);
  }

  void _drawPlay(Canvas canvas, double size, double opacity) {
    final r = size * 0.95;
    final circleFill = Paint()
      ..color = Colors.white.withOpacity(0.12 * opacity)
      ..style = PaintingStyle.fill;
    final stroke = Paint()
      ..color = Colors.white.withOpacity(0.9 * opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    canvas.drawCircle(Offset.zero, r, circleFill);
    canvas.drawCircle(Offset.zero, r, stroke);

    final tri = Path()
      ..moveTo(-r * 0.32, -r * 0.42)
      ..lineTo(r * 0.42, 0)
      ..lineTo(-r * 0.32, r * 0.42)
      ..close();
    canvas.drawPath(
      tri,
      Paint()
        ..color = Colors.white.withOpacity(0.85 * opacity)
        ..style = PaintingStyle.fill,
    );
  }

  void _drawLinkIcon(Canvas canvas, double size, double opacity) {
    final stroke = Paint()
      ..color = Colors.white.withOpacity(0.9 * opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size * 0.24
      ..strokeCap = StrokeCap.round;

    final r = size * 0.42;
    final off = size * 0.32;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(-off, off * 0.4), width: r * 2, height: r * 1.15),
        Radius.circular(r * 0.6),
      ),
      stroke,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(off, -off * 0.4), width: r * 2, height: r * 1.15),
        Radius.circular(r * 0.6),
      ),
      stroke,
    );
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

  void _drawBulb(Canvas canvas, double size, double opacity) {
    final stroke = Paint()
      ..color = Colors.white.withOpacity(0.9 * opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    final glassFill = Paint()
      ..color = const Color(0xFFFFE8A3).withOpacity(0.16 * opacity)
      ..style = PaintingStyle.fill;
    final glowFill = Paint()
      ..color = const Color(0xFFFFE8A3).withOpacity(0.10 * opacity)
      ..style = PaintingStyle.fill;

    final bulbCenter = Offset(0, -size * 0.15);
    final bulbR = size * 0.75;

    canvas.drawCircle(bulbCenter, bulbR * 1.5, glowFill);
    canvas.drawCircle(bulbCenter, bulbR, glassFill);
    canvas.drawCircle(bulbCenter, bulbR, stroke);
    final filament = Path()
      ..moveTo(bulbCenter.dx - bulbR * 0.3, bulbCenter.dy + bulbR * 0.2)
      ..quadraticBezierTo(bulbCenter.dx, bulbCenter.dy - bulbR * 0.35,
          bulbCenter.dx + bulbR * 0.3, bulbCenter.dy + bulbR * 0.2);
    canvas.drawPath(
      filament,
      Paint()
        ..color = Colors.white.withOpacity(0.7 * opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9,
    );
    final baseRect = Rect.fromCenter(
      center: Offset(0, bulbCenter.dy + bulbR * 0.95),
      width: bulbR * 0.9,
      height: bulbR * 0.55,
    );
    canvas.drawRect(baseRect, glassFill);
    canvas.drawRect(baseRect, stroke);
    for (int i = 1; i <= 2; i++) {
      final ly = baseRect.top + baseRect.height * (i / 3);
      canvas.drawLine(
        Offset(baseRect.left, ly),
        Offset(baseRect.right, ly),
        Paint()
          ..color = Colors.white.withOpacity(0.45 * opacity)
          ..strokeWidth = 0.8,
      );
    }
  }

  @override
  bool shouldRepaint(_HeaderPainter old) => old.anim != anim;
}

// ─────────────────────────────────────────────
//  PDF PREVIEW SCREEN (baru)
// ─────────────────────────────────────────────
class PdfPreviewScreen extends StatefulWidget {
  final String url;
  final String title;

  const PdfPreviewScreen({super.key, required this.url, required this.title});

  @override
  State<PdfPreviewScreen> createState() => _PdfPreviewScreenState();
}

class _PdfPreviewScreenState extends State<PdfPreviewScreen> {
  final PdfViewerController _pdfController = PdfViewerController();
  bool _hasError = false;
  String? _errorMessage;

  @override
  Widget build(BuildContext context) {
    final directUrl = _LinkUtil.toDirectUrl(widget.url);

    return Scaffold(
      backgroundColor: _C.bgBase,
      appBar: AppBar(
        title: Text(
          widget.title,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 15),
        ),
        backgroundColor: _C.headerBot,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.zoom_in_rounded),
            tooltip: "Perbesar",
            onPressed: () {
              _pdfController.zoomLevel = _pdfController.zoomLevel + 0.25;
            },
          ),
          IconButton(
            icon: const Icon(Icons.zoom_out_rounded),
            tooltip: "Perkecil",
            onPressed: () {
              _pdfController.zoomLevel = _pdfController.zoomLevel - 0.25;
            },
          ),
          IconButton(
            icon: const Icon(Icons.open_in_browser_rounded),
            tooltip: "Buka di browser",
            onPressed: () async {
              final uri = Uri.parse(widget.url);
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              }
            },
          ),
        ],
      ),
      body: _hasError
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline_rounded, size: 48, color: _C.danger),
                    const SizedBox(height: 12),
                    Text(
                      "Gagal memuat PDF",
                      style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w800, fontSize: 15, color: _C.textDark),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _errorMessage ?? "Pastikan link dapat diakses publik.",
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(fontSize: 12.5, color: _C.textGrey),
                    ),
                    const SizedBox(height: 18),
                    ElevatedButton.icon(
                      onPressed: () async {
                        final uri = Uri.parse(widget.url);
                        if (await canLaunchUrl(uri)) {
                          await launchUrl(uri, mode: LaunchMode.externalApplication);
                        }
                      },
                      icon: const Icon(Icons.open_in_new_rounded, size: 18),
                      label: const Text("Buka di Browser"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _C.accent,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : SfPdfViewer.network(
              directUrl,
              controller: _pdfController,
              canShowScrollHead: true,
              canShowScrollStatus: true,
              enableDoubleTapZooming: true,
              onDocumentLoadFailed: (details) {
                setState(() {
                  _hasError = true;
                  _errorMessage = details.description;
                });
              },
            ),
    );
  }
}

// ─────────────────────────────────────────────
//  MAIN WIDGET — MateriScreen (Kelola Materi)
// ─────────────────────────────────────────────
class MateriScreen extends StatefulWidget {
  const MateriScreen({super.key});

  @override
  State<MateriScreen> createState() => _MateriScreenState();
}

class _MateriScreenState extends State<MateriScreen>
    with TickerProviderStateMixin {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final TextEditingController searchController = TextEditingController();

  String keyword = "";

  late AnimationController _headerAnim;
  late AnimationController _headerEntranceAnim;
  late Animation<double> _headerFade;
  late Animation<Offset> _headerSlide;

  CollectionReference<Map<String, dynamic>> get materiCollection =>
      firestore.collection('materi');

  @override
  void initState() {
    super.initState();
    _headerAnim = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat();

    _headerEntranceAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    _headerFade = CurvedAnimation(
      parent: _headerEntranceAnim,
      curve: Curves.easeOut,
    );
    _headerSlide = Tween<Offset>(
      begin: const Offset(0, 0.15),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _headerEntranceAnim,
      curve: Curves.easeOutCubic,
    ));
    _headerEntranceAnim.forward();
  }

  @override
  void dispose() {
    searchController.dispose();
    _headerAnim.dispose();
    _headerEntranceAnim.dispose();
    super.dispose();
  }

  // ---------- Reusable input decoration ----------
  InputDecoration _inputDecoration(String label,
      {String? hint, IconData? icon}) {
    return InputDecoration(
      labelText: label,
      labelStyle: GoogleFonts.poppins(
          fontSize: 12.5, color: _C.textDark, fontWeight: FontWeight.w800),
      floatingLabelStyle: GoogleFonts.poppins(
          fontSize: 12.5, color: _C.accent, fontWeight: FontWeight.w800),
      hintText: hint,
      hintStyle: GoogleFonts.poppins(
          fontSize: 12.5, color: _C.textGrey, fontWeight: FontWeight.w700),
      prefixIcon: icon != null ? Icon(icon, color: _C.accent, size: 20) : null,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: _C.shadowDark.withOpacity(0.5)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _C.accent, width: 1.5),
      ),
    );
  }

  // ---------- Tambah Materi ----------
  Future<void> tambahMateri() async {
    final judulController = TextEditingController();
    final deskripsiController = TextEditingController();
    final linkController = TextEditingController();
    final urutanController = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) {
        return _MateriFormDialog(
          title: "Tambah Materi",
          icon: Icons.note_add_rounded,
          judulController: judulController,
          deskripsiController: deskripsiController,
          linkController: linkController,
          urutanController: urutanController,
          inputDecoration: _inputDecoration,
          submitLabel: "Simpan",
          onSubmit: () async {
            final judul = judulController.text.trim();
            if (judul.isEmpty) {
              _showSnack("Judul tidak boleh kosong", danger: true);
              return;
            }

            final snapshot = await materiCollection.get();
            final nextId = snapshot.docs.length;

            await materiCollection.add({
              "judul_materi": judul,
              "deskripsi": deskripsiController.text.trim(),
              "link_materi": linkController.text.trim(),
              "urutan": int.tryParse(urutanController.text.trim()) ?? 0,
              "id_materi": nextId,
              "created_at": FieldValue.serverTimestamp(),
            });

            if (!context.mounted) return;
            Navigator.pop(context);
            _showSnack("Materi berhasil ditambahkan");
          },
        );
      },
    );
  }

  // ---------- Edit Materi ----------
  Future<void> editMateri(String id, Map<String, dynamic> data) async {
    final judulController =
        TextEditingController(text: data['judul_materi']?.toString() ?? '');
    final deskripsiController =
        TextEditingController(text: data['deskripsi']?.toString() ?? '');
    final linkController =
        TextEditingController(text: data['link_materi']?.toString() ?? '');
    final urutanController =
        TextEditingController(text: data['urutan']?.toString() ?? '');

    await showDialog(
      context: context,
      builder: (context) {
        return _MateriFormDialog(
          title: "Edit Materi",
          icon: Icons.edit_note_rounded,
          judulController: judulController,
          deskripsiController: deskripsiController,
          linkController: linkController,
          urutanController: urutanController,
          inputDecoration: _inputDecoration,
          submitLabel: "Update",
          onSubmit: () async {
            final judul = judulController.text.trim();
            if (judul.isEmpty) {
              _showSnack("Judul tidak boleh kosong", danger: true);
              return;
            }

            await materiCollection.doc(id).update({
              "judul_materi": judul,
              "deskripsi": deskripsiController.text.trim(),
              "link_materi": linkController.text.trim(),
              "urutan": int.tryParse(urutanController.text.trim()) ?? 0,
            });

            if (!context.mounted) return;
            Navigator.pop(context);
            _showSnack("Materi berhasil diperbarui");
          },
        );
      },
    );
  }

  Future<void> hapusMateri(String id, String judul) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: _C.bgBase,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFDE3E1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.delete_outline_rounded,
                    color: _C.danger, size: 22),
              ),
              const SizedBox(height: 14),
              Text("Hapus Materi",
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.bold, fontSize: 16, color: _C.textDark)),
              const SizedBox(height: 8),
              Text('Yakin ingin menghapus "$judul"?',
                  style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: _C.textDark,
                      fontWeight: FontWeight.w600,
                      height: 1.4)),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        side: BorderSide(color: Colors.grey.shade300),
                      ),
                      onPressed: () => Navigator.pop(context, false),
                      child: Text("Batal",
                          style: GoogleFonts.poppins(
                              color: _C.textDark, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _C.danger,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () => Navigator.pop(context, true),
                      child: Text("Hapus",
                          style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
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
      await materiCollection.doc(id).delete();
      if (!context.mounted) return;
      _showSnack("Materi berhasil dihapus");
    }
  }

  void _showSnack(String msg, {bool danger = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg,
            style: GoogleFonts.poppins(
                fontSize: 12.5, fontWeight: FontWeight.bold)),
        backgroundColor: danger ? _C.danger : _C.headerMid,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  String _formatTanggal(dynamic value) {
    if (value == null) return '-';
    if (value is Timestamp) {
      final dt = value.toDate();
      return "${dt.day.toString().padLeft(2, '0')}/"
          "${dt.month.toString().padLeft(2, '0')}/"
          "${dt.year}";
    }
    return value.toString();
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

  // ---------- Handler saat badge "Link" ditekan ----------
  Future<void> _bukaLinkMateri(String link, String judul) async {
    if (link.trim().isEmpty) return;

    if (_LinkUtil.isPdf(link)) {
      // Buka preview PDF in-app
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PdfPreviewScreen(url: link, title: judul),
        ),
      );
    } else {
      // Bukan PDF (misalnya video/link lain) -> buka via browser/aplikasi eksternal
      final uri = Uri.tryParse(link);
      if (uri != null && await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        _showSnack("Link tidak valid atau tidak bisa dibuka", danger: true);
      }
    }
  }

  // ─── Build ────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ));

    return Scaffold(
      backgroundColor: _C.bgBase,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: _C.accent,
        elevation: 3,
        onPressed: tambahMateri,
        icon: const Icon(Icons.add_rounded),
        label: Text("Materi",
            style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: materiCollection
                  .orderBy('urutan', descending: false)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: _C.accent),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Text("Terjadi kesalahan: ${snapshot.error}",
                        style: GoogleFonts.poppins(
                            fontSize: 12.5, fontWeight: FontWeight.bold)),
                  );
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return _EmptyState(onTambah: tambahMateri);
                }

                final docs = snapshot.data!.docs;

                final filtered = docs.where((doc) {
                  final data = doc.data();
                  final judul =
                      (data['judul_materi'] ?? '').toString().toLowerCase();
                  return judul.contains(keyword);
                }).toList();

                if (filtered.isEmpty) {
                  return const _EmptyState(searchMode: true);
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 100),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final materi = filtered[index];
                    final data = materi.data();
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: _AnimatedEntry(
                        index: index,
                        child: _buildMateriCard(materi.id, data),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ── Header (ikon materi mengambang, gaya GuruPage) ──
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
            child: FadeTransition(
              opacity: _headerFade,
              child: SlideTransition(
                position: _headerSlide,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(22, 14, 22, 22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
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
                              child: const Icon(Icons.arrow_back_rounded,
                                  color: Colors.white, size: 18),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Kelola Materi',
                                    style: GoogleFonts.poppins(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 17)),
                                const SizedBox(height: 2),
                                Text('Atur bahan ajar untuk siswa',
                                    style: GoogleFonts.poppins(
                                        color: Colors.white.withOpacity(0.85),
                                        fontWeight: FontWeight.w700,
                                        fontSize: 11.5)),
                              ],
                            ),
                          ),
                        ],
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
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.white.withOpacity(0.18)),
                        ),
                        child: TextField(
                          controller: searchController,
                          style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.bold),
                          onChanged: (value) {
                            setState(() => keyword = value.toLowerCase());
                          },
                          decoration: InputDecoration(
                            hintText: "Cari materi...",
                            hintStyle: GoogleFonts.poppins(
                                color: Colors.white.withOpacity(0.8),
                                fontSize: 13,
                                fontWeight: FontWeight.w700),
                            prefixIcon: Icon(Icons.search,
                                color: Colors.white.withOpacity(0.95), size: 20),
                            suffixIcon: keyword.isNotEmpty
                                ? IconButton(
                                    icon: Icon(Icons.close,
                                        size: 18,
                                        color: Colors.white.withOpacity(0.95)),
                                    onPressed: () {
                                      searchController.clear();
                                      setState(() => keyword = "");
                                    },
                                  )
                                : null,
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                                vertical: 14, horizontal: 4),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Materi Card (neumorphic) ────────────────────────────────────
  Widget _buildMateriCard(String id, Map<String, dynamic> data) {
    final urutan = data['urutan']?.toString() ?? '-';
    final judul = data['judul_materi']?.toString() ?? '';
    final link = (data['link_materi'] ?? '').toString().trim();
    final hasLink = link.isNotEmpty;
    final isPdf = hasLink && _LinkUtil.isPdf(link);

    return _NeumorphBox(
      borderRadius: 18,
      blurRadius: 12,
      distance: 5,
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFFDDE8FB),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Text(urutan,
                style: GoogleFonts.poppins(
                    color: _C.accent, fontWeight: FontWeight.w800, fontSize: 14)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  judul,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w800, fontSize: 14, color: _C.textDark),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.calendar_today_rounded, size: 11, color: _C.textGrey),
                    const SizedBox(width: 4),
                    Text(
                      _formatTanggal(data['created_at']),
                      style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: _C.textGrey,
                          fontWeight: FontWeight.w800),
                    ),
                    if (hasLink) ...[
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () => _bukaLinkMateri(link, judul),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: _C.successBg,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isPdf
                                    ? Icons.picture_as_pdf_rounded
                                    : Icons.link_rounded,
                                size: 10,
                                color: _C.successFg,
                              ),
                              const SizedBox(width: 3),
                              Text(isPdf ? "Lihat PDF" : "Link",
                                  style: GoogleFonts.poppins(
                                      fontSize: 9.5,
                                      color: _C.successFg,
                                      fontWeight: FontWeight.w800)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            icon:  const Icon(Icons.more_vert_rounded, color: _C.textDark, size: 20),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            color: _C.bgBase,
            onSelected: (value) {
              if (value == "edit") editMateri(id, data);
              if (value == "hapus") hapusMateri(id, judul);
              if (value == "preview" && hasLink) _bukaLinkMateri(link, judul);
            },
            itemBuilder: (context) => [
              if (hasLink)
                PopupMenuItem(
                  value: "preview",
                  child: Row(children: [
                    Icon(
                        isPdf
                            ? Icons.picture_as_pdf_rounded
                            : Icons.open_in_new_rounded,
                        size: 17,
                        color: _C.successFg),
                    const SizedBox(width: 10),
                    Text(isPdf ? "Preview PDF" : "Buka Link",
                        style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: _C.textDark)),
                  ]),
                ),
              PopupMenuItem(
                value: "edit",
                child: Row(children: [
                  const Icon(Icons.edit_rounded, size: 17, color: _C.accent),
                  const SizedBox(width: 10),
                  Text("Edit",
                      style: GoogleFonts.poppins(
                          fontSize: 13, fontWeight: FontWeight.w800, color: _C.textDark)),
                ]),
              ),
              PopupMenuItem(
                value: "hapus",
                child: Row(children: [
                  const Icon(Icons.delete_rounded, size: 17, color: _C.danger),
                  const SizedBox(width: 10),
                  Text("Hapus",
                      style: GoogleFonts.poppins(
                          fontSize: 13, fontWeight: FontWeight.w800, color: _C.danger)),
                ]),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------- Animated list entry (fade + slide-up staggered) ----------------
class _AnimatedEntry extends StatelessWidget {
  final int index;
  final Widget child;

  const _AnimatedEntry({required this.index, required this.child});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 380 + (index.clamp(0, 8) * 40)),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 18),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

// ---------------- Empty State Widget ----------------
class _EmptyState extends StatelessWidget {
  final bool searchMode;
  final VoidCallback? onTambah;

  const _EmptyState({this.searchMode = false, this.onTambah});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 84,
            height: 84,
            decoration: const BoxDecoration(
              color:  Color(0xFFDDE8FB),
              shape: BoxShape.circle,
            ),
            child: Icon(
              searchMode ? Icons.search_off_rounded : Icons.menu_book_rounded,
              size: 36,
              color: _C.accent,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            searchMode ? "Materi tidak ditemukan" : "Belum ada materi",
            style: GoogleFonts.poppins(
                fontSize: 15, fontWeight: FontWeight.w800, color: _C.textDark),
          ),
          const SizedBox(height: 6),
          Text(
            searchMode ? "Coba kata kunci lain" : "Tambahkan materi pertama Anda",
            style: GoogleFonts.poppins(
                fontSize: 12.5, color: _C.textGrey, fontWeight: FontWeight.w700),
          ),
          if (!searchMode && onTambah != null) ...[
            const SizedBox(height: 22),
            ElevatedButton.icon(
              onPressed: onTambah,
              style: ElevatedButton.styleFrom(
                backgroundColor: _C.accent,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text("Tambah Materi",
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.bold, fontSize: 12.5)),
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------- Reusable Form Dialog (neumorphic) ----------------
class _MateriFormDialog extends StatelessWidget {
  final String title;
  final IconData icon;
  final TextEditingController judulController;
  final TextEditingController deskripsiController;
  final TextEditingController linkController;
  final TextEditingController urutanController;
  final InputDecoration Function(String label, {String? hint, IconData? icon})
      inputDecoration;
  final String submitLabel;
  final Future<void> Function() onSubmit;

  const _MateriFormDialog({
    required this.title,
    required this.icon,
    required this.judulController,
    required this.deskripsiController,
    required this.linkController,
    required this.urutanController,
    required this.inputDecoration,
    required this.submitLabel,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: _C.bgBase,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDDE8FB),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: _C.accent, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                        fontSize: 16, fontWeight: FontWeight.w800, color: _C.textDark),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              TextField(
                controller: judulController,
                style: GoogleFonts.poppins(
                    fontSize: 13.5, fontWeight: FontWeight.w700, color: _C.textDark),
                decoration: inputDecoration(
                  "Judul Materi",
                  hint: "Masukkan judul materi",
                  icon: Icons.title_rounded,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: deskripsiController,
                maxLines: 4,
                style: GoogleFonts.poppins(
                    fontSize: 13.5, fontWeight: FontWeight.w700, color: _C.textDark),
                decoration: inputDecoration(
                  "Deskripsi / Isi Materi",
                  hint: "Masukkan deskripsi atau isi materi",
                  icon: Icons.description_outlined,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: linkController,
                style: GoogleFonts.poppins(
                    fontSize: 13.5, fontWeight: FontWeight.w700, color: _C.textDark),
                decoration: inputDecoration(
                  "Link Materi (opsional)",
                  hint: "https://... (PDF, video, dll)",
                  icon: Icons.link_rounded,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: urutanController,
                keyboardType: TextInputType.number,
                style: GoogleFonts.poppins(
                    fontSize: 13.5, fontWeight: FontWeight.w700, color: _C.textDark),
                decoration: inputDecoration(
                  "Urutan",
                  hint: "Nomor urutan materi",
                  icon: Icons.sort_rounded,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape:
                            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        side: BorderSide(color: Colors.grey.shade300),
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: Text("Batal",
                          style: GoogleFonts.poppins(
                              color: _C.textDark, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _C.accent,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape:
                            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      onPressed: onSubmit,
                      child: Text(submitLabel,
                          style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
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