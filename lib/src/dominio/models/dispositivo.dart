/// Celular que quedó asociado a una puerta.
class Dispositivo {
  const Dispositivo({
    required this.id,
    required this.identificador,
    required this.nombre,
    required this.plataforma,
    required this.eventoId,
    required this.puertaId,
    required this.puertaVersion,
    required this.activo,
    required this.configuradoEn,
    required this.ultimoUsoEn,
    required this.creadoEn,
  });

  final int id;
  final String identificador;
  final String nombre;
  final String plataforma;
  final int eventoId;
  final int puertaId;
  final int puertaVersion;
  final bool activo;
  final String configuradoEn;
  final String ultimoUsoEn;
  final String creadoEn;
}
