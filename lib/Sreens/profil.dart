import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

class Profil extends StatefulWidget {
  const Profil({super.key});

  @override
  State<Profil> createState() => _ProfilState();
}

class _ProfilState extends State<Profil> with TickerProviderStateMixin {
  // ─── DATA ────────────────────────────────────────────────────
  String namaMahasiswa   = "Risky Kumala Rabanny";
  String statusMahasiswa = "Mahasiswa Aktif";
  String nomorHP         = "089503948537";
  String email           = "riskykumalaa@gmail.com";
  String namaUniversitas = "Universitas PGRI Sumatera Barat";
  String prodiMahasiswa  = "Program Studi Informatika";
  String jurusanMahasiswa = "Pendidikan Informatika";
  String pathFotoProfil  = 'assets/kiy.jpeg';
  String pathLogoInstitusi = 'assets/images/pgri.jpg';

  final List<Map<String, String>> dosenList = [
    {
      'nama' : 'Heri Mulyono, S.Kom., M.Pd.',
      'peran': 'Dosen Pembimbing I',
      'foto' : 'assets/pakheri.jpeg',
      'inisial': 'HM',
    },
    {
      'nama' : 'Herisvan Hendra, M.Pd.T.',
      'peran': 'Dosen Pembimbing II',
      'foto' : 'assets/pakherisvan.jpeg',
      'inisial': 'HH',
    },
  ];

  bool isDataExist = true;

  // ─── WARNA ───────────────────────────────────────────────────
  static const Color kNavy       = Color(0xFF1A2980);
  static const Color kTeal       = Color(0xFF26D0CE);
  static const Color kNavyLight  = Color(0xFF2A3F9F);
  static const Color kBgPage     = Color(0xFFF0F4F8);
  static const Color kBgCard     = Colors.white;
  static const Color kTextPri    = Color(0xFF0D1B4B);
  static const Color kTextSec    = Color(0xFF6B7A99);
  static const Color kDivider    = Color(0xFFE8EDF5);

  // ─── ANIMASI ─────────────────────────────────────────────────
  late final AnimationController _heroCtrl;
  late final AnimationController _cardsCtrl;
  late final Animation<double>   _heroFade;
  late final Animation<Offset>   _heroSlide;
  late final Animation<double>   _cardsFade;
  late final Animation<Offset>   _cardsSlide;

