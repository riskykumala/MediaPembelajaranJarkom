import 'dart:async';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ─────────────────────────────────────────────
//  KONSTANTA WARNA
// ─────────────────────────────────────────────
class _SQ {
  static const bgBase       = Color(0xFFE8EDF5);
  static const accent       = Color(0xFF2356C8);
  static const accentBg     = Color(0xFFDDE8FB);
  static const textDark     = Color(0xFF1A237E);
  static const textGrey     = Color(0xFF8A9BC0);
  static const cardShadowDark  = Color(0xFFC8D0E0);
  static const cardShadowLight = Color(0xFFFFFFFF);
  static const successGreen = Color(0xFF2E7D32);
  static const successBg    = Color(0xFFE0F5E5);
  static const dangerRed    = Color(0xFFC62828);
  static const dangerBg     = Color(0xFFFDE8E8);
  static const warnOrange   = Color(0xFFB45309);
}

// ─────────────────────────────────────────────
//  HALAMAN 1 — DAFTAR QUIZ TERSEDIA
//
//  Bisa dipakai dalam 2 mode:
//  1) Mode daftar (default, quizId == null): tampilkan semua quiz,
//     siswa memilih sendiri mau kerjakan yang mana.
//  2) Mode langsung (quizId != null): dipanggil dari kartu quiz di
//     dashboard siswa. Halaman ini akan otomatis cek riwayat lalu
//     langsung membuka halaman pengerjaan quiz yang dimaksud, tanpa
//     menampilkan daftar terlebih dahulu.
// ─────────────────────────────────────────────
class KerjakanQuizPage extends StatefulWidget {
  final String? quizId;

  const KerjakanQuizPage({super.key, this.quizId});

  @override
  State<KerjakanQuizPage> createState() => _KerjakanQuizPageState();
}

class _KerjakanQuizPageState extends State<KerjakanQuizPage> {
  final _searchCtrl = TextEditingController();
  String _keyword = '';

  bool _modeLangsung = false;

