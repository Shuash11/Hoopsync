import 'package:flutter/material.dart';

class ControlButtons extends StatelessWidget {
  final VoidCallback onReset;
  const ControlButtons({super.key, required this.onReset});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          icon: const Icon(Icons.refresh, size: 30),
          onPressed: onReset,
        ),
        const Text("Reset Match"),
      ],
    );
  }
}