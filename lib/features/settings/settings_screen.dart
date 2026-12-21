import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'widgets/manage_profile_sheet.dart';

class SettingsScreen extends StatefulWidget {
  final bool isDarkMode;
  final ValueChanged<bool> onToggleNightMode;
  final ValueChanged<UserProfileData>? onProfileUpdated;

  const SettingsScreen({
    super.key,
    required this.isDarkMode,
    required this.onToggleNightMode,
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
    if (mounted) setState(() => _profile = loaded);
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

  void _showPlaceholder(String title) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$title — coming soon!'),
        duration: const Duration(seconds: 2),
      ),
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

    final hasPhoto = _profile.photoPath != null &&
        _profile.photoPath!.isNotEmpty &&
        File(_profile.photoPath!).existsSync();

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar (Back button + Title)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  Material(
                    color: cardBg,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => Navigator.of(context).pop(),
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

            // Scrollable Body
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
                physics: const BouncingScrollPhysics(),
                children: [
                  // Profile Header (Photo + Name only)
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
                                  const Color(0xFFB4A9FF),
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
                                child: hasPhoto
                                    ? Image.file(
                                        File(_profile.photoPath!),
                                        fit: BoxFit.cover,
                                      )
                                    : Icon(
                                        Icons.person_rounded,
                                        size: 46,
                                        color: accent,
                                      ),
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
                          color: Colors.black.withOpacity(isDark ? 0.25 : 0.04),
                          blurRadius: 20,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        // 1. Night Mode Toggle (First Item)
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
                                value: widget.isDarkMode,
                                activeColor: accent,
                                onChanged: widget.onToggleNightMode,
                              ),
                            ],
                          ),
                        ),
                        Divider(height: 1, indent: 68, color: dividerColor),

                        // 2. Manage Profile (Opens near-top sheet + Hero avatar)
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
                          accent: accent,
                          textPrimary: textPrimary,
                          textMuted: textMuted,
                          isDark: isDark,
                          onTap: () => _showPlaceholder('Display & Appearance'),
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

                  // Bottom Log out button (placeholder for now)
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
          ],
        ),
      ),
    );
  }

  Widget _buildRow({
    required IconData icon,
    required String title,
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
