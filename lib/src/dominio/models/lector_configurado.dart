import 'configuracion_puerta.dart';
import 'dispositivo.dart';

/// Token del celular y la puerta a la que quedó amarrado.
///
/// El token solo llega en configurar. Hay que guardarlo: no se vuelve a enviar.
class LectorConfigurado {
  const LectorConfigurado({
    required this.token,
    required this.dispositivo,
    required this.configuracion,
  });

  final String token;
  final Dispositivo dispositivo;
  final ConfiguracionPuerta configuracion;
}
