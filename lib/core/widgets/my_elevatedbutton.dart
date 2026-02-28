import 'package:flutter/material.dart';

class MyElevatedButton extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;
  final IconData? icon;
  final Color? backgroundColor;
  final Gradient? gradient;
  final Color textColor;
  final BoxBorder? border;
  final double width;
  final double height;
  final double borderRadius;
  final double fontSize;
  final FontWeight fontWeight;
  final List<BoxShadow>? boxShadow;
  final bool isLoading;
  final bool enabled;

  const MyElevatedButton({
    super.key,
    required this.text,
    required this.onTap,
    this.backgroundColor,
    this.border,
    this.icon,
    this.gradient,
    this.textColor = Colors.white,
    this.width = double.infinity,
    this.height = 50,
    this.borderRadius = 12,
    this.fontSize = 16,
    this.fontWeight = FontWeight.w600,
    this.boxShadow,
    this.isLoading = false,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1 : 0.6,
      child: GestureDetector(
        onTap: (enabled && !isLoading && onTap != null) ? onTap : null,
        child: Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            border: border ?? Border.all(width: 1, color: Colors.black12),
            color: gradient == null ? backgroundColor ?? Colors.blue : null,
            gradient: gradient,
            borderRadius: BorderRadius.circular(borderRadius),
            boxShadow: boxShadow,
          ),
          alignment: Alignment.center,
          child: isLoading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : icon != null
                  ? Icon(icon, color: textColor)
                  : Text(
                      text,
                      style: TextStyle(
                        color: textColor,
                        fontSize: fontSize,
                        fontWeight: fontWeight,
                      ),
                    ),
        ),
      ),
    );
  }
}
