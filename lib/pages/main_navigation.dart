import 'package:flutter/material.dart';

import 'dashboard_page.dart';
import 'kendaraan_page.dart';
import 'servis_page.dart';
import 'profil_page.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() =>
      _MainNavigationState();
}

class _MainNavigationState
    extends State<MainNavigation> {

  int currentIndex = 0;

  final List<Widget> pages = const [

    DashboardPage(),

    KendaraanPage(),

    ServisPage(),

    ProfilPage(),

  ];

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      body: pages[currentIndex],

      bottomNavigationBar: NavigationBar(

        selectedIndex: currentIndex,

        onDestinationSelected: (index) {

          setState(() {

            currentIndex = index;

          });

        },

        destinations: const [

          NavigationDestination(

            icon: Icon(Icons.dashboard),

            label: "Dashboard",

          ),

          NavigationDestination(

            icon: Icon(Icons.directions_car),

            label: "Kendaraan",

          ),

          NavigationDestination(

            icon: Icon(Icons.build),

            label: "Servis",

          ),

          NavigationDestination(

            icon: Icon(Icons.person),

            label: "Profil",

          ),

        ],
      ),

    );

  }

}