  @override
  void initState() {
    super.initState();

    _heroCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));
    _cardsCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));

    _heroFade  = CurvedAnimation(parent: _heroCtrl,  curve: Curves.easeOut);
    _heroSlide = Tween<Offset>(begin: const Offset(0, -0.06), end: Offset.zero)
        .animate(CurvedAnimation(parent: _heroCtrl, curve: Curves.easeOut));

    _cardsFade  = CurvedAnimation(parent: _cardsCtrl, curve: Curves.easeOut);
    _cardsSlide = Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero)
        .animate(CurvedAnimation(parent: _cardsCtrl, curve: Curves.easeOut));

    _heroCtrl.forward();
    Future.delayed(const Duration(milliseconds: 250),
        () => _cardsCtrl.forward());
  }

  @override
  void dispose() {
    _heroCtrl.dispose();
    _cardsCtrl.dispose();
    super.dispose();
  }

  // ─── EDIT DIALOG ─────────────────────────────────────────────
  void _showEditDialog() {
    final nameCtrl    = TextEditingController(text: namaMahasiswa);
    final phoneCtrl   = TextEditingController(text: nomorHP);
    final emailCtrl   = TextEditingController(text: email);
    final jurusanCtrl = TextEditingController(text: jurusanMahasiswa);
    final prodiCtrl   = TextEditingController(text: prodiMahasiswa);

    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 36, height: 36,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                          colors: [kNavy, kTeal]),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.edit_rounded,
                        color: Colors.white, size: 18),
                  ),
                  const SizedBox(width: 12),
                  Text("Edit Profil",
                      style: GoogleFonts.dmSans(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: kTextPri)),
                ],
              ),
              const SizedBox(height: 20),
              _dialogField(nameCtrl,  "Nama Lengkap",  Icons.person_rounded),
              const SizedBox(height: 12),
              _dialogField(phoneCtrl, "No. WhatsApp",  Icons.phone_rounded),
              const SizedBox(height: 12),
              _dialogField(emailCtrl, "Email",         Icons.email_rounded),
              const SizedBox(height: 12),
              _dialogField(jurusanCtrl, "Jurusan",     Icons.menu_book_rounded),
              const SizedBox(height: 12),
              _dialogField(prodiCtrl, "Program Studi", Icons.school_rounded),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        side: const BorderSide(color: kDivider),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      child: Text("Batal",
                          style: GoogleFonts.dmSans(
                              color: kTextSec, fontWeight: FontWeight.w600)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                            colors: [kNavy, kNavyLight]),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() {
                            namaMahasiswa   = nameCtrl.text;
                            nomorHP         = phoneCtrl.text;
                            email           = emailCtrl.text;
                            jurusanMahasiswa = jurusanCtrl.text;
                            prodiMahasiswa  = prodiCtrl.text;
                          });
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                        child: Text("Simpan",
                            style: GoogleFonts.dmSans(
                                color: Colors.white,
                                fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dialogField(
      TextEditingController ctrl, String label, IconData icon) {
    return TextField(
      controller: ctrl,
      style: GoogleFonts.dmSans(fontSize: 14, color: kTextPri),
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: kNavy, size: 20),
        labelText: label,
        labelStyle: GoogleFonts.dmSans(color: kTextSec, fontSize: 13),
        filled: true,
        fillColor: kBgPage,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: kNavy, width: 1.5)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      ),
    );
  }

  // ─── BUILD ───────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ));

    return Scaffold(
      backgroundColor: kBgPage,
      body: isDataExist ? _buildMainContent() : _buildEmptyState(),
    );
  }

  Widget _buildMainContent() {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        _buildSliverAppBar(),
        SliverToBoxAdapter(
          child: SlideTransition(
            position: _cardsSlide,
            child: FadeTransition(
              opacity: _cardsFade,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  16,
                  20,
                  16,
                  // Beri ruang ekstra di bawah supaya konten terakhir
                  // (kartu dosen ke-2, dst) tidak ketutupan bottom
                  // navigation bar yang mengambang di atas halaman ini.
                  // Nilai dinaikkan dari 100 -> 140 agar ada ruang
                  // aman ekstra. Jika masih ada bagian yang ketutupan
                  // di HP kamu, naikkan lagi angka ini (mis. 160, 180)
                  // sampai kartu dosen kedua terlihat penuh.
                  140 + MediaQuery.of(context).padding.bottom,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildContactCard(),
                    const SizedBox(height: 14),
                    _buildInstitusiCard(),
                    const SizedBox(height: 14),
                    _buildDosenSection(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ─── SLIVER APP BAR (Hero) ────────────────────────────────────
  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 300,
      pinned: true,
      backgroundColor: kNavy,
      elevation: 0,
      automaticallyImplyLeading: false,
      actions: [
        IconButton(
          icon: const Icon(Icons.more_vert_rounded, color: Colors.white),
          onPressed: () {},
        ),
      ],
      title: Text(
        "Profil Pengembang",
        style: GoogleFonts.dmSans(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 16),
      ),
      flexibleSpace: FlexibleSpaceBar(
        collapseMode: CollapseMode.parallax,
        background: FadeTransition(
          opacity: _heroFade,
          child: SlideTransition(
            position: _heroSlide,
            child: _buildHeroSection(),
          ),
        ),
      ),
    );
  }

  Widget _buildHeroSection() {
    return Stack(
      children: [
        // ── Cover Banner ──────────────────────────────────────
        Container(
          width: double.infinity,
          height: 210,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [kNavy, Color(0xFF1E4DB7), kTeal],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Stack(
            children: [
              // Decorative circles
              Positioned(
                top: -30, right: -20,
                child: Container(
                  width: 140, height: 140,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.05),
                  ),
                ),
              ),
              Positioned(
                bottom: 10, left: 20,
                child: Container(
                  width: 80, height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.04),
                  ),
                ),
              ),
              // Pattern dots
              Positioned(
                top: 24, left: 24,
                child: _dotGrid(),
              ),
              // Top bar spacing placeholder
              Positioned(
                top: 16, right: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: Colors.white.withOpacity(0.3), width: 1),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6, height: 6,
                        decoration: const BoxDecoration(
                          color: Color(0xFF4ADE80),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        "Aktif",
                        style: GoogleFonts.dmSans(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        // ── Avatar centered ───────────────────────────────────
        Positioned(
          top: 108,
          left: 0, right: 0,
          child: Center(
            child: Stack(
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: kBgPage,
                    boxShadow: [
                      BoxShadow(
                        color: kNavy.withOpacity(0.2),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: CircleAvatar(
                    radius: 52,
                    backgroundImage: AssetImage(pathFotoProfil),
                    backgroundColor: kDivider,
                  ),
                ),
                // Edit badge
                Positioned(
                  bottom: 4, right: 4,
                  child: GestureDetector(
                    onTap: _showEditDialog,
                    child: Container(
                      width: 28, height: 28,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                            colors: [kNavy, kTeal]),
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: kBgPage, width: 2),
                      ),
                      child: const Icon(Icons.edit_rounded,
                          color: Colors.white, size: 13),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // ── Name & Badge ──────────────────────────────────────
        Positioned(
          top: 220, left: 0, right: 0,
          child: Column(
            children: [
              Text(
                namaMahasiswa,
                textAlign: TextAlign.center,
                style: GoogleFonts.dmSans(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.2,
                ),
              ),
              const SizedBox(height: 4),
              _heroBadge(statusMahasiswa),
            ],
          ),
        ),
      ],
    );
  }

  Widget _heroBadge(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.18),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.3)),
      ),
      child: Text(
        label,
        style: GoogleFonts.dmSans(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5),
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
            crossAxisSpacing: 6),
        itemBuilder: (_, __) => Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withOpacity(0.15),
          ),
        ),
      ),
    );
  }

  // ─── CONTACT CARD ─────────────────────────────────────────────
  Widget _buildContactCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader("Informasi Kontak", Icons.contact_page_rounded),
          const SizedBox(height: 14),
          _contactRow(Icons.phone_android_rounded, "No. WhatsApp", nomorHP),
          _divider(),
          _contactRow(Icons.alternate_email_rounded, "Email", email),
          _divider(),
          _contactRow(Icons.menu_book_rounded, "Jurusan", jurusanMahasiswa),
        ],
      ),
    );
  }

  Widget _contactRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 38, height: 38,
            decoration: BoxDecoration(
              color: kNavy.withOpacity(0.07),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: kNavy, size: 18),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: GoogleFonts.dmSans(
                        fontSize: 11,
                        color: kTextSec,
                        fontWeight: FontWeight.w500)),
                const SizedBox(height: 2),
                Text(value,
                    style: GoogleFonts.dmSans(
                        fontSize: 14,
                        color: kTextPri,
                        fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── INSTITUSI CARD ───────────────────────────────────────────
  Widget _buildInstitusiCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader("Institusi Pendidikan", Icons.account_balance_rounded),
          const SizedBox(height: 14),
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.asset(
                  pathLogoInstitusi,
                  width: 50,
                  height: 50,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      namaUniversitas,
                      style: GoogleFonts.dmSans(
                          fontSize: 14,
                          color: kTextPri,
                          fontWeight: FontWeight.w700,
                          height: 1.3),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          width: 6, height: 6,
                          decoration: const BoxDecoration(
                              color: kTeal, shape: BoxShape.circle),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            prodiMahasiswa,
                            style: GoogleFonts.dmSans(
                                fontSize: 12,
                                color: kTextSec,
                                fontWeight: FontWeight.w500),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ─── DOSEN SECTION ────────────────────────────────────────────
  Widget _buildDosenSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 2, bottom: 12),
          child: Row(
            children: [
              Container(
                width: 3.5, height: 16,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      colors: [kNavy, kTeal],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                "DOSEN PEMBIMBING",
                style: GoogleFonts.dmSans(
                    fontSize: 11,
                    color: kTextSec,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2),
              ),
            ],
          ),
        ),
        ...dosenList.asMap().entries.map((e) {
          final idx   = e.key;
          final dosen = e.value;
          return Padding(
            padding: EdgeInsets.only(bottom: idx < dosenList.length - 1 ? 10 : 0),
            child: _buildDosenCard(dosen),
          );
        }),
      ],
    );
  }

  Widget _buildDosenCard(Map<String, String> dosen) {
    return _card(
      child: Row(
        children: [
          Stack(
            children: [
              Container(
                padding: const EdgeInsets.all(2.5),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                      colors: [kNavy, kTeal],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight),
                ),
                child: CircleAvatar(
                  radius: 28,
                  backgroundImage: AssetImage(dosen['foto']!),
                  backgroundColor: kDivider,
                ),
              ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 9, vertical: 3),
                  decoration: BoxDecoration(
                    color: kNavy.withOpacity(0.07),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    dosen['peran']!,
                    style: GoogleFonts.dmSans(
                        fontSize: 10,
                        color: kNavy,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.3),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  dosen['nama']!,
                  style: GoogleFonts.dmSans(
                      fontSize: 13.5,
                      color: kTextPri,
                      fontWeight: FontWeight.w700,
                      height: 1.35),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── EMPTY STATE ─────────────────────────────────────────────
  Widget _buildEmptyState() {
    return Scaffold(
      backgroundColor: kBgPage,
      appBar: AppBar(
        backgroundColor: kNavy,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text("Profil Pengembang",
            style: GoogleFonts.dmSans(
                color: Colors.white,
                fontWeight: FontWeight.w700)),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 90, height: 90,
              decoration: BoxDecoration(
                color: kNavy.withOpacity(0.06),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.person_off_rounded,
                  size: 42, color: kNavy.withOpacity(0.3)),
            ),
            const SizedBox(height: 20),
            Text("Profil Tidak Ditampilkan",
                style: GoogleFonts.dmSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: kTextPri)),
            const SizedBox(height: 6),
            Text("Data profil sedang disembunyikan.",
                style: GoogleFonts.dmSans(
                    fontSize: 13, color: kTextSec)),
            const SizedBox(height: 28),
            GestureDetector(
              onTap: () => setState(() => isDataExist = true),
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 28, vertical: 13),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      colors: [kNavy, kNavyLight]),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: kNavy.withOpacity(0.25),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Text("Tampilkan Kembali",
                    style: GoogleFonts.dmSans(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 14)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── HELPERS ─────────────────────────────────────────────────
  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: kBgCard,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.055),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _cardHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: kNavy, size: 16),
        const SizedBox(width: 8),
        Text(
          title.toUpperCase(),
          style: GoogleFonts.dmSans(
              fontSize: 10.5,
              color: kNavy,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1),
        ),
      ],
    );
  }

  Widget _divider() {
    return const Divider(color: kDivider, height: 1, thickness: 1);
  }
}