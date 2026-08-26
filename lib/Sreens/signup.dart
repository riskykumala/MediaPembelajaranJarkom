import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Warna teks utama: abu gelap hangat (bukan hitam pekat Colors.black87)
/// supaya lebih nyaman dibaca dalam waktu lama.
const Color kTextPrimary = Color(0xFF2D3436);
const Color kTextSecondary = Color(0xFF5B6470);

/// Kode akses khusus untuk registrasi sebagai guru.
/// Bagikan kode ini secara offline ke guru-guru (WA grup, surat, dll).
/// Ganti sesuka hati -- bisa diperbarui tiap semester untuk keamanan.
const String kKodeAksesGuru = 'GURU-SMKMUTU-2026';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  final TextEditingController _teacherCodeController = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _obscureTeacherCode = true;
  String _selectedRole = 'siswa'; // default role

  Future<void> _signUp() async {
    // Validasi semua field
    if (_nameController.text.trim().isEmpty ||
        _emailController.text.trim().isEmpty ||
        _passwordController.text.isEmpty ||
        _confirmPasswordController.text.isEmpty) {
      _showSnackBar('Harap lengkapi semua data', Colors.orange);
      return;
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      _showSnackBar('Password tidak cocok!', Colors.redAccent);
      return;
    }

    if (_passwordController.text.length < 6) {
      _showSnackBar('Password minimal 6 karakter', Colors.orange);
      return;
    }

    final bool isTeacher = _selectedRole == 'guru';

    // Validasi kode akses guru SEBELUM akun dibuat di Firebase Auth,
    // supaya tidak ada akun "nyangkut" kalau kode salah.
    if (isTeacher) {
      if (_teacherCodeController.text.trim().isEmpty) {
        _showSnackBar('Masukkan kode akses guru', Colors.orange);
        return;
      }
      if (_teacherCodeController.text.trim() != kKodeAksesGuru) {
        _showSnackBar('Kode akses guru tidak valid', Colors.redAccent);
        return;
      }
    }

    setState(() => _isLoading = true);

    try {
      // 1. Buat akun di Firebase Auth
      final UserCredential userCredential =
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      final uid = userCredential.user!.uid;

      // 2. Simpan data ke Firestore.
      //
      // KONSEP PENTING (tanpa approval admin, tanpa Cloud Functions):
      // - Daftar sebagai "siswa" -> role: "siswa", status: "approved"
      //   -> bisa langsung login setelah daftar.
      // - Daftar sebagai "guru"  -> role: "guru", status: "approved"
      //   -> juga langsung bisa login, karena kode akses guru sudah
      //      divalidasi di atas sebelum akun dibuat.
      //
      // Firestore Security Rules (lihat firestore.rules) tetap
      // memvalidasi ulang kombinasi role+status ini di server. Role
      // "admin" TIDAK PERNAH bisa dibuat lewat form ini -- hanya lewat
      // edit manual di Firebase Console.
      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'name': _nameController.text.trim(),
        'email': _emailController.text.trim(),
        'role': _selectedRole,
        'status': 'approved',
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        _showSnackBar('Akun berhasil dibuat! Silahkan login.', Colors.green);
        await Future.delayed(const Duration(seconds: 1));
        if (mounted) Navigator.pop(context);
      }
    } on FirebaseAuthException catch (e) {
      String message = 'Pendaftaran gagal';
      if (e.code == 'weak-password') {
        message = 'Password terlalu lemah.';
      } else if (e.code == 'email-already-in-use') {
        message = 'Email sudah terdaftar.';
      } else if (e.code == 'invalid-email') {
        message = 'Format email tidak valid.';
      }
      _showSnackBar(message, Colors.redAccent);
    } catch (e) {
      _showSnackBar('Gagal menyimpan data. Coba lagi.', Colors.red);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _teacherCodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E3C72),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // --- HEADER ---
            Container(
              width: double.infinity,
              padding: const EdgeInsets.only(bottom: 40),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF1E3C72), Color(0xFF2A5298)],
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(60),
                ),
              ),
              child: const Column(
                children: [
                  Hero(
                    tag: 'logo',
                    child: Icon(Icons.person_add_rounded, size: 70, color: Colors.white),
                  ),
                  SizedBox(height: 15),
                  Text(
                    'Daftar Akun',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 1.2,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(
                    'Mulai perjalanan belajarmu di SMKMUTU',
                    style: TextStyle(color: Colors.white70, fontSize: 14, height: 1.4),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(30.0),
              child: Column(
                children: [
                  // Field: Nama Lengkap
                  _buildModernField(
                    controller: _nameController,
                    label: 'Nama Lengkap',
                    icon: Icons.badge_outlined,
                    hint: 'Masukkan nama lengkap',
                  ),
                  const SizedBox(height: 20),

                  // Field: Email
                  _buildModernField(
                    controller: _emailController,
                    label: 'Alamat Email',
                    icon: Icons.alternate_email_rounded,
                    hint: 'Masukkan email aktif',
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 20),

                  // Field: Password
                  _buildModernField(
                    controller: _passwordController,
                    label: 'Buat Password',
                    icon: Icons.lock_outline_rounded,
                    hint: 'Minimal 6 karakter',
                    isPassword: true,
                    obscure: _obscurePassword,
                    onToggle: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                  ),
                  const SizedBox(height: 20),

                  // Field: Konfirmasi Password
                  _buildModernField(
                    controller: _confirmPasswordController,
                    label: 'Konfirmasi Password',
                    icon: Icons.lock_reset_rounded,
                    hint: 'Ulangi password',
                    isPassword: true,
                    obscure: _obscureConfirm,
                    onToggle: () =>
                        setState(() => _obscureConfirm = !_obscureConfirm),
                  ),
                  const SizedBox(height: 20),

                  // --- PILIH ROLE ---
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Daftar Sebagai',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: kTextPrimary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          // Tombol Siswa
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _selectedRole = 'siswa'),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                decoration: BoxDecoration(
                                  color: _selectedRole == 'siswa'
                                      ? const Color(0xFF1E3C72)
                                      : Colors.grey.shade50,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: _selectedRole == 'siswa'
                                        ? const Color(0xFF1E3C72)
                                        : Colors.grey.shade200,
                                    width: 1.5,
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.school_rounded,
                                      size: 20,
                                      color: _selectedRole == 'siswa'
                                          ? Colors.white
                                          : kTextSecondary,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Siswa',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                        color: _selectedRole == 'siswa'
                                            ? Colors.white
                                            : kTextSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          // Tombol Guru
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _selectedRole = 'guru'),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                decoration: BoxDecoration(
                                  color: _selectedRole == 'guru'
                                      ? const Color(0xFF1E3C72)
                                      : Colors.grey.shade50,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: _selectedRole == 'guru'
                                        ? const Color(0xFF1E3C72)
                                        : Colors.grey.shade200,
                                    width: 1.5,
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.person_pin_rounded,
                                      size: 20,
                                      color: _selectedRole == 'guru'
                                          ? Colors.white
                                          : kTextSecondary,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Guru',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                        color: _selectedRole == 'guru'
                                            ? Colors.white
                                            : kTextSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      // --- FIELD KODE AKSES GURU (muncul kalau pilih Guru) ---
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        transitionBuilder: (child, animation) => SizeTransition(
                          sizeFactor: animation,
                          axisAlignment: -1,
                          child: FadeTransition(opacity: animation, child: child),
                        ),
                        child: _selectedRole == 'guru'
                            ? Padding(
                                key: const ValueKey('teacher-code-field'),
                                padding: const EdgeInsets.only(top: 16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding:  const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFEAF0FB),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(color: const Color(0xFFD3E0F7)),
                                      ),
                                      child: const Row(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                           Icon(Icons.info_outline_rounded,
                                              color: Color(0xFF1E3C72), size: 20),
                                           SizedBox(width: 10),
                                          Expanded(
                                            child: Text(
                                              'Masukkan kode akses guru yang diberikan '
                                              'oleh pihak sekolah untuk mendaftar sebagai guru.',
                                              style: TextStyle(
                                                fontSize: 12.5,
                                                color: kTextSecondary,
                                                height: 1.4,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    _buildModernField(
                                      controller: _teacherCodeController,
                                      label: 'Kode Akses Guru',
                                      icon: Icons.vpn_key_rounded,
                                      hint: 'Masukkan kode dari sekolah',
                                      isPassword: true,
                                      obscure: _obscureTeacherCode,
                                      onToggle: () => setState(
                                          () => _obscureTeacherCode = !_obscureTeacherCode),
                                    ),
                                  ],
                                ),
                              )
                            : const SizedBox.shrink(key: ValueKey('no-teacher-note')),
                      ),
                    ],
                  ),

                  const SizedBox(height: 35),

                  // Tombol Daftar
                  _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : Container(
                          width: double.infinity,
                          height: 55,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(15),
                            gradient: const LinearGradient(
                              colors: [Color(0xFF1E3C72), Color(0xFF2A5298)],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF1E3C72).withOpacity(0.3),
                                blurRadius: 10,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15)),
                            ),
                            onPressed: _signUp,
                            child: const Text(
                              'BUAT AKUN SEKARANG',
                              style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white),
                            ),
                          ),
                        ),

                  const SizedBox(height: 20),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text("Sudah punya akun?",
                          style: TextStyle(color: kTextSecondary)),
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text(
                          'Login Disini',
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E3C72)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModernField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required String hint,
    bool isPassword = false,
    bool obscure = false,
    VoidCallback? onToggle,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
              fontWeight: FontWeight.bold, fontSize: 14, color: kTextPrimary),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: isPassword ? obscure : false,
          keyboardType: keyboardType,
          style: const TextStyle(color: kTextPrimary),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
            prefixIcon: Icon(icon, color: const Color(0xFF1E3C72), size: 22),
            suffixIcon: isPassword
                ? IconButton(
                    icon: Icon(
                        obscure
                            ? Icons.visibility_off_rounded
                            : Icons.visibility_rounded,
                        color: kTextSecondary),
                    onPressed: onToggle,
                  )
                : null,
            filled: true,
            fillColor: Colors.grey.shade50,
            contentPadding: const EdgeInsets.symmetric(vertical: 18),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide(color: Colors.grey.shade200),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide:
                  const BorderSide(color: Color(0xFF1E3C72), width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}