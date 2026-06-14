import 'package:flutter/material.dart';

class LevelButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const LevelButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
          minimumSize: Size(double.infinity, 56), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
      onPressed: onTap,
      child: Text(label, style: TextStyle(fontSize: 16)),
    );
  }
}
