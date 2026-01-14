import 'package:flutter/material.dart';
import '../db/db_helper.dart';

class ServicePage extends StatefulWidget {
  const ServicePage({super.key});

  @override
  State<ServicePage> createState() => _ServicePageState();
}

class _ServicePageState extends State<ServicePage> {
  List<Map<String, dynamic>> services = [];

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final db = await DBHelper.db;
    final result = await db.query("services", orderBy: "id ASC");
    setState(() {
      services = List<Map<String, dynamic>>.from(result);
    });
  }

  Future<void> openForm({Map<String, dynamic>? service}) async {
    final nameC = TextEditingController(text: service?['name']?.toString() ?? '');
    final priceC = TextEditingController(
      text: service == null ? '' : (service['price'] ?? 0).toString(),
    );

    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(service == null ? "Tambah Layanan" : "Edit Layanan"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameC,
              decoration: const InputDecoration(labelText: "Nama Layanan"),
            ),
            TextField(
              controller: priceC,
              decoration: const InputDecoration(labelText: "Harga"),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Batal")),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text("Simpan")),
        ],
      ),
    );

    if (ok != true) return;

    final db = await DBHelper.db;
    final data = {
      "name": nameC.text.trim(),
      "price": int.tryParse(priceC.text) ?? 0,
    };

    if (service == null) {
      await db.insert("services", data);
    } else {
      await db.update("services", data, where: "id = ?", whereArgs: [service['id']]);
    }

    load();
  }

  Future<void> deleteService(int id) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Hapus Layanan?"),
        content: const Text("Yakin mau hapus layanan ini?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Batal")),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text("Hapus")),
        ],
      ),
    );

    if (ok != true) return;

    final db = await DBHelper.db;
    await db.delete("services", where: "id = ?", whereArgs: [id]);
    load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: const Text("Layanan"), centerTitle: true),
      floatingActionButton: FloatingActionButton(
        onPressed: () => openForm(),
        child: const Icon(Icons.add),
      ),
      body: services.isEmpty
          ? Center(
              child: Text(
                "Belum ada layanan",
                style: TextStyle(color: Colors.white.withOpacity(0.7)),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: services.length,
              itemBuilder: (c, i) {
                final s = services[i];
                final name = (s['name'] ?? '').toString();
                final price = (s['price'] ?? 0).toString();

                return Card(
                  elevation: 6,
                  color: const Color(0xFF1E1E1E),
                  surfaceTintColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    title: Text(
                      name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      "Rp $price",
                      style: const TextStyle(color: Colors.white70),
                    ),
                    leading: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        color: Colors.amber.withOpacity(0.18),
                      ),
                      child: const Icon(Icons.content_cut_rounded, color: Colors.amber),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.amber),
                          onPressed: () => openForm(service: s),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.redAccent),
                          onPressed: () => deleteService(s['id'] as int),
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
