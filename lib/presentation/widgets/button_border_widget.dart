import 'package:flutter/material.dart';

class ButtonBorderWidget extends StatelessWidget {
  const ButtonBorderWidget({required this.label, required this.onPressed, super.key});
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ButtonStyle(
        foregroundColor: WidgetStateProperty.all(Colors.green),
        side: WidgetStateProperty.all(
          const BorderSide(color: Colors.green),
        ),
        padding: WidgetStateProperty.all(
          const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
        ),
      ),
      onPressed: onPressed,
      child:  Text(
        label,
        style: TextStyle(
          color: Colors.green,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
