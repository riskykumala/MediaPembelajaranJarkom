import 'package:flutter/material.dart';

/// Halaman ini ditampilkan setelah siswa menyelesaikan pengerjaan latihan.
/// Menampilkan skor akhir, jumlah jawaban benar, dan total soal.
class HasilLatihanPage extends StatelessWidget {
  final int jumlahBenar;
  final int totalSoal;
  final double skor;
  final List<Map<String, dynamic>> detailJawaban;

  const HasilLatihanPage({
    super.key,
    required this.jumlahBenar,
    required this.totalSoal,
    required this.skor,
    this.detailJawaban = const [],
  });

  // ===== Palet warna, disamakan dengan KerjakanLatihanPage =====
  static const Color primaryColor = Color(0xFF1E3A5F);
  static const Color primaryDark = Color(0xFF122A45);
  static const Color accentColor = Color(0xFFC9A24B);
  static const Color bgColor = Color(0xFFF4F6FA);
  static const Color cardColor = Colors.white;
  static const Color textOnDark = Color(0xFFF5F6FA);
  static const Color successColor = Color(0xFF2E7D5B);
  static const Color warningColor = Color(0xFFB8860B);
  static const Color dangerColor = Color(0xFFC0392B);

  // Menentukan kategori & warna berdasarkan skor.
  ({String label, Color warna, IconData ikon}) _kategoriSkor() {
    if (skor >= 80) {
      return (label: "Sangat Baik", warna: successColor, ikon: Icons.emoji_events_rounded);
    } else if (skor >= 60) {
      return (label: "Baik", warna: primaryColor, ikon: Icons.thumb_up_rounded);
    } else if (skor >= 40) {
      return (label: "Cukup", warna: warningColor, ikon: Icons.trending_up_rounded);
    } else {
      return (label: "Perlu Belajar Lagi", warna: dangerColor, ikon: Icons.menu_book_rounded);
    }
  }

