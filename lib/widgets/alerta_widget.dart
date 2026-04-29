import 'dart:async';
import 'package:flutter/material.dart';
import '../models/alerta_clima.dart';

class AlertaWidget extends StatefulWidget {
  final Stream<AlertaClima?> stream;

  const AlertaWidget({super.key, required this.stream});

  @override
  State<AlertaWidget> createState() => _AlertaWidgetState();
}

class _AlertaWidgetState extends State<AlertaWidget> {
  AlertaClima? _alertaActual;
  Timer? _hideTimer;
  Timer? _pulseTimer;
  StreamSubscription? _subscription;
  bool _pulsar = false;

  @override
  void initState() {
    super.initState();
    // Suscripción manual al stream para controlar el ocultado automático
    _subscription = widget.stream.listen((alerta) {
      if (alerta != null) {
        setState(() {
          _alertaActual = alerta;
        });

        // Manejo de la animación pulsante para alertas de PELIGRO
        _pulseTimer?.cancel();
        if (alerta.nivel == 'PELIGRO') {
          _pulseTimer = Timer.periodic(const Duration(milliseconds: 500), (_) {
            if (mounted) setState(() => _pulsar = !_pulsar);
          });
        } else {
          setState(() => _pulsar = false);
        }

        // Auto-ocultar alerta después de 5 segundos
        _hideTimer?.cancel();
        _hideTimer = Timer(const Duration(seconds: 5), () {
          if (mounted) {
            setState(() {
              _alertaActual = null;
              _pulsar = false;
            });
            _pulseTimer?.cancel();
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    _pulseTimer?.cancel();
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_alertaActual == null) return const SizedBox.shrink();

    final isPeligro = _alertaActual!.nivel == 'PELIGRO';
    final bgColor = isPeligro ? Colors.red : Colors.orange;
    final iconData = isPeligro ? Icons.dangerous : Icons.warning_amber;

    // Uso de AnimatedContainer para lograr el efecto pulsante
    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      margin: EdgeInsets.all(_pulsar ? 14.0 : 8.0),
      padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 24.0),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12.0),
        boxShadow: _pulsar
            ? [
                BoxShadow(
                  color: bgColor.withOpacity(0.6),
                  blurRadius: 15,
                  spreadRadius: 3,
                ),
              ]
            : [const BoxShadow(color: Colors.black26, blurRadius: 5)],
      ),
      child: Row(
        children: [
          Icon(iconData, color: Colors.white, size: 36),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _alertaActual!.nivel,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  _alertaActual!.mensaje,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
