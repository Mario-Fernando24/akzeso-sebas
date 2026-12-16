/// Lo que el servicio respondió al leer el QR de una boleta.
class LecturaBoleta {
  const LecturaBoleta({
    required this.permitida,
    required this.codigo,
    required this.mensaje,
    this.repetida = false,
    this.boleta,
    this.ingreso,
    this.puerta,
    this.zonasPermitidas = const [],
  });

  final bool permitida;

  /// `resultado` si entró, o `error_code` si se rechazó.
  final String codigo;
  final String mensaje;
  final bool repetida;
  final BoletaLeida? boleta;
  final IngresoLeido? ingreso;

  /// Puerta en la que está este celular, cuando el rechazo la nombra.
  final String? puerta;
  final List<String> zonasPermitidas;
}

/// Datos de la boleta que sí vinieron en la respuesta.
class BoletaLeida {
  const BoletaLeida({
    this.codigo,
    this.zona,
    this.ubicacion,
    this.titular,
    this.documento,
  });

  final String? codigo;
  final String? zona;
  final String? ubicacion;
  final String? titular;
  final String? documento;

  bool get vacia =>
      codigo == null &&
      zona == null &&
      ubicacion == null &&
      titular == null &&
      documento == null;
}

/// Ingreso que el servicio registró, o el primero si la boleta ya había entrado.
class IngresoLeido {
  const IngresoLeido({this.puerta, this.leidoEn});

  final String? puerta;

  /// Fecha tal como la envió el servicio, con su zona horaria.
  final String? leidoEn;
}
