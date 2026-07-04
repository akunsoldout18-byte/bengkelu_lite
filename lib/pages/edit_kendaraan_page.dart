import 'package:flutter/material.dart';

import '../api/kendaraan_api.dart';
import '../database/db_helper.dart';

class EditKendaraanPage extends StatefulWidget {
  final Map<String, dynamic> data;

  const EditKendaraanPage({
    super.key,
    required this.data,
  });

  @override
  State<EditKendaraanPage> createState() => _EditKendaraanPageState();
}

class _EditKendaraanPageState extends State<EditKendaraanPage> {
  late TextEditingController namaController;
  late TextEditingController merkController;
  late TextEditingController platController;
  late TextEditingController tahunController;

  bool loading = false;

  @override
  void initState() {
    super.initState();

    namaController =
        TextEditingController(text: widget.data["nama"].toString());

    merkController =
        TextEditingController(text: widget.data["merk"].toString());

    platController =
        TextEditingController(text: widget.data["plat"].toString());

    tahunController =
        TextEditingController(text: widget.data["tahun"].toString());
  }

  Future<void> update() async {
    if (namaController.text.isEmpty ||
        merkController.text.isEmpty ||
        platController.text.isEmpty ||
        tahunController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Semua data wajib diisi"),
        ),
      );
      return;
    }

    setState(() {
      loading = true;
    });

    try {
      // Update SQLite
      await DBHelper.instance.updateKendaraan(
        widget.data["id"],
        {
          "nama": namaController.text,
          "merk": merkController.text,
          "plat": platController.text,
          "tahun": int.parse(tahunController.text),
        },
      );

      // Update MySQL
      await KendaraanApi.updateKendaraan(
        id: widget.data["id"].toString(),
        nama: namaController.text,
        merk: merkController.text,
        plat: platController.text,
        tahun: tahunController.text,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.green,
          content: Text("Data berhasil diperbarui"),
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text("Terjadi kesalahan: $e"),
        ),
      );
    }

    setState(() {
      loading = false;
    });
  }

  InputDecoration input(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Kendaraan"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Card(
          elevation: 8,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const Icon(
                  Icons.edit,
                  size: 80,
                  color: Colors.orange,
                ),
                const SizedBox(height: 20),

                TextField(
                  controller: namaController,
                  decoration: input(
                    "Nama Kendaraan",
                    Icons.directions_car,
                  ),
                ),

                const SizedBox(height: 15),

                TextField(
                  controller: merkController,
                  decoration: input(
                    "Merk",
                    Icons.business,
                  ),
                ),

                const SizedBox(height: 15),

                TextField(
                  controller: platController,
                  decoration: input(
                    "Plat Nomor",
                    Icons.pin,
                  ),
                ),

                const SizedBox(height: 15),

                TextField(
                  controller: tahunController,
                  keyboardType: TextInputType.number,
                  decoration: input(
                    "Tahun",
                    Icons.calendar_today,
                  ),
                ),

                const SizedBox(height: 30),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: loading ? null : update,
                    icon: loading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.save),
                    label: Text(
                      loading ? "Menyimpan..." : "Update",
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}