/// Error que ya tiene una frase lista para mostrar.
class Fallo implements Exception {
  const Fallo(this.mensaje, {this.esRed = false, this.codigo});

  final String mensaje;

  /// No hubo respuesta del servicio.
  final bool esRed;

  /// `error_code` del servicio, cuando viene en el cuerpo.
  final String? codigo;

  @override
  String toString() => mensaje;
}
