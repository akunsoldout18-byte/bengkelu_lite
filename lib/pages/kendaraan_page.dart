import 'package:flutter/material.dart';

import '../api/kendaraan_api.dart';
import '../database/db_helper.dart';
import 'edit_kendaraan_page.dart';
import 'tambah_kendaraan_page.dart';

class KendaraanPage extends StatefulWidget {
  const KendaraanPage({super.key});

  @override
  State<KendaraanPage> createState() => _KendaraanPageState();
}

class _KendaraanPageState extends State<KendaraanPage> {
  List<Map<String, dynamic>> kendaraan = [];
  List<Map<String, dynamic>> filterKendaraan = [];

  final TextEditingController searchController =
      TextEditingController();

  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> loadData() async {
    if (mounted) {
      setState(() {
        loading = true;
      });
    }

    try {
      // Ambil data dari API
      final apiData = await KendaraanApi.getKendaraan();

      kendaraan = List<Map<String, dynamic>>.from(apiData);

      // Sinkronkan ke SQLite
      await DBHelper.instance.replaceAllKendaraan(kendaraan);
    } catch (e) {
      // Jika offline, gunakan SQLite
      kendaraan = await DBHelper.instance.getKendaraan();
    }

    filterKendaraan = List.from(kendaraan);

    if (mounted) {
      setState(() {
        loading = false;
      });
    }
  }

  void cari(String keyword) {
    if (keyword.trim().isEmpty) {
      filterKendaraan = List.from(kendaraan);
    } else {
      filterKendaraan = kendaraan.where((item) {
        final nama =
            item["nama"].toString().toLowerCase();

        final merk =
            item["merk"].toString().toLowerCase();

        final plat =
            item["plat"].toString().toLowerCase();

        return nama.contains(keyword.toLowerCase()) ||
            merk.contains(keyword.toLowerCase()) ||
            plat.contains(keyword.toLowerCase());
      }).toList();
    }

    if (mounted) {
      setState(() {});
    }
  }

  Future<void> hapus(
      Map<String, dynamic> data) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text("Konfirmasi"),
          content: const Text(
            "Apakah yakin ingin menghapus kendaraan ini?",
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(context, false),
              child: const Text("Batal"),
            ),
            ElevatedButton(
              onPressed: () =>
                  Navigator.pop(context, true),
              child: const Text("Hapus"),
            ),
          ],
        );
      },
    );

    if (konfirmasi != true) return;

    try {
      // Hapus dari SQLite
      await DBHelper.instance.deleteKendaraan(
        int.parse(data["id"].toString()),
      );

      // Coba hapus dari server
      try {
        await KendaraanApi.deleteKendaraan(
          data["id"].toString(),
        );
      } catch (_) {
        // Abaikan jika offline
      }

      await loadData();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.green,
          content: Text(
            "Data kendaraan berhasil dihapus",
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text(e.toString()),
        ),
      );
    }
  }

    @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Data Kendaraan"),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const TambahKendaraanPage(),
            ),
          );

          await loadData();
        },
      ),
      body: loading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : Column(
              children: [

                Padding(
                  padding: const EdgeInsets.all(15),
                  child: TextField(
                    controller: searchController,
                    onChanged: cari,
                    decoration: InputDecoration(
                      hintText: "Cari kendaraan...",
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                searchController.clear();
                                cari("");
                              },
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(15),
                      ),
                    ),
                  ),
                ),

                Expanded(
                  child: RefreshIndicator(
                    onRefresh: loadData,
                    child: filterKendaraan.isEmpty
                        ? ListView(
                            children: const [
                              SizedBox(height: 120),
                              Icon(
                                Icons.directions_car,
                                size: 80,
                                color: Colors.grey,
                              ),
                              SizedBox(height: 20),
                              Center(
                                child: Text(
                                  "Belum ada data kendaraan",
                                  style: TextStyle(
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                            ],
                          )
                        : ListView.builder(
                            itemCount:
                                filterKendaraan.length,
                            itemBuilder:
                                (context, index) {
                              final data =
                                  filterKendaraan[index];

                              return Card(
                                margin:
                                    const EdgeInsets.symmetric(
                                  horizontal: 15,
                                  vertical: 8,
                                ),
                                elevation: 4,
                                shape:
                                    RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(
                                          15),
                                ),
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor:
                                        Colors.blue,
                                    child: Text(
                                      data["nama"]
                                          .toString()[0]
                                          .toUpperCase(),
                                      style:
                                          const TextStyle(
                                        color:
                                            Colors.white,
                                        fontWeight:
                                            FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  title: Text(
                                    data["nama"],
                                    style:
                                        const TextStyle(
                                      fontWeight:
                                          FontWeight.bold,
                                    ),
                                  ),
                                  subtitle: Padding(
                                    padding:
                                        const EdgeInsets.only(
                                      top: 5,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment
                                              .start,
                                      children: [
                                        Text(
                                            "Merk : ${data["merk"]}"),
                                        Text(
                                            "Plat : ${data["plat"]}"),
                                        Text(
                                            "Tahun : ${data["tahun"]}"),
                                      ],
                                    ),
                                  ),
                                  trailing: SizedBox(
                                    width: 95,
                                    child: Row(
                                      children: [
                                        IconButton(
                                          icon:
                                              const Icon(
                                            Icons.edit,
                                            color: Colors
                                                .orange,
                                          ),
                                          onPressed:
                                              () async {
                                            await Navigator
                                                .push(
                                              context,
                                              MaterialPageRoute(
                                                builder:
                                                    (_) =>
                                                        EditKendaraanPage(
                                                  data:
                                                      data,
                                                ),
                                              ),
                                            );

                                            await loadData();
                                          },
                                        ),
                                        IconButton(
                                          icon:
                                              const Icon(
                                            Icons.delete,
                                            color:
                                                Colors.red,
                                          ),
                                          onPressed:
                                              () async {
                                            await hapus(
                                                data);
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ),
              ],
            ),
    );
  }
}