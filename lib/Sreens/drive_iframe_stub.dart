// drive_iframe_web.dart
// Widget khusus Flutter Web untuk merender link Google Drive sebagai iframe
// di dalam halaman, sehingga tidak membuka tab baru.
//
// File ini HANYA dikompilasi saat target web (lihat conditional import
// di materi_siswa_screen.dart menggunakan `dart.library.html`).

import 'dart:ui_web' as ui_web;
import 'package:web/web.dart' as web;
import 'package:flutter/material.dart';

class DriveIframeView extends StatefulWidget {
  final String url;
  const DriveIframeView({super.key, required this.url});

  @override
  State<DriveIframeView> createState() => _DriveIframeViewState();
}

class _DriveIframeViewState extends State<DriveIframeView> {
  late final String _viewType;

  @override
  void initState() {
    super.initState();
    _viewType = 'drive-iframe-${widget.url.hashCode}-${DateTime.now().microsecondsSinceEpoch}';

    // Daftarkan factory iframe ke registry Flutter Web
    ui_web.platformViewRegistry.registerViewFactory(_viewType, (int viewId) {
      final iframe = web.HTMLIFrameElement()
        ..src = widget.url
        ..style.border = 'none'
        ..style.width = '100%'
        ..style.height = '100%'
        ..allow = 'autoplay; encrypted-media; fullscreen';
      return iframe;
    });
  }

  @override
  Widget build(BuildContext context) {
    return HtmlElementView(viewType: _viewType);
  }
}