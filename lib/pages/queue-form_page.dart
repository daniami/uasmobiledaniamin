import 'package:flutter/material.dart';
import '../db/db_helper.dart';

class QueueFormPage extends StatefulWidget {
  const QueueFormPage({super.key});

  @override
  State<QueueFormPage> createState() => _QueueFormPageState();
}

class _QueueFormPageState extends State<QueueFormPage> {
  final nameC = TextEditingController();
  final phoneC = TextEditingController();

  List<Map<String, dynamic>> services = [];
  int? selectedServiceId;
  String selectedServiceName = "";
  int selectedPrice = 0;

  @override
  void initState() {
    super.initState();
    loadServices();
  }

  String _today() {
    final now = DateTime.now();
    final y = now.year.toString();
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    return "$y-$m-$d";
  }

  Future<void> loadServices() async {
    final db = await DBHelper.db;
    final result = await db.query("services", orderBy: "id ASC");
    setState(() {
      services = List<Map<String, dynamic>>.from(result);
    });
  }

  Future<int> _nextQueueNo(String date) async {
    final db = await DBHelper.db;
    final rows = await db.rawQuery(
      "SELECT MAX(queue_no) as mx FROM queue WHERE queue_date = ?",
      [date],
    );
    final mx = rows.isNotEmpty ? rows.first["mx"] : null;
    final maxNo = mx == null ? 0 : (mx is int ? mx : int.tryParse(mx.toString()) ?? 0);
    return maxNo + 1;
  }

  Future<void> save() async {
    final name = nameC.text.trim();
    final phone = phoneC.text.trim();

    if (name.isEmpty || selectedServiceId == null) return;

    final date = _today();
    final no = await _nextQueueNo(date);
    final now = DateTime.now().toIso8601String();

    final db = await DBHelper.db;
    await db.insert("queue", {
      "queue_no": no,
      "queue_date": date,
      "created_at": now,
      "customer_name": name,
      "phone": phone,
      "service_id": selectedServiceId,
      "service_name": selectedServiceName,
      "price": selectedPrice,
      "status": "waiting",
      "payment_method": null,
      "paid_at": null,
    });

    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: const Text("Ambil Antrian"), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: nameC,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              labelText: "Nama",
              labelStyle: const TextStyle(color: Colors.white70),
              filled: true,
              fillColor: const Color(0xFF1E1E1E),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: phoneC,
            keyboardType: TextInputType.phone,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              labelText: "No HP / WhatsApp",
              labelStyle: const TextStyle(color: Colors.white70),
              filled: true,
              fillColor: const Color(0xFF1E1E1E),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            value: selectedServiceId,
            dropdownColor: const Color(0xFF1E1E1E),
            items: services
                .map(
                  (s) => DropdownMenuItem<int>(
                    value: s['id'] as int,
                    child: Text(
                      "${s['name']} - Rp ${s['price']}",
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                )
                .toList(),
            onChanged: (id) {
              if (id == null) return;
              final s = services.firstWhere((e) => e['id'] == id);
              setState(() {
                selectedServiceId = id;
                selectedServiceName = (s['name'] ?? '').toString();
                selectedPrice = (s['price'] ?? 0) is int ? (s['price'] ?? 0) as int : int.tryParse(s['price'].toString()) ?? 0;
              });
            },
            decoration: InputDecoration(
              labelText: "Pilih Layanan",
              labelStyle: const TextStyle(color: Colors.white70),
              filled: true,
              fillColor: const Color(0xFF1E1E1E),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            color: const Color(0xFF1E1E1E),
            elevation: 6,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Total", style: TextStyle(color: Colors.white70)),
                  Text(
                    "Rp $selectedPrice",
                    style: const TextStyle(color: Colors.amber, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: save,
              child: const Text("SIMPAN ANTRIAN"),
            ),
          )
        ],
      ),
    );
  }
}
