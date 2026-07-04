import 'package:flutter/material.dart';

import '../api/kendaraan_api.dart';
import '../api/servis_api.dart';
import '../database/db_helper.dart';

class TambahServisPage extends StatefulWidget {
  const TambahServisPage({super.key});

  @override
  State<TambahServisPage> createState() =>
      _TambahServisPageState();
}

class _TambahServisPageState
    extends State<TambahServisPage> {

  List<Map<String, dynamic>> kendaraan = [];

  Map<String, dynamic>? selectedKendaraan;

  final jenisController = TextEditingController();
  final tanggalController = TextEditingController();
  final biayaController = TextEditingController();

  bool loading = false;

  @override
  void initState() {
    super.initState();
    loadKendaraan();
  }

  @override
  void dispose() {
    jenisController.dispose();
    tanggalController.dispose();
    biayaController.dispose();
    super.dispose();
  }

  Future<void> loadKendaraan() async {

    try {

      final apiData =
          await KendaraanApi.getKendaraan();

      kendaraan =
          List<Map<String, dynamic>>.from(apiData);

      await DBHelper.instance
          .replaceAllKendaraan(kendaraan);

    } catch (_) {

      kendaraan =
          await DBHelper.instance.getKendaraan();

    }

    if (mounted) {
      setState(() {});
    }
  }

  Future<void> pilihTanggal() async {

    final hasil = await showDatePicker(
      context: context,
      firstDate: DateTime(2024),
      lastDate: DateTime(2035),
      initialDate: DateTime.now(),
    );

    if (hasil != null) {

      tanggalController.text =
          hasil.toIso8601String().split("T")[0];

    }
  }

  Future<void> simpan() async {

    if (selectedKendaraan == null ||
        jenisController.text.trim().isEmpty ||
        tanggalController.text.trim().isEmpty ||
        biayaController.text.trim().isEmpty) {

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

      final id =
          DateTime.now().millisecondsSinceEpoch;

      final data = {
        "id": id,
        "kendaraan_id":
            selectedKendaraan!["id"],
        "jenis_servis":
            jenisController.text.trim(),
        "tanggal":
            tanggalController.text.trim(),
        "biaya":
            int.parse(biayaController.text),
      };

      // ==========================
      // SQLite
      // ==========================

      await DBHelper.instance.insertServis(
        data,
      );

      // ==========================
      // MySQL
      // ==========================

      try {

        await ServisApi.insertServis(
          kendaraanId:
              selectedKendaraan!["id"].toString(),
          jenisServis:
              jenisController.text.trim(),
          tanggal:
              tanggalController.text.trim(),
          biaya:
              biayaController.text.trim(),
        );

      } catch (_) {
        // Offline
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.green,
          content: Text(
            "Data servis berhasil disimpan",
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

    @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Tambah Servis"),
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
                  Icons.build_circle,
                  size: 80,
                  color: Colors.orange,
                ),

                const SizedBox(height: 20),

                DropdownButtonFormField<Map<String, dynamic>>(
                  value: selectedKendaraan,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: "Pilih Kendaraan",
                    prefixIcon: const Icon(
                      Icons.directions_car,
                    ),
                    border: OutlineInputBorder(
                      borderRadius:
                          BorderRadius.circular(15),
                    ),
                  ),
                  items: kendaraan.map((item) {
                    return DropdownMenuItem(
                      value: item,
                      child: Text(
                        "${item["nama"]} (${item["plat"]})",
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedKendaraan = value;
                    });
                  },
                ),

                const SizedBox(height: 15),

                TextField(
                  controller: jenisController,
                  decoration: InputDecoration(
                    labelText: "Jenis Servis",
                    prefixIcon: const Icon(
                      Icons.miscellaneous_services,
                    ),
                    border: OutlineInputBorder(
                      borderRadius:
                          BorderRadius.circular(15),
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                TextField(
                  controller: tanggalController,
                  readOnly: true,
                  onTap: pilihTanggal,
                  decoration: InputDecoration(
                    labelText: "Tanggal Servis",
                    prefixIcon: const Icon(
                      Icons.calendar_today,
                    ),
                    suffixIcon: const Icon(
                      Icons.date_range,
                    ),
                    border: OutlineInputBorder(
                      borderRadius:
                          BorderRadius.circular(15),
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                TextField(
                  controller: biayaController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: "Biaya Servis",
                    prefixIcon: const Icon(
                      Icons.payments,
                    ),
                    border: OutlineInputBorder(
                      borderRadius:
                          BorderRadius.circular(15),
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed:
                        loading ? null : simpan,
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
                          : "Simpan Data Servis",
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