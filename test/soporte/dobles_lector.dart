import 'package:boleteria_akzeso_/src/dominio/models/conteo_lecturas.dart';
import 'package:boleteria_akzeso_/src/dominio/models/lectura_boleta.dart';
import 'package:boleteria_akzeso_/src/dominio/models/lector_configurado.dart';
import 'package:boleteria_akzeso_/src/dominio/repositorios/preferencias_usuario.dart';
import 'package:boleteria_akzeso_/src/dominio/repositorios/repositorio_lector.dart';

import 'datos_configurado.dart';

class RepositorioLectorFalso implements RepositorioLector {
  int llamadas = 0;
  String? ultimoQr;
  String? ultimoQrBoleta;
  String? ultimoToken;
  LecturaBoleta lectura = lecturaPermitida();

  @override
  Future<LectorConfigurado> configurar(String qrConfiguracion) async {
    llamadas += 1;
    ultimoQr = qrConfiguracion;
    return lectorDeMuestra();
  }

  @override
  Future<LecturaBoleta> validar({
    required String qr,
    required String token,
  }) async {
    ultimoQrBoleta = qr;
    ultimoToken = token;
    return lectura;
  }
}

LecturaBoleta lecturaPermitida() {
  return const LecturaBoleta(
    permitida: true,
    codigo: 'valida',
    mensaje: 'Ingreso permitido',
    boleta: BoletaLeida(
      zona: 'VIP',
      ubicacion: 'Fila C · Silla 12',
      titular: 'Camila Mendoza',
      documento: 'CC 1.020.844.319',
    ),
    ingreso: IngresoLeido(
      puerta: 'Puerta VIP',
      leidoEn: '2026-12-15T19:42:08-05:00',
    ),
  );
}

LecturaBoleta lecturaZona() {
  return const LecturaBoleta(
    permitida: false,
    codigo: 'ZONA_NO_PERMITIDA',
    mensaje: 'La zona de la boleta no tiene ingreso por esta puerta',
    boleta: BoletaLeida(
      codigo: 'AKZ-GEN-49201',
      zona: 'General',
      titular: 'Mateo Restrepo',
    ),
    puerta: 'Puerta VIP',
    zonasPermitidas: ['General'],
  );
}

class PreferenciasUsuarioFalsas implements PreferenciasUsuario {
  String? identificador;
  LectorConfigurado? guardada;
  ConteoLecturas conteo = const ConteoLecturas();

  @override
  Future<void> borrar() async {
    guardada = null;
    conteo = const ConteoLecturas();
  }

  @override
  Future<ConteoLecturas> leerConteo() async => conteo;

  @override
  Future<void> guardarConteo(ConteoLecturas conteo) async {
    this.conteo = conteo;
  }

  @override
  Future<void> guardar(LectorConfigurado configuracion) async {
    guardada = configuracion;
  }

  @override
  Future<void> guardarIdentificador(String identificador) async {
    this.identificador = identificador;
  }

  @override
  Future<LectorConfigurado?> leer() async => guardada;

  @override
  Future<String?> leerIdentificador() async => identificador;
}
