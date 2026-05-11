import 'package:flutter/material.dart';
import 'db_helper.dart';

class HarianPage extends StatefulWidget {
  const HarianPage({super.key});

  @override
  State<HarianPage> createState() => _HarianPageState();
}

class _HarianPageState extends State<HarianPage> {
  List<Map<String, dynamic>> _daftarHarian = [];
  final dbHelper = DBHelper();
  int totalHariIni = 0;

  void _refreshData() async {
    final data = await dbHelper.getHarian();
    int total = 0;
    for (var item in data) {
      total += item['jumlah'] as int;
    }
    setState(() {
      _daftarHarian = data;
      totalHariIni = total;
    });
  }

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  void _showFormTambah() {
    final TextEditingController itemController = TextEditingController();
    final TextEditingController jumlahController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Catat Pengeluaran Hari Ini"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: itemController,
              decoration: const InputDecoration(
                labelText: "Beli Apa? (Contoh: Bensin)",
              ),
            ),
            TextField(
              controller: jumlahController,
              decoration: const InputDecoration(labelText: "Harga (Rp)"),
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
              if (itemController.text.isNotEmpty &&
                  jumlahController.text.isNotEmpty) {
                await dbHelper.insertHarian({
                  "item": itemController.text,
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
          "Catatan Harian",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF1A237E),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _showFormTambah,
            icon: const Icon(Icons.add_shopping_cart, size: 30),
          ),
        ],
      ),
      body: Column(
        children: [
          // HEADER RINGKASAN HARIAN
          Container(
            padding: const EdgeInsets.all(20),
            width: double.infinity,
            decoration: const BoxDecoration(
              color: Color(0xFF1A237E),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Total Jajan/Belanja Hari Ini:",
                  style: TextStyle(color: Colors.white70),
                ),
                Text(
                  "Rp $totalHariIni",
                  style: const TextStyle(
                    color: Colors.lightGreenAccent,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _daftarHarian.isEmpty
                ? const Center(child: Text("Belum ada belanja hari ini."))
                : ListView.builder(
                    itemCount: _daftarHarian.length,
                    itemBuilder: (context, index) => Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      child: ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: Colors.lightGreen,
                          child: Icon(Icons.receipt_long, color: Colors.white),
                        ),
                        title: Text(
                          _daftarHarian[index]['item'],
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text("Rp ${_daftarHarian[index]['jumlah']}"),
                        trailing: IconButton(
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                          ),
                          onPressed: () async {
                            await dbHelper.deleteHarian(
                              _daftarHarian[index]['id'],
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
