import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:webview_flutter/webview_flutter.dart';

// ─────────────────────────────────────────────
//  KONSTANTA WARNA (disamakan dengan MateriScreen / GuruPage)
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
  // Diperdalam agar tidak pudar (disamakan dengan MateriScreen)
  static const textGrey    = Color(0xFF5A6B94);
  static const danger      = Color(0xFFE53935);
  static const dangerBg    = Color(0xFFFDE3E1);
}

// ─────────────────────────────────────────────
//  NEUMORPHISM HELPER (disamakan dengan MateriScreen)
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
  final String type; // 'play' | 'film' | 'camera' | 'wave'
  final double x, y, size, angle, phase;
  const _IconData(this.type, this.x, this.y, this.size, this.angle, this.phase);
}

// ─────────────────────────────────────────────
//  HEADER PAINTER (Sinyal Broadcast + Ikon Video Mengambang)
//  — versi khusus Kelola Video: node grid 3D & ikon alat tulis
//  dihapus, diganti tema video (play, film, camera, waveform)
//  serta cincin sinyal broadcast yang berdenyut dari satu titik.
// ─────────────────────────────────────────────
class _HeaderPainter extends CustomPainter {
  final double anim;
  _HeaderPainter(this.anim);

  static const _icons = [
    _IconData('play',   0.79, 0.25, 18, -0.2, 0.0),
    _IconData('wave',   0.90, 0.50, 10,  0.4, 0.7),
    _IconData('film',   0.85, 0.75, 16,  0.6, 1.4),
    _IconData('play',   0.94, 0.28, 12,  0.3, 2.1),
    _IconData('wave',   0.82, 0.58,  8, -0.5, 2.8),
    _IconData('film',   0.93, 0.85, 11, -0.3, 3.5),
    _IconData('camera', 0.96, 0.43, 15, -0.1, 4.2),
    _IconData('wave',   0.87, 0.20, 13,  0.1, 4.9),
    _IconData('play',   0.75, 0.82,  9,  0.7, 5.6),
    _IconData('wave',   0.76, 0.40,  7,  0.9, 6.3),
    _IconData('camera', 0.68, 0.30, 14,  0.0, 1.0),
    _IconData('camera', 0.91, 0.68, 10, -0.4, 3.9),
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
    // Teal accent glow, slow independent drift, gives the header a
    // bit more color depth instead of pure blue
    bgPaint.color = const Color(0xFF2EE6C4)
        .withOpacity((0.05 + 0.03 * math.sin(t * 0.3)).clamp(0.0, 1.0));
    canvas.drawCircle(
      Offset(w * 0.30 + math.sin(t * 0.25) * 14, h * 0.75 + math.cos(t * 0.2) * 10),
      h * 0.5,
      bgPaint,
    );

    // ── Broadcast signal rings ─────────────────────────
    // Menggantikan jaringan node 3D: cincin sinyal yang berdenyut
    // keluar dari sebuah ikon play kecil — kesannya "menyiarkan video".
    final ringCenter = Offset(w * 0.80, h * 0.42);
    for (int i = 0; i < 3; i++) {
      final phase = ((anim * 0.6) + i / 3.0) % 1.0;
      final radius = 10 + phase * w * 0.38;
      final ringOpacity = ((1.0 - phase) * 0.16).clamp(0.0, 1.0);
      canvas.drawCircle(
        ringCenter,
        radius,
        Paint()
          ..color = Colors.white.withOpacity(ringOpacity)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
    }
    // Titik jangkar + glyph play kecil di tengah cincin
    canvas.drawCircle(
      ringCenter,
      13,
      Paint()..color = Colors.white.withOpacity(0.16),
    );
    canvas.drawCircle(
      ringCenter,
      13,
      Paint()
        ..color = Colors.white.withOpacity(0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1,
    );
    final playGlyph = Path()
      ..moveTo(ringCenter.dx - 4.2, ringCenter.dy - 5.6)
      ..lineTo(ringCenter.dx - 4.2, ringCenter.dy + 5.6)
      ..lineTo(ringCenter.dx + 6.2, ringCenter.dy)
      ..close();
    canvas.drawPath(playGlyph, Paint()..color = Colors.white.withOpacity(0.85));

    // ── Floating video icons ───────────────────────────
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
        case 'play':
          _drawPlay(canvas, ic.size, opacity);
          break;
        case 'film':
          _drawFilm(canvas, ic.size, opacity);
          break;
        case 'camera':
          _drawCamera(canvas, ic.size, opacity);
          break;
        case 'wave':
          _drawWave(canvas, ic.size, opacity);
          break;
        default:
          _drawPlay(canvas, ic.size, opacity);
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
    // A soft light band that glides across the header every cycle,
    // giving the whole card a subtle "glass" shine instead of a flat gradient.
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

  // ── Icon drawing helpers (tema video) ──────────────

  void _drawPlay(Canvas canvas, double size, double opacity) {
    final stroke = Paint()
      ..color = Colors.white.withOpacity(0.9 * opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final glowFill = Paint()
      ..color = Colors.white.withOpacity(0.12 * opacity)
      ..style = PaintingStyle.fill;
    final triFill = Paint()
      ..color = Colors.white.withOpacity(0.9 * opacity)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset.zero, size, glowFill);
    canvas.drawCircle(Offset.zero, size, stroke);

    final triSize = size * 0.62;
    final path = Path()
      ..moveTo(-triSize * 0.42, -triSize * 0.62)
      ..lineTo(-triSize * 0.42, triSize * 0.62)
      ..lineTo(triSize * 0.75, 0)
      ..close();
    canvas.drawPath(path, triFill);
  }

  void _drawFilm(Canvas canvas, double size, double opacity) {
    final w = size * 1.7;
    final h = size * 1.35;
    final fill = Paint()
      ..color = Colors.white.withOpacity(0.12 * opacity)
      ..style = PaintingStyle.fill;
    final stroke = Paint()
      ..color = Colors.white.withOpacity(0.9 * opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;

    // Badan clapperboard
    final bodyRect = Rect.fromLTWH(-w / 2, -h / 2 + h * 0.30, w, h * 0.70);
    final bodyRRect =
        RRect.fromRectAndRadius(bodyRect, const Radius.circular(2));
    canvas.drawRRect(bodyRRect, fill);
    canvas.drawRRect(bodyRRect, stroke);

    // Batang atas (miring, khas clapperboard)
    canvas.save();
    canvas.translate(0, -h / 2 + h * 0.15);
    canvas.rotate(-0.14);
    final topRect =
        Rect.fromCenter(center: Offset.zero, width: w * 1.02, height: h * 0.28);
    canvas.drawRect(topRect, fill);
    canvas.drawRect(topRect, stroke);
    final stripePaint = Paint()
      ..color = Colors.white.withOpacity(0.65 * opacity)
      ..strokeWidth = 2.0;
    for (int i = -2; i <= 2; i++) {
      final x = topRect.left + topRect.width * (i + 2) / 4.4;
      canvas.drawLine(
        Offset(x, topRect.top),
        Offset(x - topRect.height * 0.45, topRect.bottom),
        stripePaint,
      );
    }
    canvas.restore();
  }

  void _drawCamera(Canvas canvas, double size, double opacity) {
    final fill = Paint()
      ..color = Colors.white.withOpacity(0.12 * opacity)
      ..style = PaintingStyle.fill;
    final stroke = Paint()
      ..color = Colors.white.withOpacity(0.9 * opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;

    final bodyRect = Rect.fromCenter(
      center: Offset(-size * 0.18, 0),
      width: size * 1.5,
      height: size * 1.05,
    );
    final bodyRRect =
        RRect.fromRectAndRadius(bodyRect, const Radius.circular(3));
    canvas.drawRRect(bodyRRect, fill);
    canvas.drawRRect(bodyRRect, stroke);

    // Lensa trapesium menjorok ke kanan (khas kamera video)
    final lens = Path()
      ..moveTo(bodyRect.right, -size * 0.30)
      ..lineTo(bodyRect.right + size * 0.55, -size * 0.48)
      ..lineTo(bodyRect.right + size * 0.55, size * 0.48)
      ..lineTo(bodyRect.right, size * 0.30)
      ..close();
    canvas.drawPath(lens, fill);
    canvas.drawPath(lens, stroke);

    // Titik rekam merah
    canvas.drawCircle(
      Offset(bodyRect.left + size * 0.35, bodyRect.top + size * 0.26),
      size * 0.12,
      Paint()..color = const Color(0xFFFF6B6B).withOpacity(0.85 * opacity),
    );
  }

  void _drawWave(Canvas canvas, double size, double opacity) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.9 * opacity)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = size * 0.26;
    final heights = [0.4, 0.9, 0.6, 1.0, 0.5];
    final barW = size * 0.5;
    final totalW = barW * heights.length;
    for (int i = 0; i < heights.length; i++) {
      final x = -totalW / 2 + barW * i + barW / 2;
      final barH = size * 1.3 * heights[i];
      canvas.drawLine(Offset(x, -barH / 2), Offset(x, barH / 2), paint);
    }
  }

  @override
  bool shouldRepaint(_HeaderPainter old) => old.anim != anim;
}

// ════════════════════════════════════════════════════════
// HELPER
// ════════════════════════════════════════════════════════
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

String youtubeThumbnail(String videoId) =>
    'https://img.youtube.com/vi/$videoId/hqdefault.jpg';

// ════════════════════════════════════════════════════════
// MODEL
// ════════════════════════════════════════════════════════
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
    return id != null ? youtubeThumbnail(id) : '';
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

  Map<String, dynamic> toCreateMap() => {
    'judul_video': judulVideo,
    'deskripsi': deskripsi,
    'video_url': videoUrl,
    'durasi': durasi,
    'urutan': urutan,
    'createdat': FieldValue.serverTimestamp(),
  };

  Map<String, dynamic> toUpdateMap() => {
    'judul_video': judulVideo,
    'deskripsi': deskripsi,
    'video_url': videoUrl,
    'durasi': durasi,
    'urutan': urutan,
    'updated_at': FieldValue.serverTimestamp(),
  };
}

// ════════════════════════════════════════════════════════
// REPOSITORY
// ════════════════════════════════════════════════════════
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

  Future<void> tambah(VideoModel v) => _col.add(v.toCreateMap());

  Future<void> update(String id, VideoModel v) =>
      _col.doc(id).update(v.toUpdateMap());

  Future<void> hapus(String id) => _col.doc(id).delete();
}

// ════════════════════════════════════════════════════════
// FORM RESULT
// ════════════════════════════════════════════════════════
class VideoFormResult {
  final String judulVideo;
  final String deskripsi;
  final String videoUrl;
  final String durasi;
  final int urutan;

