import 'package:flutter/material.dart';
import 'dart:async';
import 'db_helper.dart';
// IMPORT FILE TAMBAHAN KAMU DI SINI
import 'harian.dart';
import 'bulanan.dart';
import 'kalkulatorbulanan.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Finance Pro',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1A237E),
          primary: const Color(0xFF1A237E),
          secondary: Colors.amber,
        ),
      ),
      home: const SplashScreen(),
    );
  }
}

// 1. SPLASH SCREEN (SUDAH PAKAI LOGO GAMBAR)
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 3), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const MainNavigation()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1A237E), Color(0xFF3F51B5)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // --- BAGIAN LOGO GAMBAR ---
            // Jika logo.png sudah ada di folder assets, dia akan tampil di sini
            Image.asset(
              'assets/logo.png',
              width: 120,
              height: 120,
              errorBuilder: (context, error, stackTrace) {
                // Jika gambar belum ada/error, dia balik pakai Icon biar gak merah
                return const Icon(
                  Icons.auto_graph_rounded,
                  size: 100,
                  color: Colors.amber,
                );
              },
            ),
            const SizedBox(height: 20),
            const Text(
              "FINANCE SMART PRO",
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              "Pencatatan Terpadu & Aman",
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 30),
            const CircularProgressIndicator(color: Colors.amber),
          ],
        ),
      ),
    );
  }
}

// 2. NAVIGASI UTAMA (MENGHUBUNGKAN SEMUA HALAMAN)
class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const HutangPage(),
    const HarianPage(),
    const BulananPage(),
    const KalkulatorPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (int index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.money_off), label: 'Hutang'),
          NavigationDestination(icon: Icon(Icons.today), label: 'Harian'),
          NavigationDestination(
            icon: Icon(Icons.calendar_month),
            label: 'Bulanan',
          ),
          NavigationDestination(
            icon: Icon(Icons.calculate),
            label: 'Kalkulator',
          ),
        ],
      ),
    );
  }
}

// --- 3. HALAMAN HUTANG TETAP SAMA SEPERTI SEBELUMNYA ---
class HutangPage extends StatefulWidget {
  const HutangPage({super.key});

  @override
  State<HutangPage> createState() => _HutangPageState();
}

class _HutangPageState extends State<HutangPage> {
  List<Map<String, dynamic>> _daftarHutang = [];
  final dbHelper = DBHelper();

  void _refreshData() async {
    final data = await dbHelper.getHutang();
    setState(() => _daftarHutang = data);
  }

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  void _showFormTambah() {
    final TextEditingController namaController = TextEditingController();
    final TextEditingController jumlahController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Catat Hutang Baru"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: namaController,
              decoration: const InputDecoration(labelText: "Nama"),
            ),
            TextField(
              controller: jumlahController,
              decoration: const InputDecoration(labelText: "Jumlah (Rp)"),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            onPressed: () async {
              if (namaController.text.isNotEmpty &&
                  jumlahController.text.isNotEmpty) {
                await dbHelper.insertHutang({
                  "nama": namaController.text,
                  "jumlah": int.parse(jumlahController.text),
                  "tanggal": DateTime.now().toString(),
                });
                Navigator.pop(context);
                _refreshData();
              }
            },
            child: const Text("Simpan"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Daftar Hutang",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF1A237E),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _showFormTambah,
            icon: const Icon(Icons.add_circle_outline, size: 30),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            width: double.infinity,
            color: const Color(0xFF1A237E),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Total Piutang Kamu:",
                  style: TextStyle(color: Colors.white70),
                ),
                Text(
                  "Cek Detail Dibawah",
                  style: TextStyle(
                    color: Colors.amber,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _daftarHutang.isEmpty
                ? const Center(child: Text("Belum ada data."))
                : ListView.builder(
                    itemCount: _daftarHutang.length,
                    itemBuilder: (context, index) => Card(
                      elevation: 2,
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      child: ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: Color(0xFF1A237E),
                          child: Icon(Icons.person, color: Colors.white),
                        ),
                        title: Text(
                          _daftarHutang[index]['nama'],
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text("Rp ${_daftarHutang[index]['jumlah']}"),
                        trailing: IconButton(
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                          ),
                          onPressed: () async {
                            await dbHelper.deleteHutang(
                              _daftarHutang[index]['id'],
                            );
                            _refreshData();
                          },
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
