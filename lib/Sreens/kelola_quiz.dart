import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'buat_quiz.dart';

class _KC {
  static const bgBase = Color(0xFFE8EDF5);
  static const accent = Color(0xFF00838F);
  static const accentBg = Color(0xFFE0F7FA);
  static const textDark = Color(0xFF1A237E);
  static const textGrey = Color(0xFF8A9BC0);
  static const cardShadowDark = Color(0xFFC8D0E0);
  static const cardShadowLight = Color(0xFFFFFFFF);
}

class KelolaQuizPage extends StatefulWidget {
  const KelolaQuizPage({super.key});

  @override
  State<KelolaQuizPage> createState() => _KelolaQuizPageState();
}

class _KelolaQuizPageState extends State<KelolaQuizPage> {
  final _searchCtrl = TextEditingController();
  String _keyword = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  /// Menghapus dokumen quiz beserta seluruh hasil pengerjaan siswa
  /// (collection 'hasil_quiz') yang terkait dengan quizId tersebut.
  Future<void> hapusQuizBesertaHasil(String quizId) async {
    final firestore = FirebaseFirestore.instance;

    // 1. Ambil semua hasil_quiz yang terkait quiz ini
    final hasilSnapshot = await firestore
        .collection('hasil_quiz')
        .where('quizId', isEqualTo: quizId)
        .get();

    // 2. Hapus semua dalam batch (maks 500 operasi per batch Firestore)
    //    Dipecah otomatis per 450 dokumen agar aman dari limit.
    const chunkSize = 450;
    final docs = hasilSnapshot.docs;

    for (var i = 0; i < docs.length; i += chunkSize) {
      final chunk = docs.sublist(
        i,
        (i + chunkSize > docs.length) ? docs.length : i + chunkSize,
      );
      final batch = firestore.batch();
      for (final doc in chunk) {
        batch.delete(doc.reference);
      }
      // Sertakan penghapusan dokumen quiz di batch terakhir
      if (i + chunkSize >= docs.length) {
        batch.delete(firestore.collection('quiz').doc(quizId));
      }
      await batch.commit();
    }

    // Jika tidak ada hasil_quiz sama sekali, tetap hapus dokumen quiz-nya
    if (docs.isEmpty) {
      await firestore.collection('quiz').doc(quizId).delete();
    }
  }

  Future<void> _hapusQuiz(String id, String judul) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: _KC.bgBase,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Hapus Quiz',
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: _KC.textDark)),
              const SizedBox(height: 8),
              Text('Yakin ingin menghapus "$judul"? Tindakan ini tidak bisa dibatalkan.',
                  textAlign: TextAlign.center,
                  style:
                      GoogleFonts.poppins(color: _KC.textGrey, fontSize: 12.5)),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        backgroundColor: _KC.bgBase,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text('Batal',
                          style: GoogleFonts.poppins(
                              color: _KC.textGrey,
                              fontWeight: FontWeight.w600)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () => Navigator.pop(ctx, true),
                      child: Text('Hapus',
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

    if (confirm == true) {
      try {
        await hapusQuizBesertaHasil(id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Quiz berhasil dihapus',
                  style: GoogleFonts.poppins(fontSize: 12.5)),
              backgroundColor: Colors.green.shade600,
              behavior: SnackBarBehavior.floating,
              shape:
                  RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Gagal menghapus: $e',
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
  }

  void _bukaEdit(String id, Map<String, dynamic> data) async {
    final hasil = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BuatQuizPage(quizId: id, quizData: data),
      ),
    );
    if (hasil == true && mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _KC.bgBase,
      appBar: AppBar(
        backgroundColor: _KC.bgBase,
        elevation: 0,
        foregroundColor: _KC.textDark,
        title: Text('Kelola Quiz',
            style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700, color: _KC.textDark, fontSize: 16)),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 4),
              child: TextField(
                controller: _searchCtrl,
                onChanged: (v) => setState(() => _keyword = v.toLowerCase()),
                style: GoogleFonts.poppins(fontSize: 13, color: _KC.textDark),
                decoration: InputDecoration(
                  hintText: 'Cari quiz...',
                  hintStyle:
                      GoogleFonts.poppins(fontSize: 12.5, color: _KC.textGrey),
                  prefixIcon: const Icon(Icons.search_rounded, color: _KC.textGrey),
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
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('quiz')
                    .orderBy('dibuatPada', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(
                      child: Text('Terjadi kesalahan memuat data',
                          style: GoogleFonts.poppins(color: _KC.textGrey)),
                    );
                  }
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                        child: CircularProgressIndicator(color: _KC.accent));
                  }

                  final docs = snapshot.data?.docs ?? [];
                  final filtered = docs.where((d) {
                    final data = d.data() as Map<String, dynamic>;
                    final judul = (data['judul'] ?? '').toString().toLowerCase();
                    return judul.contains(_keyword);
                  }).toList();

                  if (filtered.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.quiz_outlined,
                              size: 56, color: _KC.textGrey.withOpacity(0.5)),
                          const SizedBox(height: 12),
                          Text('Belum ada quiz',
                              style: GoogleFonts.poppins(
                                  color: _KC.textGrey, fontSize: 13)),
                        ],
                      ),
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(18, 10, 18, 90),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 14),
                    itemBuilder: (context, i) {
                      final doc = filtered[i];
                      final data = doc.data() as Map<String, dynamic>;
                      return _quizCard(doc.id, data);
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

  Widget _quizCard(String id, Map<String, dynamic> data) {
    final judul = data['judul'] ?? '-';
    final deskripsi = (data['deskripsi'] ?? '').toString();
    final jumlahSoal = data['jumlahSoal'] ?? 0;
    final durasi = data['durasiMenit'] ?? 0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _KC.bgBase,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
              color: _KC.cardShadowDark.withOpacity(0.7),
              blurRadius: 14,
              offset: const Offset(6, 6)),
          const BoxShadow(
              color: _KC.cardShadowLight,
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
                  color: _KC.accentBg,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(Icons.quiz_rounded,
                    color: _KC.accent, size: 21),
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
                            color: _KC.textDark),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                    if (deskripsi.isNotEmpty)
                      Text(deskripsi,
                          style: GoogleFonts.poppins(
                              fontSize: 11, color: _KC.textGrey),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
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
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _bukaEdit(id, data),
                  icon: const Icon(Icons.edit_rounded,
                      size: 16, color: _KC.accent),
                  label: Text('Edit',
                      style: GoogleFonts.poppins(
                          color: _KC.accent,
                          fontWeight: FontWeight.w600,
                          fontSize: 12.5)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: _KC.accent),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _hapusQuiz(id, judul),
                  icon: const Icon(Icons.delete_outline_rounded,
                      size: 16, color: Colors.redAccent),
                  label: Text('Hapus',
                      style: GoogleFonts.poppins(
                          color: Colors.redAccent,
                          fontWeight: FontWeight.w600,
                          fontSize: 12.5)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.redAccent),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],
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
          Icon(icon, size: 13, color: _KC.textGrey),
          const SizedBox(width: 5),
          Text(text,
              style: GoogleFonts.poppins(fontSize: 10.5, color: _KC.textGrey)),
        ],
      ),
    );
  }
}