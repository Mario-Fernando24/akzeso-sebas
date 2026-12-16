import 'package:dio/dio.dart';

import '../../capas/textos/textos_app.dart';
import '../../dominio/models/lectura_boleta.dart';
import '../../dominio/models/lector_configurado.dart';
import '../../nucleo/error/fallo.dart';
import '../../nucleo/dio/cuerpo_dio.dart';
import '../modelos/lectura_boleta_modelo.dart';
import '../modelos/lector_configurado_modelo.dart';

/// Llama a configurar y a validar.
///
/// Configurar no manda Authorization. Validar sí: `Bearer` del token
/// que devolvió configurar.
class FuenteLectorRemota {
  const FuenteLectorRemota(this._dio);

  final Dio _dio;

  Future<LectorConfigurado> configurar({
    required String qrConfiguracion,
    required String dispositivoIdentificador,
    String? dispositivoNombre,
    String? plataforma,
  }) async {
    final qr = qrConfiguracion.trim();
    if (qr.isEmpty) {
      throw const Fallo(TextosApp.qrObligatorio, codigo: 'VALIDACION');
    }
    final cuerpo = <String, dynamic>{
      'qr_configuracion': qr,
      'dispositivo_identificador': dispositivoIdentificador,
    };
    if (dispositivoNombre != null && dispositivoNombre.isNotEmpty) {
      cuerpo['dispositivo_nombre'] = dispositivoNombre;
    }
    if (plataforma != null && plataforma.isNotEmpty) {
      cuerpo['plataforma'] = plataforma;
    }
    final respuesta = await _enviar(
      '/api/v1/lector/configurar',
      cuerpo,
      Options(),
    );
    if (respuesta['success'] == true) {
      final data = respuesta['data'];
      if (data is! Map) {
        throw const Fallo(TextosApp.respuestaInvalida);
      }
      return LectorConfiguradoModelo.desdeMapa(Map<String, dynamic>.from(data));
    }
    throw Fallo(_mensaje(respuesta), codigo: _codigo(respuesta));
  }

  /// `POST /api/v1/lector/validar`. Un 4xx con boleta es un rechazo, no un fallo.
  Future<LecturaBoleta> validar({
    required String qr,
    required String token,
  }) async {
    final texto = qr.trim();
    if (texto.isEmpty) {
      throw const Fallo(TextosApp.qrBoletaObligatorio, codigo: 'VALIDACION');
    }
    final respuesta = await _enviar(
      '/api/v1/lector/validar',
      {'qr': texto},
      Options(headers: {'Authorization': 'Bearer $token'}),
    );
    return LecturaBoletaModelo.desdeCuerpo(respuesta);
  }

  Future<Map<String, dynamic>> _enviar(
    String ruta,
    Map<String, dynamic> cuerpo,
    Options opciones,
  ) async {
    try {
      final respuesta = await _dio.post<dynamic>(
        ruta,
        data: cuerpo,
        options: opciones,
      );
      return mapaDio(respuesta.data);
    } on Fallo {
      rethrow;
    } on DioException catch (error) {
      final datos = error.response?.data;
      if (datos != null) {
        return mapaDio(datos);
      }
      throw const Fallo(TextosApp.sinConexion, esRed: true);
    } catch (_) {
      throw const Fallo(TextosApp.sinConexion, esRed: true);
    }
  }

  String? _codigo(Map<String, dynamic> cuerpo) {
    final codigo = cuerpo['error_code'];
    if (codigo is String && codigo.isNotEmpty) {
      return codigo;
    }
    return null;
  }

  String _mensaje(Map<String, dynamic> cuerpo) {
    final detalles = _detalles(cuerpo['errors']);
    if (detalles.isNotEmpty) {
      return detalles;
    }
    final mensaje = cuerpo['message'];
    if (mensaje is String && mensaje.isNotEmpty) {
      return mensaje;
    }
    return TextosApp.noSePudoConfigurar;
  }

  String _detalles(Object? errores) {
    if (errores is! Map) {
      return '';
    }
    final frases = <String>[];
    for (final valor in errores.values) {
      if (valor is List) {
        frases.addAll(
          valor.whereType<String>().where((frase) => frase.isNotEmpty),
        );
      } else if (valor is String && valor.isNotEmpty) {
        frases.add(valor);
      }
    }
    return frases.join(' ');
  }
}
