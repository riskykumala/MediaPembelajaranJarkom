import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:webview_flutter/webview_flutter.dart';

class Webview3 extends StatefulWidget {
  const Webview3({super.key});

  @override
  State<Webview3> createState() => _ViewerState();
}

class _ViewerState extends State<Webview3> {
  late final WebViewController _controller;
  bool _isLoading = true;

  // ============================================================
  // GANTI URL INI dengan URL embed Sketchfab model Connector SC kamu
  // Contoh: https://sketchfab.com/models/MODEL_ID/embed
  // ============================================================
  static const String _sketchfabEmbedUrl =
      "https://sketchfab.com/models/8124ef30509545808b69bbb96c9674a9/embed"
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
          "Simulasi Connector SC 3D",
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
                colors: [Color(0xFF7C3AED), Color(0xFFEC4899)],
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
                  "Connector SC",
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
                                  color: Color(0xFF7C3AED),
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  "Memuat model 3D...",
                                  style: GoogleFonts.poppins(
                                    color: const Color(0xFF7C3AED),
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
                        color: Color(0xFF7C3AED),
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        "Informasi Connector SC",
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
                    "SC (Subscriber Connector) adalah konektor kabel fiber optik yang digunakan untuk menghubungkan ujung kabel serat optik ke perangkat jaringan seperti patch panel, switch, atau media converter.",
                  ),
                  _infoRow(
                    "Kegunaan",
                    "Memiliki desain push-pull berbentuk persegi yang memudahkan pemasangan dan pelepasan dengan cepat, serta memberikan koneksi yang stabil dengan tingkat redaman sinyal yang rendah.",
                  ),
                  _infoRow(
                    "Penggunaan",
                    "Umum digunakan pada jaringan fiber optik FTTH (Fiber To The Home), data center, dan jalur backbone telekomunikasi.",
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
          const Icon(Icons.check_circle, color: Color(0xFFEC4899), size: 18),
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