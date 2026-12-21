import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/widgets/glass_card.dart';

class _SavedExam {
  final String id;
  final String name;
  final DateTime targetDate;
  final DateTime createdAt;

  const _SavedExam({
    required this.id,
    required this.name,
    required this.targetDate,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'targetDate': targetDate.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
      };

  factory _SavedExam.fromJson(Map<String, dynamic> json) => _SavedExam(
        id: (json['id'] as String?) ??
            DateTime.now().microsecondsSinceEpoch.toString(),
        name: json['name'] as String,
        targetDate: DateTime.parse(json['targetDate'] as String),
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'] as String)
            : DateTime.now(),
      );
}

class ExamCountdownCard extends StatefulWidget {
  final String examName;
  final DateTime targetDate;
  final int preparedPercent;
  final VoidCallback? onTap;

  const ExamCountdownCard({
    super.key,
    required this.examName,
    required this.targetDate,
    this.preparedPercent = 0,
    this.onTap,
  });

  @override
  State<ExamCountdownCard> createState() => _ExamCountdownCardState();
}

class _ExamCountdownCardState extends State<ExamCountdownCard> {
  static const _kExamsKey = 'focus_saved_exams_v1';
  static const _kActiveExamIndexKey = 'focus_active_exam_index_v1';

  List<_SavedExam> _exams = [];
  int _activeIndex = 0;
  int _swipeDirection = 1; // 1 = left swipe (next), -1 = right swipe (prev)

  @override
  void initState() {
    super.initState();
    _exams = [
      _SavedExam(
        id: 'default_1',
        name: widget.examName,
        targetDate: widget.targetDate,
        createdAt: DateTime.now(),
      ),
    ];
    _loadExams();
  }

