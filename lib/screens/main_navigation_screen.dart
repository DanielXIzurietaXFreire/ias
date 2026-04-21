import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/event_service.dart';
import '../models/user.dart';
import 'dashboard_screen.dart';
import 'cameras_screen.dart';
import 'events_screen.dart';
import 'profile_screen.dart';
import 'manage_users_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;

  // Lista de pantallas fijas según el rol para evitar que se reconstruyan innecesariamente
  late List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _initScreens();
  }

  void _initScreens() {
    _screens = [
      const DashboardScreen(),
      const CamerasScreen(),
      const EventsScreen(),
    ];

    if (AuthService.currentUser?.role == UserRole.superadmin) {
      _screens.add(const ManageUsersScreen());
    }

    _screens.add(const ProfileScreen());
  }

  @override
  Widget build(BuildContext context) {
    final bool isSuperAdmin = AuthService.currentUser?.role == UserRole.superadmin;

    // Si el número de pantallas no coincide con el rol actual (por ejemplo, cambio de sesión), reinicializar
    int expectedCount = isSuperAdmin ? 5 : 4;
    if (_screens.length != expectedCount) {
      _initScreens();
    }

    if (_selectedIndex >= _screens.length) {
      _selectedIndex = _screens.length - 1;
    }

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(15),
              blurRadius: 10,
              offset: const Offset(0, -5),
            )
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (index) => setState(() => _selectedIndex = index),
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: const Color(0xFFD32F2F),
          unselectedItemColor: Colors.grey,
          showUnselectedLabels: true,
          elevation: 0,
          items: [
            const BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_outlined),
              activeIcon: Icon(Icons.dashboard),
              label: 'Dashboard',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.videocam_outlined),
              activeIcon: Icon(Icons.videocam),
              label: 'Cámaras',
            ),
            BottomNavigationBarItem(
              icon: StreamBuilder<int>(
                stream: EventService.getPendingEventsCountStream(),
                builder: (context, snapshot) {
                  int count = snapshot.data ?? 0;
                  return Badge(
                    label: Text(count.toString()),
                    isLabelVisible: count > 0,
                    backgroundColor: const Color(0xFFD32F2F),
                    child: const Icon(Icons.notifications_outlined),
                  );
                },
              ),
              activeIcon: StreamBuilder<int>(
                stream: EventService.getPendingEventsCountStream(),
                builder: (context, snapshot) {
                  int count = snapshot.data ?? 0;
                  return Badge(
                    label: Text(count.toString()),
                    isLabelVisible: count > 0,
                    backgroundColor: const Color(0xFFD32F2F),
                    child: const Icon(Icons.notifications),
                  );
                },
              ),
              label: 'Eventos',
            ),
            if (isSuperAdmin)
              const BottomNavigationBarItem(
                icon: Icon(Icons.people_outline),
                activeIcon: Icon(Icons.people),
                label: 'Usuarios',
              ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: 'Perfil',
            ),
          ],
        ),
      ),
    );
  }
}
