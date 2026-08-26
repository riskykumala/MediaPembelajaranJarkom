import 'package:flutter/material.dart';

class TambahMateri extends StatelessWidget {
  const TambahMateri({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Tambah Materi"),
      ),
      body: const Center(
        child: Text("Halaman Tambah Materi"),
      ),
    );
  }
}