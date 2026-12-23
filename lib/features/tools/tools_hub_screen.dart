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
    final bgCard = isDark
        ? Colors.white.withOpacity(0.05)
        : Colors.black.withOpacity(0.04);
    final borderCol = isDark
        ? Colors.white.withOpacity(0.09)
        : Colors.black.withOpacity(0.08);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0E1716);
    final textMuted = isDark ? Colors.white60 : Colors.black54;

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'FOCUS SUITE',
              style: TextStyle(
                fontFamily: 'SpaceGrotesk',
                fontSize: 11,
                letterSpacing: 2.0,
                fontWeight: FontWeight.w600,
                color: accentColor,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Tools',
              style: TextStyle(
                fontFamily: 'SpaceGrotesk',
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: textPrimary,
              ),
            ),
            const SizedBox(height: 20),

            // 2x2 Square Grid
            GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 1.0,
              children: [
                _SquareToolCard(
                  title: 'Peace',
                  subtitle: 'Meditation & Ambient',
                  icon: Icons.self_improvement_rounded,
                  accent: accentColor,
                  bgColor: bgCard,
                  borderColor: borderCol,
                  textPrimary: textPrimary,
                  textMuted: textMuted,
                  onTap: onOpenPeace ?? () {},
                ),
                _SquareToolCard(
                  title: 'Breathing',
                  subtitle: 'Calm, Focus & Rest',
                  icon: Icons.air_rounded,
                  accent: accentColor,
                  bgColor: bgCard,
                  borderColor: borderCol,
                  textPrimary: textPrimary,
                  textMuted: textMuted,
                  onTap: onOpenBreathing ?? () {},
                ),
                _SquareToolCard(
                  title: 'Reflection',
                  subtitle: 'Daily Gratitude',
                  icon: Icons.auto_stories_rounded,
                  accent: accentColor,
                  bgColor: bgCard,
                  borderColor: borderCol,
                  textPrimary: textPrimary,
                  textMuted: textMuted,
                  onTap: onOpenReflection ?? () {},
                ),
                _SquareToolCard(
                  title: 'Wellness',
                  subtitle: 'Eye, Dump & Ground',
                  icon: Icons.spa_rounded,
                  accent: accentColor,
                  bgColor: bgCard,
                  borderColor: borderCol,
                  textPrimary: textPrimary,
                  textMuted: textMuted,
                  onTap: onOpenWellness ?? () {},
                ),
              ],
            ),

            const SizedBox(height: 14),

            // Full-width To-Do Card
            _WideToolCard(
              title: 'To-Do List',
              subtitle: 'Quick study & daily tasks',
              icon: Icons.check_circle_outline_rounded,
              progressText: '0 / 0 done',
              progress: 0.0,
              accent: accentColor,
              bgColor: bgCard,
              borderColor: borderCol,
              textPrimary: textPrimary,
              textMuted: textMuted,
              onTap: onOpenTodo ?? () {},
            ),
          ],
        ),
      ),
    );
  }
}

class _SquareToolCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final Color bgColor;
  final Color borderColor;
  final Color textPrimary;
  final Color textMuted;
  final VoidCallback onTap;

  const _SquareToolCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
    required this.bgColor,
    required this.borderColor,
    required this.textPrimary,
    required this.textMuted,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        splashColor: accent.withOpacity(0.15),
        highlightColor: accent.withOpacity(0.08),
        child: Ink(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: borderColor, width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: accent.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: accent.withOpacity(0.30)),
                ),
                child: Icon(icon, color: accent, size: 24),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontFamily: 'SpaceGrotesk',
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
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

class _WideToolCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final String progressText;
  final double progress;
  final Color accent;
  final Color bgColor;
  final Color borderColor;
  final Color textPrimary;
  final Color textMuted;
  final VoidCallback onTap;

  const _WideToolCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.progressText,
    required this.progress,
    required this.accent,
    required this.bgColor,
    required this.borderColor,
    required this.textPrimary,
    required this.textMuted,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        splashColor: accent.withOpacity(0.15),
        highlightColor: accent.withOpacity(0.08),
        child: Ink(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: borderColor, width: 1),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: accent.withOpacity(0.14),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: accent.withOpacity(0.30)),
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
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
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
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: accent.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      progressText,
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
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: progress.clamp(0.0, 1.0),
                  minHeight: 4,
                  backgroundColor: borderColor,
                  valueColor: AlwaysStoppedAnimation<Color>(accent),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
