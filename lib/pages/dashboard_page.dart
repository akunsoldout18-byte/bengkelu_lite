import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../api/servis_api.dart';
import '../database/db_helper.dart';
import 'kendaraan_page.dart';
import 'servis_page.dart';
import 'profil_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {

  bool loading = true;

  int totalKendaraan = 0;
  int totalServis = 0;
  int totalPendapatan = 0;
  int servisHariIni = 0;

  final NumberFormat rupiah = NumberFormat.currency(
    locale: "id_ID",
    symbol: "Rp ",
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    loadDashboard();
  }

  Future<void> loadDashboard() async {

    if (mounted) {
      setState(() {
        loading = true;
      });
    }

    try {

      // ==========================
      // MODE ONLINE (MySQL)
      // ==========================

      final data = await ServisApi.getStatistik();

      totalKendaraan = data["total_kendaraan"] ?? 0;
      totalServis = data["total_servis"] ?? 0;
      totalPendapatan = data["total_biaya"] ?? 0;
      servisHariIni = data["servis_hari_ini"] ?? 0;

    } catch (_) {

      // ==========================
      // MODE OFFLINE (SQLite)
      // ==========================

      totalKendaraan =
          await DBHelper.instance.totalKendaraan();

      totalServis =
          await DBHelper.instance.totalServis();

      totalPendapatan =
          await DBHelper.instance.totalPendapatan();

      servisHariIni = totalServis;
    }

    if (mounted) {
      setState(() {
        loading = false;
      });
    }
  }

  Widget cardStat(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {

    return Card(
      elevation: 5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [

            CircleAvatar(
              radius: 28,
              backgroundColor: color,
              child: Icon(
                icon,
                color: Colors.white,
              ),
            ),

            const SizedBox(width: 18),

            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [

                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                ],
              ),
            ),

          ],
        ),
      ),
    );
  }

  Widget menuButton(
    String title,
    IconData icon,
    Color color,
    Widget page,
  ) {

    return SizedBox(
      width: double.infinity,
      height: 55,

      child: ElevatedButton.icon(

        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
        ),

        onPressed: () async {

          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => page,
            ),
          );

          await loadDashboard();

        },

        icon: Icon(icon),

        label: Text(title),

      ),
    );
  }

    @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("BengkelKu"),
        centerTitle: true,
      ),

      body: loading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : RefreshIndicator(

              onRefresh: loadDashboard,

              child: ListView(

                padding: const EdgeInsets.all(18),

                children: [

                  cardStat(
                    "Jumlah Kendaraan",
                    totalKendaraan.toString(),
                    Icons.directions_car,
                    Colors.blue,
                  ),

                  cardStat(
                    "Jumlah Servis",
                    totalServis.toString(),
                    Icons.build,
                    Colors.orange,
                  ),

                  cardStat(
                    "Total Pendapatan",
                    rupiah.format(totalPendapatan),
                    Icons.payments,
                    Colors.green,
                  ),

                  cardStat(
                    "Servis Hari Ini",
                    servisHariIni.toString(),
                    Icons.today,
                    Colors.purple,
                  ),

                  const SizedBox(height: 30),

                  menuButton(
                    "Data Kendaraan",
                    Icons.directions_car,
                    Colors.blue,
                    const KendaraanPage(),
                  ),

                  const SizedBox(height: 15),

                  menuButton(
                    "Data Servis",
                    Icons.build,
                    Colors.orange,
                    const ServisPage(),
                  ),

                  const SizedBox(height: 15),

                  menuButton(
                    "Profil Aplikasi",
                    Icons.person,
                    Colors.teal,
                    const ProfilPage(),
                  ),

                  const SizedBox(height: 30),

                ],

              ),

            ),

    );

  }

}