import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:webview_flutter/webview_flutter.dart';

class Webview2 extends StatefulWidget {
  const Webview2({super.key});

  @override
  State<Webview2> createState() => _ViewerState();
}

class _ViewerState extends State<Webview2> {
  late final WebViewController _controller;
  bool _isLoading = true;

  // ============================================================
  // GANTI URL INI dengan URL embed Sketchfab model Kabel UTP kamu
  // Contoh: https://sketchfab.com/models/MODEL_ID/embed
  // ============================================================
  static const String _sketchfabEmbedUrl =
      "https://sketchfab.com/models/de4147c1e26e4e3f85a86396e2f2cd24/embed"
      '?autostart=1'
      '&ui_controls=1'
      '&ui_infos=0'
      '&ui_inspector=0'
      '&ui_stop=0'
      '&ui_watermark=0'
      '&ui_watermark_link=0';

  @override
  void initState() {
    super.initState();

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFFEAF4FF))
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
          "Simulasi Kabel UTP 3D",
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
                colors: [Color(0xFFD97706), Color(0xFFF59E0B)],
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
                  Icons.cable_rounded,
                  color: Colors.white,
                  size: 36,
                ),
                const SizedBox(width: 14),
                Text(
                  "Kabel UTP",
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
          // VIEWER 3D (Sketchfab Embed via WebView)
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
                      // WebView menampilkan Sketchfab embed
                      WebViewWidget(controller: _controller),

                      // Loading indicator sementara model dimuat
                      if (_isLoading)
                        Container(
                          color: const Color(0xFFEAF4FF),
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const CircularProgressIndicator(
                                  color: Color(0xFFD97706),
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  "Memuat model 3D...",
                                  style: GoogleFonts.poppins(
                                    color: const Color(0xFFD97706),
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
                        color: Color(0xFFD97706),
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        "Informasi Kabel UTP",
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _infoRow(
                    "Fungsi",
                    "Menghantarkan data antar perangkat jaringan melalui 4 pasang kabel tembaga yang saling dipilin.",
                  ),
                  _infoRow(
                    "Kegunaan",
                    "Digunakan sebagai media transmisi kabel pada jaringan LAN untuk menghubungkan komputer, switch, dan router.",
                  ),
                  _infoRow(
                    "Penggunaan",
                    "Umum digunakan di rumah, kantor, sekolah, dan berbagai infrastruktur jaringan kabel.",
                  ),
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
          const Icon(Icons.check_circle, color: Color(0xFFF59E0B), size: 18),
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