/// Evento, puerta y zonas que el servicio devuelve al configurar el celular.
class ConfiguracionPuerta {
  const ConfiguracionPuerta({
    required this.version,
    required this.evento,
    required this.puerta,
    required this.zonas,
    required this.acreditaciones,
    required this.generadoEn,
  });

  final int version;
  final EventoAcceso evento;
  final Puerta puerta;
  final List<Zona> zonas;
  final Acreditaciones acreditaciones;
  final String generadoEn;
}

class EventoAcceso {
  const EventoAcceso({
    required this.id,
    required this.nombre,
    required this.estado,
    required this.fechaInicio,
    required this.fechaFin,
    required this.fechaAperturaPuertas,
    required this.escenario,
  });

  final int id;
  final String nombre;
  final String estado;
  final String fechaInicio;
  final String fechaFin;
  final String fechaAperturaPuertas;
  final Escenario? escenario;
}

class Escenario {
  const Escenario({required this.id, required this.nombre});

  final int id;
  final String nombre;
}

class Puerta {
  const Puerta({
    required this.id,
    required this.nombre,
    required this.descripcion,
  });

  final int id;
  final String nombre;
  final String descripcion;
}

class Zona {
  const Zona({required this.id, required this.nombre, required this.tipo});

  final int id;
  final String nombre;
  final String tipo;
}

class Acreditaciones {
  const Acreditaciones({
    required this.permitidas,
    required this.todas,
    required this.zonaIds,
  });

  final bool permitidas;
  final bool todas;
  final List<int> zonaIds;
}
