import 'package:flutter/material.dart';

class BuildAmenitiesGrid extends StatefulWidget {
  final List<String> amenities;
  final Function(List<String>)? onSelectionChanged;

  const BuildAmenitiesGrid({
    super.key,
    required this.amenities,
    this.onSelectionChanged,
  });

  @override
  State<BuildAmenitiesGrid> createState() => _BuildAmenitiesGridState();
}

class _BuildAmenitiesGridState extends State<BuildAmenitiesGrid> {
  final List<String> _selected = [];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: widget.amenities.map((amenity) {
        final isSelected = _selected.contains(amenity);
        return GestureDetector(
          onTap: () {
            setState(() {
              isSelected ? _selected.remove(amenity) : _selected.add(amenity);
            });
            widget.onSelectionChanged?.call(_selected);
          },
          child: Container(
            width: (MediaQuery.of(context).size.width - 56) / 2,
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
            decoration: BoxDecoration(
              color: isSelected ? Colors.green.shade100 : Colors.grey.shade200,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isSelected ? Colors.green : Colors.grey.shade400,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  isSelected ? Icons.check_circle : Icons.circle_outlined,
                  color: isSelected ? Colors.green : Colors.grey,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Flexible(
                    child: Text(amenity, style: const TextStyle(fontSize: 13))),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
