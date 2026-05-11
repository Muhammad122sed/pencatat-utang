import 'package:flutter/material.dart';

class KalkulatorPage extends StatefulWidget {
  const KalkulatorPage({super.key});

  @override
  State<KalkulatorPage> createState() => _KalkulatorPageState();
}

class _KalkulatorPageState extends State<KalkulatorPage> {
  final TextEditingController _amountController = TextEditingController();
  double _resultBulanan = 0;
  double _resultTahunan = 0;

  void _hitung() {
    double input = double.tryParse(_amountController.text) ?? 0;
    setState(() {
      // Jika input dianggap sebagai nilai bulanan
      _resultTahunan = input * 12;
      // Jika input dianggap sebagai nilai tahunan (dibagi ke bulan)
      _resultBulanan = input / 12;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Kalkulator Finansial",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF1A237E),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Masukkan Jumlah Uang (Rp):",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: "Contoh: 1000000",
                prefixText: "Rp ",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                filled: true,
                fillColor: Colors.grey[100],
              ),
              onChanged: (value) => _hitung(),
            ),
            const SizedBox(height: 30),

            // CARD HASIL TAHUNAN
            _buildResultCard(
              title: "Jika ini nilai per BULAN, maka setahun:",
              amount: _resultTahunan,
              color: Colors.indigo,
              icon: Icons.calendar_view_month,
            ),

            const SizedBox(height: 15),

            // CARD HASIL BULANAN
            _buildResultCard(
              title: "Jika ini nilai per TAHUN, maka sebulan:",
              amount: _resultBulanan,
              color: Colors.amber[800]!,
              icon: Icons.today,
            ),

            const SizedBox(height: 40),
            const Center(
              child: Text(
                "Gunakan kalkulator ini untuk merencanakan\ntabungan atau cicilan kamu.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget tambahan biar kode gak kepanjangan
  Widget _buildResultCard({
    required String title,
    required double amount,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 5, offset: Offset(0, 3)),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 40),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
                Text(
                  "Rp ${amount.toStringAsFixed(0)}",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
