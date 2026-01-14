import 'package:flutter/material.dart';
import 'package:java_barbershop/pages/queue-form_page.dart';
import 'package:url_launcher/url_launcher.dart';
import '../db/db_helper.dart';
import '../models/queue_args.dart';
import 'queue_detail_page.dart';
import 'queue_form_page.dart';

class QueuePage extends StatefulWidget {
  const QueuePage({super.key});

  @override
  State<QueuePage> createState() => _QueuePageState();
}

class _QueuePageState extends State<QueuePage> {
  List<Map<String, dynamic>> queues = [];

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final db = await DBHelper.db;
    final result = await db.query(
      "queue",
      where: "status = ? AND queue_date = date('now')",
      whereArgs: ["waiting"],
      orderBy: "queue_no ASC",
    );
    setState(() {
      queues = List<Map<String, dynamic>>.from(result);
    });
  }

  Future<void> addQueue() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const QueueFormPage()),
    );
    load();
  }

  Future<void> deleteQueue(int id) async {
    final ok = await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text("Hapus Antrian?"),
            content: const Text("Yakin mau hapus antrian ini?"),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Batal")),
              ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text("Hapus")),
            ],
          ),
        ) ??
        false;

    if (!ok) return;

    final db = await DBHelper.db;
    await db.delete("queue", where: "id = ?", whereArgs: [id]);
    load();
  }

  String _normalizePhone(String input) {
    var p = input.trim().replaceAll(' ', '').replaceAll('-', '');
    if (p.isEmpty) return '';
    if (p.startsWith('+')) p = p.substring(1);
    if (p.startsWith('0')) p = '62${p.substring(1)}';
    if (!p.startsWith('62')) p = '62$p';
    return p;
  }

  Future<void> sendWA(Map<String, dynamic> q) async {
    final no = (q['queue_no'] ?? 0).toString();
    final name = (q['customer_name'] ?? '').toString();
    final phoneRaw = (q['phone'] ?? '').toString();
    final phone = _normalizePhone(phoneRaw);
    final service = (q['service_name'] ?? '').toString();
    final price = (q['price'] ?? 0).toString();

    if (phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No HP customer belum diisi")),
      );
      return;
    }

    final msg =
        "Halo $name, ini Java Barbershop 👋\n"
        "Antrian kamu sudah dipanggil.\n\n"
        "No. Antrian: #$no\n"
        "Layanan: $service\n"
        "Total: Rp $price\n\n"
        "Silakan menuju barber sekarang ya.\n"
        "Terima kasih.";

    final uri = Uri.parse("https://wa.me/$phone?text=${Uri.encodeComponent(msg)}");
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);

    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Gagal membuka WhatsApp")),
      );
    }
  }

  void openDetail(Map<String, dynamic> q) {
    final args = QueueArgs(
      queueId: q['id'] as int,
      queueNo: (q['queue_no'] ?? 0) is int ? (q['queue_no'] ?? 0) as int : int.tryParse(q['queue_no'].toString()) ?? 0,
      queueDate: (q['queue_date'] ?? '').toString(),
      customerName: (q['customer_name'] ?? '').toString(),
      phone: (q['phone'] ?? '').toString(),
      serviceId: (q['service_id'] ?? 0) as int,
      serviceName: (q['service_name'] ?? '').toString(),
      total: (q['price'] ?? 0) is int ? (q['price'] ?? 0) as int : int.tryParse(q['price'].toString()) ?? 0,
    );

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => QueueDetailPage(args: args)),
    ).then((_) => load());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: const Text("Antrian"), centerTitle: true),
      floatingActionButton: FloatingActionButton(
        onPressed: addQueue,
        child: const Icon(Icons.add),
      ),
      body: queues.isEmpty
          ? Center(
              child: Text(
                "Belum ada antrian hari ini",
                style: TextStyle(color: Colors.white.withOpacity(0.7)),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: queues.length,
              itemBuilder: (c, i) {
                final q = queues[i];
                final no = (q['queue_no'] ?? '').toString();
                final name = (q['customer_name'] ?? '-').toString();
                final service = (q['service_name'] ?? '-').toString();
                final price = (q['price'] ?? 0).toString();

                return Card(
                  elevation: 6,
                  color: const Color(0xFF1E1E1E),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: ListTile(
                    onTap: () => openDetail(q),
                    title: Text(
                      "$name • #$no",
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      "$service • Rp $price",
                      style: const TextStyle(color: Colors.white70),
                    ),
                    leading: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        color: Colors.amber.withOpacity(0.18),
                      ),
                      child: const Icon(Icons.people_alt_rounded, color: Colors.amber),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.chat, color: Colors.greenAccent),
                          onPressed: () => sendWA(q),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.redAccent),
                          onPressed: () => deleteQueue(q['id'] as int),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