  const VideoFormResult({
    required this.judulVideo,
    required this.deskripsi,
    required this.videoUrl,
    required this.durasi,
    required this.urutan,
  });
}

// ════════════════════════════════════════════════════════
// WIDGET PREVIEW / PLAYER YOUTUBE — via WebView + youtube-nocookie.com
//
// KENAPA PAKAI INI (bukan youtube_player_flutter / youtube_player_iframe):
// Package lama memutar video lewat WebView dengan origin "www.youtube.com".
// Sejak YouTube memperketat validasi referrer, origin tsb sering ditolak
// dan memunculkan "Error code: 152" walau video & embed-nya sendiri baik-
// baik saja. Fix yang terbukti bekerja: load WebView manual dengan origin
// "www.youtube-nocookie.com", sama seperti di video_player.dart.
// ════════════════════════════════════════════════════════
class _YoutubeEmbedPlayer extends StatefulWidget {
  const _YoutubeEmbedPlayer({
    super.key,
    required this.videoId,
    this.autoPlay = false,
  });

  final String videoId;
  final bool autoPlay;

  @override
  State<_YoutubeEmbedPlayer> createState() => _YoutubeEmbedPlayerState();
}

class _YoutubeEmbedPlayerState extends State<_YoutubeEmbedPlayer> {
  late WebViewController _controller;
  bool _isLoading = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _initController();
  }

