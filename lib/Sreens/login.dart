import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:project_mp/Sreens/guru/guru_dasboard.dart';
import 'package:project_mp/Sreens/menuutama.dart';
import 'signup.dart';
import 'biometric_auth_service.dart';

class LoginPage extends StatefulWidget {
  final String? initialRole;

  const LoginPage({super.key, this.initialRole});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage>
    with SingleTickerProviderStateMixin {
  final TextEditingController _emailController    = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading   = false;
  bool _obscureText = true;

  late String _selectedRole;

  // ── STATE UNTUK LOGIN SIDIK JARI ──
  final BiometricAuthService _biometric = BiometricAuthService.instance;
  bool _biometricSupported = false; // perangkat punya sensor & sidik jari terdaftar
  bool _biometricEnabled   = false; // user sudah pernah aktifkan di app ini
  bool _isBiometricChecking = false;

  late final AnimationController _animController;
  late final Animation<double>   _fadeAnim;
  late final Animation<Offset>   _slideAnim;

  static const Color kPrimary    = Color(0xFF1E3C72);
  static const Color kPrimaryMid = Color(0xFF2A5298);
  static const Color kAccentGold = Color(0xFFFFD700);

  // ── RESPONSIVE HELPERS (dioptimalkan untuk layar besar seperti Pixel 9 Pro XL) ──
  double _scale(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return (width / 390).clamp(0.92, 1.18);
  }

  double _sp(BuildContext context, double base) => base * _scale(context);

  // ── FONT STYLES (plain TextStyle, tanpa GoogleFonts) ──
  TextStyle _serifDisplay(BuildContext context, {
    required double size,
    FontWeight weight = FontWeight.w800,
    Color color = Colors.white,
    double? letterSpacing,
    double? height,
  }) {
    return TextStyle(
      fontSize: _sp(context, size),
      fontWeight: weight,
      color: color,
      letterSpacing: letterSpacing,
      height: height,
    );
  }

  TextStyle _serifBody(BuildContext context, {
    required double size,
    FontWeight weight = FontWeight.w400,
    Color color = const Color(0xFF2D3748),
    double? letterSpacing,
    double? height,
  }) {
    return TextStyle(
      fontSize: _sp(context, size),
      fontWeight: weight,
      color: color,
      letterSpacing: letterSpacing,
      height: height,
    );
  }

  TextStyle _sansLabel(BuildContext context, {
    required double size,
    FontWeight weight = FontWeight.w700,
    Color color = const Color(0xFF2D3748),
    double? letterSpacing,
  }) {
    return TextStyle(
      fontSize: _sp(context, size),
      fontWeight: weight,
      color: color,
      letterSpacing: letterSpacing,
    );
  }

  @override
  void initState() {
    super.initState();

    _selectedRole = widget.initialRole ?? 'siswa';

    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic));

