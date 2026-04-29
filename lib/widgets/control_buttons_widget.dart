import 'package:flutter/material.dart';

class ControlButtonsWidget extends StatelessWidget {
  final VoidCallback onIniciar;
  final VoidCallback onDetener;
  final bool isActive;

  const ControlButtonsWidget({
    super.key,
    required this.onIniciar,
    required this.onDetener,
    required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        ElevatedButton.icon(
          onPressed: isActive ? null : onIniciar,
          icon: const Icon(Icons.play_arrow),
          label: const Text('INICIAR'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
        ),
        ElevatedButton.icon(
          onPressed: isActive ? onDetener : null,
          icon: const Icon(Icons.stop),
          label: const Text('DETENER'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
        ),
      ],
    );
  }
}