  @override
  void didUpdateWidget(covariant _YoutubeEmbedPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Kalau videoId berubah (mis. user ganti URL di form), reload player.
    if (oldWidget.videoId != widget.videoId) {
      _initController();
    }
  }

  void _initController() {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    final html = _buildPlayerHtml(widget.videoId, widget.autoPlay);

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.black)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) {
            final url = request.url;
            final isInitialFrame =
                url.startsWith('about:blank') || url.startsWith('data:');
            final isYoutubeEmbedResource =
                url.contains('youtube-nocookie.com') ||
                url.contains('youtube.com') ||
                url.contains('ytimg.com') ||
                url.contains('googlevideo.com') ||
                url.contains('doubleclick.net');
            if (isInitialFrame || isYoutubeEmbedResource) {
              return NavigationDecision.navigate;
            }
            return NavigationDecision.prevent;
          },
          onPageFinished: (_) {
            if (mounted) setState(() => _isLoading = false);
          },
          onWebResourceError: (error) {
            if (mounted && error.isForMainFrame == true) {
              setState(() {
                _isLoading = false;
                _hasError = true;
              });
            }
          },
        ),
      )
      ..loadHtmlString(html, baseUrl: 'https://www.youtube-nocookie.com');
  }

  String _buildPlayerHtml(String videoId, bool autoPlay) {
    final autoplayParam = autoPlay ? 1 : 0;
    return '''
<!DOCTYPE html>
<html>
<head>
  <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
  <style>
    html, body { margin: 0; padding: 0; background: #000; height: 100%; overflow: hidden; }
    iframe { width: 100%; height: 100%; border: 0; display: block; }
  </style>
</head>
<body>
  <iframe
    src="https://www.youtube-nocookie.com/embed/$videoId?autoplay=$autoplayParam&playsinline=1&rel=0&modestbranding=1&fs=1"
    allow="autoplay; encrypted-media; picture-in-picture; fullscreen"
    allowfullscreen>
  </iframe>
</body>
</html>
''';
  }

  void _reload() => _initController();

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(color: Colors.black),
          if (!_hasError) WebViewWidget(controller: _controller),
          if (_isLoading && !_hasError)
            const CircularProgressIndicator(color: Colors.white70),
          if (_hasError) _buildError(),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.error_outline_rounded, color: Colors.white70, size: 34),
        const SizedBox(height: 10),
        Text(
          'Video gagal dimuat',
          style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12),
        ),
        const SizedBox(height: 10),
        TextButton.icon(
          onPressed: _reload,
          icon: const Icon(Icons.refresh_rounded, size: 16, color: Colors.white),
          label: Text('Coba Lagi',
              style: GoogleFonts.poppins(color: Colors.white, fontSize: 12)),
        ),
      ],
    );
  }
}

