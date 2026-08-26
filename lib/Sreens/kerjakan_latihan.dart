import 'dart:math';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'hasil_latihan.dart';

class KerjakanLatihanPage extends StatefulWidget {
  final String latihanId;
  const KerjakanLatihanPage({super.key, required this.latihanId});

  @override
  State<KerjakanLatihanPage> createState() => _KerjakanLatihanPageState();
}

class _KerjakanLatihanPageState extends State<KerjakanLatihanPage> {
  // ===== Palet warna "modern akademik" (disamakan dengan main.dart) =====
  static const Color primaryColor = Color(0xFF1E3A5F);
  static const Color primaryDark = Color(0xFF14283F);
  static const Color accentColor = Color(0xFFC8952C);
  static const Color bgColor = Color(0xFFF3F5F8);
  static const Color cardColor = Colors.white;
  static const Color textOnDark = Colors.white;
  static const Color successColor = Color(0xFF2F855A);

  // Ambang batas kecocokan kata kunci agar jawaban essay dianggap "benar".
  // 0.5 artinya minimal separuh kata kunci dari 'kunciJawaban' harus
  // muncul di jawaban siswa.
  static const double _ambangKecocokan = 0.5;

  // Menyimpan soal dalam bentuk Map hasil acak (bukan lagi QueryDocumentSnapshot
  // langsung), supaya urutan soal bisa diubah dengan bebas tanpa mengubah
  // data asli di Firestore.
  //
  // Setiap Map berisi:
  //   'pertanyaan'   -> teks soal
  //   'kataKunci'    -> List<String> kata kunci (huruf kecil, sudah di-trim)
  //                     hasil pecahan dari field 'kunciJawaban'.
  //                     Jika 'kunciJawaban' ditulis sebagai kalimat biasa
  //                     (bukan dipisah koma), maka dipecah per kata dan
  //                     kata-kata umum (stopword) dibuang, supaya tetap
  //                     bisa dicocokkan otomatis dengan jawaban siswa.
  List<Map<String, dynamic>>? _daftarSoal;
  bool _loading = true;
  bool _submitting = false;
  String? _error;

  int _indexSoal = 0;

  final Map<int, TextEditingController> _controllerJawaban = {};
  final ScrollController _dotsController = ScrollController();

  // Kata-kata umum Bahasa Indonesia yang diabaikan saat memecah
  // 'kunciJawaban' menjadi kata kunci per-kata (fallback jika guru
  // menulis kunci jawaban sebagai kalimat, bukan daftar dipisah koma).
  static const Set<String> _stopwords = {
    'yang', 'dan', 'di', 'ke', 'dari', 'untuk', 'pada', 'dengan', 'adalah',
    'atau', 'itu', 'ini', 'akan', 'dapat', 'juga', 'karena', 'sebagai',
    'oleh', 'dalam', 'tidak', 'ada', 'saat', 'suatu', 'para', 'sebuah',
    'yaitu', 'seperti', 'antara', 'bagi', 'hingga', 'sampai', 'agar',
    'maka', 'namun', 'tetapi', 'serta', 'sehingga', 'the', 'a', 'is',
    'are', 'of', 'to', 'and', 'in',
  };

  @override
  void initState() {
    super.initState();
    _muatSoal();
  }

  @override
  void dispose() {
    _dotsController.dispose();
    for (final controller in _controllerJawaban.values) {
      controller.dispose();
    }
    super.dispose();
  }

  TextEditingController _controllerUntuk(int index) {
    return _controllerJawaban.putIfAbsent(index, () => TextEditingController());
  }

  // Memecah 'kunciJawaban' menjadi daftar kata kunci.
  // - Jika mengandung koma -> dianggap daftar kata kunci eksplisit
  //   (mis. "fotosintesis, klorofil, cahaya matahari").
  // - Jika tidak ada koma -> dipecah per kata, stopword dibuang, dan
  //   kata yang tersisa (panjang > 2 huruf) dijadikan kata kunci.
  List<String> _ekstrakKataKunci(String kunciJawabanRaw) {
    final teks = kunciJawabanRaw.trim();
    if (teks.isEmpty) return [];

    if (teks.contains(',')) {
      return teks
          .split(',')
          .map((k) => k.trim().toLowerCase())
          .where((k) => k.isNotEmpty)
          .toList();
    }

    final kataKunci = teks
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\s]'), ' ')
        .split(RegExp(r'\s+'))
        .map((k) => k.trim())
        .where((k) => k.length > 2 && !_stopwords.contains(k))
        .toSet() // hilangkan duplikat
        .toList();

