import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/admin_auth_provider.dart';
import 'providers/gear_provider.dart';
import 'screens/catalog_screen.dart';
import 'screens/rental_history_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => GearProvider()..load()),
        ChangeNotifierProvider(
          create: (_) => AdminAuthProvider()..initialize(),
        ),
      ],
      child: const GearinApp(),
    ),
  );
}

class GearinApp extends StatelessWidget {
  const GearinApp({super.key});

  @override
  Widget build(BuildContext context) {
    const ink = Color(0xFF202923);
    return MaterialApp(
      title: 'GEARIN',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F6F1),
        colorScheme: ColorScheme.fromSeed(
          seedColor: ink,
          primary: ink,
          secondary: const Color(0xFFC9EF55),
          surface: Colors.white,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF5F6F1),
          foregroundColor: ink,
          elevation: 0,
          surfaceTintColor: Colors.transparent,
        ),
      ),
      home: const GearinShell(),
    );
  }
}

class GearinShell extends StatefulWidget {
  const GearinShell({super.key});

  @override
  State<GearinShell> createState() => _GearinShellState();
}

class _GearinShellState extends State<GearinShell> {
  int _selectedIndex = 0;
  AdminAuthProvider? _adminAuth;

  static const _screens = [CatalogScreen(), RentalHistoryScreen()];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final adminAuth = context.read<AdminAuthProvider>();
    if (_adminAuth == adminAuth) return;
    _adminAuth?.removeListener(_onAdminAuthChanged);
    _adminAuth = adminAuth..addListener(_onAdminAuthChanged);
  }

  @override
  void dispose() {
    _adminAuth?.removeListener(_onAdminAuthChanged);
    super.dispose();
  }

  void _onAdminAuthChanged() {
    if (!mounted) return;
    setState(() {
      if (!_adminAuth!.isAuthenticated) _selectedIndex = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.watch<AdminAuthProvider>().isAuthenticated;
    final screens = isAdmin ? _screens : [_screens.first];

    return Scaffold(
      body: IndexedStack(
        index: isAdmin ? _selectedIndex : 0,
        children: screens,
      ),
      bottomNavigationBar: isAdmin
          ? NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (index) =>
                  setState(() => _selectedIndex = index),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.inventory_2_outlined),
                  selectedIcon: Icon(Icons.inventory_2),
                  label: 'Katalog',
                ),
                NavigationDestination(
                  icon: Icon(Icons.assignment_outlined),
                  selectedIcon: Icon(Icons.assignment),
                  label: 'Peminjaman',
                ),
              ],
            )
          : null,
    );
  }
}
