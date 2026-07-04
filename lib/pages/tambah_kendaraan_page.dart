import 'package:flutter/material.dart';

import '../api/kendaraan_api.dart';
import '../database/db_helper.dart';

class TambahKendaraanPage extends StatefulWidget {
  const TambahKendaraanPage({super.key});

  @override
  State<TambahKendaraanPage> createState() =>
      _TambahKendaraanPageState();
}

class _TambahKendaraanPageState
    extends State<TambahKendaraanPage> {

  final namaController = TextEditingController();
  final merkController = TextEditingController();
  final platController = TextEditingController();
  final tahunController = TextEditingController();

  bool loading = false;

  @override
  void dispose() {
    namaController.dispose();
    merkController.dispose();
    platController.dispose();
    tahunController.dispose();
    super.dispose();
  }

  Future<void> simpan() async {

    if (namaController.text.trim().isEmpty ||
        merkController.text.trim().isEmpty ||
        platController.text.trim().isEmpty ||
        tahunController.text.trim().isEmpty) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.orange,
          content: Text(
            "Semua data wajib diisi.",
          ),
        ),
      );

      return;
    }

    setState(() {
      loading = true;
    });

    try {

      int id = DateTime.now()
          .millisecondsSinceEpoch;

      // ===========================
      // Simpan ke SQLite
      // ===========================

      await DBHelper.instance.insertKendaraan(
        {
          "id": id,
          "nama": namaController.text.trim(),
          "merk": merkController.text.trim(),
          "plat": platController.text.trim(),
          "tahun": int.parse(
            tahunController.text,
          ),
        },
      );

      // ===========================
      // Simpan ke Server
      // ===========================

      try {

        await KendaraanApi.insertKendaraan(
          nama: namaController.text.trim(),
          merk: merkController.text.trim(),
          plat: platController.text.trim(),
          tahun: tahunController.text.trim(),
        );

      } catch (_) {

        // Offline
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.green,
          content: Text(
            "Data kendaraan berhasil disimpan",
          ),
        ),
      );

      Navigator.pop(context, true);

    } catch (e) {

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text(e.toString()),
        ),
      );

    } finally {

      if (mounted) {
        setState(() {
          loading = false;
        });
      }

    }
  }

  InputDecoration dekorasi(
    String label,
    IconData icon,
  ) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      border: OutlineInputBorder(
        borderRadius:
            BorderRadius.circular(15),
      ),
    );
  }

    @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Tambah Kendaraan"),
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
                  Icons.directions_car,
                  size: 80,
                  color: Colors.blue,
                ),

                const SizedBox(height: 20),

                TextField(
                  controller: namaController,
                  textCapitalization:
                      TextCapitalization.words,
                  decoration: dekorasi(
                    "Nama Kendaraan",
                    Icons.drive_file_rename_outline,
                  ),
                ),

                const SizedBox(height: 15),

                TextField(
                  controller: merkController,
                  textCapitalization:
                      TextCapitalization.words,
                  decoration: dekorasi(
                    "Merk Kendaraan",
                    Icons.business,
                  ),
                ),

                const SizedBox(height: 15),

                TextField(
                  controller: platController,
                  textCapitalization:
                      TextCapitalization.characters,
                  decoration: dekorasi(
                    "Nomor Plat",
                    Icons.pin,
                  ),
                ),

                const SizedBox(height: 15),

                TextField(
                  controller: tahunController,
                  keyboardType: TextInputType.number,
                  decoration: dekorasi(
                    "Tahun Kendaraan",
                    Icons.calendar_today,
                  ),
                ),

                const SizedBox(height: 30),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: loading
                        ? null
                        : simpan,
                    icon: loading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child:
                                CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.save),
                    label: Text(
                      loading
                          ? "Menyimpan..."
                          : "Simpan Kendaraan",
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