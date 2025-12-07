import 'package:flutter/material.dart';

void showPopup(BuildContext context, String message) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      backgroundColor: const Color(0xFFE0F2F1),
      title: const Text('Alert', style: TextStyle(color: Colors.teal, fontWeight: FontWeight.bold)),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text("OK", style: TextStyle(color: Colors.teal)),
        ),
      ],
    ),
  );
}
