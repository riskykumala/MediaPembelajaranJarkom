import 'package:flutter/material.dart';

class EditMateri extends StatelessWidget {

  final String id;
  final String judul;
  final String deskripsi;

  const EditMateri({
    super.key,
    required this.id,
    required this.judul,
    required this.deskripsi,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Materi"),
      ),
      body: Center(
        child: Text("Edit Materi: $judul"),
      ),
    );
  }
}