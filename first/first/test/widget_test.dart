import 'package:flutter/material.dart';

void showPopup(BuildContext context, String message) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      backgroundColor: const Color(0xFFE0F2F1), // soft teal background
      title: const Text(
        'Alert',
        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.teal),
      ),
      content: Text(
        message,
        style: const TextStyle(fontSize: 16),
      ),
      actions: [
        TextButton(
          child: const Text('OK', style: TextStyle(color: Colors.teal)),
          onPressed: () {
            Navigator.of(ctx).pop();
          },
        ),
      ],
    ),
  );
}