// ════════════════════════════════════════════════════════
// DIALOG PEMUTAR VIDEO
// ════════════════════════════════════════════════════════
class _VideoPlayerDialog extends StatelessWidget {
  const _VideoPlayerDialog({required this.videoId, required this.judul});

  final String videoId;
  final String judul;

  static Future<void> show(
    BuildContext context, {
    required String videoId,
    required String judul,
  }) {
    return showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (_) => _VideoPlayerDialog(videoId: videoId, judul: judul),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.black,
      insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 6, 6),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    judul,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, color: Colors.white),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(18),
            ),
            child: _YoutubeEmbedPlayer(videoId: videoId, autoPlay: true),
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════
// FORM DIALOG (neumorphic, gaya sama dgn _MateriFormDialog)
// ════════════════════════════════════════════════════════
class _VideoFormDialog extends StatefulWidget {
  const _VideoFormDialog({this.initial});

  final VideoModel? initial;

  static Future<VideoFormResult?> show(
    BuildContext context, {
    VideoModel? initial,
  }) {
    return showDialog<VideoFormResult>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _VideoFormDialog(initial: initial),
    );
  }

  @override
  State<_VideoFormDialog> createState() => _VideoFormDialogState();
}

class _VideoFormDialogState extends State<_VideoFormDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _judulCtrl;
  late final TextEditingController _deskripsiCtrl;
  late final TextEditingController _youtubeCtrl;
  late final TextEditingController _durasiCtrl;
  late final TextEditingController _urutanCtrl;

  bool _saving = false;
  String? _previewId;

  bool get _isEdit => widget.initial != null;

  @override
  void initState() {
    super.initState();
    final v = widget.initial;
    _judulCtrl = TextEditingController(text: v?.judulVideo ?? '');
    _deskripsiCtrl = TextEditingController(text: v?.deskripsi ?? '');
    _youtubeCtrl = TextEditingController(text: v?.videoUrl ?? '');
    _durasiCtrl = TextEditingController(text: v?.durasi ?? '');
    _urutanCtrl = TextEditingController(text: (v?.urutan ?? 0).toString());

    _previewId = extractYoutubeId(v?.videoUrl ?? '');
    _youtubeCtrl.addListener(_onYoutubeUrlChanged);
  }

  void _onYoutubeUrlChanged() {
    final id = extractYoutubeId(_youtubeCtrl.text);
    if (id != _previewId) {
      setState(() => _previewId = id);
    }
  }

  @override
  void dispose() {
    _youtubeCtrl.removeListener(_onYoutubeUrlChanged);
    _judulCtrl.dispose();
    _deskripsiCtrl.dispose();
    _youtubeCtrl.dispose();
    _durasiCtrl.dispose();
    _urutanCtrl.dispose();
    super.dispose();
  }

  String? _validateRequired(String? v, String fieldName) {
    if (v == null || v.trim().isEmpty) return '$fieldName harus diisi';
    return null;
  }

  String? _validateYoutubeUrl(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'URL YouTube harus diisi';
    final id = extractYoutubeId(trimmed);
    if (id == null) {
      return 'URL tidak dikenali. Contoh:\nhttps://youtu.be/XXXX atau ?v=XXXX';
    }
    return null;
  }

  Future<void> _onSave() async {
    if (_saving) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);

    final result = VideoFormResult(
      judulVideo: _judulCtrl.text.trim(),
      deskripsi: _deskripsiCtrl.text.trim(),
      videoUrl: _youtubeCtrl.text.trim(),
      durasi: _durasiCtrl.text.trim(),
      urutan: int.tryParse(_urutanCtrl.text) ?? 0,
    );

    if (mounted) Navigator.of(context).pop(result);
  }

  // ─────────────────────────────────────────────
  // Style dekorasi input — font di-bold-kan agar
  // lebih enak dibaca (label, hint, & floating label)
  // ─────────────────────────────────────────────
  InputDecoration _dec({required String label, String? hint, IconData? icon}) {
    return InputDecoration(
      labelText: label,
      labelStyle: GoogleFonts.poppins(
        fontSize: 12.5,
        color: _C.textDark,
        fontWeight: FontWeight.w800,
      ),
      floatingLabelStyle: GoogleFonts.poppins(
        fontSize: 12.5,
        color: _C.accent,
        fontWeight: FontWeight.w800,
      ),
      hintText: hint,
      hintStyle: GoogleFonts.poppins(
        fontSize: 12.5,
        color: _C.textGrey,
        fontWeight: FontWeight.w700,
      ),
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
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _C.danger),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _C.danger, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: _C.bgBase,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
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
                      child: Icon(
                        _isEdit
                            ? Icons.video_settings_rounded
                            : Icons.video_library_rounded,
                        color: _C.accent,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _isEdit ? 'Edit Video' : 'Tambah Video',
                            style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: _C.textDark),
                          ),
                          Text(
                            _isEdit
                                ? 'Perbarui informasi video'
                                : 'Lengkapi detail video untuk siswa',
                            style: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: _C.textGrey),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // ── Preview video (otomatis muncul kalau URL valid) ──
                if (_previewId != null) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    // key: ValueKey supaya widget di-recreate saat
                    // videoId berubah (WebView reload dengan video baru)
                    child: _YoutubeEmbedPlayer(
                      key: ValueKey(_previewId),
                      videoId: _previewId!,
                      autoPlay: false,
                    ),
                  ),
                  const SizedBox(height: 14),
                ] else if (_youtubeCtrl.text.trim().isNotEmpty) ...[
                  // URL sudah diisi tapi belum valid → beri info
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: _C.dangerBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline_rounded,
                            color: _C.danger, size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'URL YouTube belum valid, preview tidak bisa ditampilkan',
                            style: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: _C.danger),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                ],

                // ── Judul Video ──────────────────────────
                TextFormField(
                  controller: _judulCtrl,
                  style: GoogleFonts.poppins(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: _C.textDark,
                  ),
                  decoration: _dec(
                    label: 'Judul Video',
                    hint: 'Masukkan judul video',
                    icon: Icons.title_rounded,
                  ).copyWith(counterText: ''),
                  maxLength: 150,
                  textInputAction: TextInputAction.next,
                  validator: (v) => _validateRequired(v, 'Judul video'),
                  enabled: !_saving,
                ),
                const SizedBox(height: 12),

                // ── Deskripsi ─────────────────────────────
                TextFormField(
                  controller: _deskripsiCtrl,
                  style: GoogleFonts.poppins(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: _C.textDark,
                  ),
                  decoration: _dec(
                    label: 'Deskripsi / Isi Materi',
                    hint: 'Masukkan deskripsi video',
                    icon: Icons.description_outlined,
                  ),
                  maxLines: 3,
                  textInputAction: TextInputAction.next,
                  enabled: !_saving,
                ),
                const SizedBox(height: 12),

                // ── URL YouTube ───────────────────────────
                TextFormField(
                  controller: _youtubeCtrl,
                  style: GoogleFonts.poppins(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: _C.textDark,
                  ),
                  decoration: _dec(
                    label: 'URL YouTube',
                    hint: 'https://youtu.be/xxxxx atau ?v=xxxxx',
                    icon: Icons.smart_display_rounded,
                  ),
                  keyboardType: TextInputType.url,
                  textInputAction: TextInputAction.next,
                  validator: _validateYoutubeUrl,
                  // rebuild agar blok info/preview di atas ikut update
                  onChanged: (_) => setState(() {}),
                  enabled: !_saving,
                ),
                const SizedBox(height: 12),

                // ── Durasi & Urutan ───────────────────────
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _durasiCtrl,
                        style: GoogleFonts.poppins(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: _C.textDark,
                        ),
                        decoration: _dec(
                          label: 'Durasi',
                          hint: '12:34',
                          icon: Icons.timer_rounded,
                        ),
                        textInputAction: TextInputAction.next,
                        validator: (v) => _validateRequired(v, 'Durasi'),
                        enabled: !_saving,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _urutanCtrl,
                        style: GoogleFonts.poppins(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: _C.textDark,
                        ),
                        decoration: _dec(
                          label: 'Urutan',
                          hint: '1',
                          icon: Icons.sort_rounded,
                        ),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        enabled: !_saving,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed:
                            _saving ? null : () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          side: BorderSide(color: Colors.grey.shade300),
                        ),
                        child: Text("Batal",
                            style: GoogleFonts.poppins(
                                color: _C.textDark,
                                fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _saving ? null : _onSave,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _C.accent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          elevation: 0,
                        ),
                        child: _saving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(_isEdit ? 'Update' : 'Simpan',
                                style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.bold)),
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
  }
}

