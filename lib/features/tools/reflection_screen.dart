import 'package:flutter/material.dart';

class _ReflectionEntry {
  final DateTime date;
  final String mood;
  final String win;
  final String gratitude;
  final String tomorrow;

  _ReflectionEntry({
    required this.date,
    required this.mood,
    required this.win,
    required this.gratitude,
    required this.tomorrow,
  });
}

class ReflectionScreen extends StatefulWidget {
  final Color accentColor;

  const ReflectionScreen({super.key, required this.accentColor});

  @override
  State<ReflectionScreen> createState() => _ReflectionScreenState();
}

class _ReflectionScreenState extends State<ReflectionScreen> {
  // 0 = Today, 1 = History
  int _tab = 0;

  final List<String> _moods = const [
    'Calm',
    'Focused',
    'Grateful',
    'Tired',
    'Stressed',
  ];
  String _selectedMood = 'Focused';

  final TextEditingController _winCtrl = TextEditingController();
  final TextEditingController _gratitudeCtrl = TextEditingController();
  final TextEditingController _tomorrowCtrl = TextEditingController();

  final List<_ReflectionEntry> _history = [];

  @override
  void dispose() {
    _winCtrl.dispose();
    _gratitudeCtrl.dispose();
    _tomorrowCtrl.dispose();
    super.dispose();
  }

