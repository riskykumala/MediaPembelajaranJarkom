import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'buat_latihan.dart';

/// ============================================================
/// 🎨 PALET WARNA — disamakan dengan kelola_quiz.dart supaya
/// tampilan konsisten di seluruh halaman "Kelola".
/// ============================================================
class _KC {
  static const bgBase = Color(0xFFE8EDF5);
  static const accent = Color(0xFF00838F);
  static const accentBg = Color(0xFFE0F7FA);
  static const textDark = Color(0xFF1A237E);
  static const textGrey = Color(0xFF8A9BC0);
  static const cardShadowDark = Color(0xFFC8D0E0);
  static const cardShadowLight = Color(0xFFFFFFFF);
}

////////////////////////////////////////////////////////
/// 🛠️ KELOLA SOAL — CRUD Latihan (Esai) untuk Guru
/// - Lihat semua latihan (dengan pencarian)
/// - Edit latihan (judul + seluruh soal) lewat halaman penuh,
///   mengikuti pola _bukaEdit() pada kelola_quiz.dart
/// - Hapus latihan (beserta soal & hasil pengerjaan siswa di dalamnya)
/// - Masuk ke detail soal per latihan (lihat & hapus soal satuan)
////////////////////////////////////////////////////////
class KelolaSoalPage extends StatefulWidget {
  const KelolaSoalPage({super.key});

  @override
  State<KelolaSoalPage> createState() => _KelolaSoalPageState();
}

class _KelolaSoalPageState extends State<KelolaSoalPage> {
  final _searchCtrl = TextEditingController();
  String _keyword = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  /// Menghapus dokumen latihan beserta:
  /// 1. Semua soal di subcollection 'latihan/{id}/soal'
  /// 2. Semua hasil pengerjaan siswa di collection 'hasil_latihan'
  ///    yang memiliki field latihanId == id
  /// 3. Dokumen latihan itu sendiri
  Future<void> _hapusLatihanBesertaHasil(String latihanId) async {
    final firestore = FirebaseFirestore.instance;

    final soalSnapshot = await firestore
        .collection('latihan')
        .doc(latihanId)
        .collection('soal')
        .get();

    final hasilSnapshot = await firestore
        .collection('hasil_latihan')
        .where('latihanId', isEqualTo: latihanId)
        .get();

    final allRefs = <DocumentReference>[
      ...soalSnapshot.docs.map((d) => d.reference),
      ...hasilSnapshot.docs.map((d) => d.reference),
    ];

    const chunkSize = 450;
    for (var i = 0; i < allRefs.length; i += chunkSize) {
      final chunk = allRefs.sublist(
        i,
        (i + chunkSize > allRefs.length) ? allRefs.length : i + chunkSize,
      );
      final batch = firestore.batch();
      for (final ref in chunk) {
        batch.delete(ref);
      }
      if (i + chunkSize >= allRefs.length) {
        batch.delete(firestore.collection('latihan').doc(latihanId));
      }
      await batch.commit();
    }

    if (allRefs.isEmpty) {
      await firestore.collection('latihan').doc(latihanId).delete();
    }
  }

