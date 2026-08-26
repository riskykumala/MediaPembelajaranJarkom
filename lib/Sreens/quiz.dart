import 'package:flutter/material.dart';

class QuizPage extends StatefulWidget {
  const QuizPage({super.key});

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  int indexSoal = 0;
  int skor = 0;

  final List<Map<String, dynamic>> soal = [
    {
      "pertanyaan": "Apa kepanjangan dari WAN?",
      "jawaban": ["Wide Area Network", "Wireless Area Network"],
      "benar": 0
    },
    {
      "pertanyaan": "Perangkat untuk menghubungkan jaringan adalah?",
      "jawaban": ["Router", "Mouse"],
      "benar": 0
    }
  ];

  void jawab(int pilihan) {
    if (pilihan == soal[indexSoal]["benar"]) {
      skor += 10;
    }

    setState(() {
      indexSoal++;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (indexSoal >= soal.length) {
      return Scaffold(
        appBar: AppBar(title: const Text("Hasil Quiz")),
        body: Center(
          child: Text(
            "Skor Anda: $skor",
            style: const TextStyle(fontSize: 22),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Quiz"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              soal[indexSoal]["pertanyaan"],
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 20),

            ...List.generate(
              soal[indexSoal]["jawaban"].length,
              (i) => ElevatedButton(
                onPressed: () => jawab(i),
                child: Text(soal[indexSoal]["jawaban"][i]),
              ),
            )
          ],
        ),
      ),
    );
  }
}