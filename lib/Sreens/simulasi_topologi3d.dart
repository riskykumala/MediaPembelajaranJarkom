import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ─────────────────────────────────────────────
//  SIMULASI TOPOLOGI JARINGAN 3D
//  - Pilih jenis topologi: Star, Bus, Ring, Mesh, Tree, Hybrid
//  - Geser layar untuk memutar tampilan 3D
//  - Ada animasi paket data mengalir di kabel
//  - Panel edukasi: kelebihan & kekurangan tiap topologi
//  - Header disamakan dengan halaman "Petunjuk" + animasi
//    mini-jaringan (node & paket data) di latar header
//  - Tiap perangkat memiliki alamat IP & info protokol
//    jaringan yang dipakai pada topologi tersebut
//  - Mode "Susun Sendiri" — pengguna bisa menambahkan,
//    menggeser, menyambungkan, dan menghapus perangkat untuk
//    membangun topologi jaringannya sendiri.
//  - Dialog instruksi/petunjuk penggunaan.
//
//  BARU (revisi ini):
//  - Simulasi pengiriman paket interaktif: pilih perangkat
//    sumber & tujuan pada viewport 3D, lalu lihat animasi
//    paket data mengikuti jalur nyata (hasil pencarian jalur
//    di graf topologi) menuju tujuan, lengkap status
//    berhasil/gagal terkirim.
//  - Deteksi & validasi topologi pada mode "Susun Sendiri":
//    menganalisis graf yang disusun pengguna dan menebak jenis
//    topologi apa yang paling mendekati (Star/Bus/Ring/Mesh/
//    Tree/Hybrid) beserta penjelasan singkat.
//  - Undo/Redo pada mode "Susun Sendiri" untuk menambah,
//    menghapus, menyambungkan, dan menggeser perangkat.
//  - Simpan & muat rancangan topologi buatan pengguna
//    (persisten via SharedPreferences, beberapa slot bernama).
//  - Efek haptic + system sound saat paket berhasil sampai
//    di tujuan, dan pola haptic berbeda saat pengiriman gagal
//    (mis. topologi belum tersambung).
//  - Efek haptic/suara edukatif yang diperkaya: getaran ringan
//    tiap kali paket berpindah hop selama transit, pola dua
//    ketukan saat tiba (dengan info jumlah hop), dan pola tiga
//    ketukan yang makin kuat saat gagal (dengan info sejauh
//    mana paket sebenarnya bisa menjangkau sebelum mentok).
//
//  PERBAIKAN BUILD (revisi ini):
//  - Menghilangkan penggunaan IconData(...) non-const yang
//    menyebabkan Flutter gagal melakukan tree-shaking icon font
//    saat build release ("Avoid non-constant invocations of
//    IconData"). Sekarang setiap ikon disimpan/dimuat sebagai
//    nama string (mis. "computer", "dns") dan dipetakan kembali
//    ke konstanta Icons.xxx melalui _iconFromName().
// ─────────────────────────────────────────────

// ─────────────────────────────────────────────
//  PALET WARNA
// ─────────────────────────────────────────────
class _TC {
  static const bg = Color(0xFFE8EDF5);
  static const headerTop = Color(0xFF0F2460);
  static const headerMid = Color(0xFF1A3A8F);
  static const headerBot = Color(0xFF2356C8);
  static const accent = Color(0xFF2356C8);
  static const accentGlow = Color(0xFF6B9EFF);
  static const textDark = Color(0xFF1A237E);
  static const textMid = Color(0xFF455A8A);
  static const shadow = Color(0xFFC8D0E0);
  static const border = Color(0xFFDCE3F0);
  static const cable = Color(0xFF9CC1FF);
  static const cableDim = Color(0xFF6B85B8);
  static const packet = Color(0xFFFFD54F);
  static const devicePc = Color(0xFF2356C8);
  static const deviceServer = Color(0xFF00897B);
  static const deviceSwitch = Color(0xFF6A1B9A);
  static const deviceHub = Color(0xFFEF6C00);
  static const success = Color(0xFF2E7D32);
  static const danger = Color(0xFFC62828);
}

// ─────────────────────────────────────────────
//  MODEL DATA 3D SEDERHANA
// ─────────────────────────────────────────────
class Vector3 {
  final double x, y, z;
  const Vector3(this.x, this.y, this.z);
}

class NetworkNode {
  final Vector3 pos;
  final IconData icon;
  final String label;
  final Color color;
  final bool isVirtual; // titik sambungan kabel (bukan perangkat)
  final String ipAddress; // alamat IP perangkat (kosong untuk titik virtual)
  final String macAddress; // alamat MAC contoh
  final String deviceProtocol; // protokol utama perangkat ini
  const NetworkNode({
    required this.pos,
    this.icon = Icons.circle,
    this.label = '',
    this.color = Colors.blue,
    this.isVirtual = false,
    this.ipAddress = '',
    this.macAddress = '',
    this.deviceProtocol = '',
  });
}

class NetworkEdge {
  final int a, b;
  final bool isVirtual;
  const NetworkEdge(this.a, this.b, {this.isVirtual = false});
}

class _TopologyData {
  final List<NetworkNode> nodes;
  final List<NetworkEdge> edges;
  _TopologyData(this.nodes, this.edges);
}

// ─────────────────────────────────────────────
//  MODE TAMPILAN: Simulasi preset vs Susun Sendiri
// ─────────────────────────────────────────────
enum _ViewMode { simulate, builder }

/// Mode pemilihan node untuk simulasi pengiriman paket pada viewport 3D.
enum _PickMode { none, source, destination }

/// Konfigurasi satu jenis perangkat yang bisa ditambahkan
/// pengguna pada mode "Susun Sendiri".
class _DevicePreset {
  final String label;
  final IconData icon;
  final Color color;
  final String protocol;
  const _DevicePreset(this.label, this.icon, this.color, this.protocol);
}

const List<_DevicePreset> _devicePresets = [
  _DevicePreset('PC', Icons.computer_rounded, _TC.devicePc, 'TCP/IP'),
  _DevicePreset('Server', Icons.dns_rounded, _TC.deviceServer, 'TCP/IP Server'),
  _DevicePreset('Switch', Icons.router_rounded, _TC.deviceSwitch, 'Ethernet Switching'),
  _DevicePreset('Hub', Icons.hub_rounded, _TC.deviceHub, 'Ethernet Hub'),
];

// ─────────────────────────────────────────────
//  PEMETAAN IKON ↔ NAMA STRING (agar IconData tetap const
//  dan bisa di-tree-shake oleh Flutter saat build release)
// ─────────────────────────────────────────────
/// Mengubah sebuah IconData yang dipakai di aplikasi ini menjadi
/// nama string yang bisa disimpan (mis. ke SharedPreferences).
/// PENTING: hanya bandingkan dengan ikon-ikon const yang memang
/// dipakai di file ini (lihat _iconFromName di bawah).
String _iconNameFor(IconData icon) {
  if (icon == Icons.computer_rounded) return 'computer';
  if (icon == Icons.dns_rounded) return 'dns';
  if (icon == Icons.router_rounded) return 'router';
  if (icon == Icons.hub_rounded) return 'hub';
  if (icon == Icons.circle) return 'circle';
  return 'computer'; // fallback aman
}

/// Kebalikan dari _iconNameFor: mengubah nama string kembali menjadi
/// IconData konstan (Icons.xxx) sehingga Flutter tetap bisa melakukan
/// tree-shaking icon font pada build release.
IconData _iconFromName(String name) {
  switch (name) {
    case 'computer':
      return Icons.computer_rounded;
    case 'dns':
      return Icons.dns_rounded;
    case 'router':
      return Icons.router_rounded;
    case 'hub':
      return Icons.hub_rounded;
    case 'circle':
      return Icons.circle;
    default:
      return Icons.computer_rounded;
  }
}

// ─────────────────────────────────────────────
//  UTILITAS ALAMAT IP & MAC
// ─────────────────────────────────────────────
String _ipFor(int hostId, {String subnet = '192.168.1'}) {
  return '$subnet.${hostId + 1}';
}

String _macFor(int seed) {
  final rnd = math.Random(seed * 97 + 13);
  String byte() => rnd.nextInt(256).toRadixString(16).padLeft(2, '0').toUpperCase();
  return '${byte()}:${byte()}:${byte()}:${byte()}:${byte()}:${byte()}';
}

/// Memberi alamat IP & MAC otomatis ke seluruh node non-virtual
/// pada sebuah topologi, berurutan sesuai indeks node.
_TopologyData _assignAddresses(_TopologyData data, {String subnet = '192.168.1'}) {
  var hostCounter = 0;
  final newNodes = <NetworkNode>[];
  for (int i = 0; i < data.nodes.length; i++) {
    final n = data.nodes[i];
    if (n.isVirtual) {
      newNodes.add(n);
      continue;
    }
    final ip = _ipFor(hostCounter, subnet: subnet);
    final mac = _macFor(i);
    hostCounter++;
    newNodes.add(NetworkNode(
      pos: n.pos,
      icon: n.icon,
      label: n.label,
      color: n.color,
      isVirtual: n.isVirtual,
      ipAddress: ip,
      macAddress: mac,
      deviceProtocol: n.deviceProtocol,
    ));
  }
  return _TopologyData(newNodes, data.edges);
}

// ─────────────────────────────────────────────
//  PENCARIAN JALUR (BFS) UNTUK SIMULASI PAKET
// ─────────────────────────────────────────────
/// Mencari jalur terpendek (dalam jumlah lompatan) antara dua node
/// pada sebuah graf topologi (termasuk melewati titik virtual seperti
/// backbone Bus). Mengembalikan null jika kedua node tidak terhubung.
List<int>? _findPath(List<NetworkEdge> edges, int nodeCount, int from, int to) {
  if (from == to) return [from];
  final adj = List.generate(nodeCount, (_) => <int>[]);
  for (final e in edges) {
    if (e.a < nodeCount && e.b < nodeCount) {
      adj[e.a].add(e.b);
      adj[e.b].add(e.a);
    }
  }
  final visited = List<bool>.filled(nodeCount, false);
  final prev = List<int>.filled(nodeCount, -1);
  final queue = <int>[from];
  visited[from] = true;
  while (queue.isNotEmpty) {
    final cur = queue.removeAt(0);
    if (cur == to) break;
    for (final nb in adj[cur]) {
      if (!visited[nb]) {
        visited[nb] = true;
        prev[nb] = cur;
        queue.add(nb);
      }
    }
  }
  if (!visited[to]) return null;
  final path = <int>[to];
  int cur = to;
  while (cur != from) {
    cur = prev[cur];
    path.add(cur);
  }
  return path.reversed.toList();
}

// ─────────────────────────────────────────────
//  JENIS TOPOLOGI + INFO EDUKASI
// ─────────────────────────────────────────────
enum TopologyType { star, bus, ring, mesh, tree, hybrid }

extension TopologyInfo on TopologyType {
  String get title {
    switch (this) {
      case TopologyType.star:
        return 'Topologi Star';
      case TopologyType.bus:
        return 'Topologi Bus';
      case TopologyType.ring:
        return 'Topologi Ring';
      case TopologyType.mesh:
        return 'Topologi Mesh';
      case TopologyType.tree:
        return 'Topologi Tree';
      case TopologyType.hybrid:
        return 'Topologi Hybrid';
    }
  }

  IconData get icon {
    switch (this) {
      case TopologyType.star:
        return Icons.hub_rounded;
      case TopologyType.bus:
        return Icons.linear_scale_rounded;
      case TopologyType.ring:
        return Icons.donut_large_rounded;
      case TopologyType.mesh:
        return Icons.share_rounded;
      case TopologyType.tree:
        return Icons.account_tree_rounded;
      case TopologyType.hybrid:
        return Icons.device_hub_rounded;
    }
  }

