import 'package:flutter/material.dart';

class BuildCategoryBar extends StatefulWidget {
  final Function(String)? onCategorySelected;
  const BuildCategoryBar({super.key, this.onCategorySelected});

  @override
  State<BuildCategoryBar> createState() => _BuildCategoryBarState();
}

class _BuildCategoryBarState extends State<BuildCategoryBar> {
  int _selected = 0;
  final List<String> _chips = [
    "All (142)",
    "Apartments (89)",
    "Houses (34)",
    "Studios (19)"
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 60,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        itemCount: _chips.length,
        itemBuilder: (context, index) {
          final isSelected = _selected == index;
          return GestureDetector(
            onTap: () {
              setState(() => _selected = index);
              widget.onCategorySelected?.call(_chips[index]);
            },
            child: Container(
              margin: const EdgeInsets.only(right: 10),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFF1E88E5)
                    : const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(25),
              ),
              child: Center(
                child: Text(
                  _chips[index],
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.grey[700],
                    fontWeight: FontWeight.bold,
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
