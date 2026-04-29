import 'package:flutter/material.dart';
import '../models/clima_data.dart';

class HistorialWidget extends StatelessWidget {
  final Stream<List<ClimaData>> stream;

  const HistorialWidget({super.key, required this.stream});

  IconData _getIcon(String condicion) {
    switch (condicion) {
      case 'Soleado':
        return Icons.wb_sunny;
      case 'Nublado':
        return Icons.cloud;
      case 'Lluvia':
        return Icons.grain;
      case 'Tormenta':
        return Icons.thunderstorm;
      default:
        return Icons.error;
    }
  }

  Color _getColor(String condicion) {
    switch (condicion) {
      case 'Soleado':
        return Colors.amber;
      case 'Nublado':
        return Colors.blueGrey;
      case 'Lluvia':
        return Colors.blue;
      case 'Tormenta':
        return Colors.deepPurple;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ClimaData>>(
      stream: stream,
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(
            child: Text(
              'Aún no hay registros climáticos.',
              style: TextStyle(color: Colors.grey),
            ),
          );
        }

        final historial = snapshot.data!;

        return ListView.builder(
          itemCount: historial.length,
          itemBuilder: (context, index) {
            final data = historial[index];
            return Card(
              margin: const EdgeInsets.symmetric(
                horizontal: 8.0,
                vertical: 4.0,
              ),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: _getColor(data.condicion).withOpacity(0.2),
                  child: Icon(
                    _getIcon(data.condicion),
                    color: _getColor(data.condicion),
                  ),
                ),
                title: Text(
                  '${data.temperatura}°C - ${data.condicion}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  'Hum: ${data.humedad}% | Viento: ${data.viento} km/h',
                ),
                trailing: Text(
                  '${data.timestamp.hour.toString().padLeft(2, '0')}:${data.timestamp.minute.toString().padLeft(2, '0')}',
                ),
              ),
            );
          },
        );
      },
    );
  }
}
