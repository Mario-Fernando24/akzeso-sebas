import 'dart:convert';

import '../../capas/textos/textos_app.dart';
import '../error/fallo.dart';

/// Convierte el `data` de Dio en un mapa JSON.
///
/// Dio a veces entrega el cuerpo ya decodificado y a veces como texto.
Map<String, dynamic> mapaDio(Object? datos) {
  if (datos is String) {
    try {
      datos = jsonDecode(datos);
    } catch (_) {
      throw const Fallo(TextosApp.respuestaInvalida);
    }
  }
  if (datos is! Map) {
    throw const Fallo(TextosApp.respuestaInvalida);
  }
  return Map<String, dynamic>.from(datos);
}