  @override
  Widget build(BuildContext context) {
    final kategori = _kategoriSkor();
    final jumlahSalah = totalSoal - jumlahBenar;
    final skorText = skor % 1 == 0 ? skor.toStringAsFixed(0) : skor.toStringAsFixed(1);

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: bgColor,
        appBar: AppBar(
          title: const Text(
            "Hasil Latihan",
            style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 0.2),
          ),
          centerTitle: false,
          backgroundColor: primaryColor,
          foregroundColor: textOnDark,
          elevation: 0,
          automaticallyImplyLeading: false,
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ===== Kartu skor utama =====
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [primaryColor, primaryDark],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: primaryColor.withOpacity(0.3),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: accentColor.withOpacity(0.15),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(kategori.ikon, color: accentColor, size: 36),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        "Latihan Selesai!",
                        style: TextStyle(
                          color: textOnDark,
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            skorText,
                            style: const TextStyle(
                              color: textOnDark,
                              fontSize: 56,
                              fontWeight: FontWeight.w800,
                              height: 1,
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.only(top: 12, left: 2),
                            child: Text(
                              "/100",
                              style: TextStyle(
                                color: Color(0xB3F5F6FA),
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: accentColor,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          kategori.label,
                          style: const TextStyle(
                            color: primaryDark,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // ===== Detail jumlah benar / salah / total =====
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        label: "Benar",
                        value: "$jumlahBenar",
                        warna: successColor,
                        ikon: Icons.check_circle_rounded,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        label: "Salah",
                        value: "$jumlahSalah",
                        warna: dangerColor,
                        ikon: Icons.cancel_rounded,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        label: "Total Soal",
                        value: "$totalSoal",
                        warna: primaryColor,
                        ikon: Icons.list_alt_rounded,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // ===== Progress bar visual proporsi benar/salah =====
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Proporsi Jawaban",
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: primaryDark,
                          fontSize: 13.5,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: SizedBox(
                          height: 14,
                          child: Row(
                            children: [
                              if (jumlahBenar > 0)
                                Expanded(
                                  flex: jumlahBenar,
                                  child: Container(color: successColor),
                                ),
                              if (jumlahSalah > 0)
                                Expanded(
                                  flex: jumlahSalah,
                                  child: Container(color: dangerColor.withOpacity(0.35)),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),

                // ===== Tombol aksi =====
                if (detailJawaban.isNotEmpty) ...[
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DetailJawabanPage(detailJawaban: detailJawaban),
                        ),
                      );
                    },
                    icon: const Icon(Icons.fact_check_rounded, size: 18),
                    label: const Text("Lihat Detail Jawaban"),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: primaryColor,
                      side: const BorderSide(color: primaryColor),
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  },
                  icon: const Icon(Icons.home_rounded, size: 18),
                  label: const Text("Kembali ke Beranda"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: textOnDark,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required String label,
    required String value,
    required Color warna,
    required IconData ikon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: warna.withOpacity(0.2), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(ikon, color: warna, size: 22),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: warna,
              fontWeight: FontWeight.w800,
              fontSize: 20,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

/// Halaman detail jawaban: menampilkan tiap soal, jawaban siswa,
/// kata kunci yang cocok/tidak cocok, dan status benar/salah.
/// Data diambil dari field 'detailJawaban' yang tersimpan di Firestore
/// pada koleksi 'hasil_latihan'.
class DetailJawabanPage extends StatelessWidget {
  final List<Map<String, dynamic>> detailJawaban;

  const DetailJawabanPage({super.key, required this.detailJawaban});

  static const Color primaryColor = Color(0xFF1E3A5F);
  static const Color primaryDark = Color(0xFF122A45);
  static const Color bgColor = Color(0xFFF4F6FA);
  static const Color cardColor = Colors.white;
  static const Color textOnDark = Color(0xFFF5F6FA);
  static const Color successColor = Color(0xFF2E7D5B);
  static const Color dangerColor = Color(0xFFC0392B);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: const Text(
          "Detail Jawaban",
          style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 0.2),
        ),
        centerTitle: false,
        backgroundColor: primaryColor,
        foregroundColor: textOnDark,
        elevation: 0,
      ),
      body: SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          itemCount: detailJawaban.length,
          separatorBuilder: (_, __) => const SizedBox(height: 14),
          itemBuilder: (context, i) {
            final item = detailJawaban[i];
            final pertanyaan = (item['pertanyaan'] ?? '').toString();
            final jawabanSiswa = (item['jawabanSiswa'] ?? '').toString();
            final benar = item['benar'] == true;
            final rasio = (item['rasioKecocokan'] is num)
                ? (item['rasioKecocokan'] as num).toDouble()
                : 0.0;

            final kataKunci = (item['kataKunci'] is List)
                ? List<String>.from(item['kataKunci'])
                : <String>[];
            final teksLower = jawabanSiswa.toLowerCase();

            final warna = benar ? successColor : dangerColor;

            return Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border(left: BorderSide(color: warna, width: 4)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: warna.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          benar ? Icons.check_rounded : Icons.close_rounded,
                          color: warna,
                          size: 16,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          "Soal ${i + 1}",
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: primaryDark,
                            fontSize: 13.5,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: warna.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          "${(rasio * 100).round()}% cocok",
                          style: TextStyle(
                            color: warna,
                            fontWeight: FontWeight.w600,
                            fontSize: 11.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    pertanyaan,
                    style: const TextStyle(
                      fontSize: 14.5,
                      height: 1.4,
                      color: Color(0xFF20242C),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: bgColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Jawaban Anda:",
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          jawabanSiswa.isEmpty ? "(tidak dijawab)" : jawabanSiswa,
                          style: TextStyle(
                            fontSize: 13.5,
                            height: 1.4,
                            color: jawabanSiswa.isEmpty
                                ? Colors.grey.shade400
                                : const Color(0xFF20242C),
                            fontStyle: jawabanSiswa.isEmpty
                                ? FontStyle.italic
                                : FontStyle.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (kataKunci.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      "Kata kunci:",
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: kataKunci.map((kunci) {
                        final cocok = teksLower.contains(kunci);
                        final warnaChip = cocok ? successColor : Colors.grey.shade400;
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: warnaChip.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: warnaChip.withOpacity(0.4)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                cocok ? Icons.check_rounded : Icons.remove_rounded,
                                size: 12,
                                color: warnaChip,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                kunci,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: warnaChip,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}