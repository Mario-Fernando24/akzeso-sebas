import 'package:boleteria_akzeso_/src/capas/textos/textos_app.dart';
import 'package:boleteria_akzeso_/src/data/fuentes/fuente_lector_remota.dart';
import 'package:boleteria_akzeso_/src/nucleo/error/fallo.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'soporte/datos_configurado.dart';

void main() {
  test('envía el QR sin autorización y lee el token', () async {
    final cliente = _DioFijo({
      'success': true,
      'message': 'Dispositivo configurado',
      'data': datosConfigurado(),
    });
    final fuente = FuenteLectorRemota(cliente.dio);

    final lector = await fuente.configurar(
      qrConfiguracion: 'c1.puerta',
      dispositivoIdentificador: '3f1c2a9e-7b1d-4c55-9a0e-2d7c1f0b8e11',
      dispositivoNombre: 'Celular Android',
      plataforma: 'android',
    );

    expect(cliente.ruta, '/api/v1/lector/configurar');
    expect(cliente.cuerpo, {
      'qr_configuracion': 'c1.puerta',
      'dispositivo_identificador': '3f1c2a9e-7b1d-4c55-9a0e-2d7c1f0b8e11',
      'dispositivo_nombre': 'Celular Android',
      'plataforma': 'android',
    });
    expect(lector.configuracion.puerta.nombre, 'Puerta Norte');
  });

  test('omite plataforma cuando el equipo no es un celular', () async {
    final cliente = _DioFijo({
      'success': true,
      'message': 'Dispositivo configurado',
      'data': datosConfigurado(),
    });
    final fuente = FuenteLectorRemota(cliente.dio);

    await fuente.configurar(
      qrConfiguracion: 'c1.puerta',
      dispositivoIdentificador: 'uuid',
      dispositivoNombre: 'Celular AKZESO',
    );

    expect(cliente.cuerpo?.containsKey('plataforma'), isFalse);
  });

  test('envía cualquier QR al configurar', () async {
    final cliente = _DioFijo({
      'success': true,
      'message': 'Dispositivo configurado',
      'data': datosConfigurado(),
    });
    final fuente = FuenteLectorRemota(cliente.dio);

    await fuente.configurar(
      qrConfiguracion: 'v1.boleta',
      dispositivoIdentificador: 'uuid',
    );

    expect(cliente.ruta, '/api/v1/lector/configurar');
    expect(cliente.cuerpo?['qr_configuracion'], 'v1.boleta');
  });

  test('expone el código cuando el QR de la puerta no sirve', () async {
    final fuente = FuenteLectorRemota(
      _DioFijo({
        'success': false,
        'data': null,
        'error_code': 'CONFIG_QR_INVALIDO',
        'message': 'El QR de configuración no es válido',
      }).dio,
    );

    expect(
      () => fuente.configurar(
        qrConfiguracion: 'c1.basura',
        dispositivoIdentificador: 'uuid',
      ),
      throwsA(
        isA<Fallo>()
            .having((fallo) => fallo.codigo, 'codigo', 'CONFIG_QR_INVALIDO')
            .having((fallo) => fallo.mensaje, 'mensaje', TextosApp.qrInvalido),
      ),
    );
  });

  test('muestra el campo que faltó en una validación', () async {
    final fuente = FuenteLectorRemota(
      _DioFijo({
        'success': false,
        'data': null,
        'error_code': 'VALIDACION',
        'message': 'Datos inválidos',
        'errors': {
          'qr_configuracion': ['El campo QR de configuración es obligatorio.'],
        },
      }).dio,
    );

    expect(
      () => fuente.configurar(
        qrConfiguracion: 'c1.',
        dispositivoIdentificador: 'uuid',
      ),
      throwsA(
        isA<Fallo>()
            .having((fallo) => fallo.codigo, 'codigo', 'VALIDACION')
            .having(
              (fallo) => fallo.mensaje,
              'mensaje',
              TextosApp.qrObligatorio,
            ),
      ),
    );
  });

  test('envía el texto completo de cualquier QR', () async {
    final cliente = _DioFijo({
      'success': false,
      'data': null,
      'error_code': 'QR_INVALIDO',
      'message': 'El QR no es válido',
    });
    final fuente = FuenteLectorRemota(cliente.dio);

    final lectura = await fuente.validar(
      qr: '  https://boleta.ejemplo/abc  ',
      token: 'token-1',
    );

    expect(cliente.ruta, '/api/v1/lector/validar');
    expect(cliente.cuerpo, {'qr': 'https://boleta.ejemplo/abc'});
    expect(cliente.autorizacion, 'Bearer token-1');
    expect(lectura.permitida, isFalse);
    expect(lectura.codigo, 'QR_INVALIDO');
  });

  test('envía el QR de la boleta con el token y lee el ingreso', () async {
    final cliente = _DioFijo({
      'success': true,
      'message': 'Ingreso permitido',
      'data': {
        'resultado': 'valida',
        'permitido': true,
        'repetida': false,
        'ingreso': {
          'puerta': 'Puerta Norte',
          'leido_en': '2026-12-20T17:05:42-05:00',
        },
        'boleta': {
          'codigo': 'AKZ-7F3K9Q',
          'zona': {'nombre': 'Platea'},
          'ubicacion': 'Platea A-1',
          'titular': {'nombre': 'Ana Gómez', 'documento': 'CC 1020304050'},
        },
      },
    });
    final fuente = FuenteLectorRemota(cliente.dio);

    final lectura = await fuente.validar(qr: ' v1.boleta ', token: 'token-1');

    expect(cliente.ruta, '/api/v1/lector/validar');
    expect(cliente.cuerpo, {'qr': 'v1.boleta'});
    expect(cliente.autorizacion, 'Bearer token-1');
    expect(lectura.permitida, isTrue);
    expect(lectura.boleta?.zona, 'Platea');
    expect(lectura.boleta?.titular, 'Ana Gómez');
    expect(lectura.ingreso?.puerta, 'Puerta Norte');
    expect(lectura.ingreso?.leidoEn, '2026-12-20T17:05:42-05:00');
  });

  test('un rechazo de zona trae la boleta y no se lanza como fallo', () async {
    final fuente = FuenteLectorRemota(
      _DioFijo({
        'success': false,
        'data': null,
        'error_code': 'ZONA_NO_PERMITIDA',
        'message': 'La zona de la boleta no tiene ingreso por esta puerta',
        'errors': {
          'boleta': {
            'codigo': 'AKZ-7F3K9Q',
            'zona': {'nombre': 'Palcos'},
            'titular': {'nombre': 'Ana Gómez'},
          },
          'puerta': {'nombre': 'Puerta Norte'},
          'zonas_permitidas': [
            {'nombre': 'Platea'},
            {'nombre': 'General'},
          ],
        },
      }).dio,
    );

    final lectura = await fuente.validar(qr: 'v1.boleta', token: 'token-1');

    expect(lectura.permitida, isFalse);
    expect(lectura.codigo, 'ZONA_NO_PERMITIDA');
    expect(lectura.boleta?.zona, 'Palcos');
    expect(lectura.puerta, 'Puerta Norte');
    expect(lectura.zonasPermitidas, ['Platea', 'General']);
  });
}

class _DioFijo {
  _DioFijo(this._respuesta) {
    dio = Dio();
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (opciones, cadena) {
          ruta = opciones.path;
          autorizacion = opciones.headers['Authorization']?.toString();
          final datos = opciones.data;
          cuerpo = datos is Map ? Map<String, dynamic>.from(datos) : null;
          cadena.resolve(
            Response<dynamic>(
              requestOptions: opciones,
              statusCode: 200,
              data: _respuesta,
            ),
          );
        },
      ),
    );
  }

  final Map<String, dynamic> _respuesta;
  late final Dio dio;
  String? ruta;
  String? autorizacion;
  Map<String, dynamic>? cuerpo;
}
