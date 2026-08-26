import 'package:flutter/material.dart';

import 'link_embed_util.dart';
import 'materi_webview_mobile.dart'
    if (dart.library.html) 'materi_webview_web.dart' as impl;

/// Halaman yang menampilkan materi (link) di dalam aplikasi,
/// menggunakan WebView (Android/iOS) atau iframe (Web),
/// sehingga pengguna tidak pindah ke tab/browser lain.
class MateriWebViewScreen extends StatelessWidget {
  final String url;
  final String title;

  const MateriWebViewScreen({
    super.key,
    required this.url,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    // Konversi otomatis link Google Drive/Docs/YouTube ke format embed
    // supaya bisa tampil langsung di dalam WebView/iframe.
    final embedUrl = convertToEmbedUrl(url);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        title: Text(
          title.isEmpty ? "Materi" : title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: SafeArea(
        child: impl.MateriWebViewBody(url: embedUrl),
      ),
    );
  }
}