  String get description {
    switch (this) {
      case TopologyType.star:
        return 'Semua perangkat terhubung ke satu titik pusat (switch/hub). '
            'Jika kabel salah satu klien putus, klien lain tetap bisa terhubung.';
      case TopologyType.bus:
        return 'Semua perangkat terhubung pada satu kabel utama (backbone) '
            'melalui konektor T. Sederhana, tapi rawan tabrakan data (collision).';
      case TopologyType.ring:
        return 'Setiap perangkat terhubung ke dua perangkat lain sehingga '
            'membentuk lingkaran tertutup. Data mengalir dari satu node ke node berikutnya.';
      case TopologyType.mesh:
        return 'Setiap perangkat terhubung langsung ke semua perangkat lain. '
            'Sangat andal, tetapi membutuhkan banyak kabel dan port.';
      case TopologyType.tree:
        return 'Gabungan beberapa topologi star yang disusun bertingkat membentuk '
            'struktur hierarki seperti pohon. Umum dipakai pada jaringan skala besar.';
      case TopologyType.hybrid:
        return 'Gabungan dua atau lebih jenis topologi berbeda (misalnya Star dan Ring) '
            'yang disatukan melalui satu hub pusat. Dipakai saat kebutuhan jaringan '
            'tidak bisa dipenuhi oleh satu jenis topologi saja, sehingga kelebihan '
            'masing-masing topologi bisa saling melengkapi.';
    }
  }

  List<String> get advantages {
    switch (this) {
      case TopologyType.star:
        return [
          'Mudah dipasang dan dikelola',
          'Kerusakan satu kabel tidak mengganggu klien lain',
          'Mudah mendeteksi letak masalah',
        ];
      case TopologyType.bus:
        return [
          'Hemat penggunaan kabel',
          'Instalasi sederhana',
          'Biaya pemasangan murah',
        ];
      case TopologyType.ring:
        return [
          'Performa stabil untuk beban yang merata',
          'Tidak membutuhkan server/hub pusat',
          'Instalasi tergolong mudah',
        ];
      case TopologyType.mesh:
        return [
          'Sangat andal karena banyak jalur alternatif',
          'Keamanan jalur data lebih tinggi',
          'Tidak mudah mengalami down total',
        ];
      case TopologyType.tree:
        return [
          'Mudah dikembangkan (scalable)',
          'Manajemen bisa dilakukan per cabang',
          'Cocok untuk jaringan besar/kampus',
        ];
      case TopologyType.hybrid:
        return [
          'Fleksibel karena bisa menggabungkan kelebihan tiap topologi',
          'Dapat disesuaikan dengan kebutuhan tiap bagian jaringan',
          'Skalabilitas tinggi untuk jaringan kompleks',
        ];
    }
  }

  List<String> get disadvantages {
    switch (this) {
      case TopologyType.star:
        return [
          'Sangat bergantung pada switch/hub pusat',
          'Membutuhkan lebih banyak kabel',
        ];
      case TopologyType.bus:
        return [
          'Sulit melacak sumber gangguan',
          'Jika kabel utama putus, seluruh jaringan lumpuh',
        ];
      case TopologyType.ring:
        return [
          'Satu node bermasalah bisa mengganggu seluruh jaringan',
          'Menambah perangkat baru cukup merepotkan',
        ];
      case TopologyType.mesh:
        return [
          'Membutuhkan sangat banyak kabel dan port',
          'Biaya instalasi mahal',
        ];
      case TopologyType.tree:
        return [
          'Jika switch pusat rusak, banyak cabang ikut terganggu',
          'Kebutuhan kabel cukup banyak',
        ];
      case TopologyType.hybrid:
        return [
          'Desain dan instalasi lebih rumit',
          'Biaya perangkat dan pengelolaan cenderung lebih mahal',
          'Membutuhkan teknisi dengan pemahaman lebih luas',
        ];
    }
  }

  /// Protokol jaringan yang umum dipakai pada topologi ini.
  String get primaryProtocol {
    switch (this) {
      case TopologyType.star:
        return 'Ethernet (IEEE 802.3) / TCP-IP';
      case TopologyType.bus:
        return 'Ethernet CSMA/CD (10BASE2)';
      case TopologyType.ring:
        return 'Token Ring (IEEE 802.5)';
      case TopologyType.mesh:
        return 'TCP/IP dengan Routing (OSPF)';
      case TopologyType.tree:
        return 'Ethernet Hierarki + TCP/IP';
      case TopologyType.hybrid:
        return 'Campuran: Ethernet, Token Passing, TCP/IP';
    }
  }

  /// Penjelasan singkat cara kerja protokol tersebut pada topologi ini.
  String get protocolDescription {
    switch (this) {
      case TopologyType.star:
        return 'Setiap paket data dikirim ke switch pusat menggunakan alamat IP '
            'tujuan, lalu switch meneruskannya (forwarding) ke port perangkat '
            'yang sesuai berdasarkan tabel alamat.';
      case TopologyType.bus:
        return 'Perangkat berbagi satu kabel yang sama. Sebelum mengirim, '
            'perangkat "mendengar" dulu (carrier sense) agar tidak bertabrakan '
            'dengan data lain di kabel yang sama (collision).';
      case TopologyType.ring:
        return 'Data (atau "token") diteruskan berputar dari satu node ke node '
            'berikutnya hingga sampai ke alamat IP tujuan yang dituju.';
      case TopologyType.mesh:
        return 'Karena banyak jalur, router memilih rute tercepat/teraman menuju '
            'alamat IP tujuan menggunakan protokol routing seperti OSPF.';
      case TopologyType.tree:
        return 'Paket data mengalir naik-turun hierarki switch berdasarkan '
            'alamat IP, mirip beberapa topologi Star yang bertingkat.';
      case TopologyType.hybrid:
        return 'Setiap cluster memakai protokolnya sendiri (mis. Ethernet pada '
            'cluster Star, Token Passing pada cluster Ring), lalu hub pusat '
            'menjembatani komunikasi antar-cluster via TCP/IP.';
    }
  }

  /// Subnet contoh yang dipakai untuk mensimulasikan alamat IP topologi ini.
  String get sampleSubnet {
    switch (this) {
      case TopologyType.star:
        return '192.168.1';
      case TopologyType.bus:
        return '192.168.2';
      case TopologyType.ring:
        return '192.168.3';
      case TopologyType.mesh:
        return '192.168.4';
      case TopologyType.tree:
        return '192.168.5';
      case TopologyType.hybrid:
        return '192.168.10';
    }
  }
}

// ─────────────────────────────────────────────
//  GENERATOR LAYOUT 3D TIAP TOPOLOGI
// ─────────────────────────────────────────────
_TopologyData _buildStar() {
  final nodes = <NetworkNode>[];
  final edges = <NetworkEdge>[];
  nodes.add(const NetworkNode(
    pos: Vector3(0, -70, 0),
    icon: Icons.router_rounded,
    label: 'Switch',
    color: _TC.deviceSwitch,
    deviceProtocol: 'Ethernet Switching',
  ));
  const clientCount = 6;
  for (int i = 0; i < clientCount; i++) {
    final angle = (2 * math.pi / clientCount) * i;
    final x = 140 * math.cos(angle);
    final z = 140 * math.sin(angle);
    nodes.add(NetworkNode(
      pos: Vector3(x, 50, z),
      icon: Icons.computer_rounded,
      label: 'PC ${i + 1}',
      color: _TC.devicePc,
      deviceProtocol: 'TCP/IP',
    ));
    edges.add(NetworkEdge(0, i + 1));
  }
  return _TopologyData(nodes, edges);
}

_TopologyData _buildBus() {
  final nodes = <NetworkNode>[];
  final edges = <NetworkEdge>[];
  const clientCount = 5;
  const spacing = 70.0;
  const start = -(spacing * (clientCount - 1)) / 2;

  // titik-titik backbone (kabel utama)
  for (int i = 0; i < clientCount; i++) {
    final z = start + spacing * i;
    nodes.add(NetworkNode(pos: Vector3(0, 0, z), isVirtual: true));
  }
  for (int i = 0; i < clientCount - 1; i++) {
    edges.add(NetworkEdge(i, i + 1, isVirtual: true));
  }
  // klien yang menempel ke backbone lewat konektor T
  for (int i = 0; i < clientCount; i++) {
    final z = start + spacing * i;
    final side = i.isEven ? -1.0 : 1.0;
    final idx = nodes.length;
    nodes.add(NetworkNode(
      pos: Vector3(side * 85.0, -60, z),
      icon: Icons.computer_rounded,
      label: 'PC ${i + 1}',
      color: _TC.devicePc,
      deviceProtocol: 'Ethernet CSMA/CD',
    ));
    edges.add(NetworkEdge(idx, i, isVirtual: true));
  }
  return _TopologyData(nodes, edges);
}

_TopologyData _buildRing() {
  final nodes = <NetworkNode>[];
  final edges = <NetworkEdge>[];
  const count = 6;
  for (int i = 0; i < count; i++) {
    final angle = (2 * math.pi / count) * i;
    final x = 130 * math.cos(angle);
    final z = 130 * math.sin(angle);
    final y = 20 * math.sin(angle * 2);
    nodes.add(NetworkNode(
      pos: Vector3(x, y, z),
      icon: i.isEven ? Icons.computer_rounded : Icons.dns_rounded,
      label: 'Node ${i + 1}',
      color: i.isEven ? _TC.devicePc : _TC.deviceServer,
      deviceProtocol: 'Token Ring',
    ));
  }
  for (int i = 0; i < count; i++) {
    edges.add(NetworkEdge(i, (i + 1) % count));
  }
  return _TopologyData(nodes, edges);
}

_TopologyData _buildMesh() {
  final nodes = <NetworkNode>[];
  final edges = <NetworkEdge>[];
  const count = 5;
  for (int i = 0; i < count; i++) {
    final angle = (2 * math.pi / count) * i;
    final x = 120 * math.cos(angle);
    final z = 120 * math.sin(angle);
    final y = -30 + 60 * (i / count);
    nodes.add(NetworkNode(
      pos: Vector3(x, y, z),
      icon: Icons.computer_rounded,
      label: 'Node ${i + 1}',
      color: _TC.devicePc,
      deviceProtocol: 'TCP/IP + OSPF',
    ));
  }
  for (int i = 0; i < count; i++) {
    for (int j = i + 1; j < count; j++) {
      edges.add(NetworkEdge(i, j));
    }
  }
  return _TopologyData(nodes, edges);
}

_TopologyData _buildTree() {
  final nodes = <NetworkNode>[];
  final edges = <NetworkEdge>[];
  nodes.add(const NetworkNode(
    pos: Vector3(0, -130, 0),
    icon: Icons.dns_rounded,
    label: 'Server Pusat',
    color: _TC.deviceServer,
    deviceProtocol: 'TCP/IP (Root)',
  ));
  final childX = [-110.0, 110.0];
  for (int c = 0; c < 2; c++) {
    final idx = nodes.length;
    nodes.add(NetworkNode(
      pos: Vector3(childX[c], -30, 0),
      icon: Icons.router_rounded,
      label: 'Switch ${c + 1}',
      color: _TC.deviceSwitch,
      deviceProtocol: 'Ethernet Switching',
    ));
    edges.add(NetworkEdge(0, idx));
    for (int k = 0; k < 3; k++) {
      final leafIdx = nodes.length;
      final x = childX[c] + (k - 1) * 55.0;
      final z = (k - 1) * 60.0;
      nodes.add(NetworkNode(
        pos: Vector3(x, 90, z),
        icon: Icons.computer_rounded,
        label: 'PC ${c * 3 + k + 1}',
        color: _TC.devicePc,
        deviceProtocol: 'TCP/IP',
      ));
      edges.add(NetworkEdge(idx, leafIdx));
    }
  }
  return _TopologyData(nodes, edges);
}

