import 'dart:async';
import 'dart:math';
import '../models/clima_data.dart';
import '../models/alerta_clima.dart';

class ClimaService {
  // Declaración de StreamControllers tipo broadcast para múltiples listeners
  final _climaController = StreamController<ClimaData>.broadcast();
  final _historialController = StreamController<List<ClimaData>>.broadcast();
  final _alertaController = StreamController<AlertaClima?>.broadcast();

  // Exposición encapsulada: solo se expone el getter de cada stream
  Stream<ClimaData> get climaStream => _climaController.stream;
  Stream<List<ClimaData>> get historialStream => _historialController.stream;
  Stream<AlertaClima?> get alertaStream => _alertaController.stream;

  Timer? _timer;
  final Random _random = Random();
  final List<ClimaData> _historial = [];

  final List<String> _condiciones = [
    'Soleado',
    'Nublado',
    'Lluvia',
    'Tormenta',
  ];

  void iniciarMonitoreo() {
    // Evita crear múltiples timers si ya está activo
    if (_timer != null && _timer!.isActive) return;

    // Timer periódico cada 3 segundos
    _timer = Timer.periodic(const Duration(seconds: 3), (timer) {
      _generarDatosYNotificar();
    });
  }

  void _generarDatosYNotificar() {
    // Generación de datos aleatorios según los rangos establecidos
    final temp = 10.0 + _random.nextDouble() * 40.0; // 10 a 50
    final hum = 20.0 + _random.nextDouble() * 80.0; // 20 a 100
    final viento = _random.nextDouble() * 120.0; // 0 a 120
    final condicion = _condiciones[_random.nextInt(_condiciones.length)];

    final data = ClimaData(
      temperatura: double.parse(temp.toStringAsFixed(1)),
      humedad: double.parse(hum.toStringAsFixed(1)),
      viento: double.parse(viento.toStringAsFixed(1)),
      condicion: condicion,
      timestamp: DateTime.now(),
    );

    // Emite el nuevo dato al stream de clima
    if (!_climaController.isClosed) {
      _climaController.add(data);
    }

    // Actualiza el historial (máximo 20 registros, el más reciente primero)
    _historial.insert(0, data);
    if (_historial.length > 20) {
      _historial.removeLast();
    }

    // Emite el historial actualizado
    if (!_historialController.isClosed) {
      _historialController.add(List.from(_historial));
    }

    _evaluarAlertas(data);
  }

  void _evaluarAlertas(ClimaData data) {
    AlertaClima? alerta;

    // Evaluación de umbrales en orden de prioridad (Peligro > Advertencia)
    if (data.condicion == 'Tormenta') {
      alerta = AlertaClima(
        tipo: 'TORMENTA',
        mensaje: 'Tormenta detectada en la zona',
        nivel: 'PELIGRO',
        timestamp: DateTime.now(),
      );
    } else if (data.viento >= 100) {
      alerta = AlertaClima(
        tipo: 'VIENTO',
        mensaje: 'Vientos peligrosos: ${data.viento} km/h',
        nivel: 'PELIGRO',
        timestamp: DateTime.now(),
      );
    } else if (data.viento >= 80) {
      alerta = AlertaClima(
        tipo: 'VIENTO',
        mensaje: 'Vientos fuertes: ${data.viento} km/h',
        nivel: 'ADVERTENCIA',
        timestamp: DateTime.now(),
      );
    } else if (data.temperatura >= 45) {
      alerta = AlertaClima(
        tipo: 'TEMPERATURA',
        mensaje: 'Temperatura extrema: ${data.temperatura}°C',
        nivel: 'PELIGRO',
        timestamp: DateTime.now(),
      );
    } else if (data.temperatura >= 40) {
      alerta = AlertaClima(
        tipo: 'TEMPERATURA',
        mensaje: 'Temperatura elevada: ${data.temperatura}°C',
        nivel: 'ADVERTENCIA',
        timestamp: DateTime.now(),
      );
    }

    if (!_alertaController.isClosed && alerta != null) {
      _alertaController.add(alerta);
    }
  }

  void detenerMonitoreo() {
    _timer?.cancel();
    _timer = null;
    // NOTA: Para cumplir con la directiva "La UI muestra el último estado registrado"
    // NO se cierran los StreamControllers aquí. Si se cerraran, el StreamBuilder
    // perdería el estado al intentar suscribirse de nuevo.
    // Los controladores se cierran adecuadamente en el método dispose().
  }

  void dispose() {
    detenerMonitoreo();
    _climaController.close();
    _historialController.close();
    _alertaController.close();
  }
}
