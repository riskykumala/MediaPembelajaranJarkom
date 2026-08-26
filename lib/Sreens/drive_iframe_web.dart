// drive_iframe_stub.dart
// Stub kosong yang dipakai saat target BUKAN web (Android/iOS).
// Class ini tidak pernah benar-benar dipakai di mobile karena kode
// MateriSiswaScreen sudah memilih jalur WebViewWidget untuk mobile,
// tapi harus tetap ada agar import tidak gagal saat compile.

import 'package:flutter/material.dart';

class DriveIframeView extends StatelessWidget {
  final String url;
  const DriveIframeView({super.key, required this.url});

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}