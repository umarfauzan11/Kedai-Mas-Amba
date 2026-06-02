import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CustomButton extends StatelessWidget {
  final String buttonText;
  final double buttonWidth;
  final double buttonHeight;
  final VoidCallback onPressed;
  final Color buttonColor;
  final Color textColor;
  final IconData? icon;
  final double iconOpacity;

  const CustomButton({
    super.key,
    required this.buttonText,
    required this.onPressed,
    this.buttonWidth = double.infinity,
    this.buttonHeight = 50,
    this.buttonColor = Colors.black,
    this.textColor = Colors.white,
    this.icon,
    this.iconOpacity = 0.5,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: buttonWidth,
      height: buttonHeight,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: buttonColor,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Opacity(
                opacity: iconOpacity,
                child: Icon(icon, color: textColor),
              ),
              const SizedBox(width: 8),
            ],
            Text(
              buttonText,
              style: GoogleFonts.inter(fontSize: 16, color: textColor),
            ),
          ],
        ),
      ),
    );
  }
}
