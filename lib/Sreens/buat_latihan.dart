import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

void main() {
  runApp(const MyApp());
}

/// ============================================================
/// 🎨 PALET WARNA — Modern Academic
/// Kombinasi navy tua + emerald + gold accent, dengan neutral
/// yang lembut supaya lebih nyaman di mata.
/// ============================================================
class AppColors {
  static const primary = Color(0xFF1E3A5F); // navy akademik
  static const primaryDark = Color(0xFF14283F);
  static const primaryLight = Color(0xFF335C85);
  static const accent = Color(0xFF2F855A); // hijau "benar/sukses"

  static const gold = Color(0xFFC8952C);
  static const goldText = Color(0xFF8A6416);

  static const background = Color(0xFFF3F5F8);
  static const surface = Colors.white;
  static const border = Color(0xFFE1E6EC);

  static const textPrimary = Color(0xFF33383D);
  static const textSecondary = Color(0xFF667080);
  static const inputText = Color(0xFF1A1D21);
  static const danger = Color(0xFFB33A2E);

  static const gradient = LinearGradient(
    colors: [primary, primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.background,
        fontFamily: 'Georgia',
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
          secondary: AppColors.accent,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Colors.white,
            letterSpacing: 0.2,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              fontFamily: 'Roboto',
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.primary,
            side: const BorderSide(color: AppColors.primary, width: 1.4),
            padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              fontFamily: 'Roboto',
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.surface,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.primary, width: 1.8),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.danger),
          ),
          labelStyle: const TextStyle(
              color: AppColors.textSecondary, fontFamily: 'Roboto'),
          hintStyle: const TextStyle(
            color: AppColors.textSecondary,
            fontFamily: 'Roboto',
            fontWeight: FontWeight.w500,
          ),
        ),
        cardTheme: CardTheme(
          color: AppColors.surface,
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: AppColors.border),
          ),
        ),
        textTheme: const TextTheme(
          titleLarge: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
            fontFamily: 'Georgia',
          ),
          titleMedium: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
            fontFamily: 'Roboto',
          ),
          bodyMedium: TextStyle(
            color: AppColors.textPrimary,
            fontFamily: 'Roboto',
            height: 1.4,
          ),
          bodyLarge: TextStyle(
            color: AppColors.inputText,
            fontWeight: FontWeight.w600,
            fontFamily: 'Roboto',
            fontSize: 15,
            height: 1.4,
          ),
        ),
      ),
      home: const ListLatihanPage(),
    );
  }
}

/// ============================================================
/// 🧩 KOMPONEN BANTU — Kartu dengan bayangan lembut
/// ============================================================
BoxDecoration softCardDecoration({Color? color}) {
  return BoxDecoration(
    color: color ?? AppColors.surface,
    borderRadius: BorderRadius.circular(14),
    border: Border.all(color: AppColors.border),
    boxShadow: [
      BoxShadow(
        color: AppColors.primary.withOpacity(0.05),
        blurRadius: 12,
        offset: const Offset(0, 4),
      ),
    ],
  );
}

/// ============================================================
/// 🗂️ EMPTY STATE — dipakai di beberapa halaman
/// ============================================================
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 38, color: AppColors.primary),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
                fontFamily: 'Georgia',
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

////////////////////////////////////////////////////////
/// 📋 LIST LATIHAN
////////////////////////////////////////////////////////
class ListLatihanPage extends StatelessWidget {
  const ListLatihanPage({super.key});

  Future<void> deleteLatihan(BuildContext context, String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Text("Hapus Latihan?"),
        content: const Text(
            "Semua soal di dalam latihan ini juga akan terhapus secara permanen."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text("Batal"),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text("Hapus"),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final soalSnapshot = await FirebaseFirestore.instance
        .collection('latihan')
        .doc(id)
        .collection('soal')
        .get();

    for (var doc in soalSnapshot.docs) {
      await doc.reference.delete();
    }

    await FirebaseFirestore.instance.collection('latihan').doc(id).delete();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 130,
            pinned: true,
            backgroundColor: AppColors.primary,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
              title: const Text(
                "List Latihan",
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Georgia',
                  fontSize: 20,
                ),
              ),
              background: Container(
                decoration: const BoxDecoration(gradient: AppColors.gradient),
                child: Align(
                  alignment: Alignment.bottomRight,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8, bottom: 8),
                    child: Icon(
                      Icons.school_outlined,
                      size: 90,
                      color: Colors.white.withOpacity(0.10),
                    ),
                  ),
                ),
              ),
            ),
          ),
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('latihan')
                .orderBy('createdAt', descending: true)
                .snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              final data = snapshot.data!.docs;

              if (data.isEmpty) {
                return const SliverFillRemaining(
                  child: EmptyState(
                    icon: Icons.menu_book_outlined,
                    title: "Belum ada latihan",
                    subtitle:
                        "Ketuk tombol + di bawah untuk membuat latihan pertama Anda.",
                  ),
                );
              }

              return SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final latihan = data[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ListSoalPage(
                                    latihanId: latihan.id,
                                    judul: latihan['judul'],
                                  ),
                                ),
                              );
                            },
                            child: Container(
                              decoration: softCardDecoration(),
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                children: [
                                  Container(
                                    width: 46,
                                    height: 46,
                                    decoration: BoxDecoration(
                                      color: AppColors.primary.withOpacity(0.08),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(
                                      Icons.article_outlined,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          latihan['judul'],
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 15,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        const Text(
                                          "Ketuk untuk melihat soal",
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline,
                                        color: AppColors.danger),
                                    onPressed: () =>
                                        deleteLatihan(context, latihan.id),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                    childCount: data.length,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add),
        label: const Text("Latihan Baru"),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const BuatLatihanPage()),
          );
        },
      ),
    );
  }
}