  void _saveEntry() {
    final win = _winCtrl.text.trim();
    final grat = _gratitudeCtrl.text.trim();
    final tom = _tomorrowCtrl.text.trim();

    if (win.isEmpty && grat.isEmpty && tom.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Write at least one prompt before saving.',
            style: TextStyle(fontFamily: 'SpaceGrotesk'),
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF1A2624),
        ),
      );
      return;
    }

    setState(() {
      _history.insert(
        0,
        _ReflectionEntry(
          date: DateTime.now(),
          mood: _selectedMood,
          win: win,
          gratitude: grat,
          tomorrow: tom,
        ),
      );
      _winCtrl.clear();
      _gratitudeCtrl.clear();
      _tomorrowCtrl.clear();
      _tab = 1;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text(
          'Reflection saved.',
          style: TextStyle(fontFamily: 'SpaceGrotesk'),
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: widget.accentColor.withOpacity(0.9),
      ),
    );
  }

  String _formatDate(DateTime d) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF070D0C) : const Color(0xFFF3F6F5);
    final cardBg = isDark
        ? Colors.white.withOpacity(0.05)
        : Colors.black.withOpacity(0.04);
    final borderCol = isDark
        ? Colors.white.withOpacity(0.10)
        : Colors.black.withOpacity(0.08);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0E1716);
    final textMuted = isDark ? Colors.white60 : Colors.black54;
    final accent = widget.accentColor;

    final now = DateTime.now();
    const dayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            children: [
              // Top bar
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: borderCol),
                      ),
                      child: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 18,
                        color: textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'DAILY JOURNAL',
                        style: TextStyle(
                          fontFamily: 'SpaceGrotesk',
                          fontSize: 10,
                          letterSpacing: 1.8,
                          fontWeight: FontWeight.w600,
                          color: accent,
                        ),
                      ),
                      Text(
                        'Reflection',
                        style: TextStyle(
                          fontFamily: 'SpaceGrotesk',
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: textPrimary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // 7-day streak strip
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: borderCol),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(7, (i) {
                    final dayIndex = i + 1; // 1 = Mon .. 7 = Sun
                    final isToday = now.weekday == dayIndex;
                    final hasEntry = isToday && _history.isNotEmpty;
                    return Column(
                      children: [
                        Text(
                          dayLabels[i],
                          style: TextStyle(
                            fontFamily: 'SpaceGrotesk',
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: isToday ? accent : textMuted,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: hasEntry
                                ? accent
                                : isToday
                                    ? accent.withOpacity(0.18)
                                    : Colors.transparent,
                            border: Border.all(
                              color: isToday ? accent : borderCol,
                            ),
                          ),
                          child: hasEntry
                              ? const Icon(
                                  Icons.check_rounded,
                                  size: 16,
                                  color: Color(0xFF07110F),
                                )
                              : null,
                        ),
                      ],
                    );
                  }),
                ),
              ),

              const SizedBox(height: 14),

              // Today / History toggle
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: borderCol),
                ),
                child: Row(
                  children: [
                    _RefTab(
                      label: 'Today',
                      selected: _tab == 0,
                      accent: accent,
                      textMuted: textMuted,
                      onTap: () => setState(() => _tab = 0),
                    ),
                    _RefTab(
                      label: 'History (${_history.length})',
                      selected: _tab == 1,
                      accent: accent,
                      textMuted: textMuted,
                      onTap: () => setState(() => _tab = 1),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Tab content
              Expanded(
                child: _tab == 0
                    ? SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'HOW ARE YOU FEELING?',
                              style: TextStyle(
                                fontFamily: 'SpaceGrotesk',
                                fontSize: 11,
                                letterSpacing: 1.4,
                                fontWeight: FontWeight.w600,
                                color: textMuted,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: _moods.map((mood) {
                                final active = _selectedMood == mood;
                                return GestureDetector(
                                  onTap: () =>
                                      setState(() => _selectedMood = mood),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 180),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: active
                                          ? accent.withOpacity(0.18)
                                          : cardBg,
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: active ? accent : borderCol,
                                      ),
                                    ),
                                    child: Text(
                                      mood,
                                      style: TextStyle(
                                        fontFamily: 'SpaceGrotesk',
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: active ? accent : textMuted,
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 18),
                            _PromptCard(
                              title: 'One win today',
                              hint: 'What went well during study or work?',
                              controller: _winCtrl,
                              cardBg: cardBg,
                              borderCol: borderCol,
                              textPrimary: textPrimary,
                              textMuted: textMuted,
                              accent: accent,
                            ),
                            const SizedBox(height: 12),
                            _PromptCard(
                              title: 'Grateful for',
                              hint: 'One small thing you appreciate today...',
                              controller: _gratitudeCtrl,
                              cardBg: cardBg,
                              borderCol: borderCol,
                              textPrimary: textPrimary,
                              textMuted: textMuted,
                              accent: accent,
                            ),
                            const SizedBox(height: 12),
                            _PromptCard(
                              title: "Tomorrow's main focus",
                              hint: 'The #1 thing to finish tomorrow...',
                              controller: _tomorrowCtrl,
                              cardBg: cardBg,
                              borderCol: borderCol,
                              textPrimary: textPrimary,
                              textMuted: textMuted,
                              accent: accent,
                            ),
                            const SizedBox(height: 18),
                            SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: ElevatedButton(
                                onPressed: _saveEntry,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: accent,
                                  foregroundColor: const Color(0xFF07110F),
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                ),
                                child: const Text(
                                  'Save Reflection',
                                  style: TextStyle(
                                    fontFamily: 'SpaceGrotesk',
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    : _history.isEmpty
                        ? Center(
                            child: Text(
                              'No reflections saved yet.',
                              style: TextStyle(
                                fontFamily: 'SpaceGrotesk',
                                fontSize: 14,
                                color: textMuted,
                              ),
                            ),
                          )
                        : ListView.separated(
                            itemCount: _history.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 12),
                            itemBuilder: (_, i) {
                              final e = _history[i];
                              return Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: cardBg,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: borderCol),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          _formatDate(e.date),
                                          style: TextStyle(
                                            fontFamily: 'SpaceGrotesk',
                                            fontSize: 12,
                                            color: textMuted,
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: accent.withOpacity(0.14),
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          child: Text(
                                            e.mood,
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
                                    if (e.win.isNotEmpty) ...[
                                      const SizedBox(height: 10),
                                      Text(
                                        'Win: ${e.win}',
                                        style: TextStyle(
                                          fontFamily: 'SpaceGrotesk',
                                          fontSize: 13,
                                          color: textPrimary,
                                        ),
                                      ),
                                    ],
                                    if (e.gratitude.isNotEmpty) ...[
                                      const SizedBox(height: 6),
                                      Text(
                                        'Grateful: ${e.gratitude}',
                                        style: TextStyle(
                                          fontFamily: 'SpaceGrotesk',
                                          fontSize: 13,
                                          color: textPrimary,
                                        ),
                                      ),
                                    ],
                                    if (e.tomorrow.isNotEmpty) ...[
                                      const SizedBox(height: 6),
                                      Text(
                                        'Focus: ${e.tomorrow}',
                                        style: TextStyle(
                                          fontFamily: 'SpaceGrotesk',
                                          fontSize: 13,
                                          color: textMuted,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              );
                            },
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RefTab extends StatelessWidget {
  final String label;
  final bool selected;
  final Color accent;
  final Color textMuted;
  final VoidCallback onTap;

  const _RefTab({
    required this.label,
    required this.selected,
    required this.accent,
    required this.textMuted,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? accent.withOpacity(0.18) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontFamily: 'SpaceGrotesk',
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: selected ? accent : textMuted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PromptCard extends StatelessWidget {
  final String title;
  final String hint;
  final TextEditingController controller;
  final Color cardBg;
  final Color borderCol;
  final Color textPrimary;
  final Color textMuted;
  final Color accent;

  const _PromptCard({
    required this.title,
    required this.hint,
    required this.controller,
    required this.cardBg,
    required this.borderCol,
    required this.textPrimary,
    required this.textMuted,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderCol),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontFamily: 'SpaceGrotesk',
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: accent,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: controller,
            maxLines: 2,
            style: TextStyle(
              fontFamily: 'SpaceGrotesk',
              fontSize: 13,
              color: textPrimary,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(
                fontFamily: 'SpaceGrotesk',
                fontSize: 13,
                color: textMuted,
              ),
              border: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ],
      ),
    );
  }
}
