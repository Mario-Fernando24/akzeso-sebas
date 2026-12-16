import 'package:dio/dio.dart';

import '../../capas/variables/variables_app.dart';

/// Opciones compartidas de todas las llamadas.
///
/// Cambia aquí la base, los tiempos o las cabeceras. No pongas el token
/// del celular: cada endpoint lo agrega en su propia petición.
BaseOptions opcionesDio({String? urlBase}) {
  return BaseOptions(
    // https://api.akzesologistica.com
    baseUrl: urlBase ?? VariablesApp.urlBase,
    connectTimeout: VariablesApp.esperaRed,
    sendTimeout: VariablesApp.esperaRed,
    receiveTimeout: VariablesApp.esperaRed,
    contentType: Headers.jsonContentType,
    responseType: ResponseType.json,
    headers: const {Headers.acceptHeader: Headers.jsonContentType},
    // 4xx y 5xx también traen JSON. Dio no debe lanzar solo por el estado:
    // la fuente lee success y error_code del cuerpo.
    validateStatus: (estado) => estado != null,
  );
}
