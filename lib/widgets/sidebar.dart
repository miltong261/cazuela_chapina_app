import 'package:flutter/material.dart';

class Sidebar extends StatelessWidget {
  final List<Map<String, dynamic>> menuItems;
  final Function(int) onSelect;
  final int selectedIndex;

  const Sidebar({
    super.key,
    required this.menuItems,
    required this.onSelect,
    required this.selectedIndex,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            height: 100,
            color: Colors.blue,
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: const Text(
              'MENÚ',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ...List.generate(menuItems.length, (i) {
            final item = menuItems[i];
            return ListTile(
              leading: Icon(
                item['icon'] as IconData,
                color: i == selectedIndex ? Colors.blue : null,
              ),
              title: Text(item['name'] as String),
              selected: i == selectedIndex,
              onTap: () {
                onSelect(i);
                Navigator.pop(context);
                Navigator.pushNamed(context, item['route'].toString());
              },
            );
          }),
        ],
      ),
    );
  }
}
