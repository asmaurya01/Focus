import 'package:flutter/material.dart';
import 'tools_hub_screen.dart';
import 'peace_screen.dart';
import 'breathing_screen.dart';
import 'reflection_screen.dart';
import 'wellness_screen.dart';
import 'todo_screen.dart';

class ToolsTab extends StatelessWidget {
  final Color accentColor;

  const ToolsTab({
    super.key,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return ToolsHubScreen(
      accentColor: accentColor,
      onOpenPeace: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PeaceScreen(accentColor: accentColor),
        ),
      ),
      onOpenBreathing: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => BreathingScreen(accentColor: accentColor),
        ),
      ),
      onOpenReflection: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ReflectionScreen(accentColor: accentColor),
        ),
      ),
      onOpenWellness: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => WellnessScreen(accentColor: accentColor),
        ),
      ),
      onOpenTodo: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => TodoScreen(accentColor: accentColor),
        ),
      ),
    );
  }
}
