import 'package:flutter/material.dart';
import '../services/clima_service.dart';
import '../widgets/clima_card_widget.dart';
import '../widgets/alerta_widget.dart';
import '../widgets/historial_widget.dart';
import '../widgets/control_buttons_widget.dart';

class ClimaScreen extends StatefulWidget {
  const ClimaScreen({super.key});

  @override
  State<ClimaScreen> createState() => _ClimaScreenState();
}

class _ClimaScreenState extends State<ClimaScreen> {
  // Se instancia el servicio que encapsula la lógica de monitoreo
  final ClimaService _climaService = ClimaService();
  bool _isActive = false;

  @override
  void dispose() {
    // Es imperativo cerrar los streams para evitar memory leaks
    _climaService.dispose();
    super.dispose();
  }

  void _iniciar() {
    setState(() {
      _isActive = true;
    });
    _climaService.iniciarMonitoreo();
  }

  void _detener() {
    setState(() {
      _isActive = false;
    });
    _climaService.detenerMonitoreo();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('WeatherMonitor'),
        actions: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Icon(
                  Icons.circle,
                  color: _isActive ? Colors.green : Colors.red,
                  size: 16,
                ),
                const SizedBox(width: 8),
                Text(
                  _isActive ? 'Transmisión Activa' : 'Detenido',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // Banner de alerta (se muestra solo si hay eventos peligrosos en el stream)
              AlertaWidget(stream: _climaService.alertaStream),
              const SizedBox(height: 12),

              // Tarjeta principal escuchando al stream del clima actual
              ClimaCardWidget(stream: _climaService.climaStream),
              const SizedBox(height: 24),

              // Controles para gestionar el Timer del servicio
              ControlButtonsWidget(
                onIniciar: _iniciar,
                onDetener: _detener,
                isActive: _isActive,
              ),
              const SizedBox(height: 24),

              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Historial de Lecturas (Últimos 20)',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.blueGrey,
                  ),
                ),
              ),
              const Divider(),

              // Lista histórica escuchando al stream del historial de lecturas
              Expanded(
                child: HistorialWidget(stream: _climaService.historialStream),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
