import 'package:boleteria_akzeso_/src/data/fuentes/preferencias_usuario_local.dart';
import 'package:boleteria_akzeso_/src/dominio/models/conteo_lecturas.dart';
import 'package:boleteria_akzeso_/src/dominio/models/lectura_boleta.dart';
import 'package:boleteria_akzeso_/src/nucleo/preferencias/almacen_seguro.dart';
import 'package:boleteria_akzeso_/src/nucleo/preferencias/preferencias_locales.dart';
import 'package:flutter_test/flutter_test.dart';

import 'soporte/datos_configurado.dart';

void main() {
  test('guarda el token aparte de la puerta y lo vuelve a leer', () async {
    final preferencias = _PreferenciasMemoria();
    final seguro = _SeguroMemoria();
    final usuario = PreferenciasUsuarioLocal(preferencias, seguro);
    final lector = lectorDeMuestra();

    await usuario.guardarIdentificador(lector.dispositivo.identificador);
    await usuario.guardar(lector);

    expect(preferencias.valores.containsValue(lector.token), isFalse);
    expect(seguro.valores[lector.token], isNull);
    expect(seguro.valores.values, contains(lector.token));

    final leido = await usuario.leer();
    expect(leido?.token, lector.token);
    expect(leido?.configuracion.puerta.nombre, 'Puerta Norte');
    expect(await usuario.leerIdentificador(), lector.dispositivo.identificador);

    const lectura = LecturaBoleta(
      permitida: false,
      codigo: 'QR_INVALIDO',
      mensaje: 'QR no válido',
    );
    await usuario.guardarConteo(const ConteoLecturas().sumar(lectura));
    expect((await usuario.leerConteo()).porCodigo['QR_INVALIDO'], 1);

    await usuario.borrar();
    expect(await usuario.leer(), isNull);
    expect((await usuario.leerConteo()).vacio, isTrue);
    expect(await usuario.leerIdentificador(), lector.dispositivo.identificador);
  });
}

class _PreferenciasMemoria implements PreferenciasLocales {
  final Map<String, String> valores = {};

  @override
  Future<void> borrar(String clave) async {
    valores.remove(clave);
  }

  @override
  Future<void> guardar(String clave, String valor) async {
    valores[clave] = valor;
  }

  @override
  Future<String?> leer(String clave) async => valores[clave];
}

class _SeguroMemoria implements AlmacenSeguro {
  final Map<String, String> valores = {};

  @override
  Future<void> borrar(String clave) async {
    valores.remove(clave);
  }

  @override
  Future<void> guardar(String clave, String valor) async {
    valores[clave] = valor;
  }

  @override
  Future<String?> leer(String clave) async => valores[clave];
}