////////////////////////////////////////////////////////
/// 📘 LIST SOAL (ESSAY)
////////////////////////////////////////////////////////
class ListSoalPage extends StatelessWidget {
  final String latihanId;
  final String judul;

  const ListSoalPage({
    super.key,
    required this.latihanId,
    required this.judul,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(judul)),
      backgroundColor: AppColors.background,
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('latihan')
            .doc(latihanId)
            .collection('soal')
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data!.docs;

          if (data.isEmpty) {
            return const EmptyState(
              icon: Icons.help_outline,
              title: "Belum ada soal",
              subtitle: "Latihan ini belum memiliki soal apa pun.",
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: data.length,
            itemBuilder: (context, index) {
              final soal = data[index];
              final Map<String, dynamic> soalData =
                  soal.data() as Map<String, dynamic>;

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: softCardDecoration(),
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.gold.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        "${index + 1}",
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.goldText,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            soalData['pertanyaan'] ?? '',
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14.5,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.accent.withOpacity(0.06),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: AppColors.accent.withOpacity(0.25),
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Icons.check_circle,
                                    size: 15, color: AppColors.accent),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    soalData['kunciJawaban'] ?? '',
                                    style: const TextStyle(
                                      color: AppColors.accent,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12.5,
                                      height: 1.35,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline,
                          color: AppColors.danger, size: 20),
                      onPressed: () async {
                        await FirebaseFirestore.instance
                            .collection('latihan')
                            .doc(latihanId)
                            .collection('soal')
                            .doc(soal.id)
                            .delete();
                      },
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

////////////////////////////////////////////////////////
/// 📝 MODEL SOAL ESSAY
/// (setara dengan QuizQuestion di BuatQuizPage)
////////////////////////////////////////////////////////
class EssaySoal {
  String pertanyaan;
  String kunciJawaban;

  EssaySoal({
    this.pertanyaan = '',
    this.kunciJawaban = '',
  });

  Map<String, dynamic> toMap() => {
        'pertanyaan': pertanyaan,
        'kunciJawaban': kunciJawaban,
      };

  factory EssaySoal.fromMap(Map<String, dynamic> map) => EssaySoal(
        pertanyaan: map['pertanyaan'] ?? '',
        kunciJawaban: map['kunciJawaban'] ?? '',
      );
}

////////////////////////////////////////////////////////
/// ✏️ BUAT LATIHAN (ESSAY)
/// Disamakan pola pembuatannya dengan BuatQuizPage:
/// SATU HALAMAN — judul di atas, daftar soal ditambah
/// langsung di list (bukan wizard/step), simpan di bawah.
////////////////////////////////////////////////////////
class BuatLatihanPage extends StatefulWidget {
  final String? latihanId;
  final Map<String, dynamic>? latihanData;

  const BuatLatihanPage({super.key, this.latihanId, this.latihanData});

  @override
  State<BuatLatihanPage> createState() => _BuatLatihanPageState();
}

class _BuatLatihanPageState extends State<BuatLatihanPage> {
  final _judulCtrl = TextEditingController();

  final List<EssaySoal> _soal = [];
  bool _saving = false;

  bool get _isEdit => widget.latihanId != null;

  @override
  void initState() {
    super.initState();
    if (widget.latihanData != null) {
      _judulCtrl.text = widget.latihanData!['judul'] ?? '';
      final list = (widget.latihanData!['soal'] as List?) ?? [];
      for (final s in list) {
        _soal.add(EssaySoal.fromMap(Map<String, dynamic>.from(s)));
      }
    }
    if (_soal.isEmpty) {
      _soal.add(EssaySoal());
    }
  }

  @override
  void dispose() {
    _judulCtrl.dispose();
    super.dispose();
  }

  void _tambahSoal() {
    setState(() => _soal.add(EssaySoal()));
  }

  void _hapusSoal(int index) {
    if (_soal.length == 1) {
      _showSnack('Minimal harus ada 1 soal');
      return;
    }
    setState(() => _soal.removeAt(index));
  }

  void _showSnack(String msg, {bool error = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: error ? AppColors.danger : AppColors.accent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  bool _validasi() {
    if (_judulCtrl.text.trim().isEmpty) {
      _showSnack('Judul latihan tidak boleh kosong');
      return false;
    }
    for (int i = 0; i < _soal.length; i++) {
      final s = _soal[i];
      if (s.pertanyaan.trim().isEmpty) {
        _showSnack('Pertanyaan nomor ${i + 1} belum diisi');
        return false;
      }
      if (s.kunciJawaban.trim().isEmpty) {
        _showSnack('Kunci jawaban nomor ${i + 1} belum diisi');
        return false;
      }
    }
    return true;
  }

  Future<void> _simpanLatihan() async {
    if (!_validasi()) return;
    setState(() => _saving = true);
    try {
      if (_isEdit) {
        final latihanRef =
            FirebaseFirestore.instance.collection('latihan').doc(widget.latihanId);

        await latihanRef.update({
          'judul': _judulCtrl.text.trim(),
          'tipe': 'essay',
          'jumlahSoal': _soal.length,
        });

        // Ganti seluruh soal lama dengan yang baru
        final soalLamaSnapshot = await latihanRef.collection('soal').get();
        for (var doc in soalLamaSnapshot.docs) {
          await doc.reference.delete();
        }
        for (var s in _soal) {
          await latihanRef.collection('soal').add(s.toMap());
        }
      } else {
        final latihanRef =
            await FirebaseFirestore.instance.collection('latihan').add({
          'judul': _judulCtrl.text.trim(),
          'tipe': 'essay',
          'jumlahSoal': _soal.length,
          'createdAt': Timestamp.now(),
        });

        for (var s in _soal) {
          await latihanRef.collection('soal').add(s.toMap());
        }
      }

      if (mounted) {
        _showSnack(
          _isEdit ? 'Latihan berhasil diperbarui' : 'Latihan berhasil dibuat',
          error: false,
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      _showSnack('Gagal menyimpan latihan: $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Latihan' : 'Buat Latihan'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _label('Judul Latihan'),
                          _field(
                            _judulCtrl,
                            hint: 'Contoh: Ujian Tengah Semester - Informatika',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Daftar Soal (${_soal.length})',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13.5,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: _tambahSoal,
                          icon: const Icon(Icons.add_circle_rounded,
                              size: 18, color: AppColors.accent),
                          label: const Text(
                            'Tambah Soal',
                            style: TextStyle(
                              color: AppColors.accent,
                              fontWeight: FontWeight.w600,
                              fontSize: 12.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _soal.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 14),
                      itemBuilder: (context, i) => _buildSoalCard(i),
                    ),
                  ],
                ),
              ),
            ),
            _buildBottomBar(),
          ],
        ),
      ),
    );
  }

  Widget _sectionCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: softCardDecoration(),
      child: child,
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      );

  Widget _field(
    TextEditingController ctrl, {
    String hint = '',
    int maxLines = 1,
  }) {
    return TextField(
      controller: ctrl,
      maxLines: maxLines,
      style: const TextStyle(
        color: AppColors.inputText,
        fontWeight: FontWeight.w600,
      ),
      decoration: InputDecoration(hintText: hint),
    );
  }

  Widget _buildSoalCard(int index) {
    final soal = _soal[index];
    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.gold.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Soal ${index + 1}',
                  style: const TextStyle(
                    color: AppColors.goldText,
                    fontWeight: FontWeight.w700,
                    fontSize: 11.5,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => _hapusSoal(index),
                icon: const Icon(Icons.delete_outline_rounded,
                    color: AppColors.danger, size: 20),
                splashRadius: 20,
              ),
            ],
          ),
          const SizedBox(height: 8),
          _label('Pertanyaan'),
          TextField(
            controller: TextEditingController(text: soal.pertanyaan)
              ..selection =
                  TextSelection.collapsed(offset: soal.pertanyaan.length),
            maxLines: 3,
            onChanged: (v) => soal.pertanyaan = v,
            style: const TextStyle(
              color: AppColors.inputText,
              fontWeight: FontWeight.w600,
            ),
            decoration: const InputDecoration(
              hintText: 'Tulis pertanyaan esai di sini...',
            ),
          ),
          const SizedBox(height: 12),
          _label('Kunci Jawaban / Jawaban Model'),
          TextField(
            controller: TextEditingController(text: soal.kunciJawaban)
              ..selection =
                  TextSelection.collapsed(offset: soal.kunciJawaban.length),
            maxLines: 5,
            onChanged: (v) => soal.kunciJawaban = v,
            style: const TextStyle(
              color: AppColors.inputText,
              fontWeight: FontWeight.w600,
            ),
            decoration: const InputDecoration(
              hintText: 'Tulis jawaban model atau poin-poin penilaian...',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: const Border(top: BorderSide(color: AppColors.border)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton(
          onPressed: _saving ? null : _simpanLatihan,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            elevation: 0,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          child: _saving
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                      color: Colors.white, strokeWidth: 2.4),
                )
              : Text(
                  _isEdit ? 'Simpan Perubahan' : 'Simpan Latihan',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
        ),
      ),
    );
  }
}