import 'dart:convert';

import '../../dominio/models/conteo_lecturas.dart';
import '../../dominio/models/lector_configurado.dart';
import '../../dominio/repositorios/preferencias_usuario.dart';
import '../../nucleo/error/fallo.dart';
import '../../nucleo/preferencias/almacen_seguro.dart';
import '../../nucleo/preferencias/preferencias_locales.dart';
import '../modelos/lector_configurado_modelo.dart';

/// El identificador y la puerta viven en [PreferenciasLocales].
/// El token, solo en [AlmacenSeguro]: el servicio no lo vuelve a dar.
class PreferenciasUsuarioLocal implements PreferenciasUsuario {
  const PreferenciasUsuarioLocal(this._preferencias, this._seguro);

  static const String _claveIdentificador = 'dispositivo_identificador';
  static const String _claveConfiguracion = 'configuracion_lector';
  static const String _claveToken = 'token_dispositivo';
  static const String _claveConteo = 'conteo_lecturas';

  final PreferenciasLocales _preferencias;
  final AlmacenSeguro _seguro;

  @override
  Future<String?> leerIdentificador() async {
    final identificador = await _preferencias.leer(_claveIdentificador);
    if (identificador == null || identificador.isEmpty) {
      return null;
    }
    return identificador;
  }

  @override
  Future<void> guardarIdentificador(String identificador) {
    return _preferencias.guardar(_claveIdentificador, identificador);
  }

  @override
  Future<LectorConfigurado?> leer() async {
    final token = await _seguro.leer(_claveToken);
    final texto = await _preferencias.leer(_claveConfiguracion);
    if (token == null || token.isEmpty || texto == null || texto.isEmpty) {
      return null;
    }
    try {
      final datos = jsonDecode(texto);
      if (datos is! Map) {
        return null;
      }
      final mapa = Map<String, dynamic>.from(datos);
      mapa['token'] = token;
      return LectorConfiguradoModelo.desdeMapa(mapa);
    } on Fallo {
      return null;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> guardar(LectorConfigurado configuracion) async {
    await _seguro.guardar(_claveToken, configuracion.token);
    final mapa = LectorConfiguradoModelo.aMapa(configuracion)..remove('token');
    await _preferencias.guardar(_claveConfiguracion, jsonEncode(mapa));
  }

  @override
  Future<ConteoLecturas> leerConteo() async {
    final texto = await _preferencias.leer(_claveConteo);
    if (texto == null || texto.isEmpty) {
      return const ConteoLecturas();
    }
    try {
      return ConteoLecturas.desde(jsonDecode(texto));
    } catch (_) {
      return const ConteoLecturas();
    }
  }

  @override
  Future<void> guardarConteo(ConteoLecturas conteo) {
    return _preferencias.guardar(_claveConteo, jsonEncode(conteo.aMapa()));
  }

  @override
  Future<void> borrar() async {
    await _seguro.borrar(_claveToken);
    await _preferencias.borrar(_claveConfiguracion);
    await _preferencias.borrar(_claveConteo);
  }
}
