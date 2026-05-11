import 'package:flutter/material.dart';
import 'db_helper.dart';

class BulananPage extends StatefulWidget {
  const BulananPage({super.key});

  @override
  State<BulananPage> createState() => _BulananPageState();
}

class _BulananPageState extends State<BulananPage> {
  List<Map<String, dynamic>> _dataBulanan = [];
  final dbHelper = DBHelper();
  int totalBulanan = 0;

  void _refreshData() async {
    final data = await dbHelper.getBulanan();
    int total = 0;
    for (var item in data) {
      total += item['jumlah'] as int;
    }
    setState(() {
      _dataBulanan = data;
      totalBulanan = total;
    });
  }

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  void _showFormTambah() {
    final TextEditingController ketController = TextEditingController();
    final TextEditingController jumlahController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Catat Pengeluaran Bulanan"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: ketController,
              decoration: const InputDecoration(
                labelText: "Keterangan (Contoh: Listrik)",
              ),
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
              if (ketController.text.isNotEmpty &&
                  jumlahController.text.isNotEmpty) {
                await dbHelper.insertBulanan({
                  "keterangan": ketController.text,
                  "jumlah": int.parse(jumlahController.text),
                  "bulan": DateTime.now().month.toString(),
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
          "Laporan Bulanan",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF1A237E),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _showFormTambah,
            icon: const Icon(Icons.add_box_outlined, size: 30),
          ),
        ],
      ),
      body: Column(
        children: [
          // KOTAK TOTAL (Biar Kelihatan Pro)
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
                  "Total Pengeluaran Bulan Ini:",
                  style: TextStyle(color: Colors.white70),
                ),
                Text(
                  "Rp $totalBulanan",
                  style: const TextStyle(
                    color: Colors.amber,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _dataBulanan.isEmpty
                ? const Center(child: Text("Belum ada catatan bulan ini."))
                : ListView.builder(
                    itemCount: _dataBulanan.length,
                    itemBuilder: (context, index) => Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      child: ListTile(
                        leading: const Icon(
                          Icons.shopping_bag,
                          color: Color(0xFF1A237E),
                        ),
                        title: Text(
                          _dataBulanan[index]['keterangan'],
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text("Rp ${_dataBulanan[index]['jumlah']}"),
                        trailing: IconButton(
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                          ),
                          onPressed: () async {
                            await dbHelper.deleteBulanan(
                              _dataBulanan[index]['id'],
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
