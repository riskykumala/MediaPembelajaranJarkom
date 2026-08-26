import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

class _QC {
  static const bgBase = Color(0xFFE8EDF5);
  static const accent = Color(0xFF2356C8);
  static const accentBg = Color(0xFFDDE8FB);
  static const textDark = Color(0xFF1A237E);
  static const textGrey = Color(0xFF8A9BC0);
  static const cardShadowDark = Color(0xFFC8D0E0);
  static const cardShadowLight = Color(0xFFFFFFFF);
  static const deleteColor = Color(0xFF5C6BC0); // pengganti warna merah untuk hapus
}

class QuizQuestion {
  String pertanyaan;
  List<String> opsi;
  int jawabanBenar; // index 0-3

  QuizQuestion({
    this.pertanyaan = '',
    List<String>? opsi,
    this.jawabanBenar = 0,
  }) : opsi = opsi ?? ['', '', '', ''];

  Map<String, dynamic> toMap() => {
        'pertanyaan': pertanyaan,
        'opsi': opsi,
        'jawabanBenar': jawabanBenar,
      };

  factory QuizQuestion.fromMap(Map<String, dynamic> map) => QuizQuestion(
        pertanyaan: map['pertanyaan'] ?? '',
        opsi: List<String>.from(map['opsi'] ?? ['', '', '', '']),
        jawabanBenar: map['jawabanBenar'] ?? 0,
      );
}

class BuatQuizPage extends StatefulWidget {
  final String? quizId;
  final Map<String, dynamic>? quizData;

  const BuatQuizPage({super.key, this.quizId, this.quizData});

  @override
  State<BuatQuizPage> createState() => _BuatQuizPageState();
}

class _BuatQuizPageState extends State<BuatQuizPage> {
  final _judulCtrl = TextEditingController();
  final _deskripsiCtrl = TextEditingController();
  final _durasiCtrl = TextEditingController(text: '10');

  final List<QuizQuestion> _soal = [];
  bool _saving = false;

  bool get _isEdit => widget.quizId != null;

  @override
  void initState() {
    super.initState();
    if (widget.quizData != null) {
      _judulCtrl.text = widget.quizData!['judul'] ?? '';
      _deskripsiCtrl.text = widget.quizData!['deskripsi'] ?? '';
      _durasiCtrl.text = (widget.quizData!['durasiMenit'] ?? 10).toString();
      final list = (widget.quizData!['soal'] as List?) ?? [];
      for (final s in list) {
        _soal.add(QuizQuestion.fromMap(Map<String, dynamic>.from(s)));
      }
    }
    if (_soal.isEmpty) {
      _soal.add(QuizQuestion());
    }
  }

  @override
  void dispose() {
    _judulCtrl.dispose();
    _deskripsiCtrl.dispose();
    _durasiCtrl.dispose();
    super.dispose();
  }

