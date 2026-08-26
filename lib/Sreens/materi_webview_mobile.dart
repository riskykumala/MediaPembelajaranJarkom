import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

/// Body WebView untuk platform mobile (Android & iOS).
class MateriWebViewBody extends StatefulWidget {
  final String url;
  const MateriWebViewBody({super.key, required this.url});

  @override
  State<MateriWebViewBody> createState() => _MateriWebViewBodyState();
}

class _MateriWebViewBodyState extends State<MateriWebViewBody> {
  late final WebViewController _controller;
  bool _isLoading = true;
  bool _hasError = false;

  // ── Zoom state ──
  double _zoomLevel = 1.0;
  static const double _minZoom = 0.5;
  static const double _maxZoom = 2.5;
  static const double _zoomStep = 0.1;

  // Script untuk memaksa viewport agar bisa di-pinch zoom,
  // meskipun halaman aslinya memasang user-scalable=no
  static const String _enableZoomScript = '''
    (function() {
      var meta = document.querySelector('meta[name="viewport"]');
      if (!meta) {
        meta = document.createElement('meta');
        meta.name = 'viewport';
        document.getElementsByTagName('head')[0].appendChild(meta);
      }
      meta.setAttribute('content',
        'width=device-width, initial-scale=1.0, minimum-scale=1.0, maximum-scale=5.0, user-scalable=yes'
      );
    })();
  ''';

  // Script untuk menerapkan zoom level lewat tombol.
  //
  // PERBAIKAN: sebelumnya pakai `transform: scale()` + manual
  // `body.style.width = '<100/level>%'`. Pendekatan itu TIDAK
  // menyesuaikan tinggi dokumen, sehingga pada halaman yang punya
  // elemen position:fixed/absolute atau container full-height,
  // konten jadi "terdorong" keluar viewport dan layar terlihat
  // kosong/hitam begitu tombol zoom ditekan (terlihat di video yang
  // dikirim: AppBar normal tapi body benar-benar blank, hanya
  // menyisakan kursor kedip).
  //
  // Sekarang pakai CSS `zoom` (didukung penuh oleh Chromium/Android
  // WebView) yang membuat browser reflow ulang layout secara natural,
  // termasuk tinggi & scroll dokumen — jadi tidak ada lagi konten yang
  // hilang.
  String _buildZoomScript(double level) {
    return """
      (function() {
        document.documentElement.style.zoom = '$level';
      })();
    """;
  }

  @override
  void initState() {
    super.initState();

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) {
            if (mounted) {
              setState(() {
                _isLoading = true;
                _hasError = false;
              });
            }
          },
          onPageFinished: (_) async {
            // Suntikkan script setelah halaman selesai dimuat
            await _controller.runJavaScript(_enableZoomScript);
            await _controller.runJavaScript(_buildZoomScript(_zoomLevel));
            if (mounted) setState(() => _isLoading = false);
          },
          onWebResourceError: (_) {
            if (mounted) {
              setState(() {
                _isLoading = false;
                _hasError = true;
              });
            }
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url));

    // Pengaturan khusus Android agar built-in zoom controls aktif
    if (_controller.platform is AndroidWebViewController) {
      final androidController = _controller.platform as AndroidWebViewController;
      androidController.setMediaPlaybackRequiresUserGesture(false);
    }
  }

  void _applyZoom() {
    _controller.runJavaScript(_buildZoomScript(_zoomLevel));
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
    return Stack(
      children: [
        WebViewWidget(controller: _controller),
        if (_isLoading)
          const Center(child: CircularProgressIndicator()),
        if (_hasError)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.grey),
                  const SizedBox(height: 12),
                  const Text(
                    "Gagal memuat materi. Periksa koneksi internet Anda.",
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () {
                      setState(() => _hasError = false);
                      _controller.loadRequest(Uri.parse(widget.url));
                    },
                    child: const Text("Coba Lagi"),
                  ),
                ],
              ),
            ),
          ),
        if (!_isLoading && !_hasError) _buildZoomControls(),
      ],
    );
  }

  // ── Kontrol zoom (+/-/reset) mengambang di pojok kanan bawah ──
  Widget _buildZoomControls() {
    return Positioned(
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