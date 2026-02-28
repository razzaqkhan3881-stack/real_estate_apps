import 'package:flutter/material.dart';

class MyTextButton extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;
  final Color textColor;
  final double fontSize;
  final FontWeight fontWeight;
  final bool underline;
  final EdgeInsetsGeometry padding;
  final MainAxisAlignment alignment;
  final Widget? icon;

  const MyTextButton({
    super.key,
    required this.text,
    required this.onTap,
    this.textColor = const Color(0xFF2D68FF),
    this.fontSize = 14,
    this.fontWeight = FontWeight.w600,
    this.underline = false,
    this.padding = EdgeInsets.zero,
    this.alignment = MainAxisAlignment.center,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: alignment,
          children: [
            if (icon != null) ...[icon!, const SizedBox(width: 6)],
            Text(
              text,
              style: TextStyle(
                color: textColor,
                fontSize: fontSize,
                fontWeight: fontWeight,
                decoration:
                    underline ? TextDecoration.underline : TextDecoration.none,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
