import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/theme_controller.dart';
import 'widgets/manage_profile_sheet.dart';

class SettingsScreen extends StatefulWidget {
  final ThemeController themeController;
  final ValueChanged<UserProfileData>? onProfileUpdated;

  const SettingsScreen({
    super.key,
    required this.themeController,
    this.onProfileUpdated,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  UserProfileData _profile = const UserProfileData(name: 'Ankit Maurya');

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final loaded = await UserProfileData.load();
    if (mounted) {
      setState(() => _profile = loaded);
      widget.onProfileUpdated?.call(loaded);
    }
  }

  Future<void> _openManageProfile() async {
    final updated = await showManageProfileSheet(
      context,
      initialProfile: _profile,
    );
    if (updated != null && mounted) {
      setState(() => _profile = updated);
      widget.onProfileUpdated?.call(updated);
    }
  }

  void _openAppearanceSheet() {
    AppPalette tempSelected = widget.themeController.palette;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final isDark = widget.themeController.isDark;
            final sheetBg = isDark ? const Color(0xFF171421) : Colors.white;
            final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
            final textMuted = isDark ? Colors.white60 : const Color(0xFF64748B);
            final activeCfg = kFocusPalettes[tempSelected]!;

            return Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              decoration: BoxDecoration(
                color: sheetBg,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(28),
                ),
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 42,
                        height: 4,
                        decoration: BoxDecoration(
                          color: textMuted.withOpacity(0.35),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Display & Appearance',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Choose a theme and tap Save to apply.',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        color: textMuted,
                      ),
                    ),
                    const SizedBox(height: 16),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: AppPalette.values.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        childAspectRatio: 2.8,
                      ),
                      itemBuilder: (_, index) {
                        final palette = AppPalette.values[index];
                        final cfg = kFocusPalettes[palette]!;
                        final selected = palette == tempSelected;

                        return InkWell(
                          onTap: () {
                            setSheetState(() => tempSelected = palette);
                          },
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: selected
                                  ? cfg.primary.withOpacity(isDark ? 0.22 : 0.12)
                                  : (isDark
                                      ? Colors.white.withOpacity(0.05)
                                      : const Color(0xFFF6F4F9)),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: selected
                                    ? cfg.primary
                                    : Colors.transparent,
                                width: 1.6,
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 22,
                                  height: 22,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: LinearGradient(
                                      colors: [cfg.primary, cfg.secondary],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                  ),
                                  child: selected
                                      ? const Icon(
                                          Icons.check_rounded,
                                          size: 14,
                                          color: Colors.white,
                                        )
                                      : null,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    cfg.name,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 13,
                                      fontWeight: selected
                                          ? FontWeight.w700
                                          : FontWeight.w600,
                                      color: textPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () {
                          widget.themeController.setPalette(tempSelected);
                          Navigator.of(ctx).pop();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: activeCfg.primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Text(
                          'Save Theme',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showPlaceholder(String title) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$title — coming soon!'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Widget _buildAvatarImage(Color accent) {
    final path = _profile.photoPath;
    if (path == null || path.isEmpty) {
      return Icon(Icons.person_rounded, size: 46, color: accent);
    }
    return Image.file(
      File(path),
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
      cacheWidth: 256,
      errorBuilder: (context, error, stackTrace) {
        return Icon(Icons.person_rounded, size: 46, color: accent);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = Theme.of(context).colorScheme.primary;
    final bgColor = isDark ? const Color(0xFF110F18) : const Color(0xFFF6F4F9);
    final cardBg = isDark ? const Color(0xFF1B1826) : Colors.white;
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textMuted = isDark ? Colors.white60 : const Color(0xFF64748B);
    final dividerColor = isDark
        ? Colors.white.withOpacity(0.07)
        : Colors.black.withOpacity(0.05);

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  Material(
                    color: cardBg,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => Navigator.of(context).maybePop(),
                      child: SizedBox(
                        width: 42,
                        height: 42,
                        child: Icon(
                          Icons.arrow_back_rounded,
                          size: 20,
                          color: textPrimary,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      'Settings',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 42),
                ],
              ),
            ),

            // Smooth Scrollable Body
            Expanded(
              child: RepaintBoundary(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 120),
                  physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
                  children: [
                    // Profile Header
                    Center(
                      child: Column(
                        children: [
                          Hero(
                            tag: 'profile-avatar',
                            child: Container(
                              width: 96,
                              height: 96,
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  colors: [
                                    accent,
                                    widget.themeController.config.secondary,
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                              ),
                              child: Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: cardBg,
                                ),
                                child: ClipOval(
                                  child: _buildAvatarImage(accent),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            _profile.name,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                              color: textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 26),

                    // Grouped Settings Card
                    Container(
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(26),
                        boxShadow: [
                          BoxShadow(
                            color:
                                Colors.black.withOpacity(isDark ? 0.2 : 0.04),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          // 1. Night Mode Toggle
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    color: accent.withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    Icons.dark_mode_outlined,
                                    size: 20,
                                    color: accent,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Text(
                                    'Night Mode',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: textPrimary,
                                    ),
                                  ),
                                ),
                                Switch.adaptive(
                                  value: isDark,
                                  activeColor: accent,
                                  onChanged: (v) =>
                                      widget.themeController.toggleDarkMode(v),
                                ),
                              ],
                            ),
                          ),
                          Divider(height: 1, indent: 68, color: dividerColor),

                          // 2. Manage Profile
                          _buildRow(
                            icon: Icons.person_outline_rounded,
                            title: 'Manage Profile',
                            accent: accent,
                            textPrimary: textPrimary,
                            textMuted: textMuted,
                            isDark: isDark,
                            onTap: _openManageProfile,
                          ),
                          Divider(height: 1, indent: 68, color: dividerColor),

                          // 3. Notifications
                          _buildRow(
                            icon: Icons.notifications_none_rounded,
                            title: 'Notifications',
                            accent: accent,
                            textPrimary: textPrimary,
                            textMuted: textMuted,
                            isDark: isDark,
                            onTap: () => _showPlaceholder('Notifications'),
                          ),
                          Divider(height: 1, indent: 68, color: dividerColor),

                          // 4. Privacy & Security
                          _buildRow(
                            icon: Icons.verified_user_outlined,
                            title: 'Privacy & Security',
                            accent: accent,
                            textPrimary: textPrimary,
                            textMuted: textMuted,
                            isDark: isDark,
                            onTap: () => _showPlaceholder('Privacy & Security'),
                          ),
                          Divider(height: 1, indent: 68, color: dividerColor),

                          // 5. Display & Appearance
                          _buildRow(
                            icon: Icons.palette_outlined,
                            title: 'Display & Appearance',
                            subtitle: widget.themeController.config.name,
                            accent: accent,
                            textPrimary: textPrimary,
                            textMuted: textMuted,
                            isDark: isDark,
                            onTap: _openAppearanceSheet,
                          ),
                          Divider(height: 1, indent: 68, color: dividerColor),

                          // 6. Help & Support
                          _buildRow(
                            icon: Icons.help_outline_rounded,
                            title: 'Help & Support',
                            accent: accent,
                            textPrimary: textPrimary,
                            textMuted: textMuted,
                            isDark: isDark,
                            onTap: () => _showPlaceholder('Help & Support'),
                          ),
                          Divider(height: 1, indent: 68, color: dividerColor),

                          // 7. Report a Bug
                          _buildRow(
                            icon: Icons.bug_report_outlined,
                            title: 'Report a Bug',
                            accent: accent,
                            textPrimary: textPrimary,
                            textMuted: textMuted,
                            isDark: isDark,
                            onTap: () => _showPlaceholder('Report a Bug'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 28),

                    // Log out button
                    Center(
                      child: TextButton(
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Log out'),
                              content: const Text(
                                'Login setup is not connected yet. You can wire it up later!',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.of(ctx).pop(),
                                  child: const Text('OK'),
                                ),
                              ],
                            ),
                          );
                        },
                        child: Text(
                          'Log out',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFFEF4444),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRow({
    required IconData icon,
    required String title,
    String? subtitle,
    required Color accent,
    required Color textPrimary,
    required Color textMuted,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withOpacity(0.06)
                    : const Color(0xFFF3F1F8),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 20, color: textPrimary.withOpacity(0.85)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: textPrimary,
                ),
              ),
            ),
            if (subtitle != null) ...[
              Text(
                subtitle,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: accent,
                ),
              ),
              const SizedBox(width: 8),
            ],
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDark
                    ? Colors.white.withOpacity(0.07)
                    : const Color(0xFFF3F1F8),
              ),
              child: Icon(
                Icons.arrow_forward_rounded,
                size: 16,
                color: textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
