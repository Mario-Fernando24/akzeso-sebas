import '../../capas/textos/textos_app.dart';
import '../../dominio/models/configuracion_puerta.dart';
import '../../dominio/models/dispositivo.dart';
import '../../dominio/models/lector_configurado.dart';
import '../../nucleo/error/fallo.dart';

/// Traduce `data` de `POST /lector/configurar` a [LectorConfigurado].
class LectorConfiguradoModelo {
  const LectorConfiguradoModelo._();

  static LectorConfigurado desdeMapa(Map<String, dynamic> mapa) {
    final token = _texto(mapa['token'], obligatorio: true);
    if (token.isEmpty) {
      throw const Fallo(TextosApp.respuestaInvalida);
    }
    return LectorConfigurado(
      token: token,
      dispositivo: _dispositivo(_mapa(mapa['dispositivo'])),
      configuracion: _configuracion(_mapa(mapa['configuracion'])),
    );
  }

  static Map<String, dynamic> aMapa(LectorConfigurado lector) {
    final evento = lector.configuracion.evento;
    final escenario = evento.escenario;
    return {
      'token': lector.token,
      'dispositivo': {
        'id': lector.dispositivo.id,
        'identificador': lector.dispositivo.identificador,
        'nombre': lector.dispositivo.nombre,
        'plataforma': lector.dispositivo.plataforma,
        'evento_id': lector.dispositivo.eventoId,
        'puerta_id': lector.dispositivo.puertaId,
        'puerta_version': lector.dispositivo.puertaVersion,
        'activo': lector.dispositivo.activo,
        'configurado_en': lector.dispositivo.configuradoEn,
        'ultimo_uso_en': lector.dispositivo.ultimoUsoEn,
        'creado_en': lector.dispositivo.creadoEn,
      },
      'configuracion': {
        'version': lector.configuracion.version,
        'evento': {
          'id': evento.id,
          'nombre': evento.nombre,
          'estado': evento.estado,
          'fecha_inicio': evento.fechaInicio,
          'fecha_fin': evento.fechaFin,
          'fecha_apertura_puertas': evento.fechaAperturaPuertas,
          'escenario': escenario == null
              ? null
              : {'id': escenario.id, 'nombre': escenario.nombre},
        },
        'puerta': {
          'id': lector.configuracion.puerta.id,
          'nombre': lector.configuracion.puerta.nombre,
          'descripcion': lector.configuracion.puerta.descripcion,
        },
        'zonas': [
          for (final zona in lector.configuracion.zonas)
            {'id': zona.id, 'nombre': zona.nombre, 'tipo': zona.tipo},
        ],
        'acreditaciones': {
          'permitidas': lector.configuracion.acreditaciones.permitidas,
          'todas': lector.configuracion.acreditaciones.todas,
          'zona_ids': lector.configuracion.acreditaciones.zonaIds,
        },
        'generado_en': lector.configuracion.generadoEn,
      },
    };
  }

  static Dispositivo _dispositivo(Map<String, dynamic> mapa) {
    final identificador = _texto(mapa['identificador'], obligatorio: true);
    if (identificador.isEmpty) {
      throw const Fallo(TextosApp.respuestaInvalida);
    }
    return Dispositivo(
      id: _entero(mapa['id']),
      identificador: identificador,
      nombre: _texto(mapa['nombre']),
      plataforma: _texto(mapa['plataforma']),
      eventoId: _entero(mapa['evento_id']),
      puertaId: _entero(mapa['puerta_id']),
      puertaVersion: _entero(mapa['puerta_version']),
      activo: _bandera(mapa['activo']),
      configuradoEn: _texto(mapa['configurado_en']),
      ultimoUsoEn: _texto(mapa['ultimo_uso_en']),
      creadoEn: _texto(mapa['creado_en']),
    );
  }

  static ConfiguracionPuerta _configuracion(Map<String, dynamic> mapa) {
    return ConfiguracionPuerta(
      version: _entero(mapa['version']),
      evento: _evento(_mapa(mapa['evento'])),
      puerta: _puerta(_mapa(mapa['puerta'])),
      zonas: _zonas(mapa['zonas']),
      acreditaciones: _acreditaciones(_mapa(mapa['acreditaciones'])),
      generadoEn: _texto(mapa['generado_en']),
    );
  }

  static EventoAcceso _evento(Map<String, dynamic> mapa) {
    return EventoAcceso(
      id: _entero(mapa['id']),
      nombre: _texto(mapa['nombre'], obligatorio: true),
      estado: _texto(mapa['estado']),
      fechaInicio: _texto(mapa['fecha_inicio']),
      fechaFin: _texto(mapa['fecha_fin']),
      fechaAperturaPuertas: _texto(mapa['fecha_apertura_puertas']),
      escenario: _escenario(mapa['escenario']),
    );
  }

  static Escenario? _escenario(Object? valor) {
    if (valor == null) {
      return null;
    }
    final mapa = _mapa(valor);
    return Escenario(
      id: _entero(mapa['id']),
      nombre: _texto(mapa['nombre'], obligatorio: true),
    );
  }

  static Puerta _puerta(Map<String, dynamic> mapa) {
    return Puerta(
      id: _entero(mapa['id']),
      nombre: _texto(mapa['nombre'], obligatorio: true),
      descripcion: _texto(mapa['descripcion']),
    );
  }

  static List<Zona> _zonas(Object? valor) {
    if (valor is! List) {
      throw const Fallo(TextosApp.respuestaInvalida);
    }
    return [for (final item in valor) _zona(_mapa(item))];
  }

  static Zona _zona(Map<String, dynamic> mapa) {
    return Zona(
      id: _entero(mapa['id']),
      nombre: _texto(mapa['nombre'], obligatorio: true),
      tipo: _texto(mapa['tipo']),
    );
  }

  static Acreditaciones _acreditaciones(Map<String, dynamic> mapa) {
    return Acreditaciones(
      permitidas: _bandera(mapa['permitidas']),
      todas: _bandera(mapa['todas']),
      zonaIds: _enteros(mapa['zona_ids']),
    );
  }

  static Map<String, dynamic> _mapa(Object? valor) {
    if (valor is! Map) {
      throw const Fallo(TextosApp.respuestaInvalida);
    }
    return Map<String, dynamic>.from(valor);
  }

  static String _texto(Object? valor, {bool obligatorio = false}) {
    if (valor is String) {
      return valor;
    }
    if (valor == null && !obligatorio) {
      return '';
    }
    throw const Fallo(TextosApp.respuestaInvalida);
  }

  static int _entero(Object? valor) {
    if (valor is int) {
      return valor;
    }
    if (valor is num) {
      return valor.toInt();
    }
    throw const Fallo(TextosApp.respuestaInvalida);
  }

  static List<int> _enteros(Object? valor) {
    if (valor is! List) {
      throw const Fallo(TextosApp.respuestaInvalida);
    }
    return [for (final item in valor) _entero(item)];
  }

  static bool _bandera(Object? valor) {
    if (valor is bool) {
      return valor;
    }
    throw const Fallo(TextosApp.respuestaInvalida);
  }
}
