import 'package:flutter/material.dart';
import 'core/theme/theme_controller.dart';
import 'core/widgets/glass_card.dart';
import 'features/home/home_screen.dart';
import 'features/settings/settings_screen.dart';
import 'features/settings/widgets/manage_profile_sheet.dart';
import 'features/splash/splash_screen.dart';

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

    final pages = [
      const _ToolsPlaceholder(),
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
          child: GlassCard(
            borderRadius: 32,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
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

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? accent.withOpacity(0.18) : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 22,
              color: selected
                  ? accent
                  : (isDark ? Colors.white60 : Colors.black54),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected
                    ? accent
                    : (isDark ? Colors.white60 : Colors.black54),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ToolsPlaceholder extends StatelessWidget {
  const _ToolsPlaceholder();

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 20, 18, 120),
        children: [
          Text(
            'Tools',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 16),
          GlassCard(
            child: Row(
              children: [
                Icon(Icons.construction_rounded, color: accent),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Calculator, Calendar, aur Age Calculator agle step mein add honge.',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
