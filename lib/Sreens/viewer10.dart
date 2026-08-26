import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:webview_flutter/webview_flutter.dart';

class Viewer10 extends StatefulWidget {
  const Viewer10({super.key});

  @override
  State<Viewer10> createState() => _Viewer9State();
}

class _Viewer9State extends State<Viewer10> {
  late final WebViewController _controller;
  bool _isLoading = true;

  // ============================================================
  // Sketchfab Embed — 48 Way Network Switch by cavicom
  // Model ID: 4ada17c4d93b47d9ad64ebc59480bcc8
  // ============================================================
  static const String _sketchfabEmbedUrl =
      "https://sketchfab.com/models/4ada17c4d93b47d9ad64ebc59480bcc8/embed"
      '?autostart=1'
      '&ui_theme=dark'
      '&camera=0'
      '&transparent=0'
      '&ui_controls=1'
      '&ui_infos=0'
      '&ui_stop=0'
      '&ui_watermark=1'
      '&ui_ar=0';

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) => setState(() => _isLoading = true),
          onPageFinished: (_) => setState(() => _isLoading = false),
        ),
      )
      ..loadRequest(Uri.parse(_sketchfabEmbedUrl));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),

      // =========================================================
      // APP BAR
      // =========================================================
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        backgroundColor: const Color(0xFF0F172A),
        title: Text(
          "Simulasi Switch 3D",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 20,
            color: Colors.white,
          ),
        ),
      ),

      // =========================================================
      // BODY
      // =========================================================
      body: Column(
        children: [

          // =====================================================
          // HEADER — hanya ikon + judul, tanpa teks deskripsi
          // =====================================================
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF1D4ED8), Color(0xFF0EA5E9)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(28),
                bottomRight: Radius.circular(28),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.device_hub_rounded,
                  color: Colors.white,
                  size: 36,
                ),
                const SizedBox(width: 14),
                Text(
                  "Switch 48 Port",
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 22,
                  ),
                ),
              ],
            ),
          ),

          // =====================================================
          // VIEWER 3D
          // =====================================================
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Stack(
                    children: [
                      WebViewWidget(controller: _controller),
                      if (_isLoading)
                        Container(
                          color: const Color(0xFFEAF4FF),
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const CircularProgressIndicator(
                                  color: Color(0xFF1D4ED8),
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  "Memuat model 3D...",
                                  style: GoogleFonts.poppins(
                                    color: const Color(0xFF1D4ED8),
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // =====================================================
          // PANEL INFORMASI
          // =====================================================
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        color: Color(0xFF1D4ED8),
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        "Informasi Switch 48 Port",
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _infoRow("Fungsi",
                      "Menghubungkan hingga 48 perangkat dalam satu jaringan LAN secara bersamaan."),
                  _infoRow("Jumlah Port",
                      "48 port RJ45 Gigabit, ideal untuk jaringan skala besar dan data center."),
                  _infoRow("Kecepatan",
                      "Mendukung 10/100/1000 Mbps (Gigabit) per port dengan switching capacity tinggi."),
                  _infoRow("Form Factor",
                      "Rack-mount 1U untuk dipasang di server rack 19 inci secara profesional."),
                  _infoRow("Penggunaan",
                      "Digunakan di data center, kampus, gedung korporat, dan infrastruktur enterprise."),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =============================================================
  // WIDGET BARIS INFORMASI
  // =============================================================
  static Widget _infoRow(String title, String desc) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle, color: Color(0xFF0EA5E9), size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: GoogleFonts.poppins(
                  color: Colors.black87,
                  fontSize: 13,
                  height: 1.5,
                ),
                children: [
                  TextSpan(
                    text: "$title: ",
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  TextSpan(text: desc),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}