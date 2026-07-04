import 'package:flutter/material.dart';

import '../api/servis_api.dart';
import '../database/db_helper.dart';
import '../utils/currency.dart';
import 'tambah_servis_page.dart';

class ServisPage extends StatefulWidget {
  const ServisPage({super.key});

  @override
  State<ServisPage> createState() => _ServisPageState();
}

class _ServisPageState extends State<ServisPage> {
  List<Map<String, dynamic>> servis = [];
  List<Map<String, dynamic>> filterServis = [];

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
      // ===========================
      // ONLINE
      // ===========================

      final apiData = await ServisApi.getServis();

      servis = List<Map<String, dynamic>>.from(apiData);

      // Sinkronkan ke SQLite
      await DBHelper.instance.replaceAllServis(servis);

    } catch (_) {

      // ===========================
      // OFFLINE
      // ===========================

      servis = await DBHelper.instance.getServis();
    }

    filterServis = List.from(servis);

    if (mounted) {
      setState(() {
        loading = false;
      });
    }
  }

  void cari(String keyword) {

    if (keyword.trim().isEmpty) {

      filterServis = List.from(servis);

    } else {

      filterServis = servis.where((item) {

        final nama =
            item["nama"].toString().toLowerCase();

        final jenis =
            item["jenis_servis"].toString().toLowerCase();

        return nama.contains(keyword.toLowerCase()) ||
            jenis.contains(keyword.toLowerCase());

      }).toList();

    }

    if (mounted) {
      setState(() {});
    }
  }

  Future<void> hapus(
    Map<String, dynamic> data,
  ) async {

    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text("Konfirmasi"),
          content: const Text(
            "Yakin ingin menghapus data servis ini?",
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

      // Hapus SQLite
      await DBHelper.instance.deleteServis(
        int.parse(data["id"].toString()),
      );

      // Coba hapus dari server
      try {

        await ServisApi.deleteServis(
          data["id"].toString(),
        );

      } catch (_) {}

      await loadData();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.green,
          content: Text(
            "Data servis berhasil dihapus",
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

  Widget cardServis(
    Map<String, dynamic> data,
  ) {
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 8,
      ),
      elevation: 5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: ListTile(
        leading: const CircleAvatar(
          radius: 25,
          child: Icon(Icons.build),
        ),
        title: Text(
          data["nama"] ?? "-",
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Text(
                  "Servis : ${data["jenis_servis"]}"),
              Text(
                  "Tanggal : ${data["tanggal"]}"),
              Text(
                Currency.rupiah(
                  int.parse(
                    data["biaya"].toString(),
                  ),
                ),
              ),
            ],
          ),
        ),
        trailing: IconButton(
          icon: const Icon(
            Icons.delete,
            color: Colors.red,
          ),
          onPressed: () => hapus(data),
        ),
      ),
    );
  }

    @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Data Servis"),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const TambahServisPage(),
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
                      hintText: "Cari data servis...",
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
                    child: filterServis.isEmpty
                        ? ListView(
                            children: const [
                              SizedBox(height: 180),
                              Icon(
                                Icons.build_circle_outlined,
                                size: 80,
                                color: Colors.grey,
                              ),
                              SizedBox(height: 15),
                              Center(
                                child: Text(
                                  "Belum ada data servis",
                                  style: TextStyle(
                                    fontSize: 18,
                                  ),
                                ),
                              ),
                            ],
                          )
                        : ListView.builder(
                            itemCount:
                                filterServis.length,
                            itemBuilder:
                                (context, index) {
                              return cardServis(
                                filterServis[index],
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