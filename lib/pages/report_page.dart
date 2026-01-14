import 'package:flutter/material.dart';
import '../db/db_helper.dart';

class ReportPage extends StatefulWidget {
  const ReportPage({super.key});

  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  DateTime selected = DateTime.now();
  List<Map<String, dynamic>> paid = [];
  int totalAll = 0;
  int totalCash = 0;
  int totalQris = 0;
  int totalTransfer = 0;

  @override
  void initState() {
    super.initState();
    load();
  }

  String _dateOnly(DateTime d) {
    final y = d.year.toString();
    final m = d.month.toString().padLeft(2, '0');
    final dd = d.day.toString().padLeft(2, '0');
    return "$y-$m-$dd";
  }

  String dateLabel(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    final yy = d.year.toString();
    return "$dd-$mm-$yy";
  }

  String rupiah(dynamic n) {
    final val = n is int ? n : int.tryParse(n.toString()) ?? 0;
    final s = val.toString();
    final out = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      final left = s.length - i;
      out.write(s[i]);
      if (left > 1 && left % 3 == 1) out.write('.');
    }
    return out.toString();
  }

  Future<void> pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selected,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() => selected = picked);
    load();
  }

  Future<void> load() async {
    final db = await DBHelper.db;
    final day = _dateOnly(selected);

    final result = await db.query(
      "queue",
      where: "status = ? AND queue_date = ? AND paid_at IS NOT NULL",
      whereArgs: ["paid", day],
      orderBy: "paid_at DESC, queue_no DESC",
    );

    int all = 0, cash = 0, qris = 0, tf = 0;

    for (final r in result) {
      final price = (r["price"] ?? 0) is int ? (r["price"] ?? 0) as int : int.tryParse(r["price"].toString()) ?? 0;
      final method = (r["payment_method"] ?? "Cash").toString();
      all += price;
      if (method == "Cash") cash += price;
      if (method == "QRIS") qris += price;
      if (method == "Transfer") tf += price;
    }

    setState(() {
      paid = List<Map<String, dynamic>>.from(result);
      totalAll = all;
      totalCash = cash;
      totalQris = qris;
      totalTransfer = tf;
    });
  }

  Widget _card({required Widget child}) {
    return Card(
      color: const Color(0xFF1E1E1E),
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: child,
      ),
    );
  }

  Widget _row(String label, int value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: Colors.white.withOpacity(0.8))),
        Text("Rp ${rupiah(value)}", style: const TextStyle(color: Colors.white)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("Report Harian"),
        centerTitle: true,
        actions: [
          IconButton(onPressed: pickDate, icon: const Icon(Icons.calendar_month)),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Tanggal: ${dateLabel(selected)}", style: const TextStyle(color: Colors.white70)),
                  const SizedBox(height: 8),
                  const Text("Total Pemasukan", style: TextStyle(color: Colors.white70)),
                  const SizedBox(height: 6),
                  Text(
                    "Rp ${rupiah(totalAll)}",
                    style: const TextStyle(color: Colors.amber, fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  _row("Cash", totalCash),
                  const SizedBox(height: 6),
                  _row("QRIS", totalQris),
                  const SizedBox(height: 6),
                  _row("Transfer", totalTransfer),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text("Transaksi (Paid)", style: TextStyle(color: Colors.white.withOpacity(0.9), fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            if (paid.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.only(top: 40),
                  child: Text("Belum ada transaksi", style: TextStyle(color: Colors.white.withOpacity(0.7))),
                ),
              )
            else
              ...paid.map((q) {
                final no = (q["queue_no"] ?? "-").toString();
                final name = (q["customer_name"] ?? "-").toString();
                final service = (q["service_name"] ?? "-").toString();
                final method = (q["payment_method"] ?? "Cash").toString();
                final price = q["price"] ?? 0;

                return Card(
                  color: const Color(0xFF1E1E1E),
                  elevation: 6,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: ListTile(
                    leading: const Icon(Icons.receipt_long, color: Colors.amber),
                    title: Text("#$no • $name - $service", style: const TextStyle(color: Colors.white)),
                    subtitle: Text("$method • Rp ${rupiah(price)}", style: const TextStyle(color: Colors.white70)),
                    trailing: const Icon(Icons.check_circle, color: Colors.green),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}