  Future<void> _loadExams() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_kExamsKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = (jsonDecode(raw) as List)
            .map((e) => _SavedExam.fromJson(e as Map<String, dynamic>))
            .toList();
        if (decoded.isNotEmpty) {
          _exams = decoded;
        }
      }
      final savedIndex = prefs.getInt(_kActiveExamIndexKey) ?? 0;
      _activeIndex = savedIndex.clamp(0, _exams.length - 1);
      if (mounted) setState(() {});
    } catch (_) {
      // Keep default exam on error
    }
  }

  Future<void> _persistExams() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kExamsKey,
      jsonEncode(_exams.map((e) => e.toJson()).toList()),
    );
    await prefs.setInt(_kActiveExamIndexKey, _activeIndex);
  }

  void _onHorizontalSwipe(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    if (velocity.abs() < 120 || _exams.length < 2) return;

    setState(() {
      if (velocity < 0) {
        _swipeDirection = 1;
        _activeIndex = (_activeIndex + 1) % _exams.length;
      } else {
        _swipeDirection = -1;
        _activeIndex = (_activeIndex - 1 + _exams.length) % _exams.length;
      }
    });
    _persistExams();
  }

  _SavedExam get _activeExam =>
      _exams[_activeIndex.clamp(0, _exams.length - 1)];

  int _calculateDaysLeft(DateTime targetDate) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(targetDate.year, targetDate.month, targetDate.day);
    return target.difference(today).inDays;
  }

  double _calculateDynamicRingProgress(_SavedExam exam, int daysLeft) {
    if (daysLeft <= 0) return 1.0;
    final start = DateTime(
      exam.createdAt.year,
      exam.createdAt.month,
      exam.createdAt.day,
    );
    final target = DateTime(
      exam.targetDate.year,
      exam.targetDate.month,
      exam.targetDate.day,
    );
    final totalDays = target.difference(start).inDays;
    if (totalDays > 0 && daysLeft <= totalDays) {
      return ((totalDays - daysLeft) / totalDays).clamp(0.08, 1.0);
    }
    // Fallback scale: 90-day countdown window
    return (1.0 - (daysLeft / 90.0)).clamp(0.10, 0.96);
  }

  String _getStatusLabel(int daysLeft) {
    if (daysLeft < 0) return 'Completed';
    if (daysLeft == 0) return 'Exam Today! 🎯';
    if (daysLeft <= 7) return 'Final Week • $daysLeft Days Left';
    if (daysLeft <= 15) return 'Urgent • $daysLeft Days Left';
    return 'On Track • $daysLeft Days Left';
  }

  Color _getStatusColor(int daysLeft, Color accent) {
    if (daysLeft < 0) return const Color(0xFF94A3B8);
    if (daysLeft == 0) return const Color(0xFF10B981);
    if (daysLeft <= 7) return const Color(0xFFEF4444);
    if (daysLeft <= 15) return const Color(0xFFF59E0B);
    return accent;
  }

  void _openExamManager() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = Theme.of(context).colorScheme.primary;
    final nameCtrl = TextEditingController();
    DateTime pickedDate = DateTime.now().add(const Duration(days: 30));
    String? editingId;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
            final textMuted = isDark ? Colors.white60 : const Color(0xFF475569);

            return ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(28)),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
                child: Container(
                  padding: EdgeInsets.fromLTRB(
                    20,
                    14,
                    20,
                    MediaQuery.of(context).viewInsets.bottom + 24,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: isDark
                          ? [
                              const Color(0xFF1A1625).withValues(alpha: 0.90),
                              const Color(0xFF0F0D18).withValues(alpha: 0.94),
                            ]
                          : [
                              Colors.white.withValues(alpha: 0.90),
                              const Color(0xFFF3F0FA).withValues(alpha: 0.94),
                            ],
                    ),
                    border: Border(
                      top: BorderSide(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.16)
                            : Colors.black.withValues(alpha: 0.08),
                      ),
                    ),
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Container(
                            width: 40,
                            height: 4,
                            decoration: BoxDecoration(
                              color: textMuted.withValues(alpha: 0.4),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Manage Exams (${_exams.length})',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Tap an exam to show • Swipe card ←/→ to switch',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11.5,
                            color: textMuted,
                          ),
                        ),
                        const SizedBox(height: 14),
                        ..._exams.asMap().entries.map((entry) {
                          final idx = entry.key;
                          final exam = entry.value;
                          final isActive = idx == _activeIndex;
                          final dLeft = _calculateDaysLeft(exam.targetDate);
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: isActive
                                  ? accent.withValues(alpha: 0.16)
                                  : (isDark
                                      ? Colors.white.withValues(alpha: 0.06)
                                      : Colors.black.withValues(alpha: 0.04)),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isActive
                                    ? accent.withValues(alpha: 0.55)
                                    : Colors.transparent,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  isActive
                                      ? Icons.event_available_rounded
                                      : Icons.event_outlined,
                                  color: isActive ? accent : textMuted,
                                  size: 20,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () async {
                                      setState(() => _activeIndex = idx);
                                      await _persistExams();
                                      if (mounted) Navigator.pop(sheetContext);
                                    },
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          exam.name,
                                          style: GoogleFonts.plusJakartaSans(
                                            fontWeight: FontWeight.w700,
                                            color: textPrimary,
                                          ),
                                        ),
                                        Text(
                                          '${DateFormat('dd MMM yyyy').format(exam.targetDate)} • ${dLeft < 0 ? 'Completed' : (dLeft == 0 ? 'Today!' : '$dLeft days left')}',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 11.5,
                                            color: textMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.edit_outlined,
                                      size: 19),
                                  color: textMuted,
                                  onPressed: () {
                                    setSheetState(() {
                                      editingId = exam.id;
                                      nameCtrl.text = exam.name;
                                      pickedDate = exam.targetDate;
                                    });
                                  },
                                ),
                                if (_exams.length > 1)
                                  IconButton(
                                    icon: const Icon(
                                        Icons.delete_outline_rounded,
                                        size: 19),
                                    color: textMuted,
                                    onPressed: () async {
                                      setState(() {
                                        _exams.removeAt(idx);
                                        _activeIndex = _activeIndex.clamp(
                                            0, _exams.length - 1);
                                      });
                                      await _persistExams();
                                      setSheetState(() {});
                                    },
                                  ),
                              ],
                            ),
                          );
                        }),
                        const SizedBox(height: 12),
                        Text(
                          editingId == null ? 'Add New Exam' : 'Edit Exam',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: nameCtrl,
                          style: TextStyle(color: textPrimary),
                          decoration: InputDecoration(
                            hintText: 'Exam name (e.g. RRB NTPC Station Master)',
                            hintStyle:
                                TextStyle(color: textMuted, fontSize: 13),
                            filled: true,
                            fillColor: isDark
                                ? Colors.white.withValues(alpha: 0.08)
                                : Colors.black.withValues(alpha: 0.05),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () async {
                                  final selected = await showDatePicker(
                                    context: context,
                                    initialDate: pickedDate,
                                    firstDate: DateTime(2025),
                                    lastDate: DateTime(2032),
                                  );
                                  if (selected != null) {
                                    setSheetState(() => pickedDate = selected);
                                  }
                                },
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: textPrimary,
                                  side: BorderSide(
                                    color: textMuted.withValues(alpha: 0.35),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                    horizontal: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                icon: const Icon(Icons.calendar_month_rounded,
                                    size: 18),
                                label: Text(
                                  DateFormat('dd MMM yyyy').format(pickedDate),
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            ElevatedButton(
                              onPressed: () async {
                                final cleanName = nameCtrl.text.trim();
                                if (cleanName.isEmpty) return;

                                setState(() {
                                  if (editingId != null) {
                                    final idx = _exams
                                        .indexWhere((e) => e.id == editingId);
                                    if (idx != -1) {
                                      _exams[idx] = _SavedExam(
                                        id: _exams[idx].id,
                                        name: cleanName,
                                        targetDate: pickedDate,
                                        createdAt: _exams[idx].createdAt,
                                      );
                                      _activeIndex = idx;
                                    }
                                  } else {
                                    _exams.add(
                                      _SavedExam(
                                        id: DateTime.now()
                                            .microsecondsSinceEpoch
                                            .toString(),
                                        name: cleanName,
                                        targetDate: pickedDate,
                                        createdAt: DateTime.now(),
                                      ),
                                    );
                                    _activeIndex = _exams.length - 1;
                                  }
                                });
                                await _persistExams();
                                nameCtrl.clear();
                                editingId = null;
                                setSheetState(() {});
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: accent,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 13,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: Text(
                                editingId == null ? 'Add' : 'Update',
                                style: GoogleFonts.plusJakartaSans(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = Theme.of(context).colorScheme.primary;
    final secondary = Theme.of(context).colorScheme.secondary;
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textMuted = isDark ? Colors.white60 : const Color(0xFF475569);

    final exam = _activeExam;
    final rawDaysLeft = _calculateDaysLeft(exam.targetDate);
    final displayDays = rawDaysLeft < 0 ? 0 : rawDaysLeft.clamp(0, 999);
    final dateText = DateFormat('dd MMM yyyy').format(exam.targetDate);
    final progress = _calculateDynamicRingProgress(exam, rawDaysLeft);
    final statusLabel = _getStatusLabel(rawDaysLeft);
    final statusColor = _getStatusColor(rawDaysLeft, accent);

    return GestureDetector(
      onHorizontalDragEnd: _onHorizontalSwipe,
      child: GlassCard(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
        borderRadius: 26,
        onTap: _openExamManager,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 340),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, animation) {
            final isIncoming = child.key == ValueKey(exam.id);
            final beginOffset = isIncoming
                ? Offset(_swipeDirection * 0.28, 0)
                : Offset(-_swipeDirection * 0.28, 0);
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: beginOffset,
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            );
          },
          child: Row(
            key: ValueKey(exam.id),
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Left Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.calendar_today_rounded,
                              size: 16,
                              color: accent,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Exam Countdown',
                              style: GoogleFonts.plusJakartaSans(
                                color: textMuted,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                        if (_exams.length > 1)
                          Row(
                            children: List.generate(
                              _exams.length,
                              (i) => Container(
                                width: 5,
                                height: 5,
                                margin: const EdgeInsets.only(left: 4),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: i == _activeIndex
                                      ? accent
                                      : textMuted.withValues(alpha: 0.35),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      exam.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w800,
                        fontSize: 20,
                        letterSpacing: -0.4,
                        color: textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          Icons.event_rounded,
                          size: 14,
                          color: textMuted,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '$dateText  Target Date',
                          style: GoogleFonts.plusJakartaSans(
                            color: textMuted,
                            fontWeight: FontWeight.w500,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(
                            alpha: isDark ? 0.18 : 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        statusLabel,
                        style: GoogleFonts.plusJakartaSans(
                          color: isDark ? Colors.white70 : Colors.black87,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),

              // Right Circular Countdown Ring
              SizedBox(
                width: 120,
                height: 120,
                child: CustomPaint(
                  painter: _CountdownRingPainter(
                    progress: progress,
                    accent: accent,
                    secondary: secondary,
                    isDark: isDark,
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          rawDaysLeft < 0 ? 'DONE' : '$displayDays',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: rawDaysLeft < 0 ? 22 : 44,
                            fontWeight: FontWeight.w800,
                            height: 0.95,
                            letterSpacing: rawDaysLeft < 0 ? 0.5 : -1.8,
                            color: accent,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          rawDaysLeft < 0
                              ? 'EXAM OVER'
                              : (rawDaysLeft == 0 ? 'TODAY' : 'DAYS TO GO'),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.6,
                            color: textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CountdownRingPainter extends CustomPainter {
  final double progress;
  final Color accent;
  final Color secondary;
  final bool isDark;

  _CountdownRingPainter({
    required this.progress,
    required this.accent,
    required this.secondary,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - 8;
    const strokeWidth = 10.5;

    // Background track
    final trackPaint = Paint()
      ..color = accent.withValues(alpha: isDark ? 0.16 : 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, trackPaint);

    // Subtle outer glow
    final sweepAngle = 2 * math.pi * progress;
    final rect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawArc(
      rect,
      -math.pi / 2,
      sweepAngle,
      false,
      Paint()
        ..color = accent.withValues(alpha: 0.30)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth + 3
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );

    // Active progress arc (theme primary -> secondary gradient)
    final progressPaint = Paint()
      ..shader = SweepGradient(
        startAngle: 0.0,
        endAngle: 2 * math.pi,
        transform: const GradientRotation(-math.pi / 2 - 0.12),
        stops: const [0.0, 0.55, 1.0],
        colors: [
          secondary.withValues(alpha: 0.72),
          accent.withValues(alpha: 0.88),
          accent,
        ],
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      rect,
      -math.pi / 2,
      sweepAngle,
      false,
      progressPaint,
    );

    // Moving marker dot at the tip of the progress arc
    final endAngle = -math.pi / 2 + sweepAngle;
    final endDot = Offset(
      center.dx + radius * math.cos(endAngle),
      center.dy + radius * math.sin(endAngle),
    );
    canvas.drawCircle(endDot, 6.0, Paint()..color = Colors.white);
    canvas.drawCircle(endDot, 3.6, Paint()..color = accent);
  }

  @override
  bool shouldRepaint(covariant _CountdownRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.accent != accent ||
        oldDelegate.secondary != secondary ||
        oldDelegate.isDark != isDark;
  }
}
