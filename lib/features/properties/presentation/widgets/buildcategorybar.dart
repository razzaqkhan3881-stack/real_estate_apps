import 'package:flutter/material.dart';

class BuildCategoryBar extends StatefulWidget {
  final List<Map<String, dynamic>> results;
  final Function(String? type)? onCategorySelected;

  const BuildCategoryBar({
    super.key,
    required this.results,
    this.onCategorySelected,
  });

  @override
  State<BuildCategoryBar> createState() => _BuildCategoryBarState();
}

class _BuildCategoryBarState extends State<BuildCategoryBar> {
  int _selected = 0;

  List<Map<String, dynamic>> get _chips {
    final Map<String, int> typeCounts = {};
    for (final p in widget.results) {
      final type = p['property_type']?.toString() ?? 'Other';
      typeCounts[type] = (typeCounts[type] ?? 0) + 1;
    }

    return [
      {'label': 'All', 'type': null, 'count': widget.results.length},
      ...typeCounts.entries.map(
        (e) => {'label': e.key, 'type': e.key, 'count': e.value},
      ),
    ];
  }

  @override
  void didUpdateWidget(BuildCategoryBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.results != widget.results) {
      setState(() => _selected = 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final chips = _chips;

    if (chips.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 60,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        itemCount: chips.length,
        itemBuilder: (context, index) {
          final chip = chips[index];
          final isSelected = _selected == index;
          final label = chip['label'] as String;
          final count = chip['count'] as int;
          final type = chip['type'] as String?;

          return GestureDetector(
            onTap: () {
              setState(() => _selected = index);
              widget.onCategorySelected?.call(type);
            },
            child: Container(
              margin: const EdgeInsets.only(right: 10),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFF1E88E5)
                    : const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(25),
              ),
              child: Center(
                child: Text(
                  '$label ($count)',
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.grey[700],
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
