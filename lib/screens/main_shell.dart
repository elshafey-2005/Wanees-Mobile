import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../services/map_service.dart';
import 'account_screen.dart';
import 'home_screen.dart';
import 'map_screen.dart';
import 'requests_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _i = 0;
  AirportPlace? _selectedPlace;

  void _handlePlaceSelected(AirportPlace place) {
    setState(() {
      _selectedPlace = place;
      _i = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _i, children: [
        HomeScreen(
          onOpenMap: () => setState(() => _i = 1),
          onSelectPlace: _handlePlaceSelected,
        ),
        MapScreen(initialPlace: _selectedPlace),
        const RequestsScreen(),
        const AccountScreen(),
      ]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _i,
        backgroundColor: Colors.white,
        indicatorColor: Colors.transparent,
        onDestinationSelected: (v) => setState(() => _i = v),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_outlined, color: AppColors.muted),
              selectedIcon: Icon(Icons.home, color: AppColors.navy),
              label: 'الرئيسية'),
          NavigationDestination(
              icon: Icon(Icons.map_outlined, color: AppColors.muted),
              selectedIcon: Icon(Icons.map, color: AppColors.navy),
              label: 'الخريطة'),
          NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined, color: AppColors.muted),
              selectedIcon: Icon(Icons.receipt_long, color: AppColors.navy),
              label: 'طلباتي'),
          NavigationDestination(
              icon: Icon(Icons.person_outline, color: AppColors.muted),
              selectedIcon: Icon(Icons.person, color: AppColors.navy),
              label: 'حسابي'),
        ],
      ),
    );
  }
}
