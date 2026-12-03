import 'package:flutter/material.dart';
import 'dashboard/dashboard_page.dart';
import 'pantau_hd/pantau_hd_page.dart';
import 'setelan/setelan_page.dart';
import 'shared/nephora_ui.dart';
import 'splash_screen/splash_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  static const Color primaryColor = Color(0xFF0077FF);
  static const Color navyColor = Color(0xFF0D1B34);
  static const Color textColor = Color(0xFF333333);
  static const Color backgroundColor = Color(0xFFFFFFFF);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nephora',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Poppins',
        scaffoldBackgroundColor: backgroundColor,
        colorScheme: const ColorScheme.light(
          primary: primaryColor,
          secondary: navyColor,
          onSurface: textColor,
          surface: backgroundColor,
        ),
      ),
      home: const SplashScreen(),
    );
  }
}

/// Shell sementara untuk menampilkan fitur Tiwi (Dashboard, Pantau HD, Setelan)
/// sebelum integrasi navbar utama & halaman Riwayat oleh Rani.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;
  int _profileRevision = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardPage(
        key: ValueKey('dashboard_$_profileRevision'),
        onOpenPantauHd: () => setState(() => _selectedIndex = 1),
        onOpenSetelan: () => setState(() => _selectedIndex = 2),
      ),
      PantauHdPage(
        key: ValueKey('pantau_$_profileRevision'),
        showBackButton: true,
        onBack: () => setState(() => _selectedIndex = 0),
      ),
      SetelanPage(
        onProfileUpdated: () => setState(() => _profileRevision++),
      ),
    ];

    return Scaffold(
      backgroundColor: NephoraColors.background,
      extendBody: true,
      body: IndexedStack(
        index: _selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(18, 0, 18, 14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: NephoraColors.border),
            boxShadow: const [
              BoxShadow(
                color: Color(0x160D1B34),
                blurRadius: 22,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              _NavItem(
                icon: Icons.home_rounded,
                label: 'Beranda',
                selected: _selectedIndex == 0,
                onTap: () => setState(() => _selectedIndex = 0),
              ),
              _NavItem(
                icon: Icons.monitor_heart_rounded,
                label: 'Pantau HD',
                selected: _selectedIndex == 1,
                onTap: () => setState(() => _selectedIndex = 1),
              ),
              _NavItem(
                icon: Icons.settings_rounded,
                label: 'Setelan',
                selected: _selectedIndex == 2,
                onTap: () => setState(() => _selectedIndex = 2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: selected ? NephoraColors.primarySoft : Colors.transparent,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 20,
                color: selected
                    ? NephoraColors.primary
                    : NephoraColors.textMuted,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected
                      ? NephoraColors.primary
                      : NephoraColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
