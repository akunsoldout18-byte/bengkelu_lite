import 'package:flutter/material.dart';

class ProfilPage extends StatelessWidget {
  const ProfilPage({super.key});

  Widget infoTile({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.blue.shade100,
          child: Icon(
            icon,
            color: Colors.blue,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(value),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Profil Aplikasi"),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [

          const CircleAvatar(
            radius: 60,
            backgroundColor: Colors.blue,
            child: Icon(
              Icons.garage,
              size: 65,
              color: Colors.white,
            ),
          ),

          const SizedBox(height: 20),

          const Center(
            child: Text(
              "BengkelKu",
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(height: 8),

          const Center(
            child: Text(
              "Aplikasi Manajemen Bengkel",
              style: TextStyle(
                color: Colors.grey,
                fontSize: 16,
              ),
            ),
          ),

          const SizedBox(height: 30),

          infoTile(
            icon: Icons.person,
            title: "Developer",
            value: "Bany",
          ),

          infoTile(
            icon: Icons.school,
            title: "Mata Kuliah",
            value: "Pemrograman Mobile",
          ),

          infoTile(
            icon: Icons.flutter_dash,
            title: "Framework",
            value: "Flutter",
          ),

          infoTile(
            icon: Icons.storage,
            title: "Database Lokal",
            value: "SQLite (sqflite)",
          ),

          infoTile(
            icon: Icons.cloud,
            title: "Database Server",
            value: "MySQL + PHP (mysqli)",
          ),

          infoTile(
            icon: Icons.api,
            title: "REST API",
            value: "PHP Native",
          ),

          infoTile(
            icon: Icons.phone_android,
            title: "Platform",
            value: "Android",
          ),

          infoTile(
            icon: Icons.code,
            title: "Bahasa Pemrograman",
            value: "Dart & PHP",
          ),

          const SizedBox(height: 25),

          const Divider(),

          const SizedBox(height: 15),

          const Center(
            child: Text(
              "Versi 1.0.0",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 17,
              ),
            ),
          ),

          const SizedBox(height: 10),

          const Center(
            child: Text(
              "© 2026 BengkelKu\nUniversitas - Tugas UAS Pemrograman Mobile",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey,
              ),
            ),
          ),

          const SizedBox(height: 20),

        ],
      ),
    );
  }
}