  void _tambahSoal() {
    setState(() => _soal.add(QuizQuestion()));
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
        content: Text(msg, style: GoogleFonts.poppins(fontSize: 12.5)),
        backgroundColor: error ? _QC.deleteColor : Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  bool _validasi() {
    if (_judulCtrl.text.trim().isEmpty) {
      _showSnack('Judul quiz tidak boleh kosong');
      return false;
    }
    final durasi = int.tryParse(_durasiCtrl.text.trim());
    if (durasi == null || durasi <= 0) {
      _showSnack('Durasi harus berupa angka lebih dari 0');
      return false;
    }
    for (int i = 0; i < _soal.length; i++) {
      final s = _soal[i];
      if (s.pertanyaan.trim().isEmpty) {
        _showSnack('Pertanyaan nomor ${i + 1} belum diisi');
        return false;
      }
      for (int j = 0; j < s.opsi.length; j++) {
        if (s.opsi[j].trim().isEmpty) {
          _showSnack('Opsi jawaban di soal nomor ${i + 1} belum lengkap');
          return false;
        }
      }
    }
    return true;
  }

  Future<void> _simpanQuiz() async {
    if (!_validasi()) return;
    setState(() => _saving = true);
    try {
      final data = {
        'judul': _judulCtrl.text.trim(),
        'deskripsi': _deskripsiCtrl.text.trim(),
        'durasiMenit': int.parse(_durasiCtrl.text.trim()),
        'jumlahSoal': _soal.length,
        'soal': _soal.map((s) => s.toMap()).toList(),
        'diperbaruiPada': FieldValue.serverTimestamp(),
      };

      if (_isEdit) {
        await FirebaseFirestore.instance
            .collection('quiz')
            .doc(widget.quizId)
            .update(data);
      } else {
        data['dibuatPada'] = FieldValue.serverTimestamp();
        await FirebaseFirestore.instance.collection('quiz').add(data);
      }

      if (mounted) {
        _showSnack(
          _isEdit ? 'Quiz berhasil diperbarui' : 'Quiz berhasil dibuat',
          error: false,
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      _showSnack('Gagal menyimpan quiz: $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _QC.bgBase,
      appBar: AppBar(
        backgroundColor: _QC.bgBase,
        elevation: 0,
        foregroundColor: _QC.textDark,
        title: Text(
          _isEdit ? 'Edit Quiz' : 'Buat Quiz',
          style: GoogleFonts.poppins(
              fontWeight: FontWeight.w700, color: _QC.textDark, fontSize: 16),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _label('Judul Quiz'),
                          _field(_judulCtrl, hint: 'Contoh: Quiz Bab 1 - Pecahan'),
                          const SizedBox(height: 14),
                          _label('Deskripsi (opsional)'),
                          _field(_deskripsiCtrl,
                              hint: 'Deskripsi singkat quiz', maxLines: 2),
                          const SizedBox(height: 14),
                          _label('Durasi (menit)'),
                          _field(_durasiCtrl,
                              hint: '10',
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly
                              ]),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Daftar Soal (${_soal.length})',
                          style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w700,
                              fontSize: 13.5,
                              color: _QC.textDark),
                        ),
                        TextButton.icon(
                          onPressed: _tambahSoal,
                          icon: const Icon(Icons.add_circle_rounded,
                              size: 18, color: _QC.accent),
                          label: Text('Tambah Soal',
                              style: GoogleFonts.poppins(
                                  color: _QC.accent,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12.5)),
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
      decoration: BoxDecoration(
        color: _QC.bgBase,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
              color: _QC.cardShadowDark.withOpacity(0.7),
              blurRadius: 14,
              offset: const Offset(6, 6)),
          const BoxShadow(
    color: _QC.cardShadowLight,
    blurRadius: 14,
    offset: Offset(-6, -6)),
        ],
      ),
      child: child,
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(text,
            style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: _QC.textDark)),
      );

  Widget _field(
    TextEditingController ctrl, {
    String hint = '',
    int maxLines = 1,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return TextField(
      controller: ctrl,
      maxLines: maxLines,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      style: GoogleFonts.poppins(fontSize: 13, color: _QC.textDark),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.poppins(fontSize: 12.5, color: _QC.textGrey),
        filled: true,
        fillColor: Colors.white.withOpacity(0.6),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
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
                  color: _QC.accentBg,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text('Soal ${index + 1}',
                    style: GoogleFonts.poppins(
                        color: _QC.accent,
                        fontWeight: FontWeight.w700,
                        fontSize: 11.5)),
              ),
              IconButton(
                onPressed: () => _hapusSoal(index),
                icon: const Icon(Icons.delete_outline_rounded,
                    color: _QC.deleteColor, size: 20),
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
            maxLines: 2,
            onChanged: (v) => soal.pertanyaan = v,
            style: GoogleFonts.poppins(fontSize: 13, color: _QC.textDark),
            decoration: InputDecoration(
              hintText: 'Tulis pertanyaan di sini',
              hintStyle:
                  GoogleFonts.poppins(fontSize: 12.5, color: _QC.textGrey),
              filled: true,
              fillColor: Colors.white.withOpacity(0.6),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 12),
          _label('Pilihan Jawaban (pilih radio untuk jawaban benar)'),
          ...List.generate(4, (opIndex) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Radio<int>(
                    value: opIndex,
                    groupValue: soal.jawabanBenar,
                    activeColor: _QC.accent,
                    onChanged: (v) =>
                        setState(() => soal.jawabanBenar = v ?? 0),
                  ),
                  Expanded(
                    child: TextField(
                      controller: TextEditingController(
                          text: soal.opsi[opIndex])
                        ..selection = TextSelection.collapsed(
                            offset: soal.opsi[opIndex].length),
                      onChanged: (v) => soal.opsi[opIndex] = v,
                      style: GoogleFonts.poppins(
                          fontSize: 12.5, color: _QC.textDark),
                      decoration: InputDecoration(
                        hintText: 'Opsi ${String.fromCharCode(65 + opIndex)}',
                        hintStyle: GoogleFonts.poppins(
                            fontSize: 12, color: _QC.textGrey),
                        filled: true,
                        fillColor: Colors.white.withOpacity(0.6),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
      decoration: BoxDecoration(
        color: _QC.bgBase,
        boxShadow: [
          BoxShadow(
              color: _QC.cardShadowDark.withOpacity(0.5),
              blurRadius: 10,
              offset: const Offset(0, -3)),
        ],
      ),
      child: SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton(
          onPressed: _saving ? null : _simpanQuiz,
          style: ElevatedButton.styleFrom(
            backgroundColor: _QC.accent,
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
                  _isEdit ? 'Simpan Perubahan' : 'Simpan Quiz',
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w700, fontSize: 14),
                ),
        ),
      ),
    );
  }
}