  @override
  void initState() {
    super.initState();
    if (widget.quizId != null) {
      _modeLangsung = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _bukaQuizLangsung(widget.quizId!);
      });
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  // Dipanggil saat halaman ini dibuka dengan quizId spesifik (dari
  // kartu quiz di dashboard). Mengambil data quiz, memastikan siswa
  // belum pernah mengerjakannya, lalu langsung masuk ke halaman soal.
  Future<void> _bukaQuizLangsung(String quizId) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    try {
      final quizDoc = await FirebaseFirestore.instance
          .collection('quiz')
          .doc(quizId)
          .get();

      if (!quizDoc.exists) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Quiz tidak ditemukan.',
                  style: GoogleFonts.poppins(fontSize: 12.5)),
              backgroundColor: Colors.red.shade600,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          );
          Navigator.pop(context);
        }
        return;
      }

      final data = quizDoc.data() as Map<String, dynamic>;

      final cekRiwayat = await FirebaseFirestore.instance
          .collection('hasil_quiz')
          .where('quizId', isEqualTo: quizId)
          .where('siswaId', isEqualTo: uid)
          .limit(1)
          .get();

      if (!mounted) return;

      if (cekRiwayat.docs.isNotEmpty) {
        final hasil = cekRiwayat.docs.first.data();
        // Kalau sudah pernah dikerjakan, langsung tampilkan hasilnya
        // supaya siswa tidak menabrak dialog "sudah dikerjakan" di
        // halaman daftar kosong.
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => _QuizResultPage(
              judul: data['judul'] ?? 'Quiz',
              benar: (hasil['benar'] ?? 0) as int,
              total: (hasil['total'] ?? 0) as int,
              skor: (hasil['skor'] ?? 0) as int,
            ),
          ),
        );
        return;
      }

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => _QuizAttemptPage(quizId: quizId, quizData: data),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal membuka quiz: $e',
                style: GoogleFonts.poppins(fontSize: 12.5)),
            backgroundColor: Colors.red.shade600,
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Mode langsung: tampilkan loading saja selagi proses cek &
    // navigasi berjalan di _bukaQuizLangsung.
    if (_modeLangsung) {
      return Scaffold(
        backgroundColor: _SQ.bgBase,
        appBar: AppBar(
          backgroundColor: _SQ.bgBase,
          elevation: 0,
          foregroundColor: _SQ.textDark,
        ),
        body: const Center(
          child: CircularProgressIndicator(color: _SQ.accent),
        ),
      );
    }

    final uid = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      backgroundColor: _SQ.bgBase,
      appBar: AppBar(
        backgroundColor: _SQ.bgBase,
        elevation: 0,
        foregroundColor: _SQ.textDark,
        title: Text('Kerjakan Quiz',
            style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700, color: _SQ.textDark, fontSize: 16)),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 4),
              child: TextField(
                controller: _searchCtrl,
                onChanged: (v) => setState(() => _keyword = v.toLowerCase()),
                style: GoogleFonts.poppins(fontSize: 13, color: _SQ.textDark),
                decoration: InputDecoration(
                  hintText: 'Cari quiz...',
                  hintStyle:
                      GoogleFonts.poppins(fontSize: 12.5, color: _SQ.textGrey),
                  prefixIcon: const Icon(Icons.search_rounded, color: _SQ.textGrey),
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.7),
                  contentPadding:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            Expanded(
              // Stream riwayat hasil quiz milik siswa yang sedang login.
              // Dipakai untuk menandai quiz mana saja yang sudah pernah dikerjakan.
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('hasil_quiz')
                    .where('siswaId', isEqualTo: uid)
                    .snapshots(),
                builder: (context, hasilSnapshot) {
                  final Map<String, Map<String, dynamic>> riwayat = {};
                  for (final d in hasilSnapshot.data?.docs ?? []) {
                    final data = d.data() as Map<String, dynamic>;
                    final qId = data['quizId'] as String?;
                    if (qId != null) riwayat[qId] = data;
                  }

                  return StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('quiz')
                        .orderBy('dibuatPada', descending: true)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return Center(
                          child: Text('Terjadi kesalahan memuat data',
                              style: GoogleFonts.poppins(color: _SQ.textGrey)),
                        );
                      }
                      if (snapshot.connectionState ==
                          ConnectionState.waiting) {
                        return const Center(
                            child:
                                CircularProgressIndicator(color: _SQ.accent));
                      }

                      final docs = snapshot.data?.docs ?? [];
                      final filtered = docs.where((d) {
                        final data = d.data() as Map<String, dynamic>;
                        final judul =
                            (data['judul'] ?? '').toString().toLowerCase();
                        return judul.contains(_keyword);
                      }).toList();

                      if (filtered.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.quiz_outlined,
                                  size: 56,
                                  color: _SQ.textGrey.withOpacity(0.5)),
                              const SizedBox(height: 12),
                              Text('Belum ada quiz tersedia',
                                  style: GoogleFonts.poppins(
                                      color: _SQ.textGrey, fontSize: 13)),
                            ],
                          ),
                        );
                      }

                      return ListView.separated(
                        padding: const EdgeInsets.fromLTRB(18, 10, 18, 20),
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 14),
                        itemBuilder: (context, i) {
                          final doc = filtered[i];
                          final data = doc.data() as Map<String, dynamic>;
                          return _quizCard(doc.id, data, riwayat[doc.id]);
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _quizCard(String quizId, Map<String, dynamic> data,
      Map<String, dynamic>? hasilRiwayat) {
    final judul = data['judul'] ?? '-';
    final deskripsi = (data['deskripsi'] ?? '').toString();
    final jumlahSoal = data['jumlahSoal'] ?? 0;
    final durasi = data['durasiMenit'] ?? 0;
    final sudahDikerjakan = hasilRiwayat != null;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _SQ.bgBase,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
              color: _SQ.cardShadowDark.withOpacity(0.7),
              blurRadius: 14,
              offset: const Offset(6, 6)),
          const BoxShadow(
    color: _SQ.cardShadowLight,
    blurRadius: 14,
    offset: Offset(-6, -6)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: _SQ.accentBg,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(Icons.quiz_rounded,
                    color: _SQ.accent, size: 21),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(judul,
                        style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w700,
                            fontSize: 13.5,
                            color: _SQ.textDark),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                    if (deskripsi.isNotEmpty)
                      Text(deskripsi,
                          style: GoogleFonts.poppins(
                              fontSize: 11, color: _SQ.textGrey),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              if (sudahDikerjakan)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 9, vertical: 5),
                  decoration: BoxDecoration(
                    color: _SQ.successBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.check_circle_rounded,
                          size: 13, color: _SQ.successGreen),
                      const SizedBox(width: 4),
                      Text('Skor ${hasilRiwayat['skor'] ?? 0}',
                          style: GoogleFonts.poppins(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: _SQ.successGreen)),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _infoChip(Icons.help_outline_rounded, '$jumlahSoal soal'),
              const SizedBox(width: 8),
              _infoChip(Icons.timer_outlined, '$durasi menit'),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: sudahDikerjakan
                ? ElevatedButton.icon(
                    onPressed: null,
                    icon: const Icon(Icons.lock_outline_rounded, size: 18),
                    label: Text('Sudah Dikerjakan',
                        style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600, fontSize: 13)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _SQ.textGrey.withOpacity(0.3),
                      disabledBackgroundColor: _SQ.textGrey.withOpacity(0.3),
                      foregroundColor: _SQ.textGrey,
                      disabledForegroundColor: _SQ.textGrey,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  )
                : ElevatedButton.icon(
                    onPressed: () => _mulaiQuiz(quizId, data),
                    icon: const Icon(Icons.play_arrow_rounded, size: 18),
                    label: Text('Mulai Quiz',
                        style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600, fontSize: 13)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _SQ.accent,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _infoChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.6),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: _SQ.textGrey),
          const SizedBox(width: 5),
          Text(text,
              style: GoogleFonts.poppins(fontSize: 10.5, color: _SQ.textGrey)),
        ],
      ),
    );
  }

  // Langsung masuk ke halaman pengerjaan soal, tanpa dialog konfirmasi.
  // Pengecekan riwayat tetap dilakukan agar siswa tidak bisa mengerjakan
  // quiz yang sama dua kali (misalnya membuka 2 tab/perangkat sekaligus).
  void _mulaiQuiz(String quizId, Map<String, dynamic> data) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final cekRiwayat = await FirebaseFirestore.instance
        .collection('hasil_quiz')
        .where('quizId', isEqualTo: quizId)
        .where('siswaId', isEqualTo: uid)
        .limit(1)
        .get();

    if (cekRiwayat.docs.isNotEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Kamu sudah pernah mengerjakan quiz ini.',
                style: GoogleFonts.poppins(fontSize: 12.5)),
            backgroundColor: Colors.red.shade600,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
      return;
    }

    if (!mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _QuizAttemptPage(quizId: quizId, quizData: data),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  HALAMAN 2 — PENGERJAAN QUIZ
// ─────────────────────────────────────────────
class _QuizAttemptPage extends StatefulWidget {
  final String quizId;
  final Map<String, dynamic> quizData;

  const _QuizAttemptPage({required this.quizId, required this.quizData});

  @override
  State<_QuizAttemptPage> createState() => _QuizAttemptPageState();
}

class _QuizAttemptPageState extends State<_QuizAttemptPage> {
  late List<Map<String, dynamic>> _soalList;
  late List<int?> _jawabanDipilih;
  int _soalIndex = 0;

  Timer? _timer;
  late int _sisaDetik;
  bool _sedangMengirim = false;

  @override
  void initState() {
    super.initState();
    final rawSoal = (widget.quizData['soal'] as List?) ?? [];

    // PENTING: pakai Random.secure() bukan Random() biasa.
    // Random() default di-seed dari jam sistem — kalau banyak siswa
    // menekan "Mulai" pada waktu yang hampir bersamaan (mis. serentak
    // saat ujian dimulai), seed-nya bisa mirip antar device sehingga
    // urutan acak yang dihasilkan ikut mirip/sama.
    // Random.secure() mengambil entropi dari OS (bukan dari jam),
    // jadi urutan soal & opsi jawaban benar-benar independen dan
    // berbeda-beda untuk tiap siswa, walau mereka mulai di detik yang
    // sama persis.
    final rng = Random.secure();

    // Susun ulang soal + opsi jawaban dengan urutan acak,
    // sambil tetap menjaga index jawaban benar tetap valid.
    _soalList = rawSoal.map((e) {
      final soal = Map<String, dynamic>.from(e);
      final opsiAsli = List<String>.from(soal['opsi'] ?? []);
      final benarAsli = soal['jawabanBenar'] ?? -1;

      if (opsiAsli.isNotEmpty) {
        final urutanOpsi =
            List<int>.generate(opsiAsli.length, (i) => i)..shuffle(rng);
        final opsiBaru = urutanOpsi.map((i) => opsiAsli[i]).toList();
        final benarBaru = urutanOpsi.indexOf(benarAsli);

        soal['opsi'] = opsiBaru;
        soal['jawabanBenar'] = benarBaru;
      }

      return soal;
    }).toList();

    // Acak urutan soal — tiap siswa akan mendapat urutan soal berbeda.
    _soalList.shuffle(rng);

    _jawabanDipilih = List.filled(_soalList.length, null);

    final durasiMenit = (widget.quizData['durasiMenit'] ?? 10) as int;
    _sisaDetik = durasiMenit * 60;

    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_sisaDetik <= 1) {
        t.cancel();
        setState(() => _sisaDetik = 0);
        _kirimJawaban(otomatis: true);
      } else {
        setState(() => _sisaDetik--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _formatWaktu {
    final m = (_sisaDetik ~/ 60).toString().padLeft(2, '0');
    final s = (_sisaDetik % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  bool get _waktuKritis => _sisaDetik <= 30;

  void _pilihJawaban(int opIndex) {
    setState(() => _jawabanDipilih[_soalIndex] = opIndex);
  }

  void _soalBerikutnya() {
    if (_soalIndex < _soalList.length - 1) {
      setState(() => _soalIndex++);
    }
  }

  void _soalSebelumnya() {
    if (_soalIndex > 0) {
      setState(() => _soalIndex--);
    }
  }

  Future<bool> _konfirmasiKeluar() async {
    final keluar = await showDialog<bool>(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: _SQ.bgBase,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Keluar dari Quiz?',
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: _SQ.textDark)),
              const SizedBox(height: 8),
              Text(
                'Progres pengerjaan tidak akan tersimpan jika kamu keluar sekarang.',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(color: _SQ.textGrey, fontSize: 12.5),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        backgroundColor: _SQ.bgBase,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text('Tetap di Sini',
                          style: GoogleFonts.poppins(
                              color: _SQ.textGrey,
                              fontWeight: FontWeight.w600)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _SQ.dangerRed,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () => Navigator.pop(ctx, true),
                      child: Text('Keluar',
                          style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    return keluar ?? false;
  }

  Future<void> _konfirmasiKirim() async {
    final belumDijawab =
        _jawabanDipilih.where((j) => j == null).length;

    final kirim = await showDialog<bool>(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: _SQ.bgBase,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Kirim Jawaban?',
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: _SQ.textDark)),
              const SizedBox(height: 8),
              Text(
                belumDijawab > 0
                    ? 'Masih ada $belumDijawab soal yang belum dijawab. Yakin ingin mengirim sekarang?'
                    : 'Semua soal sudah dijawab. Kirim jawaban sekarang?',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(color: _SQ.textGrey, fontSize: 12.5),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        backgroundColor: _SQ.bgBase,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text('Batal',
                          style: GoogleFonts.poppins(
                              color: _SQ.textGrey,
                              fontWeight: FontWeight.w600)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _SQ.accent,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () => Navigator.pop(ctx, true),
                      child: Text('Kirim',
                          style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    if (kirim == true) {
      _timer?.cancel();
      await _kirimJawaban();
    }
  }

  Future<void> _kirimJawaban({bool otomatis = false}) async {
    if (_sedangMengirim) return;
    setState(() => _sedangMengirim = true);

    int benar = 0;
    for (int i = 0; i < _soalList.length; i++) {
      final jawabanBenar = _soalList[i]['jawabanBenar'] ?? -1;
      if (_jawabanDipilih[i] != null && _jawabanDipilih[i] == jawabanBenar) {
        benar++;
      }
    }
    final total = _soalList.length;
    final skor = total == 0 ? 0 : ((benar / total) * 100).round();

    try {
      final user = FirebaseAuth.instance.currentUser;

      // Pengecekan terakhir tepat sebelum menyimpan, untuk mencegah
      // pengiriman ganda (misal double-tap atau race condition).
      final cekLagi = await FirebaseFirestore.instance
          .collection('hasil_quiz')
          .where('quizId', isEqualTo: widget.quizId)
          .where('siswaId', isEqualTo: user?.uid)
          .limit(1)
          .get();

      if (cekLagi.docs.isNotEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Quiz ini sudah pernah kamu kirim sebelumnya.',
                  style: GoogleFonts.poppins(fontSize: 12.5)),
              backgroundColor: Colors.red.shade600,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          );
          Navigator.pop(context);
        }
        return;
      }

      await FirebaseFirestore.instance.collection('hasil_quiz').add({
        'quizId': widget.quizId,
        'judulQuiz': widget.quizData['judul'] ?? '-',
        'siswaId': user?.uid,
        'siswaNama': user?.displayName ?? (user?.email ?? 'Siswa'),
        'benar': benar,
        'total': total,
        'skor': skor,
        'dikerjakanPada': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => _QuizResultPage(
              judul: widget.quizData['judul'] ?? 'Quiz',
              benar: benar,
              total: total,
              skor: skor,
              otomatis: otomatis,
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _sedangMengirim = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal mengirim jawaban: $e',
                style: GoogleFonts.poppins(fontSize: 12.5)),
            backgroundColor: Colors.red.shade600,
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_soalList.isEmpty) {
      return Scaffold(
        backgroundColor: _SQ.bgBase,
        appBar: AppBar(
          backgroundColor: _SQ.bgBase,
          elevation: 0,
          foregroundColor: _SQ.textDark,
        ),
        body: Center(
          child: Text('Quiz ini belum memiliki soal',
              style: GoogleFonts.poppins(color: _SQ.textGrey)),
        ),
      );
    }

    final soal = _soalList[_soalIndex];
    final opsi = List<String>.from(soal['opsi'] ?? []);
    final progress = (_soalIndex + 1) / _soalList.length;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final keluar = await _konfirmasiKeluar();
        if (keluar && context.mounted) Navigator.pop(context);
      },
      child: Scaffold(
        backgroundColor: _SQ.bgBase,
        appBar: AppBar(
          backgroundColor: _SQ.bgBase,
          elevation: 0,
          foregroundColor: _SQ.textDark,
          automaticallyImplyLeading: false,
          leading: IconButton(
            icon: const Icon(Icons.close_rounded),
            onPressed: () async {
              final keluar = await _konfirmasiKeluar();
              if (keluar && context.mounted) Navigator.pop(context);
            },
          ),
          title: Text(
            widget.quizData['judul'] ?? 'Quiz',
            style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700, color: _SQ.textDark, fontSize: 14),
            overflow: TextOverflow.ellipsis,
          ),
          actions: [
            Container(
              margin: const EdgeInsets.only(right: 14),
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _waktuKritis ? _SQ.dangerBg : _SQ.accentBg,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.timer_rounded,
                      size: 15,
                      color: _waktuKritis ? _SQ.dangerRed : _SQ.accent),
                  const SizedBox(width: 5),
                  Text(_formatWaktu,
                      style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5,
                          color: _waktuKritis ? _SQ.dangerRed : _SQ.accent)),
                ],
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 6, 18, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 8,
                        backgroundColor: Colors.white.withOpacity(0.6),
                        color: _SQ.accent,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Soal ${_soalIndex + 1} dari ${_soalList.length}',
                      style: GoogleFonts.poppins(
                          fontSize: 11.5, color: _SQ.textGrey),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: _SQ.bgBase,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                            color: _SQ.cardShadowDark.withOpacity(0.7),
                            blurRadius: 14,
                            offset: const Offset(6, 6)),
                        const BoxShadow(
                            color: _SQ.cardShadowLight,
                            blurRadius: 14,
                            offset: Offset(-6, -6)),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          soal['pertanyaan'] ?? '-',
                          style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                              color: _SQ.textDark,
                              height: 1.4),
                        ),
                        const SizedBox(height: 18),
                        ...List.generate(opsi.length, (i) {
                          final dipilih = _jawabanDipilih[_soalIndex] == i;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: GestureDetector(
                              onTap: () => _pilihJawaban(i),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 150),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 13),
                                decoration: BoxDecoration(
                                  color: dipilih
                                      ? _SQ.accentBg
                                      : Colors.white.withOpacity(0.6),
                                  borderRadius: BorderRadius.circular(13),
                                  border: Border.all(
                                    color: dipilih
                                        ? _SQ.accent
                                        : Colors.transparent,
                                    width: 1.6,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 24,
                                      height: 24,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: dipilih
                                            ? _SQ.accent
                                            : Colors.transparent,
                                        border: Border.all(
                                          color: dipilih
                                              ? _SQ.accent
                                              : _SQ.textGrey,
                                          width: 1.6,
                                        ),
                                      ),
                                      child: Center(
                                        child: Text(
                                          String.fromCharCode(65 + i),
                                          style: GoogleFonts.poppins(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: dipilih
                                                ? Colors.white
                                                : _SQ.textGrey,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        opsi[i],
                                        style: GoogleFonts.poppins(
                                          fontSize: 13,
                                          fontWeight: dipilih
                                              ? FontWeight.w600
                                              : FontWeight.w500,
                                          color: _SQ.textDark,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              ),
              _buildNavBar(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavBar() {
    final isTerakhir = _soalIndex == _soalList.length - 1;

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
      decoration: BoxDecoration(
        color: _SQ.bgBase,
        boxShadow: [
          BoxShadow(
              color: _SQ.cardShadowDark.withOpacity(0.5),
              blurRadius: 10,
              offset: const Offset(0, -3)),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: _soalIndex == 0 ? null : _soalSebelumnya,
              icon: const Icon(Icons.arrow_back_rounded, size: 16),
              label: Text('Sebelumnya',
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600, fontSize: 12.5)),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF455A8A),
                side: BorderSide(color: _SQ.textGrey.withOpacity(0.5)),
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: isTerakhir
                ? ElevatedButton.icon(
                    onPressed: _sedangMengirim ? null : _konfirmasiKirim,
                    icon: _sedangMengirim
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2),
                          )
                        : const Icon(Icons.check_circle_outline_rounded,
                            size: 16),
                    label: Text('Kirim',
                        style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600, fontSize: 12.5)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _SQ.successGreen,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  )
                : ElevatedButton.icon(
                    onPressed: _soalBerikutnya,
                    icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                    label: Text('Berikutnya',
                        style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600, fontSize: 12.5)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _SQ.accent,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  HALAMAN 3 — HASIL QUIZ
// ─────────────────────────────────────────────
class _QuizResultPage extends StatelessWidget {
  final String judul;
  final int benar;
  final int total;
  final int skor;
  final bool otomatis;

  const _QuizResultPage({
    required this.judul,
    required this.benar,
    required this.total,
    required this.skor,
    this.otomatis = false,
  });

  Color get _skorColor {
    if (skor >= 80) return _SQ.successGreen;
    if (skor >= 60) return _SQ.warnOrange;
    return _SQ.dangerRed;
  }

  Color get _skorBg {
    if (skor >= 80) return _SQ.successBg;
    if (skor >= 60) return const Color(0xFFFFF3E0);
    return _SQ.dangerBg;
  }

  String get _pesan {
    if (skor >= 80) return 'Kerja bagus! Pemahamanmu sangat baik.';
    if (skor >= 60) return 'Cukup baik, terus tingkatkan lagi ya!';
    return 'Jangan menyerah, coba pelajari lagi materinya.';
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: _SQ.bgBase,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (otomatis)
                  Container(
                    margin: const EdgeInsets.only(bottom: 18),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF3E0),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.info_outline_rounded,
                            size: 14, color: _SQ.warnOrange),
                        const SizedBox(width: 6),
                        Text('Waktu habis, jawaban terkirim otomatis',
                            style: GoogleFonts.poppins(
                                fontSize: 11, color: _SQ.warnOrange)),
                      ],
                    ),
                  ),
                Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _skorBg,
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('$skor',
                            style: GoogleFonts.poppins(
                                fontSize: 38,
                                fontWeight: FontWeight.w800,
                                color: _skorColor)),
                        Text('Skor',
                            style: GoogleFonts.poppins(
                                fontSize: 12, color: _skorColor)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                Text(judul,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w700,
                        fontSize: 17,
                        color: _SQ.textDark)),
                const SizedBox(height: 8),
                Text(_pesan,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                        color: _SQ.textGrey, fontSize: 12.5)),
                const SizedBox(height: 22),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _hasilChip(
                        Icons.check_circle_rounded, '$benar Benar', _SQ.successGreen),
                    const SizedBox(width: 10),
                    _hasilChip(Icons.cancel_rounded, '${total - benar} Salah',
                        _SQ.dangerRed),
                  ],
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () =>
                        Navigator.of(context).popUntil((r) => r.isFirst),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _SQ.accent,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    child: Text('Selesai',
                        style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w700, fontSize: 14)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _hasilChip(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 6),
          Text(text,
              style: GoogleFonts.poppins(
                  fontSize: 12, fontWeight: FontWeight.w600, color: color)),
        ],
      ),
    );
  }
}