    _animController.forward();
    _initBiometricState();
  }

  /// Cek dukungan perangkat + status aktif/tidaknya login sidik jari.
  Future<void> _initBiometricState() async {
    final supported = await _biometric.isDeviceSupported();
    final enabled = await _biometric.isBiometricEnabled();
    if (!mounted) return;
    setState(() {
      _biometricSupported = supported;
      _biometricEnabled = enabled;
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      _showSnackBar('Harap isi semua bidang', Colors.orange);
      return;
    }

    setState(() => _isLoading = true);
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    try {
      final ok = await _performSignIn(email: email, password: password);
      // Kalau login sukses dan biometrik didukung tapi belum aktif,
      // tawarkan aktivasi sidik jari (mirip m-banking).
      if (ok && _biometricSupported && !_biometricEnabled && mounted) {
        await _offerEnableBiometric(email, password);
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  /// Login pakai sidik jari: verifikasi sensor dulu, baru pakai kredensial
  /// tersimpan untuk sign in ke Firebase Auth.
  Future<void> _loginWithBiometric() async {
    setState(() => _isBiometricChecking = true);
    try {
      final verified = await _biometric.authenticate(
        reason: 'Verifikasi sidik jari untuk masuk ke akun kamu',
      );
      if (!verified) {
        if (mounted) {
          _showSnackBar('Verifikasi sidik jari gagal atau dibatalkan', Colors.orange);
        }
        return;
      }

      final saved = await _biometric.getSavedCredentials();
      if (saved == null) {
        if (mounted) {
          _showSnackBar('Belum ada kredensial tersimpan. Login manual dulu ya.', Colors.orange);
        }
        return;
      }

      await _performSignIn(email: saved.email, password: saved.password);
    } finally {
      if (mounted) {
        setState(() => _isBiometricChecking = false);
      }
    }
  }

  /// Logika inti sign-in ke Firebase + validasi role + navigasi.
  /// Dipakai bersama oleh login manual (email/password) dan login sidik jari.
  /// Mengembalikan true jika sign-in berhasil sampai selesai (untuk trigger
  /// tawaran aktivasi biometrik setelah login manual pertama kali).
  Future<bool> _performSignIn({
    required String email,
    required String password,
  }) async {
    try {
      final UserCredential userCredential =
          await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final uid = userCredential.user!.uid;
      final DocumentSnapshot userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();

      if (!userDoc.exists) {
        _showSnackBar('Data pengguna tidak ditemukan.', Colors.red);
        await FirebaseAuth.instance.signOut();
        return false;
      }

      final data = userDoc.data() as Map<String, dynamic>?;
      final String role = data?['role'] ?? '';

      if (!mounted) return false;

      // 1. Cek kecocokan role dengan toggle yang dipilih di UI.
      if (role != _selectedRole) {
        _showSnackBar(
          'Role tidak sesuai. Akun ini terdaftar sebagai "$role".',
          Colors.red,
        );
        await FirebaseAuth.instance.signOut();
        return false;
      }

      await _animController.reverse();
      if (!mounted) return false;

      // 2. Arahkan sesuai role.
      if (role == 'siswa') {
        _showSnackBar('Selamat Datang, Siswa!', Colors.green);
        Navigator.pushReplacement(context, _buildPageRoute(const MenuUtama()));
      } else if (role == 'guru') {
        _showSnackBar('Selamat Datang, Guru!', Colors.blue);
        Navigator.pushReplacement(context, _buildPageRoute(const GuruDashboard()));
      } else {
        _showSnackBar('Role tidak dikenali.', Colors.red);
        await FirebaseAuth.instance.signOut();
        if (mounted) {
          _animController.forward();
        }
        return false;
      }
      return true;
    } on FirebaseAuthException catch (e) {
      String message = 'Terjadi kesalahan';
      if (e.code == 'user-not-found') {
        message = 'Email tidak terdaftar.';
      } else if (e.code == 'wrong-password') {
        message = 'Password salah.';
      } else if (e.code == 'invalid-email') {
        message = 'Format email salah.';
      } else if (e.code == 'network-request-failed') {
        message = 'Koneksi internet bermasalah.';
      } else if (e.code == 'invalid-credential') {
        // Muncul kalau kredensial tersimpan sudah tidak valid lagi
        // (mis. password diganti dari perangkat lain).
        message = 'Sesi sidik jari kedaluwarsa, silahkan login manual ulang.';
        await _biometric.disableBiometricLogin();
        if (mounted) setState(() => _biometricEnabled = false);
      }
      _showSnackBar(message, Colors.redAccent);
      if (mounted) {
        _animController.forward();
      }
      return false;
    } catch (e) {
      _showSnackBar('Gagal memuat data pengguna.', Colors.red);
      if (mounted) {
        _animController.forward();
      }
      return false;
    }
  }

  /// Dialog konfirmasi aktivasi sidik jari, ditampilkan sekali setelah
  /// login manual berhasil (kalau belum pernah diaktifkan sebelumnya).
  Future<void> _offerEnableBiometric(String email, String password) async {
    final bool? agree = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        icon: const Icon(Icons.fingerprint_rounded, color: kPrimary, size: 40),
        title: const Text('Aktifkan Login Sidik Jari?'),
        content: const Text(
          'Supaya login berikutnya lebih cepat, kamu bisa pakai sidik jari '
          'tanpa mengetik email & password lagi.',
        ),
        actionsAlignment: MainAxisAlignment.spaceBetween,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Nanti Saja', style: TextStyle(color: Colors.grey.shade600)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: kPrimary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Ya, Aktifkan'),
          ),
        ],
      ),
    );

    if (agree != true) return;

    // Minta verifikasi sidik jari dulu sebelum menyimpan kredensial,
    // supaya yang mengaktifkan benar-benar pemilik perangkat.
    final verified = await _biometric.authenticate(
      reason: 'Verifikasi sidik jari untuk mengaktifkan login cepat',
    );
    if (!verified) {
      if (mounted) _showSnackBar('Aktivasi dibatalkan.', Colors.orange);
      return;
    }

    await _biometric.enableBiometricLogin(email: email, password: password);
    if (mounted) {
      setState(() => _biometricEnabled = true);
      _showSnackBar('Login sidik jari aktif! 👍', Colors.green);
    }
  }

  PageRouteBuilder _buildPageRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (_, animation, __) => page,
      transitionDuration: const Duration(milliseconds: 500),
      transitionsBuilder: (_, animation, __, child) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.05, 0),
              end: Offset.zero,
            ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
            child: child,
          ),
        );
      },
    );
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FF),
      body: SafeArea(
        top: false,
        // ── PERUBAHAN: footer sekarang pakai pola "sticky footer".
        // LayoutBuilder memberi tahu tinggi viewport yang tersedia, lalu
        // ConstrainedBox(minHeight: viewport) + Spacer memastikan footer
        // didorong ke bawah layar (tidak nempel langsung di bawah form)
        // saat konten lebih pendek dari layar. Kalau konten lebih panjang
        // (mis. keyboard muncul), halaman tetap bisa di-scroll normal.
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight,
                  maxWidth: size.width,
                ),
                child: IntrinsicHeight(
                  child: Column(
                    mainAxisSize: MainAxisSize.max,
                    children: [
                      _buildIllustrationHeader(context, size),
                      FadeTransition(
                        opacity: _fadeAnim,
                        child: SlideTransition(
                          position: _slideAnim,
                          child: _buildFormSection(context),
                        ),
                      ),
                      const Spacer(),
                      _buildFooter(context),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildIllustrationHeader(BuildContext context, Size size) {
    final aspectRatio = size.height / size.width;
    // Header dikecilkan sedikit (dari 0.40/0.46 -> 0.34/0.40) supaya
    // keseluruhan susunan konten naik dan terlihat lebih rapi/ringkas.
    final headerFactor = aspectRatio > 2.05 ? 0.34 : 0.40;
    final headerHeight = size.height * headerFactor;

    return SizedBox(
      height: headerHeight,
      width: double.infinity,
      child: Stack(
        children: [
          // Background gradient
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [kPrimary, kPrimaryMid, Color(0xFF4776E6)],
              ),
            ),
          ),

          // Lingkaran dekoratif
          Positioned(
            top: -40, right: -40,
            child: Container(
              width: 180, height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.07),
              ),
            ),
          ),
          Positioned(
            bottom: 60, left: -20,
            child: Container(
              width: 100, height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.06),
              ),
            ),
          ),

          // Dot grid
          Positioned(top: 60, left: 30, child: _dotGrid()),

          // Konten header
          Positioned.fill(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(height: _sp(context, 2)),
                // ── LOGO SEKOLAH (diperbesar) ──
                Container(
                  width: _sp(context, 150),
                  height: _sp(context, 150),
                  padding: EdgeInsets.all(_sp(context, 2)),
                  child: Image.asset(
                    'assets/images/smkmutu1.png',
                    fit: BoxFit.contain,
                  ),
                ),
                // ── END LOGO SEKOLAH ──
                SizedBox(height: _sp(context, 2)),
                // ── PERUBAHAN: blok teks nama sekolah + tagline dinaikkan
                // sedikit ke atas dengan Transform.translate. Ubah angka di
                // -_sp(context, 10) untuk mengatur jarak naiknya (makin
                // besar angkanya, makin naik posisinya). ──
                Transform.translate(
                  offset: Offset(0, -_sp(context, 10)),
                  child: Column(
                    children: [
                      Text(
                        'SMK',
                        style: _serifBody(
                          context,
                          size: 12,
                          weight: FontWeight.w400,
                          color: Colors.white70,
                          letterSpacing: 8,
                        ),
                      ),
                      SizedBox(height: _sp(context, 2)),
                      Text(
                        'MUHAMMADIYAH 1',
                        textAlign: TextAlign.center,
                        style: _serifDisplay(
                          context,
                          size: 22,
                          weight: FontWeight.w800,
                          color: kAccentGold,
                          letterSpacing: 1.0,
                          height: 1.1,
                        ),
                      ),
                      Text(
                        'PADANG',
                        style: _serifDisplay(
                          context,
                          size: 17,
                          weight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: 6,
                        ),
                      ),
                      SizedBox(height: _sp(context, 6)),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(height: 1, width: 24, color: Colors.white24),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: _sp(context, 8)),
                            child: Text(
                              'MEDIA PEMBELAJARAN DIGITAL',
                              style: _sansLabel(
                                context,
                                size: 8,
                                weight: FontWeight.w600,
                                color: Colors.white54,
                                letterSpacing: 1.4,
                              ),
                            ),
                          ),
                          Container(height: 1, width: 24, color: Colors.white24),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(height: _sp(context, 4)),
              ],
            ),
          ),

          // Wave clipper (dikecilkan agar tidak menutupi teks header)
          Positioned(
            bottom: 0, left: 0, right: 0,
            child: CustomPaint(
              size: Size(size.width, 44),
              painter: _WavePainter(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dotGrid() {
    return SizedBox(
      width: 60, height: 60,
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 16,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          mainAxisSpacing: 6,
          crossAxisSpacing: 6,
        ),
        itemBuilder: (_, __) => Container(
          width: 3, height: 3,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white24,
          ),
        ),
      ),
    );
  }

  Widget _buildFormSection(BuildContext context) {
    return Container(
      color: const Color(0xFFF4F7FF),
      padding: EdgeInsets.fromLTRB(
        _sp(context, 26), _sp(context, 4), _sp(context, 26), _sp(context, 14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Selamat Datang',
            style: _serifDisplay(
              context,
              size: 25,
              weight: FontWeight.w800,
              color: kPrimary,
              height: 1.2,
            ),
          ),
          SizedBox(height: _sp(context, 4)),
          Text(
            'Masuk untuk mengakses materi belajar kamu',
            style: _serifBody(
              context,
              size: 13.5,
              color: Colors.grey.shade500,
            ),
          ),
          SizedBox(height: _sp(context, 18)),

          // Role selector
          _buildRoleSelector(context),

          SizedBox(height: _sp(context, 16)),

          _buildField(
            context: context,
            controller: _emailController,
            label: 'Email Address',
            icon: Icons.alternate_email_rounded,
            hint: 'Email',
          ),
          SizedBox(height: _sp(context, 14)),

          _buildField(
            context: context,
            controller: _passwordController,
            label: 'Password',
            icon: Icons.lock_outline_rounded,
            hint: '••••••••',
            isPassword: true,
          ),

          SizedBox(height: _sp(context, 22)),

          _isLoading
              ? const Center(child: CircularProgressIndicator(color: kPrimary))
              : _buildLoginButton(context),

          // ── TOMBOL LOGIN SIDIK JARI (muncul kalau sudah pernah diaktifkan) ──
          if (_biometricSupported && _biometricEnabled && !_isLoading) ...[
            SizedBox(height: _sp(context, 12)),
            _buildBiometricButton(context),
          ],

          SizedBox(height: _sp(context, 18)),

          Row(
            children: [
              Expanded(child: Divider(color: Colors.grey.shade300)),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: _sp(context, 12)),
                child: Text(
                  'atau',
                  style: _serifBody(context, size: 13, color: Colors.grey.shade400),
                ),
              ),
              Expanded(child: Divider(color: Colors.grey.shade300)),
            ],
          ),

          SizedBox(height: _sp(context, 14)),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Belum punya akun?',
                style: _serifBody(context, size: 13.5, color: Colors.grey.shade600),
              ),
              SizedBox(width: _sp(context, 4)),
              GestureDetector(
                onTap: () => Navigator.push(
                    context, _buildPageRoute(const SignUpPage())),
                child: Text(
                  'Daftar Disini',
                  style: _serifBody(
                    context,
                    size: 13.5,
                    weight: FontWeight.w700,
                    color: kPrimary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── ROLE SELECTOR ──────────────────────────────────────────────────────────
  Widget _buildRoleSelector(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Masuk Sebagai',
          style: _sansLabel(context, size: 13, weight: FontWeight.w700),
        ),
        SizedBox(height: _sp(context, 8)),
        Container(
          height: _sp(context, 58),
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: const Color(0xFFEAF0FB),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Stack(
            children: [
              // Sliding indicator
              AnimatedAlign(
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOutCubic,
                alignment: _selectedRole == 'siswa'
                    ? Alignment.centerLeft
                    : Alignment.centerRight,
                child: FractionallySizedBox(
                  widthFactor: 0.5,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      gradient: const LinearGradient(
                        colors: [Color(0xFF1E3C72), Color(0xFF4776E6)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: kPrimary.withOpacity(0.28),
                          blurRadius: 14,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              // Tab buttons
              Positioned.fill(
                child: Row(
                  children: [
                    Expanded(child: _roleTab(context, 'siswa', 'Siswa', Icons.school_rounded)),
                    Expanded(child: _roleTab(context, 'guru', 'Guru', Icons.person_rounded)),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: _sp(context, 6)),
        // Deskripsi dinamis di bawah toggle
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: child,
          ),
          child: SizedBox(
            key: ValueKey(_selectedRole),
            width: double.infinity,
            child: Text(
              _selectedRole == 'siswa'
                  ? 'Masuk sebagai pelajar untuk mengakses materi'
                  : 'Masuk sebagai pengajar untuk mengelola kelas',
              style: _serifBody(context, size: 12, color: Colors.grey.shade500),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ],
    );
  }

  Widget _roleTab(BuildContext context, String value, String label, IconData icon) {
    final bool selected = _selectedRole == value;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (_selectedRole != value) {
          setState(() => _selectedRole = value);
        }
      },
      child: Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedScale(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutBack,
              scale: selected ? 1.1 : 1.0,
              child: Icon(
                icon,
                size: _sp(context, 20),
                color: selected ? Colors.white : Colors.grey.shade400,
              ),
            ),
            SizedBox(width: _sp(context, 7)),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 220),
              style: _sansLabel(
                context,
                size: 14,
                weight: FontWeight.w700,
                color: selected ? Colors.white : Colors.grey.shade400,
              ),
              child: Text(label),
            ),
          ],
        ),
      ),
    );
  }
  // ── END ROLE SELECTOR ──────────────────────────────────────────────────────

  Widget _buildLoginButton(BuildContext context) {
    return GestureDetector(
      onTap: _login,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        height: _sp(context, 56),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: const LinearGradient(
            colors: [kPrimary, Color(0xFF4776E6)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          boxShadow: [
            BoxShadow(
              color: kPrimary.withOpacity(0.35),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'MASUK SEKARANG',
                style: _sansLabel(
                  context,
                  size: 15,
                  weight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: 1.1,
                ),
              ),
              SizedBox(width: _sp(context, 10)),
              Icon(Icons.arrow_forward_rounded, color: Colors.white, size: _sp(context, 20)),
            ],
          ),
        ),
      ),
    );
  }

  // ── TOMBOL LOGIN SIDIK JARI ──────────────────────────────────────────────
  Widget _buildBiometricButton(BuildContext context) {
    return GestureDetector(
      onTap: _isBiometricChecking ? null : _loginWithBiometric,
      child: Container(
        width: double.infinity,
        height: _sp(context, 56),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: Colors.white,
          border: Border.all(color: kPrimary.withOpacity(0.4), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: kPrimary.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Center(
          child: _isBiometricChecking
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2.4, color: kPrimary),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.fingerprint_rounded, color: kPrimary, size: _sp(context, 24)),
                    SizedBox(width: _sp(context, 10)),
                    Text(
                      'MASUK DENGAN SIDIK JARI',
                      style: _sansLabel(
                        context,
                        size: 14,
                        weight: FontWeight.w800,
                        color: kPrimary,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
  // ── END TOMBOL LOGIN SIDIK JARI ──────────────────────────────────────────

  Widget _buildField({
    required BuildContext context,
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required String hint,
    bool isPassword = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: _sansLabel(context, size: 13, weight: FontWeight.w700),
        ),
        SizedBox(height: _sp(context, 8)),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: TextField(
            controller: controller,
            obscureText: isPassword ? _obscureText : false,
            style: _serifBody(context, size: 14.5, color: const Color(0xFF2D3748)),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: _serifBody(context, size: 14, color: Colors.grey.shade400),
              prefixIcon: Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Icon(icon, color: kPrimary, size: _sp(context, 21)),
              ),
              suffixIcon: isPassword
                  ? IconButton(
                      icon: Icon(
                        _obscureText
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: Colors.grey.shade400,
                        size: _sp(context, 21),
                      ),
                      onPressed: () =>
                          setState(() => _obscureText = !_obscureText),
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: Colors.grey.shade100),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: kPrimary, width: 1.8),
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: EdgeInsets.symmetric(vertical: _sp(context, 17)),
            ),
          ),
        ),
      ],
    );
  }

  // ── FOOTER: LOGO + "PENDIDIKAN INFORMATIKA UPGRISBA" ──────────────────────
  // FIX: versi flat sesuai referensi — tanpa card putih, border, shadow,
  // divider, maupun baris copyright. Hanya logo + teks dalam satu baris,
  // langsung di atas background halaman.
  Widget _buildFooter(BuildContext context) {
    return Container(
      width: double.infinity,
      color: const Color(0xFFF4F7FF),
      padding: EdgeInsets.fromLTRB(
        _sp(context, 26), _sp(context, 18), _sp(context, 26), _sp(context, 28),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Logo UPGRISBA — ditampilkan polos tanpa kotak/background,
          // biar bentuk perisai/pentagon aslinya terlihat seperti referensi.
          SizedBox(
            width: _sp(context, 34),
            height: _sp(context, 34),
            child: Image.asset(
              'assets/images/pgri.jpg',
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => Icon(
                Icons.school_outlined,
                color: kPrimary.withOpacity(0.7),
                size: _sp(context, 22),
              ),
            ),
          ),
          SizedBox(width: _sp(context, 10)),
          Flexible(
            child: Text(
              'Pendidikan Informatika • UPGRISBA',
              textAlign: TextAlign.center,
              style: _serifBody(
                context,
                size: 13.5,
                weight: FontWeight.w600,
                color: Colors.grey.shade500,
              ),
            ),
          ),
        ],
      ),
    );
  }
  // ── END FOOTER ──────────────────────────────────────────────────────────────
}

class _WavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFFF4F7FF);
    final path = Path()
      ..moveTo(0, size.height * 0.5)
      ..quadraticBezierTo(
        size.width * 0.25, 0,
        size.width * 0.5, size.height * 0.4,
      )
      ..quadraticBezierTo(
        size.width * 0.75, size.height * 0.8,
        size.width, size.height * 0.3,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}