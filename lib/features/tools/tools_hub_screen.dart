import 'package:flutter/material.dart';

class ToolsHubScreen extends StatelessWidget {
  final Color accentColor;
  final VoidCallback? onOpenPeace;
  final VoidCallback? onOpenBreathing;
  final VoidCallback? onOpenReflection;
  final VoidCallback? onOpenWellness;
  final VoidCallback? onOpenTodo;

  const ToolsHubScreen({
    super.key,
    required this.accentColor,
    this.onOpenPeace,
    this.onOpenBreathing,
    this.onOpenReflection,
    this.onOpenWellness,
    this.onOpenTodo,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? Colors.white : const Color(0xFF0E1716);
    final textMuted = isDark
        ? Colors.white.withOpacity(0.62)
        : Colors.black.withOpacity(0.55);

    return Stack(
      children: [
        // Ambient radial teal glow behind Tools Hub (matches mockup)
        if (isDark)
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0.0, -0.55),
                    radius: 1.15,
                    colors: [
                      accentColor.withOpacity(0.24),
                      accentColor.withOpacity(0.08),
                      Colors.transparent,
                    ],
                    stops: const [0.0, 0.42, 0.85],
                  ),
                ),
              ),
            ),
          ),

        SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 118),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Text(
                  'Tools',
                  style: TextStyle(
                    fontFamily: 'SpaceGrotesk',
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                    height: 1.1,
                    color: textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'FOCUS & WELLNESS',
                  style: TextStyle(
                    fontFamily: 'SpaceGrotesk',
                    fontSize: 11,
                    letterSpacing: 2.0,
                    fontWeight: FontWeight.w600,
                    color: textMuted,
                  ),
                ),

                const SizedBox(height: 22),

                // Suite sub-header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'YOUR SUITE',
                      style: TextStyle(
                        fontFamily: 'SpaceGrotesk',
                        fontSize: 11,
                        letterSpacing: 1.8,
                        fontWeight: FontWeight.w600,
                        color: textMuted,
                      ),
                    ),
                    Text(
                      '5 Tools Ready',
                      style: TextStyle(
                        fontFamily: 'SpaceGrotesk',
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: textMuted,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // 2x2 Square Grid with Glow + Status Pills
                GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  childAspectRatio: 0.96,
                  children: [
                    _GlowToolCard(
                      title: 'Peace',
                      subtitle: 'Meditation & Ambient',
                      badge: 'Ready',
                      icon: Icons.self_improvement_rounded,
                      accent: accentColor,
                      isDark: isDark,
                      textPrimary: textPrimary,
                      textMuted: textMuted,
                      onTap: onOpenPeace ?? () {},
                    ),
                    _GlowToolCard(
                      title: 'Breathing',
                      subtitle: 'Calm, Focus & Rest',
                      badge: '4 Modes',
                      icon: Icons.air_rounded,
                      accent: accentColor,
                      isDark: isDark,
                      textPrimary: textPrimary,
                      textMuted: textMuted,
                      onTap: onOpenBreathing ?? () {},
                    ),
                    _GlowToolCard(
                      title: 'Reflection',
                      subtitle: 'Daily Gratitude',
                      badge: '7d Streak',
                      icon: Icons.menu_book_rounded,
                      accent: accentColor,
                      isDark: isDark,
                      textPrimary: textPrimary,
                      textMuted: textMuted,
                      onTap: onOpenReflection ?? () {},
                    ),
                    _GlowToolCard(
                      title: 'Wellness',
                      subtitle: 'Eye Rest & Grounding',
                      badge: '3 Tools',
                      icon: Icons.visibility_outlined,
                      accent: accentColor,
                      isDark: isDark,
                      textPrimary: textPrimary,
                      textMuted: textMuted,
                      onTap: onOpenWellness ?? () {},
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // Full-width Glowing To-Do List Card
                _GlowWideCard(
                  title: 'To-Do List',
                  subtitle: 'Track daily tasks & priorities',
                  badge: '0 / 0 Done',
                  icon: Icons.check_box_outlined,
                  progress: 0.0,
                  accent: accentColor,
                  isDark: isDark,
                  textPrimary: textPrimary,
                  textMuted: textMuted,
                  onTap: onOpenTodo ?? () {},
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _GlowToolCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String badge;
  final IconData icon;
  final Color accent;
  final bool isDark;
  final Color textPrimary;
  final Color textMuted;
  final VoidCallback onTap;

  const _GlowToolCard({
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.icon,
    required this.accent,
    required this.isDark,
    required this.textPrimary,
    required this.textMuted,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cardSurface = isDark
        ? Color.lerp(const Color(0xFF0A1D1B), accent, 0.09)!.withOpacity(0.72)
        : Colors.white.withOpacity(0.75);
    final borderColor = isDark
        ? accent.withOpacity(0.28)
        : Colors.black.withOpacity(0.08);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(26),
        splashColor: accent.withOpacity(0.18),
        highlightColor: accent.withOpacity(0.08),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardSurface,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: borderColor, width: 1.1),
            boxShadow: isDark
                ? [
                    BoxShadow(
                      color: accent.withOpacity(0.10),
                      blurRadius: 22,
                      spreadRadius: -2,
                    ),
                  ]
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Top row: glowing icon box + pill badge
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: accent.withOpacity(0.14),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: accent.withOpacity(0.38),
                        width: 1.1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: accent.withOpacity(0.28),
                          blurRadius: 16,
                          spreadRadius: 0,
                        ),
                      ],
                    ),
                    child: Icon(icon, color: accent, size: 24),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: accent.withOpacity(0.13),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: accent.withOpacity(0.28),
                        width: 0.9,
                      ),
                    ),
                    child: Text(
                      badge,
                      style: TextStyle(
                        fontFamily: 'SpaceGrotesk',
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: accent,
                      ),
                    ),
                  ),
                ],
              ),

              // Bottom row: title + subtitle
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontFamily: 'SpaceGrotesk',
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'SpaceGrotesk',
                      fontSize: 12,
                      color: textMuted,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GlowWideCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String badge;
  final IconData icon;
  final double progress;
  final Color accent;
  final bool isDark;
  final Color textPrimary;
  final Color textMuted;
  final VoidCallback onTap;

  const _GlowWideCard({
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.icon,
    required this.progress,
    required this.accent,
    required this.isDark,
    required this.textPrimary,
    required this.textMuted,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cardSurface = isDark
        ? Color.lerp(const Color(0xFF0A1D1B), accent, 0.09)!.withOpacity(0.72)
        : Colors.white.withOpacity(0.75);
    final borderColor = isDark
        ? accent.withOpacity(0.28)
        : Colors.black.withOpacity(0.08);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(26),
        splashColor: accent.withOpacity(0.18),
        highlightColor: accent.withOpacity(0.08),
        child: Container(
          decoration: BoxDecoration(
            color: cardSurface,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: borderColor, width: 1.1),
            boxShadow: isDark
                ? [
                    BoxShadow(
                      color: accent.withOpacity(0.10),
                      blurRadius: 22,
                      spreadRadius: -2,
                    ),
                  ]
                : null,
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
                child: Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: accent.withOpacity(0.14),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: accent.withOpacity(0.38),
                          width: 1.1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: accent.withOpacity(0.28),
                            blurRadius: 16,
                          ),
                        ],
                      ),
                      child: Icon(icon, color: accent, size: 24),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: TextStyle(
                              fontFamily: 'SpaceGrotesk',
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            subtitle,
                            style: TextStyle(
                              fontFamily: 'SpaceGrotesk',
                              fontSize: 12,
                              color: textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: accent.withOpacity(0.13),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: accent.withOpacity(0.28),
                          width: 0.9,
                        ),
                      ),
                      child: Text(
                        badge,
                        style: TextStyle(
                          fontFamily: 'SpaceGrotesk',
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: accent,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Edge-to-edge bottom glowing progress line
              SizedBox(
                height: 4,
                width: double.infinity,
                child: Stack(
                  children: [
                    Container(color: accent.withOpacity(0.10)),
                    FractionallySizedBox(
                      widthFactor: progress.clamp(0.0, 1.0),
                      child: Container(
                        decoration: BoxDecoration(
                          color: accent,
                          boxShadow: [
                            BoxShadow(
                              color: accent.withOpacity(0.75),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
