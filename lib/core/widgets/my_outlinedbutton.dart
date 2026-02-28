import 'package:flutter/material.dart';

class MyOutlinedButton extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  final bool isSelected;
  final Color selectedColor;
  final Color unselectedColor;
  final Color selectedBorderColor;
  final Color unselectedBorderColor;
  final Color selectedTextColor;
  final Color unselectedTextColor;
  final double borderRadius;
  final EdgeInsetsGeometry padding;

  const MyOutlinedButton({
    super.key,
    required this.text,
    required this.onTap,
    required this.isSelected,
    this.selectedColor = const Color(0xFFEBF2FF),
    this.unselectedColor = Colors.white,
    this.selectedBorderColor = const Color(0xFF2D68FF),
    this.unselectedBorderColor = Colors.grey,
    this.selectedTextColor = const Color(0xFF2D68FF),
    this.unselectedTextColor = Colors.black,
    this.borderRadius = 12,
    this.padding = const EdgeInsets.symmetric(vertical: 15),
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        backgroundColor: isSelected ? selectedColor : unselectedColor,
        side: BorderSide(
          color: isSelected ? selectedBorderColor : unselectedBorderColor,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        padding: padding,
      ),
      child: Text(
        text,
        style: TextStyle(
          color: isSelected ? selectedTextColor : unselectedTextColor,
        ),
      ),
    );
  }
}
