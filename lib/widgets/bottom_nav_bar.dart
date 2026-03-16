import 'package:flutter/material.dart';

class BottomNavBar extends StatefulWidget {
  final int currentIndex;
  final Function(int) onTap;

  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  State<BottomNavBar> createState() => _BottomNavBarState();
}

class _BottomNavBarState extends State<BottomNavBar> {
  // Sports categories with emojis
  final List<Map<String, dynamic>> sportItems = [
    {'label': 'Home', 'icon': Icons.home, 'emoji': '🏠'},
    {'label': 'Cricket', 'icon': Icons.sports_cricket, 'emoji': '🏏'},
    {'label': 'Football', 'icon': Icons.sports_soccer, 'emoji': '⚽'},
    {'label': 'Tennis', 'icon': Icons.sports_tennis, 'emoji': '🎾'},
    {'label': 'More', 'icon': Icons.more_horiz, 'emoji': '⋯'},
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: Theme.of(context).colorScheme.outlineVariant,
            width: 1,
          ),
        ),
      ),
      child: BottomNavigationBar(
        currentIndex: widget.currentIndex,
        onTap: widget.onTap,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
        items: sportItems.map((item) {
          return BottomNavigationBarItem(
            icon: Icon(item['icon']),
            label: item['label'],
            tooltip: item['label'],
          );
        }).toList(),
      ),
    );
  }
}