// Topologi Hybrid: gabungan Star (kiri) + Ring (kanan) + Mesh kecil (bawah),
// disatukan lewat satu hub pusat di tengah — menggambarkan bahwa hybrid
// adalah "campuran" dari beberapa jenis topologi berbeda.
_TopologyData _buildHybrid() {
  final nodes = <NetworkNode>[];
  final edges = <NetworkEdge>[];

  // Hub pusat penghubung seluruh cluster
  nodes.add(const NetworkNode(
    pos: Vector3(0, -150, 0),
    icon: Icons.dns_rounded,
    label: 'Hub Pusat',
    color: _TC.deviceServer,
    deviceProtocol: 'TCP/IP Backbone',
  ));
  const hubIdx = 0;

  // ── Cluster 1: Star (kiri) ──
  final switchIdx = nodes.length;
  nodes.add(const NetworkNode(
    pos: Vector3(-150, -30, -20),
    icon: Icons.router_rounded,
    label: 'Switch Star',
    color: _TC.deviceSwitch,
    deviceProtocol: 'Ethernet Switching',
  ));
  edges.add(NetworkEdge(hubIdx, switchIdx));

  const starClientCount = 3;
  for (int i = 0; i < starClientCount; i++) {
    final angle = (2 * math.pi / starClientCount) * i;
    final x = -150 + 65 * math.cos(angle);
    final z = -20 + 65 * math.sin(angle);
    final idx = nodes.length;
    nodes.add(NetworkNode(
      pos: Vector3(x, 70, z),
      icon: Icons.computer_rounded,
      label: 'PC ${i + 1}',
      color: _TC.devicePc,
      deviceProtocol: 'TCP/IP',
    ));
    edges.add(NetworkEdge(switchIdx, idx));
  }

  // ── Cluster 2: Ring (kanan) ──
  final ringStart = nodes.length;
  const ringCount = 4;
  for (int i = 0; i < ringCount; i++) {
    final angle = (2 * math.pi / ringCount) * i;
    final x = 150 + 60 * math.cos(angle);
    final z = -20 + 60 * math.sin(angle);
    final y = -30 * math.sin(angle * 2);
    final idx = nodes.length;
    nodes.add(NetworkNode(
      pos: Vector3(x, y, z),
      icon: i.isEven ? Icons.computer_rounded : Icons.dns_rounded,
      label: 'Ring ${i + 1}',
      color: i.isEven ? _TC.devicePc : _TC.deviceServer,
      deviceProtocol: 'Token Ring',
    ));
    if (i > 0) edges.add(NetworkEdge(ringStart + i - 1, idx));
  }
  edges.add(NetworkEdge(ringStart + ringCount - 1, ringStart));
  // sambungkan salah satu node ring ke hub pusat
  edges.add(NetworkEdge(hubIdx, ringStart));

  // ── Cluster 3: Mesh kecil (bawah) ──
  final meshStart = nodes.length;
  const meshCount = 3;
  for (int i = 0; i < meshCount; i++) {
    final angle = (2 * math.pi / meshCount) * i + math.pi / 2;
    final x = 60 * math.cos(angle);
    final z = 160 + 60 * math.sin(angle);
    final idx = nodes.length;
    nodes.add(NetworkNode(
      pos: Vector3(x, 40, z),
      icon: Icons.computer_rounded,
      label: 'Mesh ${i + 1}',
      color: _TC.devicePc,
      deviceProtocol: 'TCP/IP + OSPF',
    ));
    if (i > 0) {
      for (int j = 0; j < i; j++) {
        edges.add(NetworkEdge(meshStart + j, idx));
      }
    }
  }
  // sambungkan salah satu node mesh ke hub pusat
  edges.add(NetworkEdge(hubIdx, meshStart));

  return _TopologyData(nodes, edges);
}

_TopologyData _buildTopology(TopologyType type) {
  late _TopologyData raw;
  switch (type) {
    case TopologyType.star:
      raw = _buildStar();
      break;
    case TopologyType.bus:
      raw = _buildBus();
      break;
    case TopologyType.ring:
      raw = _buildRing();
      break;
    case TopologyType.mesh:
      raw = _buildMesh();
      break;
    case TopologyType.tree:
      raw = _buildTree();
      break;
    case TopologyType.hybrid:
      raw = _buildHybrid();
      break;
  }
  return _assignAddresses(raw, subnet: type.sampleSubnet);
}

// ─────────────────────────────────────────────
//  PROYEKSI 3D → 2D (perspektif sederhana)
// ─────────────────────────────────────────────
class _Proj {
  final Offset offset;
  final double scale;
  final double z;
  _Proj(this.offset, this.scale, this.z);
}

_Proj _project(Vector3 p, double rotY, double rotX, Size size) {
  final cosY = math.cos(rotY), sinY = math.sin(rotY);
  final x1 = p.x * cosY + p.z * sinY;
  final z1 = -p.x * sinY + p.z * cosY;

  final cosX = math.cos(rotX), sinX = math.sin(rotX);
  final y1 = p.y * cosX - z1 * sinX;
  final z2 = p.y * sinX + z1 * cosX;

  const cameraDist = 480.0;
  final scale = cameraDist / (cameraDist + z2);
  final screenX = size.width / 2 + x1 * scale;
  final screenY = size.height / 2 + y1 * scale;
  return _Proj(Offset(screenX, screenY), scale, z2);
}

// ─────────────────────────────────────────────
//  PAINTER: gambar kabel, node, dan paket data (viewport 3D)
// ─────────────────────────────────────────────
class _TopologyPainter extends CustomPainter {
  final List<NetworkNode> nodes;
  final List<NetworkEdge> edges;
  final double rotY;
  final double rotX;
  final double packetT;
  final bool showIp;
  final int? highlightedIndex;

  // ── Simulasi pengiriman paket interaktif ──
  final int? pickSrc;
  final int? pickDst;
  final List<int>? sendPath; // urutan indeks node dari sumber ke tujuan
  final double sendProgress; // 0..1 progres animasi di sepanjang sendPath
  final bool sendActive;
  final bool sendFailed;

