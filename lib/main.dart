import 'package:flutter/material.dart';
import 'core/theme/theme_controller.dart';
import 'features/home/home_screen.dart';
import 'features/settings/settings_screen.dart';
import 'features/settings/widgets/manage_profile_sheet.dart';
import 'features/splash/splash_screen.dart';
import 'features/tools/tools_tab.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final themeController = ThemeController();
  await themeController.load();
  runApp(FocusApp(themeController: themeController));
}

class FocusApp extends StatelessWidget {
  final ThemeController themeController;

  const FocusApp({super.key, required this.themeController});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: themeController,
      builder: (context, _) {
        return MaterialApp(
          title: 'Focus',
          debugShowCheckedModeBanner: false,
          theme: themeController.themeData,
          themeAnimationDuration: Duration.zero,
          home: SplashScreen(
            themeController: themeController,
            nextScreen: MainShell(themeController: themeController),
          ),
        );
      },
    );
  }
}

class MainShell extends StatefulWidget {
  final ThemeController themeController;

  const MainShell({super.key, required this.themeController});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 1; // 0 = Tools, 1 = Home, 2 = Settings
  UserProfileData? _profile;

  void _setTab(int index) {
    if (_currentIndex == index) return;
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final config = widget.themeController.config;
    final isDark = widget.themeController.isDark;
    final accent = Theme.of(context).colorScheme.primary;

    final pages = [
      ToolsTab(accentColor: accent),
      HomeScreen(
        onProfileTap: () => _setTab(2),
        onOpenTools: () => _setTab(0),
        profile: _profile,
      ),
      SettingsScreen(
        themeController: widget.themeController,
        onProfileUpdated: (updated) {
          if (mounted) setState(() => _profile = updated);
        },
      ),
    ];

    return PopScope(
      canPop: _currentIndex == 1,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _currentIndex != 1) {
          _setTab(1);
        }
      },
      child: Scaffold(
        extendBody: true,
        backgroundColor: Colors.transparent,
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? [config.darkBgStart, config.darkBgEnd]
                  : [config.lightBgStart, config.lightBgEnd],
            ),
          ),
          child: IndexedStack(
            index: _currentIndex,
            children: pages,
          ),
        ),
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xFF0A1413).withOpacity(0.92)
                  : Colors.white.withOpacity(0.92),
              borderRadius: BorderRadius.circular(32),
              border: Border.all(
                color: isDark
                    ? accent.withOpacity(0.24)
                    : Colors.black.withOpacity(0.08),
                width: 1.1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(isDark ? 0.45 : 0.12),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
                if (isDark)
                  BoxShadow(
                    color: accent.withOpacity(0.10),
                    blurRadius: 18,
                  ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _NavItem(
                  icon: Icons.grid_view_rounded,
                  label: 'Tools',
                  selected: _currentIndex == 0,
                  onTap: () => _setTab(0),
                ),
                _NavItem(
                  icon: Icons.home_rounded,
                  label: 'Home',
                  selected: _currentIndex == 1,
                  onTap: () => _setTab(1),
                ),
                _NavItem(
                  icon: Icons.settings_rounded,
                  label: 'Settings',
                  selected: _currentIndex == 2,
                  onTap: () => _setTab(2),
                ),
              ],
            ),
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
    final accent = Theme.of(context).colorScheme.primary;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeFg = const Color(0xFF061614);
    final inactiveFg = isDark ? Colors.white70 : Colors.black54;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        padding: EdgeInsets.symmetric(
          horizontal: selected ? 20 : 18,
          vertical: 11,
        ),
        decoration: BoxDecoration(
          color: selected ? accent : Colors.transparent,
          borderRadius: BorderRadius.circular(26),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: accent.withOpacity(0.45),
                    blurRadius: 16,
                    spreadRadius: -1,
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 20,
              color: selected ? activeFg : inactiveFg,
            ),
            const SizedBox(width: 7),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'SpaceGrotesk',
                fontSize: 13,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? activeFg : inactiveFg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
