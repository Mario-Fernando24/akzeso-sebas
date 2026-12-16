import 'package:boleteria_akzeso_/src/data/modelos/lector_configurado_modelo.dart';
import 'package:boleteria_akzeso_/src/nucleo/error/fallo.dart';
import 'package:flutter_test/flutter_test.dart';

import 'soporte/datos_configurado.dart';

void main() {
  test('lee el token, la puerta y las zonas del ejemplo 200', () {
    final lector = lectorDeMuestra();

    expect(lector.token, 'q8ZcV1kP3mT9xY2bN7rL5wQ1hJ4sD6fG8kA0zE2vC9uR3tB');
    expect(lector.dispositivo.id, 3);
    expect(lector.dispositivo.puertaId, 7);
    expect(lector.configuracion.evento.nombre, 'Clásico Nacional');
    expect(
      lector.configuracion.evento.escenario?.nombre,
      'Estadio Atanasio Girardot',
    );
    expect(lector.configuracion.puerta.nombre, 'Puerta Norte');
    expect(lector.configuracion.zonas.map((zona) => zona.nombre), [
      'Platea',
      'General',
    ]);
    expect(lector.configuracion.acreditaciones.permitidas, isTrue);
    expect(lector.configuracion.acreditaciones.zonaIds, [4]);
  });

  test('el mapa guardado vuelve a ser la misma configuración', () {
    final original = lectorDeMuestra();
    final otraVez = LectorConfiguradoModelo.desdeMapa(
      LectorConfiguradoModelo.aMapa(original),
    );

    expect(otraVez.token, original.token);
    expect(
      otraVez.dispositivo.identificador,
      original.dispositivo.identificador,
    );
    expect(otraVez.configuracion.puerta.id, original.configuracion.puerta.id);
    expect(
      otraVez.configuracion.zonas.map((zona) => zona.id),
      original.configuracion.zonas.map((zona) => zona.id),
    );
  });

  test('rechaza una respuesta sin token', () {
    final datos = datosConfigurado()..['token'] = '';

    expect(
      () => LectorConfiguradoModelo.desdeMapa(datos),
      throwsA(isA<Fallo>()),
    );
  });
}