  _TopologyPainter({
    required this.nodes,
    required this.edges,
    required this.rotY,
    required this.rotX,
    required this.packetT,
    this.showIp = false,
    this.highlightedIndex,
    this.pickSrc,
    this.pickDst,
    this.sendPath,
    this.sendProgress = 0,
    this.sendActive = false,
    this.sendFailed = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final projections = nodes.map((n) => _project(n.pos, rotY, rotX, size)).toList();

    // urutkan kabel dari yang paling jauh ke dekat (painter's algorithm)
    final edgeOrder = List<int>.generate(edges.length, (i) => i)
      ..sort((a, b) {
        final za = (projections[edges[a].a].z + projections[edges[a].b].z) / 2;
        final zb = (projections[edges[b].a].z + projections[edges[b].b].z) / 2;
        return zb.compareTo(za);
      });

    // pasangan (a,b) yang termasuk jalur pengiriman aktif, untuk disorot
    final Set<String> pathPairs = {};
    if (sendPath != null && sendPath!.length >= 2) {
      for (int i = 0; i < sendPath!.length - 1; i++) {
        final a = sendPath![i], b = sendPath![i + 1];
        pathPairs.add(a < b ? '$a-$b' : '$b-$a');
      }
    }

    for (final idx in edgeOrder) {
      final e = edges[idx];
      final pa = projections[e.a];
      final pb = projections[e.b];
      final depthAvg = (pa.z + pb.z) / 2;
      final alpha = (1 - (depthAvg + 250) / 500).clamp(0.35, 1.0);

      final key = e.a < e.b ? '${e.a}-${e.b}' : '${e.b}-${e.a}';
      final onPath = pathPairs.contains(key);

      final linePaint = Paint()
        ..color = onPath
            ? _TC.packet.withOpacity(alpha)
            : (e.isVirtual ? _TC.cableDim : _TC.cable).withOpacity(alpha)
        ..strokeWidth = (onPath ? 3.6 : (e.isVirtual ? 2.0 : 2.6))
        ..style = PaintingStyle.stroke;
      canvas.drawLine(pa.offset, pb.offset, linePaint);

      // paket data ambient yang mengalir di kabel
      final t = (packetT + idx * 0.13) % 1.0;
      final pos = Offset.lerp(pa.offset, pb.offset, t)!;
      final avgScale = (pa.scale + pb.scale) / 2;
      canvas.drawCircle(
        pos,
        6 * avgScale,
        Paint()..color = _TC.packet.withOpacity(0.25 * alpha),
      );
      canvas.drawCircle(
        pos,
        3.2 * avgScale,
        Paint()..color = _TC.packet.withOpacity(alpha),
      );
    }

    // ── paket khusus simulasi pengiriman, bergerak sepanjang sendPath ──
    if (sendActive && sendPath != null && sendPath!.length >= 2 && !sendFailed) {
      final hops = sendPath!.length - 1;
      final scaledT = (sendProgress * hops).clamp(0.0, hops.toDouble());
      final seg = scaledT.floor().clamp(0, hops - 1);
      final localT = scaledT - seg;
      final a = sendPath![seg];
      final b = sendPath![seg + 1];
      final pa = projections[a];
      final pb = projections[b];
      final pos = Offset.lerp(pa.offset, pb.offset, localT)!;
      final avgScale = (pa.scale + pb.scale) / 2;
      canvas.drawCircle(pos, 12 * avgScale, Paint()..color = _TC.success.withOpacity(0.25));
      canvas.drawCircle(pos, 6.5 * avgScale, Paint()..color = _TC.success);
      canvas.drawCircle(
        pos,
        6.5 * avgScale,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
    }

    // urutkan node dari yang paling jauh ke dekat
    final nodeOrder = List<int>.generate(nodes.length, (i) => i)
      ..sort((a, b) => projections[b].z.compareTo(projections[a].z));

    for (final idx in nodeOrder) {
      final n = nodes[idx];
      final p = projections[idx];

      if (n.isVirtual) {
        canvas.drawCircle(p.offset, 3.2 * p.scale, Paint()..color = _TC.cableDim);
        continue;
      }

      final isHighlighted = highlightedIndex == idx;
      final isPickSrc = pickSrc == idx;
      final isPickDst = pickDst == idx;
      final radius = (isHighlighted || isPickSrc || isPickDst ? 26.0 : 22.0) * p.scale;

      if (isHighlighted) {
        canvas.drawCircle(
          p.offset,
          radius + 6 * p.scale,
          Paint()
            ..color = _TC.accentGlow.withOpacity(0.5)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.4,
        );
      }
      if (isPickSrc) {
        canvas.drawCircle(
          p.offset,
          radius + 7 * p.scale,
          Paint()
            ..color = _TC.success.withOpacity(0.85)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.6,
        );
      }
      if (isPickDst) {
        canvas.drawCircle(
          p.offset,
          radius + 7 * p.scale,
          Paint()
            ..color = _TC.deviceHub.withOpacity(0.9)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.6,
        );
      }

      canvas.drawCircle(
        p.offset.translate(2, 3),
        radius,
        Paint()..color = Colors.black.withOpacity(0.18),
      );
      canvas.drawCircle(p.offset, radius, Paint()..color = n.color);
      canvas.drawCircle(
        p.offset,
        radius,
        Paint()
          ..color = Colors.white.withOpacity(0.35)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );

      final iconTp = TextPainter(
        text: TextSpan(
          text: String.fromCharCode(n.icon.codePoint),
          style: TextStyle(
            fontSize: radius * 1.1,
            fontFamily: n.icon.fontFamily,
            color: Colors.white,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      iconTp.paint(canvas, p.offset - Offset(iconTp.width / 2, iconTp.height / 2));

      if (p.scale > 0.72 && n.label.isNotEmpty) {
        final labelTp = TextPainter(
          text: TextSpan(
            text: n.label,
            style: TextStyle(
              fontSize: 10 * p.scale,
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        labelTp.paint(
          canvas,
          Offset(p.offset.dx - labelTp.width / 2, p.offset.dy + radius + 3),
        );

        if (showIp && n.ipAddress.isNotEmpty) {
          final ipTp = TextPainter(
            text: TextSpan(
              text: n.ipAddress,
              style: TextStyle(
                fontSize: 8.6 * p.scale,
                color: _TC.packet,
                fontWeight: FontWeight.w600,
              ),
            ),
            textDirection: TextDirection.ltr,
          )..layout();
          ipTp.paint(
            canvas,
            Offset(
              p.offset.dx - ipTp.width / 2,
              p.offset.dy + radius + 3 + labelTp.height + 1,
            ),
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _TopologyPainter old) => true;
}

// ─────────────────────────────────────────────
//  PAINTER: animasi mini-jaringan untuk latar HEADER
// ─────────────────────────────────────────────
class _HeaderNetworkPainter extends CustomPainter {
  final double t; // 0..1 looping

  _HeaderNetworkPainter(this.t);

  static const List<Offset> _relNodes = [
    Offset(0.60, 0.32), // hub tengah
    Offset(0.80, 0.18),
    Offset(0.95, 0.42),
    Offset(0.82, 0.68),
    Offset(0.62, 0.80),
    Offset(0.45, 0.55),
  ];

  static const List<List<int>> _edges = [
    [0, 1],
    [0, 2],
    [0, 3],
    [0, 4],
    [0, 5],
    [1, 2],
    [3, 4],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    canvas.drawCircle(
      Offset(w * 0.85 + math.sin(t * math.pi * 2) * 4, h * 0.3),
      h * 1.1,
      Paint()..color = Colors.white.withOpacity(0.05),
    );
    canvas.drawCircle(
      Offset(w * 0.68 + math.cos(t * math.pi * 2) * 4, h * 0.8),
      h * 0.7,
      Paint()..color = _TC.accentGlow.withOpacity(0.07),
    );

    final pts = _relNodes.map((r) => Offset(w * r.dx, h * r.dy)).toList();

    final linePaint = Paint()
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke;
    for (int i = 0; i < _edges.length; i++) {
      final e = _edges[i];
      final a = pts[e[0]];
      final b = pts[e[1]];
      final pulse = 0.20 + 0.15 * math.sin(t * math.pi * 2 + i);
      linePaint.color = Colors.white.withOpacity(pulse);
      canvas.drawLine(a, b, linePaint);

      final packetPos = Offset.lerp(a, b, (t + i * 0.17) % 1.0)!;
      canvas.drawCircle(
        packetPos,
        3.4,
        Paint()..color = _TC.packet.withOpacity(0.22),
      );
      canvas.drawCircle(
        packetPos,
        1.7,
        Paint()..color = _TC.packet.withOpacity(0.85),
      );
    }

    for (int i = 0; i < pts.length; i++) {
      final isHub = i == 0;
      final pulse = isHub ? 0.9 + 0.1 * math.sin(t * math.pi * 2) : 1.0;
      final baseR = isHub ? 7.5 : 4.6;

      if (isHub) {
        canvas.drawCircle(
          pts[i],
          baseR * 2.1 * pulse,
          Paint()
            ..color = Colors.white.withOpacity(0.16)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2,
        );
      }
      canvas.drawCircle(pts[i], baseR, Paint()..color = Colors.white.withOpacity(0.9));
      canvas.drawCircle(
        pts[i],
        baseR,
        Paint()
          ..color = _TC.accentGlow.withOpacity(0.5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _HeaderNetworkPainter old) => old.t != t;
}

// ─────────────────────────────────────────────
//  PAINTER: kabel penghubung pada papan kerja mode "Susun Sendiri"
// ─────────────────────────────────────────────
class _BuilderEdgesPainter extends CustomPainter {
  final List<Offset> positions;
  final List<NetworkEdge> edges;
  final double packetT;
  final int? highlightIndex;

  _BuilderEdgesPainter({
    required this.positions,
    required this.edges,
    required this.packetT,
    this.highlightIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = _TC.cable
      ..strokeWidth = 2.4
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < edges.length; i++) {
      final e = edges[i];
      if (e.a >= positions.length || e.b >= positions.length) continue;
      final a = positions[e.a];
      final b = positions[e.b];
      canvas.drawLine(a, b, linePaint);

      final t = (packetT + i * 0.17) % 1.0;
      final pos = Offset.lerp(a, b, t)!;
      canvas.drawCircle(pos, 4.6, Paint()..color = _TC.packet.withOpacity(0.3));
      canvas.drawCircle(pos, 2.4, Paint()..color = _TC.packet);
    }

    if (highlightIndex != null && highlightIndex! < positions.length) {
      canvas.drawCircle(
        positions[highlightIndex!],
        34,
        Paint()
          ..color = _TC.packet.withOpacity(0.6)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BuilderEdgesPainter old) => true;
}

// ─────────────────────────────────────────────
//  PAINTER: grid titik latar papan kerja "Susun Sendiri"
// ─────────────────────────────────────────────
class _DotGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = _TC.border;
    const step = 24.0;
    for (double y = step / 2; y < size.height; y += step) {
      for (double x = step / 2; x < size.width; x += step) {
        canvas.drawCircle(Offset(x, y), 1.2, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DotGridPainter old) => false;
}

// ─────────────────────────────────────────────
//  SNAPSHOT UNTUK UNDO/REDO & SIMPAN-MUAT RANCANGAN
// ─────────────────────────────────────────────
class _BuilderSnapshot {
  final List<NetworkNode> devices;
  final List<Offset> positions;
  final List<NetworkEdge> edges;
  final int hostCounter;
  _BuilderSnapshot(this.devices, this.positions, this.edges, this.hostCounter);

  _BuilderSnapshot clone() => _BuilderSnapshot(
        List<NetworkNode>.from(devices),
        List<Offset>.from(positions),
        List<NetworkEdge>.from(edges),
        hostCounter,
      );

  // PERBAIKAN: simpan nama ikon (String) alih-alih codePoint/fontFamily
  // mentah, agar saat dimuat kembali kita bisa memetakannya ke konstanta
  // Icons.xxx melalui _iconFromName() — bukan membangun IconData(...) baru
  // yang bersifat non-const dan menggagalkan tree-shaking icon font.
  Map<String, dynamic> toJson() => {
        'devices': devices
            .map((n) => {
                  'label': n.label,
                  'iconName': _iconNameFor(n.icon),
                  'colorValue': n.color.value,
                  'ip': n.ipAddress,
                  'mac': n.macAddress,
                  'protocol': n.deviceProtocol,
                })
            .toList(),
        'positions': positions.map((o) => {'dx': o.dx, 'dy': o.dy}).toList(),
        'edges': edges.map((e) => {'a': e.a, 'b': e.b}).toList(),
        'hostCounter': hostCounter,
      };

  static _BuilderSnapshot fromJson(Map<String, dynamic> json) {
    final devices = (json['devices'] as List)
        .map((d) => NetworkNode(
              pos: const Vector3(0, 0, 0),
              // PERBAIKAN: gunakan _iconFromName (memetakan ke Icons.xxx
              // yang const) alih-alih IconData(codePoint, fontFamily: ...)
              // yang non-const dan menyebabkan build release gagal
              // ("Avoid non-constant invocations of IconData").
              // Fallback ke 'computer' untuk rancangan lama yang masih
              // memakai format iconCode/iconFontFamily.
              icon: _iconFromName(
                (d['iconName'] as String?) ?? 'computer',
              ),
              label: d['label'] as String,
              color: Color(d['colorValue'] as int),
              ipAddress: d['ip'] as String,
              macAddress: d['mac'] as String,
              deviceProtocol: d['protocol'] as String,
            ))
        .toList();
    final positions = (json['positions'] as List)
        .map((p) => Offset((p['dx'] as num).toDouble(), (p['dy'] as num).toDouble()))
        .toList();
    final edges = (json['edges'] as List)
        .map((e) => NetworkEdge(e['a'] as int, e['b'] as int))
        .toList();
    return _BuilderSnapshot(devices, positions, edges, json['hostCounter'] as int? ?? devices.length);
  }
}

// ─────────────────────────────────────────────
//  HALAMAN UTAMA
// ─────────────────────────────────────────────
class SimulasiTopologiPage extends StatefulWidget {
  const SimulasiTopologiPage({super.key});

  @override
  State<SimulasiTopologiPage> createState() => _SimulasiTopologiPageState();
}

class _SimulasiTopologiPageState extends State<SimulasiTopologiPage>
    with TickerProviderStateMixin {
  TopologyType _selected = TopologyType.star;
  late _TopologyData _data;

  double _rotY = 0.6;
  double _rotX = 0.25;
  bool _dragging = false;
  double _packetT = 0;
  bool _showIp = true;
  int? _tappedNodeIndex;

  late final Ticker _ticker;
  Duration _lastTick = Duration.zero;

  // Controller animasi untuk mini-jaringan di latar header
  late final AnimationController _headerCtrl;

  // ── STATE SIMULASI PENGIRIMAN PAKET INTERAKTIF ──
  _PickMode _pickMode = _PickMode.none;
  int? _packetSrc;
  int? _packetDst;
  List<int>? _sendPath;
  double _sendProgress = 0;
  bool _sendActive = false;
  bool _sendFailed = false;
  String? _sendStatusText;
  int? _lastHopSeg; // indeks segmen hop terakhir yang sudah dapat haptic tick

  // ── STATE MODE "SUSUN SENDIRI" ──
  _ViewMode _viewMode = _ViewMode.simulate;
  final GlobalKey _builderCanvasKey = GlobalKey();
  final List<NetworkNode> _builderDevices = [];
  final List<Offset> _builderPositions = [];
  final List<NetworkEdge> _builderEdges = [];
  int? _connectFromIndex;
  bool _builderConnectMode = false;
  bool _builderDeleteMode = false;
  int _builderHostCounter = 0;

  // ── UNDO / REDO ──
  final List<_BuilderSnapshot> _undoStack = [];
  final List<_BuilderSnapshot> _redoStack = [];
  static const int _maxHistory = 30;
  Offset? _dragStartPos; // posisi node sebelum digeser, untuk snapshot on-drag-end
  int? _draggingIdx;

  // ── ANALISIS TOPOLOGI ──
  String? _lastAnalysisName;

  @override
  void initState() {
    super.initState();
    _data = _buildTopology(_selected);
    _ticker = createTicker(_onTick)..start();
    _headerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _showInstructionsDialog(showOnStart: true);
    });
  }

  void _onTick(Duration elapsed) {
    final dt = (elapsed - _lastTick).inMilliseconds / 1000.0;
    _lastTick = elapsed;
    if (dt <= 0 || dt > 0.5) return;
    setState(() {
      if (!_dragging) {
        _rotY += dt * 0.18;
      }
      _packetT = (_packetT + dt * 0.4) % 1.0;

      // progres animasi simulasi pengiriman paket
      if (_sendActive && !_sendFailed && _sendPath != null) {
        final hops = math.max(1, _sendPath!.length - 1);
        _sendProgress += dt * (0.9 / hops) * hops / hops; // ~0.9s per hop total
        _sendProgress += dt * 0.35; // laju dasar tambahan agar terasa responsif

        // ── haptic tick tiap kali paket "melompat" ke hop berikutnya ──
        // agar pengguna secara fisik merasakan setiap lompatan data,
        // memperkuat pemahaman konsep "hop" pada jaringan.
        final hopsTotal = _sendPath!.length - 1;
        if (hopsTotal > 1) {
          final curSeg = (_sendProgress * hopsTotal).floor().clamp(0, hopsTotal - 1);
          if (_lastHopSeg != null && curSeg != _lastHopSeg) {
            HapticFeedback.lightImpact();
          }
          _lastHopSeg = curSeg;
        }

        if (_sendProgress >= 1.0) {
          _sendProgress = 1.0;
          _sendActive = false;
          _onPacketDelivered();
        }
      }
    });
  }

  @override
  void dispose() {
    _ticker.dispose();
    _headerCtrl.dispose();
    super.dispose();
  }

  void _selectTopology(TopologyType type) {
    if (type == _selected) return;
    HapticFeedback.selectionClick();
    setState(() {
      _selected = type;
      _data = _buildTopology(type);
      _tappedNodeIndex = null;
      _resetPacketSim();
    });
  }

  void _resetView() {
    HapticFeedback.lightImpact();
    setState(() {
      _rotY = 0.6;
      _rotX = 0.25;
    });
  }

  void _toggleShowIp() {
    HapticFeedback.selectionClick();
    setState(() => _showIp = !_showIp);
  }

  // ═════════════════════════════════════════════════════════
  //  FITUR BARU 1: SIMULASI PENGIRIMAN PAKET INTERAKTIF
  // ═════════════════════════════════════════════════════════
  void _resetPacketSim() {
    _pickMode = _PickMode.none;
    _packetSrc = null;
    _packetDst = null;
    _sendPath = null;
    _sendProgress = 0;
    _sendActive = false;
    _sendFailed = false;
    _sendStatusText = null;
    _lastHopSeg = null;
  }

  void _togglePickSource() {
    HapticFeedback.selectionClick();
    setState(() {
      if (_pickMode == _PickMode.source) {
        _pickMode = _PickMode.none;
      } else {
        _pickMode = _PickMode.source;
        _sendPath = null;
        _sendStatusText = null;
        _sendFailed = false;
      }
    });
  }

  void _togglePickDestination() {
    HapticFeedback.selectionClick();
    setState(() {
      if (_pickMode == _PickMode.destination) {
        _pickMode = _PickMode.none;
      } else {
        _pickMode = _PickMode.destination;
        _sendPath = null;
        _sendStatusText = null;
        _sendFailed = false;
      }
    });
  }

  /// Dipanggil saat sebuah node diketuk pada viewport 3D ketika sedang
  /// dalam mode pemilihan sumber/tujuan paket.
  bool _handlePacketPick(int nodeIdx) {
    if (_pickMode == _PickMode.source) {
      HapticFeedback.selectionClick();
      setState(() {
        _packetSrc = nodeIdx;
        _pickMode = _PickMode.none;
        _sendPath = null;
        _sendStatusText = null;
      });
      return true;
    }
    if (_pickMode == _PickMode.destination) {
      HapticFeedback.selectionClick();
      setState(() {
        _packetDst = nodeIdx;
        _pickMode = _PickMode.none;
        _sendPath = null;
        _sendStatusText = null;
      });
      return true;
    }
    return false;
  }

  void _sendPacket() {
    if (_packetSrc == null || _packetDst == null) return;
    final path = _findPath(_data.edges, _data.nodes.length, _packetSrc!, _packetDst!);
    setState(() {
      _sendPath = path;
      _sendProgress = 0;
      _sendStatusText = null;
      _lastHopSeg = null;
      if (path == null) {
        _sendActive = false;
        _sendFailed = true;
        _onPacketFailed();
      } else {
        _sendActive = true;
        _sendFailed = false;
        _lastHopSeg = 0;
        HapticFeedback.selectionClick(); // getaran ringan tanda paket "berangkat"
      }
    });
  }

  /// Mencari semua node yang masih terjangkau dari [from] pada topologi
  /// saat ini — dipakai untuk menjelaskan sejauh mana paket bisa "berjalan"
  /// sebelum akhirnya terhenti karena topologi terputus.
  List<int> _reachableNodes(int from) {
    final n = _data.nodes.length;
    final adj = List.generate(n, (_) => <int>[]);
    for (final e in _data.edges) {
      if (e.a < n && e.b < n) {
        adj[e.a].add(e.b);
        adj[e.b].add(e.a);
      }
    }
    final visited = List<bool>.filled(n, false);
    final queue = <int>[from];
    visited[from] = true;
    while (queue.isNotEmpty) {
      final cur = queue.removeAt(0);
      for (final nb in adj[cur]) {
        if (!visited[nb]) {
          visited[nb] = true;
          queue.add(nb);
        }
      }
    }
    return [
      for (int i = 0; i < n; i++)
        if (visited[i] && !_data.nodes[i].isVirtual) i,
    ];
  }

  Future<void> _onPacketDelivered() async {
    final hopCount = (_sendPath?.length ?? 1) - 1;
    // pola haptic "tiba": ketukan ringan lalu ketukan medium, seolah
    // paket "mengetuk pintu" tujuan — kontras jelas dari pola "gagal".
    HapticFeedback.lightImpact();
    await Future.delayed(const Duration(milliseconds: 90));
    HapticFeedback.mediumImpact();
    try {
      await SystemSound.play(SystemSoundType.click);
    } catch (_) {
      // beberapa platform tidak mendukung system sound; abaikan.
    }
    if (!mounted) return;
    final dstLabel = _packetDst != null && _packetDst! < _data.nodes.length
        ? _data.nodes[_packetDst!].label
        : 'tujuan';
    final hopText = hopCount > 1 ? ' setelah $hopCount lompatan (hop)' : '';
    setState(() => _sendStatusText = 'Paket berhasil sampai di $dstLabel$hopText');
    Future.delayed(const Duration(milliseconds: 2200), () {
      if (mounted) setState(() => _sendStatusText = null);
    });
  }

  Future<void> _onPacketFailed() async {
    // pola haptic berbeda (tiga ketukan yang makin kuat) untuk menandakan
    // kegagalan — kontras jelas dari pola dua ketukan saat paket berhasil
    // tiba, seperti mengetuk pintu yang tak kunjung terbuka.
    HapticFeedback.lightImpact();
    await Future.delayed(const Duration(milliseconds: 110));
    HapticFeedback.mediumImpact();
    await Future.delayed(const Duration(milliseconds: 110));
    HapticFeedback.heavyImpact();
    try {
      await SystemSound.play(SystemSoundType.alert);
    } catch (_) {
      try {
        await SystemSound.play(SystemSoundType.click);
      } catch (_) {}
    }
    if (!mounted) return;
    final reachable = _packetSrc != null ? _reachableNodes(_packetSrc!) : <int>[];
    final srcLabel = _packetSrc != null && _packetSrc! < _data.nodes.length
        ? _data.nodes[_packetSrc!].label
        : 'sumber';
    final reachText = reachable.length <= 1
        ? '$srcLabel tidak tersambung ke perangkat manapun'
        : 'dari $srcLabel, paket hanya bisa menjangkau ${reachable.length - 1} perangkat lain, tidak sampai ke tujuan';
    setState(() => _sendStatusText =
        'Paket gagal terkirim — $reachText. Topologi belum sepenuhnya tersambung.');
    Future.delayed(const Duration(milliseconds: 2800), () {
      if (mounted) setState(() => _sendStatusText = null);
    });
  }

  // ─────────────────────────────────────────────
  //  DIALOG INSTRUKSI / PETUNJUK PENGGUNAAN
  // ─────────────────────────────────────────────
  void _showInstructionsDialog({bool showOnStart = false}) {
    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withOpacity(0.45),
      builder: (context) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 32),
          backgroundColor: Colors.transparent,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.82,
              maxWidth: 460,
            ),
            child: Container(
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(26),
                boxShadow: [
                  BoxShadow(
                    color: _TC.shadow.withOpacity(0.6),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [_TC.headerMid, _TC.headerBot],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.menu_book_rounded,
                            color: Colors.white, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Sebelum Memulai',
                              style: GoogleFonts.poppins(
                                fontSize: 11.5,
                                color: _TC.textMid,
                              ),
                            ),
                            Text(
                              'Cara Menggunakan Simulasi',
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: _TC.textDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Flexible(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _instructionSection(
                            icon: Icons.play_circle_outline_rounded,
                            title: 'Mode Simulasi Preset',
                            steps: const [
                              'Pilih salah satu jenis topologi (Star, Bus, Ring, Mesh, Tree, atau Hybrid) pada daftar kartu di bagian atas.',
                              'Geser layar viewport 3D dengan jari untuk memutar dan melihat bentuk topologi dari berbagai sudut.',
                              'Ketuk salah satu perangkat pada viewport untuk melihat detail alamat IP, MAC, dan protokol yang digunakan.',
                              'Tekan tombol "Sumber" dan "Tujuan" lalu ketuk dua perangkat berbeda untuk mencoba simulasi pengiriman paket data — lihat jalur nyata yang dilalui data sesuai topologi.',
                              'Tekan ikon LAN di pojok kanan atas viewport untuk menampilkan/menyembunyikan label IP pada setiap perangkat.',
                              'Baca panel di bawah viewport untuk mempelajari penjelasan, kelebihan, kekurangan, serta protokol tiap topologi.',
                              'Tekan ikon refresh untuk mengembalikan posisi putaran viewport ke tampilan awal.',
                            ],
                          ),
                          const SizedBox(height: 16),
                          _instructionSection(
                            icon: Icons.dashboard_customize_rounded,
                            title: 'Mode Susun Sendiri',
                            steps: const [
                              'Pindah ke tab "Susun Sendiri" pada bagian atas layar.',
                              'Ketuk salah satu perangkat pada rak (PC, Server, Switch, Hub) untuk menambahkannya ke papan kerja.',
                              'Geser (drag) perangkat di papan kerja untuk mengatur posisinya sesuai keinginanmu.',
                              'Tekan tombol "Sambung", lalu ketuk dua perangkat secara berurutan untuk menghubungkannya dengan kabel.',
                              'Tekan tombol "Hapus", lalu ketuk perangkat yang ingin dihilangkan dari papan kerja.',
                              'Tekan tombol "Analisis" untuk melihat topologi apa yang paling mendekati rancanganmu beserta alasannya.',
                              'Gunakan tombol panah kiri/kanan untuk membatalkan (undo) atau mengulang (redo) perubahan terakhir.',
                              'Tekan "Simpan" untuk menyimpan rancangan dengan nama tertentu, atau "Muat" untuk membuka rancangan yang pernah disimpan.',
                              'Tekan tombol "Bersihkan" untuk mengosongkan seluruh papan kerja dan mulai menyusun dari awal.',
                              'Ketuk sebuah perangkat (di luar mode Sambung/Hapus) untuk melihat detail IP, MAC, dan protokolnya.',
                            ],
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: _TC.accent.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                               const Icon(Icons.lightbulb_outline_rounded,
                                    size: 16, color: _TC.accent),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Gunakan mode Simulasi Preset untuk memahami konsep tiap '
                                    'topologi terlebih dahulu, lalu coba mode Susun Sendiri '
                                    'untuk mempraktikkannya secara mandiri.',
                                    style: GoogleFonts.poppins(
                                      fontSize: 11.5,
                                      color: _TC.textMid,
                                      height: 1.45,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _TC.accent,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        showOnStart ? 'Mulai Simulasi' : 'Tutup',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _instructionSection({
    required IconData icon,
    required String title,
    required List<String> steps,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: _TC.accent),
            const SizedBox(width: 6),
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: _TC.textDark,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ...steps.asMap().entries.map((entry) {
          final i = entry.key;
          final text = entry.value;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 18,
                  height: 18,
                  margin: const EdgeInsets.only(top: 1),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _TC.accent.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '${i + 1}',
                    style: GoogleFonts.poppins(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      color: _TC.accent,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    text,
                    style: GoogleFonts.poppins(
                      fontSize: 11.5,
                      color: _TC.textMid,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  // ═════════════════════════════════════════════════════════
  //  FITUR BARU 3: UNDO / REDO PADA MODE "SUSUN SENDIRI"
  // ═════════════════════════════════════════════════════════
  _BuilderSnapshot _currentBuilderSnapshot() => _BuilderSnapshot(
        List<NetworkNode>.from(_builderDevices),
        List<Offset>.from(_builderPositions),
        List<NetworkEdge>.from(_builderEdges),
        _builderHostCounter,
      );

  /// Panggil SEBELUM melakukan perubahan pada papan kerja agar keadaan
  /// sebelumnya tersimpan dan bisa di-undo.
  void _pushUndoSnapshot() {
    _undoStack.add(_currentBuilderSnapshot());
    if (_undoStack.length > _maxHistory) _undoStack.removeAt(0);
    _redoStack.clear();
  }

  void _restoreSnapshot(_BuilderSnapshot snap) {
    _builderDevices
      ..clear()
      ..addAll(snap.devices);
    _builderPositions
      ..clear()
      ..addAll(snap.positions);
    _builderEdges
      ..clear()
      ..addAll(snap.edges);
    _builderHostCounter = snap.hostCounter;
    _connectFromIndex = null;
  }

  void _undo() {
    if (_undoStack.isEmpty) return;
    HapticFeedback.selectionClick();
    setState(() {
      _redoStack.add(_currentBuilderSnapshot());
      final prev = _undoStack.removeLast();
      _restoreSnapshot(prev);
    });
  }

  void _redo() {
    if (_redoStack.isEmpty) return;
    HapticFeedback.selectionClick();
    setState(() {
      _undoStack.add(_currentBuilderSnapshot());
      final next = _redoStack.removeLast();
      _restoreSnapshot(next);
    });
  }

  // ═════════════════════════════════════════════════════════
  //  FITUR BARU 2: DETEKSI & VALIDASI TOPOLOGI (SUSUN SENDIRI)
  // ═════════════════════════════════════════════════════════
  /// Menganalisis graf yang disusun pengguna secara heuristik dan
  /// menebak jenis topologi standar apa yang paling mendekati.
  MapEntry<String, String> _classifyBuilderTopology() {
    final n = _builderDevices.length;
    if (n == 0) {
      return const MapEntry('Papan Kosong', 'Belum ada perangkat yang ditambahkan ke papan kerja.');
    }
    if (n == 1) {
      return const MapEntry('Satu Perangkat', 'Hanya ada satu perangkat, belum membentuk topologi jaringan.');
    }
    if (_builderEdges.isEmpty) {
      return const MapEntry(
          'Belum Tersambung', 'Perangkat sudah ada, tetapi belum ada kabel yang menghubungkannya.');
    }

    final degree = List<int>.filled(n, 0);
    final adj = List.generate(n, (_) => <int>[]);
    for (final e in _builderEdges) {
      if (e.a >= n || e.b >= n) continue;
      degree[e.a]++;
      degree[e.b]++;
      adj[e.a].add(e.b);
      adj[e.b].add(e.a);
    }

    // cek konektivitas (apakah semua node saling terhubung)
    final visited = List<bool>.filled(n, false);
    final stack = <int>[0];
    visited[0] = true;
    int visitedCount = 1;
    while (stack.isNotEmpty) {
      final cur = stack.removeLast();
      for (final nb in adj[cur]) {
        if (!visited[nb]) {
          visited[nb] = true;
          visitedCount++;
          stack.add(nb);
        }
      }
    }
    final connected = visitedCount == n;
    if (!connected) {
      return MapEntry('Belum Terhubung Penuh',
          'Ada $n perangkat namun sebagian masih terisolasi (tidak terjangkau dari perangkat lain). '
          'Topologi jaringan yang baik harus membuat semua perangkat saling terhubung, baik langsung '
          'maupun melalui perangkat lain.');
    }

    final edgeCount = _builderEdges.length;
    final maxDeg = degree.reduce(math.max);
    final minDeg = degree.reduce(math.min);
    final degOneCount = degree.where((d) => d == 1).length;
    final degTwoCount = degree.where((d) => d == 2).length;
    final hubDegNMinus1Count = degree.where((d) => d == n - 1).length;
    final fullMeshEdges = (n * (n - 1)) ~/ 2;

    // MESH: graf lengkap, setiap node terhubung ke semua node lain
    if (n >= 3 && edgeCount == fullMeshEdges && minDeg == n - 1) {
      return MapEntry('Mesh', 'Setiap perangkat (total $n) terhubung langsung ke seluruh '
          'perangkat lainnya ($edgeCount kabel) — persis seperti ciri khas topologi Mesh: sangat andal, '
          'tetapi butuh banyak kabel.');
    }

    // Keluarga pohon (edges == n-1, tidak ada loop)
    if (edgeCount == n - 1) {
      if (maxDeg == 2 && degOneCount == 2) {
        return const MapEntry('Bus', 'Rancanganmu membentuk satu jalur lurus (rantai) di mana '
            'setiap perangkat tersambung ke maksimal dua tetangga dan hanya dua ujung yang '
            'memiliki satu sambungan — ini persis pola topologi Bus dengan kabel backbone tunggal.');
      }
      if (hubDegNMinus1Count == 1 && degOneCount == n - 1 && n >= 3) {
        return MapEntry('Star', 'Ada satu perangkat pusat yang tersambung ke seluruh '
            '${n - 1} perangkat lain, sementara perangkat lain hanya tersambung ke pusat itu saja — '
            'ini ciri utama topologi Star.');
      }
      return const MapEntry('Tree', 'Rancanganmu terhubung penuh tanpa perulangan (loop) dan '
          'bercabang bertingkat, mirip struktur hierarki pada topologi Tree.');
    }

    // Keluarga cincin (edges == n, semua derajat 2)
    if (edgeCount == n && degTwoCount == n) {
      return MapEntry('Ring', 'Semua $n perangkat memiliki tepat dua sambungan membentuk '
          'satu lingkaran tertutup — ini persis ciri topologi Ring.');
    }

    // Lebih banyak kabel dari pohon namun belum mesh penuh → campuran
    if (edgeCount > n - 1 && edgeCount < fullMeshEdges) {
      return MapEntry('Hybrid', 'Rancanganmu memiliki $edgeCount kabel untuk $n perangkat — '
          'lebih banyak dari susunan pohon sederhana namun belum membentuk jaringan penuh (mesh). '
          'Ini menunjukkan campuran pola, mirip konsep topologi Hybrid yang menggabungkan beberapa '
          'jenis topologi sekaligus.');
    }

    return const MapEntry('Pola Tidak Baku',
        'Susunan ini tidak persis cocok dengan satu pola topologi standar. Coba perhatikan jumlah '
        'sambungan tiap perangkat untuk mendekati salah satu jenis topologi baku.');
  }

  void _showTopologyAnalysis() {
    final result = _classifyBuilderTopology();
    setState(() => _lastAnalysisName = result.key);
    HapticFeedback.lightImpact();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          margin: const EdgeInsets.all(14),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: _TC.shadow.withOpacity(0.5),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: _TC.accent.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.insights_rounded, color: _TC.accent, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Hasil Analisis',
                            style: GoogleFonts.poppins(fontSize: 11.5, color: _TC.textMid)),
                        Text(result.key,
                            style: GoogleFonts.poppins(
                                fontSize: 17, fontWeight: FontWeight.w700, color: _TC.textDark)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(result.value,
                  style: GoogleFonts.poppins(fontSize: 12.5, color: _TC.textMid, height: 1.55)),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _TC.accent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: Text('Tutup', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ═════════════════════════════════════════════════════════
  //  FITUR BARU 3 (lanjutan): SIMPAN & MUAT RANCANGAN
  // ═════════════════════════════════════════════════════════
  static const _prefsKey = 'topologi_saved_designs_v1';

  Future<List<Map<String, dynamic>>> _loadSavedDesignsRaw() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefsKey);
      if (raw == null) return [];
      final list = jsonDecode(raw) as List;
      return list.cast<Map<String, dynamic>>();
    } catch (_) {
      return [];
    }
  }

  Future<void> _saveSavedDesignsRaw(List<Map<String, dynamic>> designs) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsKey, jsonEncode(designs));
    } catch (_) {
      // jika SharedPreferences tidak tersedia di platform ini, abaikan.
    }
  }

  void _showSaveDesignDialog() {
    final controller = TextEditingController(
      text: 'Rancangan ${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}',
    );
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text('Simpan Rancangan', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: 'Nama rancangan',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Batal', style: GoogleFonts.poppins()),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: _TC.accent, foregroundColor: Colors.white),
            onPressed: () async {
              final name = controller.text.trim().isEmpty ? 'Tanpa Nama' : controller.text.trim();
              final designs = await _loadSavedDesignsRaw();
              designs.add({
                'name': name,
                'savedAt': DateTime.now().toIso8601String(),
                'data': _currentBuilderSnapshot().toJson(),
              });
              await _saveSavedDesignsRaw(designs);
              // Semua penggunaan `context` di bawah ini adalah context milik
              // dialog (builder), jadi digerbangi dengan `context.mounted`
              // (bukan `State.mounted`) agar konsisten dan aman dari async gap.
              if (!context.mounted) return;
              Navigator.pop(context);
              HapticFeedback.mediumImpact();
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Rancangan "$name" tersimpan.')),
              );
            },
            child: Text('Simpan', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  void _showLoadDesignDialog() async {
    final designs = await _loadSavedDesignsRaw();
    if (!mounted) return;
    if (designs.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Belum ada rancangan yang tersimpan.')),
      );
      return;
    }
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(builder: (context, setSheetState) {
          return Container(
            margin: const EdgeInsets.all(14),
            padding: const EdgeInsets.all(18),
            constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Muat Rancangan',
                    style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: _TC.textDark)),
                const SizedBox(height: 10),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: designs.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, i) {
                      final d = designs[i];
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          border: Border.all(color: _TC.border),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(d['name']?.toString() ?? 'Tanpa nama',
                                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 12.5)),
                            ),
                            IconButton(
                              icon: const Icon(Icons.file_open_rounded, color: _TC.accent, size: 20),
                              onPressed: () {
                                _pushUndoSnapshot();
                                final snap = _BuilderSnapshot.fromJson(
                                    d['data'] as Map<String, dynamic>);
                                setState(() => _restoreSnapshot(snap));
                                Navigator.pop(context);
                                HapticFeedback.mediumImpact();
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline_rounded, color: _TC.danger, size: 20),
                              onPressed: () async {
                                designs.removeAt(i);
                                await _saveSavedDesignsRaw(designs);
                                setSheetState(() {});
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        });
      },
    );
  }

  // ─────────────────────────────────────────────
  //  MODE "SUSUN SENDIRI": tambah, hubungkan, hapus perangkat
  // ─────────────────────────────────────────────
  void _switchViewMode(_ViewMode mode) {
    if (mode == _viewMode) return;
    HapticFeedback.selectionClick();
    setState(() => _viewMode = mode);
  }

  void _addBuilderDevice(_DevicePreset preset, Size canvasSize) {
    HapticFeedback.mediumImpact();
    _pushUndoSnapshot();
    final idx = _builderDevices.length;
    final ip = _ipFor(_builderHostCounter, subnet: '10.10.10');
    final mac = _macFor(_builderHostCounter + 900);
    _builderHostCounter++;

    final col = idx % 3;
    final row = idx ~/ 3;
    final safeWidth = canvasSize.width > 0 ? canvasSize.width : 300.0;
    final dx = 60.0 + col * ((safeWidth - 100).clamp(60.0, 400.0) / 2.2);
    final dy = 70.0 + row * 95.0;

    setState(() {
      _builderDevices.add(NetworkNode(
        pos: const Vector3(0, 0, 0),
        icon: preset.icon,
        label: '${preset.label} ${idx + 1}',
        color: preset.color,
        ipAddress: ip,
        macAddress: mac,
        deviceProtocol: preset.protocol,
      ));
      _builderPositions.add(Offset(dx, dy));
    });
  }

  void _onBuilderNodeTap(int idx) {
    if (_builderDeleteMode) {
      _deleteBuilderNode(idx);
      return;
    }
    if (_builderConnectMode) {
      HapticFeedback.selectionClick();
      if (_connectFromIndex == null) {
        setState(() => _connectFromIndex = idx);
      } else if (_connectFromIndex == idx) {
        setState(() => _connectFromIndex = null);
      } else {
        final a = _connectFromIndex!;
        final exists = _builderEdges.any(
          (e) => (e.a == a && e.b == idx) || (e.a == idx && e.b == a),
        );
        if (!exists) {
          _pushUndoSnapshot();
          setState(() {
            _builderEdges.add(NetworkEdge(a, idx));
            _connectFromIndex = null;
          });
        } else {
          setState(() => _connectFromIndex = null);
        }
      }
      return;
    }
    _showDeviceDetail(_builderDevices[idx]);
  }

  void _deleteBuilderNode(int idx) {
    HapticFeedback.mediumImpact();
    _pushUndoSnapshot();
    setState(() {
      _builderDevices.removeAt(idx);
      _builderPositions.removeAt(idx);
      _builderEdges.removeWhere((e) => e.a == idx || e.b == idx);
      final updated = <NetworkEdge>[];
      for (final e in _builderEdges) {
        int a = e.a, b = e.b;
        if (a > idx) a -= 1;
        if (b > idx) b -= 1;
        updated.add(NetworkEdge(a, b));
      }
      _builderEdges
        ..clear()
        ..addAll(updated);
      if (_connectFromIndex == idx) _connectFromIndex = null;
    });
  }

  void _clearBuilder() {
    if (_builderDevices.isEmpty) return;
    HapticFeedback.lightImpact();
    _pushUndoSnapshot();
    setState(() {
      _builderDevices.clear();
      _builderPositions.clear();
      _builderEdges.clear();
      _connectFromIndex = null;
      _builderHostCounter = 0;
      _lastAnalysisName = null;
    });
  }

  void _toggleBuilderConnectMode() {
    HapticFeedback.selectionClick();
    setState(() {
      _builderConnectMode = !_builderConnectMode;
      if (_builderConnectMode) _builderDeleteMode = false;
      _connectFromIndex = null;
    });
  }

  void _toggleBuilderDeleteMode() {
    HapticFeedback.selectionClick();
    setState(() {
      _builderDeleteMode = !_builderDeleteMode;
      if (_builderDeleteMode) _builderConnectMode = false;
      _connectFromIndex = null;
    });
  }

  // Deteksi node yang di-tap berdasarkan jarak proyeksi 2D terdekat.
  // Jika sedang dalam mode pemilihan sumber/tujuan paket, tap dipakai
  // untuk memilih node tersebut; jika tidak, tampilkan detail perangkat.
  void _handleTapUp(TapUpDetails details, Size size) {
    final projections =
        _data.nodes.map((n) => _project(n.pos, _rotY, _rotX, size)).toList();
    int? bestIdx;
    double bestDist = double.infinity;
    for (int i = 0; i < _data.nodes.length; i++) {
      if (_data.nodes[i].isVirtual) continue;
      final p = projections[i];
      final radius = 22.0 * p.scale;
      final dist = (p.offset - details.localPosition).distance;
      if (dist <= radius + 10 && dist < bestDist) {
        bestDist = dist;
        bestIdx = i;
      }
    }
    if (bestIdx != null) {
      if (_handlePacketPick(bestIdx)) return;
      HapticFeedback.selectionClick();
      setState(() => _tappedNodeIndex = bestIdx);
      _showDeviceDetail(_data.nodes[bestIdx]);
    }
  }

  void _showDeviceDetail(NetworkNode node) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      builder: (context) {
        return Container(
          margin: const EdgeInsets.all(14),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: _TC.shadow.withOpacity(0.5),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: SingleChildScrollView(
            child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: node.color,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(node.icon, color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          node.label,
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: _TC.textDark,
                          ),
                        ),
                        Text(
                          node.deviceProtocol.isNotEmpty
                              ? node.deviceProtocol
                              : 'Perangkat jaringan',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 11.5,
                            color: _TC.textMid,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2E7D32).withOpacity(0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.circle, size: 8, color: Color(0xFF2E7D32)),
                        const SizedBox(width: 4),
                        Text(
                          'Aktif',
                          style: GoogleFonts.poppins(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF2E7D32),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _detailRow(Icons.lan_rounded, 'Alamat IP', node.ipAddress),
              const SizedBox(height: 10),
              _detailRow(Icons.memory_rounded, 'Alamat MAC', node.macAddress),
              const SizedBox(height: 10),
              _detailRow(Icons.hub_rounded, 'Protokol', node.deviceProtocol),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _TC.accent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'Tutup',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
            ),
          ),
        );
      },
    ).whenComplete(() {
      if (mounted) setState(() => _tappedNodeIndex = null);
    });
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: _TC.accent.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 16, color: _TC.accent),
        ),
        const SizedBox(width: 10),
        Text(
          label,
          style: GoogleFonts.poppins(fontSize: 12.5, color: _TC.textMid),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value.isNotEmpty ? value : '-',
            textAlign: TextAlign.right,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: _TC.textDark,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ));

    final screenWidth = MediaQuery.sizeOf(context).width;
    final screenHeight = MediaQuery.sizeOf(context).height;
    final uiScale = (screenWidth / 412.0).clamp(0.92, 1.18);
    final isTallScreen = screenHeight >= 850;
    final viewportFlex = isTallScreen ? 7 : 6;
    const infoFlex = 5;

    return Scaffold(
      backgroundColor: _TC.bg,
      body: Column(
        children: [
          _buildHeader(context, uiScale),
          Expanded(
            child: SafeArea(
              top: false,
              child: Column(
                children: [
                  _buildModeSwitcher(uiScale),
                  if (_viewMode == _ViewMode.simulate) ...[
                    _buildTopologySelector(uiScale),
                    Expanded(flex: viewportFlex, child: _build3DViewport()),
                    Expanded(flex: infoFlex, child: _buildInfoPanel(uiScale)),
                  ] else ...[
                    _buildDevicePalette(uiScale, isTallScreen),
                    Expanded(child: _buildBuilderCanvas(uiScale, isTallScreen)),
                    _buildBuilderToolbar(uiScale, isTallScreen),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, double uiScale) {
    return Container(
      clipBehavior: Clip.hardEdge,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_TC.headerTop, _TC.headerMid, _TC.headerBot],
          stops: [0.0, 0.5, 1.0],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _headerCtrl,
              builder: (_, __) => CustomPaint(
                painter: _HeaderNetworkPainter(_headerCtrl.value),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 16,
              left: 22 * uiScale.clamp(0.92, 1.08),
              right: 22 * uiScale.clamp(0.92, 1.08),
              bottom: 20,
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.maybePop(context),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      color: Colors.white.withOpacity(0.14),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.25),
                        width: 1,
                      ),
                    ),
                    child: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Simulasi Interaktif",
                        style: GoogleFonts.poppins(
                          color: Colors.white.withOpacity(0.70),
                          fontSize: 11.5 * uiScale.clamp(0.92, 1.05),
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      Text(
                        "Topologi Jaringan",
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 22 * uiScale.clamp(0.92, 1.08),
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () => _showInstructionsDialog(showOnStart: false),
                  child: Container(
                    width: 40,
                    height: 40,
                    margin: const EdgeInsets.only(right: 10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(13),
                      color: Colors.white.withOpacity(0.14),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.25),
                        width: 1,
                      ),
                    ),
                    child: const Icon(
                      Icons.help_outline_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.16),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.22),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _viewMode == _ViewMode.simulate
                            ? _selected.icon
                            : Icons.dashboard_customize_rounded,
                        color: Colors.white,
                        size: 13,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        _viewMode == _ViewMode.simulate
                            ? _selected.title.replaceFirst('Topologi ', '')
                            : 'Susun Sendiri',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModeSwitcher(double uiScale) {
    Widget seg(_ViewMode mode, String label, IconData icon) {
      final active = _viewMode == mode;
      return Expanded(
        child: GestureDetector(
          onTap: () => _switchViewMode(mode),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: active ? _TC.accent : Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: active ? _TC.accent : _TC.border, width: 1.2),
              boxShadow: [
                BoxShadow(
                  color: _TC.shadow.withOpacity(0.4),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 15, color: active ? Colors.white : _TC.textMid),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 11.5 * uiScale.clamp(0.92, 1.05),
                      fontWeight: FontWeight.w600,
                      color: active ? Colors.white : _TC.textMid,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Row(
        children: [
          seg(_ViewMode.simulate, 'Simulasi Preset', Icons.play_circle_outline_rounded),
          seg(_ViewMode.builder, 'Susun Sendiri', Icons.dashboard_customize_rounded),
        ],
      ),
    );
  }

  Widget _buildTopologySelector(double uiScale) {
    final cardWidth = 88.0 * uiScale;
    final cardHeight = 92.0 * uiScale;
    return SizedBox(
      height: cardHeight + 16,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.fromLTRB(16 * uiScale, 12, 16 * uiScale, 8),
        itemCount: TopologyType.values.length,
        separatorBuilder: (_, __) => SizedBox(width: 10 * uiScale),
        itemBuilder: (context, i) {
          final type = TopologyType.values[i];
          final active = type == _selected;
          return GestureDetector(
            onTap: () => _selectTopology(type),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: cardWidth,
              padding: EdgeInsets.symmetric(vertical: 10 * uiScale, horizontal: 6),
              decoration: BoxDecoration(
                color: active ? _TC.accent : Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: active ? _TC.accent : _TC.border,
                  width: 1.4,
                ),
                boxShadow: [
                  BoxShadow(
                    color: _TC.shadow.withOpacity(0.5),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    type.icon,
                    color: active ? Colors.white : _TC.accent,
                    size: 26 * uiScale.clamp(0.92, 1.1),
                  ),
                  SizedBox(height: 6 * uiScale),
                  Text(
                    type.title.replaceFirst('Topologi ', ''),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 11 * uiScale.clamp(0.92, 1.05),
                      fontWeight: FontWeight.w600,
                      color: active ? Colors.white : _TC.textDark,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _build3DViewport() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0F2460), Color(0xFF1A3A8F)],
        ),
        boxShadow: [
          BoxShadow(
            color: _TC.shadow.withOpacity(0.5),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final size = Size(constraints.maxWidth, constraints.maxHeight);
                return GestureDetector(
                  onPanStart: (_) => _dragging = true,
                  onPanUpdate: (details) {
                    setState(() {
                      _rotY += details.delta.dx * 0.01;
                      _rotX = (_rotX + details.delta.dy * 0.01).clamp(-1.1, 1.1);
                    });
                  },
                  onPanEnd: (_) => _dragging = false,
                  onTapUp: (details) => _handleTapUp(details, size),
                  child: CustomPaint(
                    size: Size.infinite,
                    painter: _TopologyPainter(
                      nodes: _data.nodes,
                      edges: _data.edges,
                      rotY: _rotY,
                      rotX: _rotX,
                      packetT: _packetT,
                      showIp: _showIp,
                      highlightedIndex: _tappedNodeIndex,
                      pickSrc: _packetSrc,
                      pickDst: _packetDst,
                      sendPath: _sendPath,
                      sendProgress: _sendProgress,
                      sendActive: _sendActive,
                      sendFailed: _sendFailed,
                    ),
                  ),
                );
              },
            ),
          ),
          Positioned(
            right: 12,
            top: 12,
            child: Row(
              children: [
                GestureDetector(
                  onTap: _toggleShowIp,
                  child: Container(
                    width: 34,
                    height: 34,
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      color: _showIp
                          ? _TC.accentGlow.withOpacity(0.35)
                          : Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: const Icon(Icons.lan_rounded, color: Colors.white, size: 17),
                  ),
                ),
                GestureDetector(
                  onTap: _resetView,
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.refresh_rounded, color: Colors.white, size: 18),
                  ),
                ),
              ],
            ),
          ),
          // ── panel kontrol simulasi pengiriman paket ──
          Positioned(
            left: 12,
            top: 12,
            right: 92,
            child: Row(
              children: [
                _packetPickChip(
                  label: _packetSrc == null
                      ? 'Sumber'
                      : _data.nodes[_packetSrc!].label,
                  icon: Icons.radio_button_checked_rounded,
                  color: _TC.success,
                  active: _pickMode == _PickMode.source,
                  onTap: _togglePickSource,
                ),
                const SizedBox(width: 6),
                _packetPickChip(
                  label: _packetDst == null
                      ? 'Tujuan'
                      : _data.nodes[_packetDst!].label,
                  icon: Icons.flag_rounded,
                  color: _TC.deviceHub,
                  active: _pickMode == _PickMode.destination,
                  onTap: _togglePickDestination,
                ),
                const SizedBox(width: 6),
                GestureDetector(
                  onTap: (_packetSrc != null && _packetDst != null && !_sendActive)
                      ? _sendPacket
                      : null,
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: (_packetSrc != null && _packetDst != null)
                          ? _TC.packet
                          : Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.send_rounded,
                      color: (_packetSrc != null && _packetDst != null)
                          ? _TC.headerTop
                          : Colors.white54,
                      size: 16,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_sendStatusText != null)
            Positioned(
              left: 14,
              right: 14,
              bottom: 34,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: (_sendFailed ? _TC.danger : _TC.success).withOpacity(0.92),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      _sendFailed ? Icons.error_outline_rounded : Icons.check_circle_outline_rounded,
                      color: Colors.white,
                      size: 15,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        _sendStatusText!,
                        style: GoogleFonts.poppins(fontSize: 10.5, color: Colors.white, height: 1.3),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Positioned(
            left: 14,
            bottom: 10,
            child: Text(
              'Geser untuk memutar • ketuk perangkat untuk lihat IP',
              style: GoogleFonts.poppins(fontSize: 10.5, color: Colors.white.withOpacity(0.65)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _packetPickChip({
    required String label,
    required IconData icon,
    required Color color,
    required bool active,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 34,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: active ? color.withOpacity(0.85) : Colors.white.withOpacity(0.14),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: active ? color : Colors.white.withOpacity(0.25),
              width: 1.2,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 12, color: Colors.white),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoPanel(double uiScale) {
    final type = _selected;
    final scale = uiScale.clamp(0.92, 1.08);
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      padding: EdgeInsets.all(18 * scale),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: _TC.shadow.withOpacity(0.4),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _TC.accent.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(type.icon, color: _TC.accent, size: 20),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    type.title,
                    style: GoogleFonts.poppins(
                      fontSize: 15 * scale,
                      fontWeight: FontWeight.w700,
                      color: _TC.textDark,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              type.description,
              style: GoogleFonts.poppins(fontSize: 12 * scale, color: _TC.textMid, height: 1.55),
            ),
            const SizedBox(height: 14),
            _buildProtocolCard(type, scale),
            const SizedBox(height: 14),
            _buildProsCons('Kelebihan', type.advantages, Icons.check_circle_rounded,
                const Color(0xFF2E7D32), scale),
            const SizedBox(height: 10),
            _buildProsCons('Kekurangan', type.disadvantages, Icons.cancel_rounded,
                const Color(0xFFC62828), scale),
          ],
        ),
      ),
    );
  }

  Widget _buildProtocolCard(TopologyType type, double scale) {
    return Container(
      padding: EdgeInsets.all(14 * scale),
      decoration: BoxDecoration(
        color: _TC.accent.withOpacity(0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _TC.accent.withOpacity(0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.hub_rounded, size: 15 * scale, color: _TC.accent),
              const SizedBox(width: 6),
              Text(
                'Protokol & Alamat IP',
                style: GoogleFonts.poppins(
                  fontSize: 12.5 * scale,
                  fontWeight: FontWeight.w700,
                  color: _TC.textDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _infoChip(Icons.settings_ethernet_rounded, type.primaryProtocol),
              _infoChip(Icons.lan_outlined, 'Subnet ${type.sampleSubnet}.0/24'),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            type.protocolDescription,
            style: GoogleFonts.poppins(
              fontSize: 11.5 * scale,
              color: _TC.textMid,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Tap tombol "Sumber" & "Tujuan" lalu ketuk dua perangkat untuk '
            'mencoba simulasi pengiriman paket data, atau ketuk satu perangkat '
            'untuk melihat detail IP, MAC, dan protokolnya.',
            style: GoogleFonts.poppins(
              fontSize: 10.5 * scale,
              color: _TC.textMid.withOpacity(0.85),
              fontStyle: FontStyle.italic,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _TC.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: _TC.accent),
          const SizedBox(width: 5),
          Text(
            text,
            style: GoogleFonts.poppins(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: _TC.textDark,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProsCons(
      String title, List<String> items, IconData icon, Color color, double scale) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 12.5 * scale,
            fontWeight: FontWeight.w700,
            color: _TC.textDark,
          ),
        ),
        const SizedBox(height: 6),
        ...items.map(
          (e) => Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: 14, color: color),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    e,
                    style: GoogleFonts.poppins(
                        fontSize: 11.5 * scale, color: _TC.textMid, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────
  //  UI MODE "SUSUN SENDIRI"
  // ─────────────────────────────────────────────
  Widget _buildDevicePalette(double uiScale, bool isTallScreen) {
    final scale = uiScale.clamp(0.92, 1.12);
    final cardWidth = (isTallScreen ? 86.0 : 78.0) * scale;
    final iconBoxSize = (isTallScreen ? 40.0 : 34.0) * scale;
    final iconSize = (isTallScreen ? 20.0 : 17.0) * scale;
    final labelSize = (isTallScreen ? 11.5 : 10.5) * scale.clamp(0.92, 1.05);
    final cardPaddingV = isTallScreen ? 12.0 : 10.0;
    final iconTextGap = isTallScreen ? 8.0 : 6.0;

    final labelPainter = TextPainter(
      text: TextSpan(
        text: '+ Server',
        style: GoogleFonts.poppins(
          fontSize: labelSize,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout(maxWidth: cardWidth - 12);
    final labelHeight = labelPainter.height;

    final cardContentHeight =
        (cardPaddingV * 2) + iconBoxSize + iconTextGap + labelHeight;
    final cardHeight = cardContentHeight + 16;

    return SizedBox(
      height: cardHeight + (isTallScreen ? 12 : 6),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.fromLTRB(16, isTallScreen ? 8 : 6, 16, isTallScreen ? 12 : 10),
        itemCount: _devicePresets.length,
        separatorBuilder: (_, __) => SizedBox(width: isTallScreen ? 12 : 10),
        itemBuilder: (context, i) {
          final preset = _devicePresets[i];
          return GestureDetector(
            onTap: () {
              final renderObj = _builderCanvasKey.currentContext?.findRenderObject();
              final canvasSize =
                  renderObj is RenderBox ? renderObj.size : const Size(300, 400);
              _addBuilderDevice(preset, canvasSize);
            },
            child: Container(
              width: cardWidth,
              constraints: BoxConstraints(maxHeight: cardHeight),
              padding: EdgeInsets.symmetric(
                vertical: cardPaddingV,
                horizontal: 6,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _TC.border, width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: _TC.shadow.withOpacity(0.4),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: iconBoxSize,
                    height: iconBoxSize,
                    decoration: BoxDecoration(
                      color: preset.color,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(preset.icon, color: Colors.white, size: iconSize),
                  ),
                  SizedBox(height: iconTextGap),
                  Text(
                    '+ ${preset.label}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: labelSize,
                      fontWeight: FontWeight.w600,
                      color: _TC.textDark,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBuilderCanvas(double uiScale, bool isTallScreen) {
    return Container(
      key: _builderCanvasKey,
      margin: EdgeInsets.fromLTRB(16, 0, 16, isTallScreen ? 10 : 8),
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _TC.border, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: _TC.shadow.withOpacity(0.4),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          return Stack(
            children: [
              Positioned.fill(child: CustomPaint(painter: _DotGridPainter())),
              Positioned.fill(
                child: CustomPaint(
                  painter: _BuilderEdgesPainter(
                    positions: _builderPositions,
                    edges: _builderEdges,
                    packetT: _packetT,
                    highlightIndex: _connectFromIndex,
                  ),
                ),
              ),
              if (_builderDevices.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      'Ketuk salah satu perangkat di atas untuk mulai '
                      'menyusun topologi jaringanmu sendiri.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 12.5,
                        color: _TC.textMid,
                        height: 1.5,
                      ),
                    ),
                  ),
                ),
              for (int i = 0; i < _builderDevices.length; i++)
                _buildDraggableDevice(i, size),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDraggableDevice(int idx, Size canvasSize) {
    final node = _builderDevices[idx];
    final pos = _builderPositions[idx];
    const radius = 26.0;
    final isConnectSource = _connectFromIndex == idx;
    return Positioned(
      left: pos.dx - radius,
      top: pos.dy - radius,
      child: GestureDetector(
        onPanStart: (_) {
          _draggingIdx = idx;
          _dragStartPos = _builderPositions[idx];
        },
        onPanUpdate: (details) {
          setState(() {
            final next = _builderPositions[idx] + details.delta;
            final maxW = math.max(radius, canvasSize.width - radius);
            final maxH = math.max(radius, canvasSize.height - radius);
            _builderPositions[idx] = Offset(
              next.dx.clamp(radius, maxW),
              next.dy.clamp(radius, maxH),
            );
          });
        },
        onPanEnd: (_) {
          // simpan snapshot untuk undo hanya sekali per aksi geser (bukan
          // per-piksel), dibandingkan dengan posisi awal sebelum drag.
          if (_draggingIdx == idx &&
              _dragStartPos != null &&
              (_dragStartPos! - _builderPositions[idx]).distance > 2) {
            final endPos = _builderPositions[idx];
            _builderPositions[idx] = _dragStartPos!;
            _pushUndoSnapshot();
            _builderPositions[idx] = endPos;
          }
          _draggingIdx = null;
          _dragStartPos = null;
        },
        onTap: () => _onBuilderNodeTap(idx),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: radius * 2,
              height: radius * 2,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: node.color,
                border: Border.all(
                  color: isConnectSource
                      ? _TC.packet
                      : (_builderDeleteMode ? Colors.redAccent : Colors.white),
                  width: isConnectSource || _builderDeleteMode ? 2.6 : 1.6,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.18),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Icon(node.icon, color: Colors.white, size: 22),
            ),
            const SizedBox(height: 3),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                node.label,
                style: GoogleFonts.poppins(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w600,
                  color: _TC.textDark,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Baris tombol aksi: undo/redo, sambungkan kabel, hapus perangkat,
  /// analisis topologi, simpan/muat rancangan, dan bersihkan papan.
  Widget _buildBuilderToolbar(double uiScale, bool isTallScreen) {
    Widget toolBtn({
      required IconData icon,
      required String label,
      required bool active,
      required VoidCallback? onTap,
      Color? activeColor,
    }) {
      final enabled = onTap != null;
      return Expanded(
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 3),
            padding: EdgeInsets.symmetric(vertical: isTallScreen ? 11 : 9),
            decoration: BoxDecoration(
              color: active ? (activeColor ?? _TC.accent) : Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: active ? (activeColor ?? _TC.accent) : _TC.border,
                width: 1.2,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: isTallScreen ? 18 : 16,
                  color: !enabled
                      ? _TC.textMid.withOpacity(0.35)
                      : (active ? Colors.white : _TC.textMid),
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: isTallScreen ? 9.5 : 9,
                    fontWeight: FontWeight.w600,
                    color: !enabled
                        ? _TC.textMid.withOpacity(0.35)
                        : (active ? Colors.white : _TC.textMid),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      child: Column(
        children: [
          if (_builderConnectMode)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                _connectFromIndex == null
                    ? 'Ketuk perangkat pertama, lalu perangkat kedua untuk menghubungkan.'
                    : 'Ketuk perangkat lain untuk menyelesaikan sambungan kabel.',
                style: GoogleFonts.poppins(fontSize: 11, color: _TC.textMid),
                textAlign: TextAlign.center,
              ),
            ),
          if (_builderDeleteMode)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                'Ketuk perangkat yang ingin dihapus dari papan kerja.',
                style: GoogleFonts.poppins(fontSize: 11, color: _TC.textMid),
                textAlign: TextAlign.center,
              ),
            ),
          if (_lastAnalysisName != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: _TC.accent.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.insights_rounded, size: 13, color: _TC.accent),
                    const SizedBox(width: 5),
                    Text(
                      'Terdeteksi mirip: $_lastAnalysisName',
                      style: GoogleFonts.poppins(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: _TC.accent,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Row(
            children: [
              toolBtn(
                icon: Icons.undo_rounded,
                label: 'Undo',
                active: false,
                onTap: _undoStack.isEmpty ? null : _undo,
              ),
              toolBtn(
                icon: Icons.redo_rounded,
                label: 'Redo',
                active: false,
                onTap: _redoStack.isEmpty ? null : _redo,
              ),
              toolBtn(
                icon: Icons.cable_rounded,
                label: 'Sambung',
                active: _builderConnectMode,
                onTap: _toggleBuilderConnectMode,
              ),
              toolBtn(
                icon: Icons.delete_outline_rounded,
                label: 'Hapus',
                active: _builderDeleteMode,
                activeColor: Colors.redAccent,
                onTap: _toggleBuilderDeleteMode,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              toolBtn(
                icon: Icons.insights_rounded,
                label: 'Analisis',
                active: false,
                onTap: _builderDevices.isEmpty ? null : _showTopologyAnalysis,
              ),
              toolBtn(
                icon: Icons.save_outlined,
                label: 'Simpan',
                active: false,
                onTap: _builderDevices.isEmpty ? null : _showSaveDesignDialog,
              ),
              toolBtn(
                icon: Icons.folder_open_rounded,
                label: 'Muat',
                active: false,
                onTap: _showLoadDesignDialog,
              ),
              toolBtn(
                icon: Icons.restart_alt_rounded,
                label: 'Bersihkan',
                active: false,
                onTap: _builderDevices.isEmpty ? null : _clearBuilder,
              ),
            ],
          ),
        ],
      ),
    );
  }
}