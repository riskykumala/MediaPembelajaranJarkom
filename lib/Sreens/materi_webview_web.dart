// ignore_for_file: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'dart:ui_web' as ui_web;

import 'package:flutter/material.dart';

/// Body untuk platform Web, menampilkan materi memakai <iframe>
/// agar tetap berada di dalam halaman aplikasi (tidak buka tab baru).
class MateriWebViewBody extends StatefulWidget {
  final String url;
  const MateriWebViewBody({super.key, required this.url});

  @override
  State<MateriWebViewBody> createState() => _MateriWebViewBodyState();
}

class _MateriWebViewBodyState extends State<MateriWebViewBody> {
  late final String _viewId;
  late final html.IFrameElement _iframe;

  // ── Zoom state ──
  double _zoomLevel = 1.0;
  static const double _minZoom = 0.5;
  static const double _maxZoom = 2.5;
  static const double _zoomStep = 0.1;

  @override
  void initState() {
    super.initState();
    _viewId = 'materi-iframe-${widget.url.hashCode}';

    _iframe = html.IFrameElement()
      ..src = widget.url
      ..style.border = 'none'
      ..style.width = '100%'
      ..style.height = '100%'
      ..style.transformOrigin = 'center center'
      ..style.transition = 'transform 0.15s ease-out'
      ..allowFullscreen = true;

    // Daftarkan factory hanya sekali per URL unik.
    // ignore: undefined_prefixed_name
    ui_web.platformViewRegistry.registerViewFactory(_viewId, (int _) => _iframe);
  }

  // Catatan: karena iframe umumnya cross-origin (Google Drive/YouTube),
  // kita tidak bisa menyuntik JS ke dalam contentDocument-nya.
  // Jadi yang di-zoom adalah elemen iframe itu sendiri via CSS transform.
  void _applyZoom() {
    _iframe.style.transform = 'scale($_zoomLevel)';
  }

  void _zoomIn() {
    setState(() => _zoomLevel = (_zoomLevel + _zoomStep).clamp(_minZoom, _maxZoom));
    _applyZoom();
  }

  void _zoomOut() {
    setState(() => _zoomLevel = (_zoomLevel - _zoomStep).clamp(_minZoom, _maxZoom));
    _applyZoom();
  }

  void _zoomReset() {
    setState(() => _zoomLevel = 1.0);
    _applyZoom();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: Stack(
        children: [
          Positioned.fill(child: HtmlElementView(viewType: _viewId)),
          Positioned(
            right: 16,
            bottom: 16,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _zoomButton(icon: Icons.add, onTap: _zoomLevel < _maxZoom ? _zoomIn : null),
                const SizedBox(height: 6),
                _zoomLabel(),
                const SizedBox(height: 6),
                _zoomButton(icon: Icons.remove, onTap: _zoomLevel > _minZoom ? _zoomOut : null),
                const SizedBox(height: 6),
                _zoomButton(icon: Icons.refresh_rounded, onTap: _zoomReset, small: true),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _zoomLabel() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.75),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '${(_zoomLevel * 100).round()}%',
        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _zoomButton({required IconData icon, VoidCallback? onTap, bool small = false}) {
    return Material(
      color: Colors.white,
      elevation: 4,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(small ? 8 : 10),
          child: Icon(
            icon,
            size: small ? 18 : 22,
            color: onTap == null ? Colors.grey.shade400 : Colors.black87,
          ),
        ),
      ),
    );
  }
}