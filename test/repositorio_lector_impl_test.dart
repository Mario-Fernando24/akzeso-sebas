import 'package:boleteria_akzeso_/src/data/fuentes/fuente_lector_remota.dart';
import 'package:boleteria_akzeso_/src/data/fuentes/lector_equipo.dart';
import 'package:boleteria_akzeso_/src/data/repositorios/repositorio_lector_impl.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'soporte/datos_configurado.dart';

void main() {
  test('manda el QR, el device id, el nombre y la plataforma', () async {
    final cliente = _DioFijo({
      'success': true,
      'message': 'Dispositivo configurado',
      'data': datosConfigurado(),
    });
    final repositorio = RepositorioLectorImpl(
      FuenteLectorRemota(cliente.dio),
      _EquipoFijo(),
    );

    await repositorio.configurar('c1.puerta');

    expect(cliente.cuerpo, {
      'qr_configuracion': 'c1.puerta',
      'dispositivo_identificador': 'android-id-1',
      'dispositivo_nombre': 'Pixel de Mario',
      'plataforma': 'android',
    });
  });
}

class _EquipoFijo implements LectorEquipo {
  @override
  Future<Equipo> leer() async {
    return const Equipo(
      identificador: 'android-id-1',
      nombre: 'Pixel de Mario',
      plataforma: 'android',
    );
  }
}

class _DioFijo {
  _DioFijo(this._respuesta) {
    dio = Dio();
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (opciones, cadena) {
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
  Map<String, dynamic>? cuerpo;
}
