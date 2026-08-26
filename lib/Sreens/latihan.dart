import 'package:flutter/material.dart';

class LatihanPage extends StatefulWidget {
  const LatihanPage({super.key});

  @override
  State<LatihanPage> createState() => _LatihanPageState();
}

class _LatihanPageState extends State<LatihanPage> {
  int nilai = 0;

  void cekJawaban(bool benar) {
    setState(() {
      if (benar) {
        nilai += 10;
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(benar ? "Jawaban Benar!" : "Jawaban Salah!"),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Latihan"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              "1. Apa kepanjangan dari LAN?",
              style: TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () => cekJawaban(true),
              child: const Text("Local Area Network"),
            ),
            ElevatedButton(
              onPressed: () => cekJawaban(false),
              child: const Text("Large Area Network"),
            ),

            const SizedBox(height: 30),
            Text("Nilai: $nilai"),
          ],
        ),
      ),
    );
  }
}