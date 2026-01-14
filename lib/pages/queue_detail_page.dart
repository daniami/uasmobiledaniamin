import 'package:flutter/material.dart';
import '../models/queue_args.dart';
import 'payment_page.dart';

class QueueDetailPage extends StatelessWidget {
  final QueueArgs args;
  const QueueDetailPage({super.key, required this.args});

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: const Text("Detail Antrian"), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _card(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("No. Antrian", style: TextStyle(color: Colors.white70)),
                Text(
                  "#${args.queueNo}",
                  style: const TextStyle(color: Colors.amber, fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(args.customerName, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text(args.phone.isEmpty ? "No HP: -" : "No HP: ${args.phone}", style: const TextStyle(color: Colors.white70)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Layanan", style: TextStyle(color: Colors.white70)),
                const SizedBox(height: 6),
                Text(args.serviceName, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Divider(color: Colors.white.withOpacity(0.12), height: 1),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Total", style: TextStyle(color: Colors.white70)),
                    Text(
                      "Rp ${rupiah(args.total)}",
                      style: const TextStyle(color: Colors.amber, fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 52,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.payment),
              label: const Text("Menuju Pembayaran"),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => PaymentPage(args: args)),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
