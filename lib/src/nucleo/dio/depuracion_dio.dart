import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Interceptores de depuración.
///
/// Solo se agregan en debug. En release la lista queda vacía.
/// Para otro interceptor, añádelo a la lista de [interceptoresDepuracion].
List<Interceptor> interceptoresDepuracion() {
  if (!kDebugMode) {
    return const [];
  }
  return [
    InterceptorsWrapper(
      onRequest: (options, handler) {
        debugPrint('*** REQUEST ***');
        debugPrint('URL: ${options.uri}');
        debugPrint('METHOD: ${options.method}');
        debugPrint('HEADERS: ${options.headers}');
        debugPrint('BODY: ${options.data}');
        handler.next(options);
      },
    ),
    LogInterceptor(
      request: true,
      requestHeader: true,
      requestBody: true,
      responseHeader: true,
      // Muestra el JSON de la API, también en 4xx. En configurar ese
      // JSON incluye el token del celular: solo aparece en debug.
      responseBody: true,
      error: true,
      logPrint: _imprimir,
    ),
  ];
}

void _imprimir(Object objeto) {
  final texto = objeto.toString();
  const tamano = 800;
  if (texto.length <= tamano) {
    debugPrint(texto);
    return;
  }
  for (var inicio = 0; inicio < texto.length; inicio += tamano) {
    final fin = inicio + tamano > texto.length ? texto.length : inicio + tamano;
    debugPrint(texto.substring(inicio, fin));
  }
}
