import 'package:flutter/material.dart';
import '../models/clima_data.dart';

class ClimaCardWidget extends StatelessWidget {
  final Stream<ClimaData> stream;

  const ClimaCardWidget({super.key, required this.stream});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<ClimaData>(
      stream: stream,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(32.0),
              child: Center(child: Text('Esperando lecturas...')),
            ),
          );
        }

        final data = snapshot.data!;
        Color bgColor;
        IconData iconData;

        // Selección dinámica de color e ícono según la condición
        switch (data.condicion) {
          case 'Soleado':
            bgColor = Colors.amber;
            iconData = Icons.wb_sunny;
            break;
          case 'Nublado':
            bgColor = Colors.blueGrey;
            iconData = Icons.cloud;
            break;
          case 'Lluvia':
            bgColor = Colors.blue;
            iconData = Icons.grain;
            break;
          case 'Tormenta':
            bgColor = Colors.deepPurple;
            iconData = Icons.thunderstorm;
            break;
          default:
            bgColor = Colors.grey;
            iconData = Icons.error;
        }

        return Card(
          color: bgColor,
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                Icon(iconData, size: 80, color: Colors.white),
                const SizedBox(height: 16),
                Text(
                  '${data.temperatura}°C',
                  style: const TextStyle(
                    fontSize: 56,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  data.condicion,
                  style: const TextStyle(fontSize: 28, color: Colors.white70),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildMetrica(Icons.water_drop, '${data.humedad}%'),
                    _buildMetrica(Icons.air, '${data.viento} km/h'),
                    _buildMetrica(
                      Icons.access_time,
                      '${data.timestamp.hour.toString().padLeft(2, '0')}:${data.timestamp.minute.toString().padLeft(2, '0')}',
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMetrica(IconData icon, String valor) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: 24),
        const SizedBox(height: 4),
        Text(valor, style: const TextStyle(color: Colors.white, fontSize: 16)),
      ],
    );
  }
}
