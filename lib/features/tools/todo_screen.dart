import 'package:flutter/material.dart';

class _TodoItem {
  final String id;
  final String title;
  final String tag;
  bool done;

  _TodoItem({
    required this.id,
    required this.title,
    required this.tag,
    this.done = false,
  });
}

class TodoScreen extends StatefulWidget {
  final Color accentColor;

  const TodoScreen({super.key, required this.accentColor});

  @override
  State<TodoScreen> createState() => _TodoScreenState();
}

class _TodoScreenState extends State<TodoScreen> {
  final TextEditingController _inputCtrl = TextEditingController();

  final List<String> _tags = const ['Study', 'Work', 'Personal', 'Urgent'];
  String _selectedTag = 'Study';

  // 0 = All, 1 = Active, 2 = Done
  int _filter = 0;

  final List<_TodoItem> _items = [
    _TodoItem(id: '1', title: 'Revise Quant shortcuts', tag: 'Study'),
    _TodoItem(id: '2', title: 'Take 1 mock test section', tag: 'Urgent'),
    _TodoItem(id: '3', title: 'Evening 20m walk', tag: 'Personal', done: true),
  ];

  @override
  void dispose() {
    _inputCtrl.dispose();
    super.dispose();
  }

  void _addTask() {
    final text = _inputCtrl.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _items.insert(
        0,
        _TodoItem(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          title: text,
          tag: _selectedTag,
        ),
      );
      _inputCtrl.clear();
    });
  }

  void _toggleTask(_TodoItem item) {
    setState(() => item.done = !item.done);
  }

  void _deleteTask(String id) {
    setState(() => _items.removeWhere((e) => e.id == id));
  }

  void _clearDone() {
    setState(() => _items.removeWhere((e) => e.done));
  }

  List<_TodoItem> get _filteredItems {
    if (_filter == 1) return _items.where((e) => !e.done).toList();
    if (_filter == 2) return _items.where((e) => e.done).toList();
    return _items;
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

    final total = _items.length;
    final doneCount = _items.where((e) => e.done).length;
    final progress = total == 0 ? 0.0 : doneCount / total;
    final visible = _filteredItems;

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
                        'DAILY TASKS',
                        style: TextStyle(
                          fontFamily: 'SpaceGrotesk',
                          fontSize: 10,
                          letterSpacing: 1.8,
                          fontWeight: FontWeight.w600,
                          color: accent,
                        ),
                      ),
                      Text(
                        'To-Do List',
                        style: TextStyle(
                          fontFamily: 'SpaceGrotesk',
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  if (doneCount > 0)
                    TextButton(
                      onPressed: _clearDone,
                      child: Text(
                        'Clear Done',
                        style: TextStyle(
                          fontFamily: 'SpaceGrotesk',
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: accent,
                        ),
                      ),
                    ),
                ],
              ),

              const SizedBox(height: 16),

              // Progress header
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: borderCol),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Today Progress',
                          style: TextStyle(
                            fontFamily: 'SpaceGrotesk',
                            fontSize: 12,
                            color: textMuted,
                          ),
                        ),
                        Text(
                          '$doneCount / $total Done',
                          style: TextStyle(
                            fontFamily: 'SpaceGrotesk',
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: accent,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 5,
                        backgroundColor: borderCol,
                        valueColor: AlwaysStoppedAnimation<Color>(accent),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // Quick add bar + tag selector
              Container(
                padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: borderCol),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _inputCtrl,
                            onSubmitted: (_) => _addTask(),
                            style: TextStyle(
                              fontFamily: 'SpaceGrotesk',
                              fontSize: 14,
                              color: textPrimary,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Add a task...',
                              hintStyle: TextStyle(
                                fontFamily: 'SpaceGrotesk',
                                fontSize: 14,
                                color: textMuted,
                              ),
                              border: InputBorder.none,
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 6,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: _addTask,
                          child: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: accent,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.add_rounded,
                              size: 22,
                              color: Color(0xFF07110F),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: _tags.map((tag) {
                        final active = _selectedTag == tag;
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: GestureDetector(
                            onTap: () => setState(() => _selectedTag = tag),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: active
                                    ? accent.withOpacity(0.18)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: active ? accent : borderCol,
                                ),
                              ),
                              child: Text(
                                tag,
                                style: TextStyle(
                                  fontFamily: 'SpaceGrotesk',
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: active ? accent : textMuted,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // Filter pills
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: borderCol),
                ),
                child: Row(
                  children: [
                    _FilterTab(
                      label: 'All',
                      selected: _filter == 0,
                      accent: accent,
                      textMuted: textMuted,
                      onTap: () => setState(() => _filter = 0),
                    ),
                    _FilterTab(
                      label: 'Active',
                      selected: _filter == 1,
                      accent: accent,
                      textMuted: textMuted,
                      onTap: () => setState(() => _filter = 1),
                    ),
                    _FilterTab(
                      label: 'Done',
                      selected: _filter == 2,
                      accent: accent,
                      textMuted: textMuted,
                      onTap: () => setState(() => _filter = 2),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // Task list
              Expanded(
                child: visible.isEmpty
                    ? Center(
                        child: Text(
                          'No tasks here yet.',
                          style: TextStyle(
                            fontFamily: 'SpaceGrotesk',
                            fontSize: 14,
                            color: textMuted,
                          ),
                        ),
                      )
                    : ListView.separated(
                        itemCount: visible.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (_, i) {
                          final item = visible[i];
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: cardBg,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: borderCol),
                            ),
                            child: Row(
                              children: [
                                GestureDetector(
                                  onTap: () => _toggleTask(item),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 180),
                                    width: 24,
                                    height: 24,
                                    decoration: BoxDecoration(
                                      color: item.done
                                          ? accent
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: item.done ? accent : borderCol,
                                        width: 1.6,
                                      ),
                                    ),
                                    child: item.done
                                        ? const Icon(
                                            Icons.check_rounded,
                                            size: 16,
                                            color: Color(0xFF07110F),
                                          )
                                        : null,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.title,
                                        style: TextStyle(
                                          fontFamily: 'SpaceGrotesk',
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                          decoration: item.done
                                              ? TextDecoration.lineThrough
                                              : TextDecoration.none,
                                          color: item.done
                                              ? textMuted
                                              : textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        item.tag,
                                        style: TextStyle(
                                          fontFamily: 'SpaceGrotesk',
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: accent.withOpacity(0.85),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  onPressed: () => _deleteTask(item.id),
                                  icon: Icon(
                                    Icons.delete_outline_rounded,
                                    size: 20,
                                    color: textMuted,
                                  ),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                ),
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

class _FilterTab extends StatelessWidget {
  final String label;
  final bool selected;
  final Color accent;
  final Color textMuted;
  final VoidCallback onTap;

  const _FilterTab({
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
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: selected ? accent.withOpacity(0.18) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontFamily: 'SpaceGrotesk',
                fontSize: 12,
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
