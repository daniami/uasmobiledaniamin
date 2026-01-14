import 'package:flutter/material.dart';
import '../db/db_helper.dart';
import '../models/queue_args.dart';
import 'report_page.dart';

class PaymentPage extends StatefulWidget {
  final QueueArgs args;
  const PaymentPage({super.key, required this.args});

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  String method = "Cash";

  Future<void> markPaid() async {
    final db = await DBHelper.db;
    await db.update(
      "queue",
      {
        "status": "paid",
        "payment_method": method,
        "paid_at": DateTime.now().toIso8601String(),
      },
      where: "id = ?",
      whereArgs: [widget.args.queueId],
    );

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const ReportPage()),
      (route) => route.isFirst,
    );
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

  Widget _methodChip(String text, IconData icon) {
    final selected = method == text;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => setState(() => method = text),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: selected ? Colors.amber.withOpacity(0.18) : Colors.white.withOpacity(0.06),
            border: Border.all(color: selected ? Colors.amber : Colors.white.withOpacity(0.10)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: selected ? Colors.amber : Colors.white70, size: 20),
              const SizedBox(height: 6),
              Text(
                text,
                style: TextStyle(
                  color: selected ? Colors.amber : Colors.white70,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.args;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: const Text("Payment"), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _card(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("No. Antrian", style: TextStyle(color: Colors.white70)),
                Text("#${a.queueNo}", style: const TextStyle(color: Colors.amber, fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(a.customerName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text(a.serviceName, style: const TextStyle(color: Colors.white70)),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Total", style: TextStyle(color: Colors.white70)),
                    Text("Rp ${rupiah(a.total)}", style: const TextStyle(color: Colors.amber, fontSize: 18, fontWeight: FontWeight.bold)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Metode Pembayaran", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _methodChip("Cash", Icons.payments),
                    const SizedBox(width: 10),
                    _methodChip("QRIS", Icons.qr_code),
                    const SizedBox(width: 10),
                    _methodChip("Transfer", Icons.account_balance),
                  ],
                ),
              ],
            ),
          ),
          if (method == "QRIS") ...[
            const SizedBox(height: 12),
            _card(
              child: Column(
                children: [
                  const Text("Scan QRIS", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.asset(
                      "assets/qris.png",
                      width: 240,
                      height: 240,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 240,
                        height: 240,
                        color: Colors.white.withOpacity(0.08),
                        alignment: Alignment.center,
                        child: const Text(
                          "QRIS tidak ditemukan\nassets/qris.png",
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white70),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 90),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: SizedBox(
          height: 52,
          child: ElevatedButton.icon(
            icon: const Icon(Icons.check_circle_outline),
            label: Text(method == "QRIS" ? "Sudah Scan • Rp ${rupiah(a.total)}" : "Bayar • Rp ${rupiah(a.total)}"),
            onPressed: markPaid,
          ),
        ),
      ),
    );
  }
}
