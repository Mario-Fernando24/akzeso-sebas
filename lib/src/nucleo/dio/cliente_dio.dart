import 'package:dio/dio.dart';

import 'depuracion_dio.dart';
import 'opciones_dio.dart';

/// Un solo Dio para todos los endpoints.
///
/// La base y los tiempos están en [opcionesDio].
/// Los logs de debug están en [interceptoresDepuracion].
Dio crearDio({String? urlBase}) {
  final dio = Dio(opcionesDio(urlBase: urlBase));
  dio.interceptors.addAll(interceptoresDepuracion());
  return dio;
}