    return kataKunci;
  }

  Future<void> _muatSoal() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('latihan')
          .doc(widget.latihanId)
          .collection('soal')
          .get();

      final rng = Random();

      final daftar = snapshot.docs.map((doc) {
        final data = Map<String, dynamic>.from(doc.data());

        final kunciJawabanRaw = (data['kunciJawaban'] ?? '').toString();
        final kataKunci = _ekstrakKataKunci(kunciJawabanRaw);

        return <String, dynamic>{
          'pertanyaan': data['pertanyaan'] ?? '',
          'kataKunci': kataKunci,
        };
      }).toList();

      // Acak urutan soal — tiap siswa akan mendapat urutan soal berbeda.
      daftar.shuffle(rng);

      setState(() {
        _daftarSoal = daftar;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<bool> _konfirmasiKeluar() async {
    final keluar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        icon: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.red.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.logout_rounded, color: Colors.red),
        ),
        title: const Text(
          "Keluar dari Latihan?",
          textAlign: TextAlign.center,
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        content: const Text(
          "Progres pengerjaan Anda saat ini tidak akan disimpan.",
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.black54, height: 1.4),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(ctx, false),
            style: OutlinedButton.styleFrom(
              foregroundColor: primaryColor,
              side: const BorderSide(color: primaryColor),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            ),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            ),
            child: const Text("Keluar"),
          ),
        ],
      ),
    );
    return keluar ?? false;
  }

  // ===== Penilaian otomatis berbasis kata kunci =====
  double _hitungRasioKecocokan(String jawabanSiswa, List<String> kataKunci) {
    if (kataKunci.isEmpty) return 0.0;
    final teks = jawabanSiswa.toLowerCase();
    int cocok = 0;
    for (final kunci in kataKunci) {
      if (kunci.isNotEmpty && teks.contains(kunci)) {
        cocok++;
      }
    }
    return cocok / kataKunci.length;
  }

  Future<void> _selesaikanLatihan() async {
    final jawabanKosong = _controllerUntuk(_indexSoal).text.trim().isEmpty;
    if (jawabanKosong) {
      _tampilkanSnackbar("Isi jawaban dulu");
      return;
    }

    setState(() => _submitting = true);

    final daftarSoal = _daftarSoal!;
    int jumlahBenar = 0;

    final List<Map<String, dynamic>> detailJawaban = [];

    for (int i = 0; i < daftarSoal.length; i++) {
      final kataKunci = List<String>.from(daftarSoal[i]['kataKunci'] ?? []);
      final jawabanSiswa = _controllerUntuk(i).text.trim();
      final rasio = _hitungRasioKecocokan(jawabanSiswa, kataKunci);
      final benar = rasio >= _ambangKecocokan;

      if (benar) jumlahBenar++;

      detailJawaban.add({
        'pertanyaan': daftarSoal[i]['pertanyaan'],
        'kataKunci': kataKunci,
        'jawabanSiswa': jawabanSiswa,
        'rasioKecocokan': rasio,
        'benar': benar,
      });
    }

    final totalSoal = daftarSoal.length;
    final skor = totalSoal == 0 ? 0.0 : (jumlahBenar / totalSoal) * 100;
    final uid = FirebaseAuth.instance.currentUser?.uid;

    try {
      await FirebaseFirestore.instance.collection('hasil_latihan').add({
        'latihanId': widget.latihanId,
        'siswaId': uid,
        'jumlahBenar': jumlahBenar,
        'totalSoal': totalSoal,
        'skor': skor,
        'detailJawaban': detailJawaban,
        'dikerjakanPada': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => HasilLatihanPage(
            jumlahBenar: jumlahBenar,
            totalSoal: totalSoal,
            skor: skor,
            detailJawaban: detailJawaban,
          ),
        ),
      );
    } catch (e) {
      setState(() => _submitting = false);
      if (!mounted) return;
      _tampilkanSnackbar("Gagal menyimpan hasil: $e", isError: true);
    }
  }

  void _tampilkanSnackbar(String pesan, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(pesan),
        backgroundColor: isError ? Colors.red.shade600 : primaryDark,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  Widget _buildProgressBar(int total) {
    final progress = total == 0 ? 0.0 : (_indexSoal + 1) / total;
    return Container(
      height: 6,
      decoration: const BoxDecoration(color: primaryDark),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: progress,
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [accentColor, Color(0xFFE0BE6B)],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStepDots(int total) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        controller: _dotsController,
        scrollDirection: Axis.horizontal,
        itemCount: total,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final aktif = i == _indexSoal;
          final terjawab = _controllerUntuk(i).text.trim().isNotEmpty;

          Color bgColorDot;
          Color textColorDot;
          Widget child;

          if (aktif) {
            bgColorDot = primaryColor;
            textColorDot = textOnDark;
            child = Text(
              "${i + 1}",
              style: TextStyle(
                color: textColorDot,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            );
          } else if (terjawab) {
            bgColorDot = successColor.withOpacity(0.12);
            textColorDot = successColor;
            child = const Icon(Icons.check_rounded, color: successColor, size: 16);
          } else {
            bgColorDot = Colors.white;
            textColorDot = Colors.grey.shade500;
            child = Text(
              "${i + 1}",
              style: TextStyle(
                color: textColorDot,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            );
          }

          return GestureDetector(
            onTap: () => setState(() => _indexSoal = i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: bgColorDot,
                shape: BoxShape.circle,
                border: Border.all(
                  color: aktif
                      ? primaryColor
                      : terjawab
                          ? successColor.withOpacity(0.3)
                          : Colors.grey.shade300,
                  width: aktif ? 2 : 1,
                ),
                boxShadow: aktif
                    ? [
                        BoxShadow(
                          color: primaryColor.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ]
                    : [],
              ),
              child: child,
            ),
          );
        },
      ),
    );
  }

  // ===== Kotak input jawaban essay =====
  // Perubahan: teks jawaban yang diketik siswa sekarang di-BOLD (tebal)
  // dan warnanya digelapkan supaya jelas terbaca, tidak lagi terkesan
  // pudar/transparan. Hint text ("Tulis jawaban Anda di sini...") tetap
  // memakai bobot font normal agar tetap terlihat beda dari jawaban asli.
  Widget _buildEssayInput() {
    final controller = _controllerUntuk(_indexSoal);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        key: ValueKey('essay_$_indexSoal'),
        controller: controller,
        minLines: 6,
        maxLines: 12,
        onChanged: (_) => setState(() {}),
        style: const TextStyle(
          fontSize: 15,
          height: 1.4,
          fontWeight: FontWeight.w700, // <- teks jawaban dibold
          color: Color(0xFF20242C),    // <- warna digelapkan, tidak transparan
        ),
        decoration: InputDecoration(
          hintText: "Tulis jawaban Anda di sini...",
          hintStyle: TextStyle(
            color: Colors.grey.shade400,
            fontWeight: FontWeight.w400, // hint tetap normal
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = _daftarSoal?.length ?? 0;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final keluar = await _konfirmasiKeluar();
        if (keluar && context.mounted) {
          Navigator.pop(context);
        }
      },
      child: Scaffold(
        backgroundColor: bgColor,
        appBar: AppBar(
          title: const Text(
            "Kerjakan Latihan",
            style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 0.2),
          ),
          centerTitle: false,
          backgroundColor: primaryColor,
          foregroundColor: textOnDark,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.close_rounded),
            onPressed: () async {
              final keluar = await _konfirmasiKeluar();
              if (keluar && context.mounted) Navigator.pop(context);
            },
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(6),
            child: _loading || _error != null || total == 0
                ? const SizedBox(height: 6)
                : _buildProgressBar(total),
          ),
        ),
        body: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: primaryColor),
            SizedBox(height: 16),
            Text(
              "Memuat soal...",
              style: TextStyle(color: Colors.black54, fontSize: 14),
            ),
          ],
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline_rounded,
                  color: Colors.red.shade300, size: 48),
              const SizedBox(height: 12),
              const Text(
                "Terjadi kesalahan",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 6),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.black54, fontSize: 13),
              ),
            ],
          ),
        ),
      );
    }

    final daftarSoal = _daftarSoal ?? [];

    if (daftarSoal.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.inbox_rounded, color: Colors.grey.shade300, size: 56),
            const SizedBox(height: 12),
            Text(
              "Belum ada soal",
              style: TextStyle(color: Colors.grey.shade600, fontSize: 15),
            ),
          ],
        ),
      );
    }

    final soalData = daftarSoal[_indexSoal];
    final isSoalTerakhir = _indexSoal == daftarSoal.length - 1;
    final terjawabCount = _controllerJawaban.values
        .where((c) => c.text.trim().isNotEmpty)
        .length;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStepDots(daftarSoal.length),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Soal ${_indexSoal + 1} dari ${daftarSoal.length}",
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: primaryDark,
                    fontSize: 13.5,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: successColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    "$terjawabCount/${daftarSoal.length} terjawab",
                    style: const TextStyle(
                      color: successColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(16),
                border: const Border(
                  left: BorderSide(color: accentColor, width: 4),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Text(
                soalData['pertanyaan'] ?? '',
                style: const TextStyle(
                  fontSize: 16.5,
                  height: 1.5,
                  color: Color(0xFF20242C),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(height: 18),
            Expanded(
              child: SingleChildScrollView(
                child: _buildEssayInput(),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (_indexSoal > 0)
                  OutlinedButton.icon(
                    onPressed:
                        _submitting ? null : () => setState(() => _indexSoal--),
                    icon: const Icon(Icons.arrow_back_rounded, size: 18),
                    label: const Text("Sebelumnya"),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: primaryColor,
                      side: const BorderSide(color: primaryColor),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 13),
                    ),
                  )
                else
                  const SizedBox(),
                ElevatedButton.icon(
                  onPressed: _submitting
                      ? null
                      : () {
                          if (_controllerUntuk(_indexSoal).text.trim().isEmpty) {
                            _tampilkanSnackbar("Isi jawaban dulu");
                            return;
                          }

                          if (isSoalTerakhir) {
                            _selesaikanLatihan();
                          } else {
                            setState(() => _indexSoal++);
                          }
                        },
                  icon: _submitting
                      ? const SizedBox.shrink()
                      : Icon(
                          isSoalTerakhir
                              ? Icons.check_circle_rounded
                              : Icons.arrow_forward_rounded,
                          size: 18,
                        ),
                  label: _submitting
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: textOnDark,
                          ),
                        )
                      : Text(isSoalTerakhir ? "Selesai" : "Selanjutnya"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        isSoalTerakhir ? successColor : primaryColor,
                    foregroundColor: textOnDark,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}