// ════════════════════════════════════════════════════════
// HALAMAN UTAMA — KelolaVideoPage
// ════════════════════════════════════════════════════════
class KelolaVideoPage extends StatefulWidget {
  const KelolaVideoPage({super.key});

  @override
  State<KelolaVideoPage> createState() => _KelolaVideoPageState();
}

class _KelolaVideoPageState extends State<KelolaVideoPage>
    with TickerProviderStateMixin {
  final VideoRepository _repo = VideoRepository();
  final TextEditingController searchController = TextEditingController();
  String keyword = "";

  late AnimationController _headerAnim;
  late AnimationController _headerEntranceAnim;
  late Animation<double> _headerFade;
  late Animation<Offset> _headerSlide;

  @override
  void initState() {
    super.initState();
    _headerAnim = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat();

    // Entrance animation: header content fades in + slides up once
    // when the screen first opens (runs alongside the looping
    // background animation above, not instead of it).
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

  Future<void> _tambah() async {
    final result = await _VideoFormDialog.show(context);
    if (result == null) return;
    try {
      await _repo.tambah(
        VideoModel(
          id: '',
          judulVideo: result.judulVideo,
          deskripsi: result.deskripsi,
          videoUrl: result.videoUrl,
          durasi: result.durasi,
          urutan: result.urutan,
        ),
      );
      _showSnack('Video berhasil ditambahkan');
    } catch (e) {
      _showSnack('Gagal menyimpan video: $e', danger: true);
    }
  }

  Future<void> _edit(VideoModel v) async {
    final result = await _VideoFormDialog.show(context, initial: v);
    if (result == null) return;
    try {
      await _repo.update(
        v.id,
        VideoModel(
          id: v.id,
          judulVideo: result.judulVideo,
          deskripsi: result.deskripsi,
          videoUrl: result.videoUrl,
          durasi: result.durasi,
          urutan: result.urutan,
        ),
      );
      _showSnack('Video berhasil diupdate');
    } catch (e) {
      _showSnack('Gagal mengupdate video: $e', danger: true);
    }
  }

  Future<void> _hapus(VideoModel v) async {
    final confirmed = await _confirmHapus(v.judulVideo);
    if (confirmed != true) return;
    try {
      await _repo.hapus(v.id);
      _showSnack('Video berhasil dihapus');
    } catch (e) {
      _showSnack('Gagal menghapus video: $e', danger: true);
    }
  }

  Future<void> _putar(VideoModel v) async {
    final id = extractYoutubeId(v.videoUrl);
    if (id == null) {
      _showSnack('URL video tidak valid', danger: true);
      return;
    }
    await _VideoPlayerDialog.show(context, videoId: id, judul: v.judulVideo);
  }

  Future<bool?> _confirmHapus(String judul) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => Dialog(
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
                  color: _C.dangerBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.delete_outline_rounded,
                    color: _C.danger, size: 22),
              ),
              const SizedBox(height: 14),
              Text("Hapus Video",
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: _C.textDark)),
              const SizedBox(height: 8),
              Text(
                '"$judul" akan dihapus permanen dan tidak bisa dikembalikan.',
                style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: _C.textDark,
                    height: 1.4),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        side: BorderSide(color: Colors.grey.shade300),
                      ),
                      child: Text("Batal",
                          style: GoogleFonts.poppins(
                              color: _C.textDark,
                              fontWeight: FontWeight.bold)),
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
                      onPressed: () => Navigator.pop(ctx, true),
                      child: Text("Hapus",
                          style: GoogleFonts.poppins(
                              fontWeight: FontWeight.bold)),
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

  void _showSnack(String msg, {bool danger = false}) {
    if (!mounted) return;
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

  // ── Header (sinyal broadcast + ikon video mengambang, gaya MateriScreen) ──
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
                                Text('Kelola Video',
                                    style: GoogleFonts.poppins(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 17)),
                                const SizedBox(height: 2),
                                Text('Atur video pembelajaran untuk siswa',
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
                      // ── Badge tanggal hari ini (gaya sama dengan GuruPage / MateriScreen) ──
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
                      // ── Search bar neumorphic-glass ──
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
                            hintText: "Cari video...",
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

  // ── Video Card (neumorphic) ─────────────────────────────────────
  Widget _buildVideoCard(VideoModel video) {
    final thumbnail = video.resolvedThumbnail;

    return _NeumorphBox(
      borderRadius: 18,
      blurRadius: 12,
      distance: 5,
      padding: const EdgeInsets.all(10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Thumbnail
          ClipRRect(
            borderRadius: BorderRadius.circular(13),
            child: SizedBox(
              width: 84,
              height: 84,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => _putar(video),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      thumbnail.isNotEmpty
                          ? Image.network(
                              thumbnail,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  Container(
                                color: const Color(0xFFDDE8FB),
                                child: const Icon(Icons.smart_display_rounded,
                                    color: _C.accent, size: 26),
                              ),
                            )
                          : Container(
                              color: const Color(0xFFDDE8FB),
                              child: const Icon(Icons.smart_display_rounded,
                                  color: _C.accent, size: 26),
                            ),
                      Container(color: Colors.black.withOpacity(0.30)),
                      const Center(
                        child: Icon(Icons.play_circle_fill_rounded,
                            color: Colors.white, size: 30),
                      ),
                      Positioned(
                        top: 5,
                        left: 5,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: _C.accent,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text('${video.urutan}',
                              style: GoogleFonts.poppins(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white)),
                        ),
                      ),
                      if (video.durasi.isNotEmpty)
                        Positioned(
                          bottom: 5,
                          right: 5,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 5, vertical: 1.5),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.7),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Text(video.durasi,
                                style: GoogleFonts.poppins(
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white)),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Konten
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    video.judulVideo.isNotEmpty
                        ? video.judulVideo
                        : '(Tanpa judul)',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                        color: _C.textDark),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    video.deskripsi.isNotEmpty
                        ? video.deskripsi
                        : 'Belum ada deskripsi',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: _C.textGrey,
                        height: 1.35),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.play_circle_outline_rounded,
                          size: 12, color: _C.accent.withOpacity(0.85)),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          'Ketuk untuk memutar',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: _C.accent.withOpacity(0.85)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          // ── Aksi (Edit / Hapus) ──────────────────────────
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded, color: _C.textDark, size: 20),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            color: _C.bgBase,
            onSelected: (value) {
              if (value == "edit") _edit(video);
              if (value == "hapus") _hapus(video);
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: "edit",
                child: Row(children: [
                  const Icon(Icons.edit_rounded, size: 17, color: _C.accent),
                  const SizedBox(width: 10),
                  Text("Edit",
                      style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: _C.textDark)),
                ]),
              ),
              PopupMenuItem(
                value: "hapus",
                child: Row(children: [
                  const Icon(Icons.delete_rounded, size: 17, color: _C.danger),
                  const SizedBox(width: 10),
                  Text("Hapus",
                      style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: _C.danger)),
                ]),
              ),
            ],
          ),
        ],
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
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: _C.accent,
        elevation: 3,
        onPressed: _tambah,
        icon: const Icon(Icons.add_rounded),
        label: Text("Video",
            style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: StreamBuilder<List<VideoModel>>(
              stream: _repo.watchVideo(),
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

                final list = snapshot.data ?? const <VideoModel>[];

                if (list.isEmpty) {
                  return _EmptyState(onTambah: _tambah);
                }

                final filtered = list
                    .where((v) =>
                        v.judulVideo.toLowerCase().contains(keyword))
                    .toList();

                if (filtered.isEmpty) {
                  return const _EmptyState(searchMode: true);
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 100),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: _AnimatedEntry(
                        index: index,
                        child: _buildVideoCard(filtered[index]),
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
              searchMode
                  ? Icons.search_off_rounded
                  : Icons.video_library_outlined,
              size: 36,
              color: _C.accent,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            searchMode ? "Video tidak ditemukan" : "Belum ada video",
            style: GoogleFonts.poppins(
                fontSize: 15, fontWeight: FontWeight.w800, color: _C.textDark),
          ),
          const SizedBox(height: 6),
          Text(
            searchMode ? "Coba kata kunci lain" : "Tambahkan video pertama Anda",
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
              label: Text("Tambah Video",
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.bold, fontSize: 12.5)),
            ),
          ],
        ],
      ),
    );
  }
}