  Future<void> _hapusLatihan(String id, String judul) async {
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
              Text('Hapus Latihan',
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: _KC.textDark)),
              const SizedBox(height: 8),
              Text(
                'Yakin ingin menghapus "$judul"? Semua soal dan hasil pengerjaan siswa di latihan ini juga akan terhapus secara permanen.',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(color: _KC.textGrey, fontSize: 12.5),
              ),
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
                              color: _KC.textGrey, fontWeight: FontWeight.w600)),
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
                          style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    if (confirm != true) return;

    try {
      await _hapusLatihanBesertaHasil(id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Latihan berhasil dihapus',
                style: GoogleFonts.poppins(fontSize: 12.5)),
            backgroundColor: Colors.green.shade600,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    }
  }

  /// ============================================================
  /// ✏️ EDIT LATIHAN — dipindah ke halaman penuh (BuatLatihanPage),
  /// mengikuti pola _bukaEdit() di kelola_quiz.dart:
  /// 1. Ambil seluruh soal esai dari subcollection
  /// 2. Susun jadi 'latihanData' lengkap dengan field 'soal'
  /// 3. Navigator.push ke BuatLatihanPage(latihanId, latihanData)
  /// ============================================================
  Future<void> _bukaEdit(DocumentSnapshot latihan) async {
    final data = latihan.data() as Map<String, dynamic>;

    final soalSnapshot = await FirebaseFirestore.instance
        .collection('latihan')
        .doc(latihan.id)
        .collection('soal')
        .get();

    final latihanData = {
      'judul': data['judul'] ?? '',
      'soal': soalSnapshot.docs.map((d) {
        final s = d.data();
        return {
          'pertanyaan': s['pertanyaan'] ?? '',
          'kunciJawaban': s['kunciJawaban'] ?? '',
        };
      }).toList(),
    };

    if (!mounted) return;

    final hasil = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BuatLatihanPage(
          latihanId: latihan.id,
          latihanData: latihanData,
        ),
      ),
    );
    if (hasil == true && mounted) setState(() {});
  }

  void _bukaDetail(String latihanId, String judul) async {
    final hasil = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => KelolaSoalDetailPage(latihanId: latihanId, judul: judul),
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
        title: Text('Kelola Latihan',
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
                  hintText: 'Cari latihan...',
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
                    .collection('latihan')
                    .orderBy('createdAt', descending: true)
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
                          Icon(Icons.folder_open_outlined,
                              size: 56, color: _KC.textGrey.withOpacity(0.5)),
                          const SizedBox(height: 12),
                          Text('Belum ada latihan',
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
                      return _latihanCard(doc, data);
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

  Widget _latihanCard(DocumentSnapshot doc, Map<String, dynamic> data) {
    final judul = data['judul'] ?? '-';
    final jumlahSoal = data['jumlahSoal'] ?? 0;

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
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => _bukaDetail(doc.id, judul),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: _KC.accentBg,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Icon(Icons.article_rounded,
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
                      Text('$jumlahSoal soal · Ketuk untuk lihat detail',
                          style:
                              GoogleFonts.poppins(fontSize: 11, color: _KC.textGrey)),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: _KC.textGrey),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _bukaEdit(doc),
                  icon: const Icon(Icons.edit_rounded, size: 16, color: _KC.accent),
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
                  onPressed: () => _hapusLatihan(doc.id, judul),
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
}

////////////////////////////////////////////////////////
/// 📝 DETAIL — Lihat & Hapus Soal Satuan di dalam satu Latihan
/// Edit soal TIDAK lagi lewat dialog di sini — semua perubahan
/// (judul & seluruh soal) dilakukan lewat BuatLatihanPage,
/// diakses dari tombol "Edit" pada KelolaSoalPage.
////////////////////////////////////////////////////////
class KelolaSoalDetailPage extends StatefulWidget {
  final String latihanId;
  final String judul;

  const KelolaSoalDetailPage({
    super.key,
    required this.latihanId,
    required this.judul,
  });

  @override
  State<KelolaSoalDetailPage> createState() => _KelolaSoalDetailPageState();
}

class _KelolaSoalDetailPageState extends State<KelolaSoalDetailPage> {
  Future<void> _hapusSoal(String soalId) async {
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
              Text('Hapus Soal',
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: _KC.textDark)),
              const SizedBox(height: 8),
              Text('Soal ini akan dihapus secara permanen.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(color: _KC.textGrey, fontSize: 12.5)),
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
                              color: _KC.textGrey, fontWeight: FontWeight.w600)),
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
                          style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    if (confirm != true) return;

    try {
      await FirebaseFirestore.instance
          .collection('latihan')
          .doc(widget.latihanId)
          .collection('soal')
          .doc(soalId)
          .delete();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Soal berhasil dihapus',
                style: GoogleFonts.poppins(fontSize: 12.5)),
            backgroundColor: Colors.green.shade600,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    }
  }

  /// Membuka halaman edit penuh (judul + seluruh soal) untuk latihan ini.
  Future<void> _bukaEditLatihan() async {
    final latihanDoc = await FirebaseFirestore.instance
        .collection('latihan')
        .doc(widget.latihanId)
        .get();

    final soalSnapshot = await FirebaseFirestore.instance
        .collection('latihan')
        .doc(widget.latihanId)
        .collection('soal')
        .get();

    final latihanData = {
      'judul': latihanDoc.data()?['judul'] ?? widget.judul,
      'soal': soalSnapshot.docs.map((d) {
        final s = d.data();
        return {
          'pertanyaan': s['pertanyaan'] ?? '',
          'kunciJawaban': s['kunciJawaban'] ?? '',
        };
      }).toList(),
    };

    if (!mounted) return;

    final hasil = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BuatLatihanPage(
          latihanId: widget.latihanId,
          latihanData: latihanData,
        ),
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
        title: Text(widget.judul,
            style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700, color: _KC.textDark, fontSize: 16)),
        actions: [
          IconButton(
            onPressed: _bukaEditLatihan,
            icon: const Icon(Icons.edit_rounded, color: _KC.accent),
            tooltip: 'Edit Latihan',
          ),
        ],
      ),
      body: SafeArea(
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('latihan')
              .doc(widget.latihanId)
              .collection('soal')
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

            final data = snapshot.data?.docs ?? [];

            if (data.isEmpty) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.help_outline_rounded,
                        size: 56, color: _KC.textGrey.withOpacity(0.5)),
                    const SizedBox(height: 12),
                    Text('Belum ada soal',
                        style:
                            GoogleFonts.poppins(color: _KC.textGrey, fontSize: 13)),
                  ],
                ),
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 24),
              itemCount: data.length,
              separatorBuilder: (_, __) => const SizedBox(height: 14),
              itemBuilder: (context, index) {
                final soal = data[index];
                return _soalCard(index, soal);
              },
            );
          },
        ),
      ),
    );
  }

  Widget _soalCard(int index, DocumentSnapshot soal) {
    final data = soal.data() as Map<String, dynamic>;
    final pertanyaan = (data['pertanyaan'] ?? '').toString();
    final kunciJawaban = (data['kunciJawaban'] ?? '').toString();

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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _KC.accentBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text('${index + 1}',
                    style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w700,
                        color: _KC.accent,
                        fontSize: 13)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(pertanyaan,
                        style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w700,
                            fontSize: 13.5,
                            color: _KC.textDark)),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.check_circle_rounded,
                              size: 14, color: _KC.accent),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(kunciJawaban,
                                style: GoogleFonts.poppins(
                                    fontSize: 11.5,
                                    color: _KC.accent,
                                    fontWeight: FontWeight.w600,
                                    height: 1.35)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton.icon(
              onPressed: () => _hapusSoal(soal.id),
              icon: const Icon(Icons.delete_outline_rounded,
                  size: 16, color: Colors.redAccent),
              label: Text('Hapus',
                  style: GoogleFonts.poppins(
                      color: Colors.redAccent,
                      fontWeight: FontWeight.w600,
                      fontSize: 12.5)),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.redAccent),
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 14),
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