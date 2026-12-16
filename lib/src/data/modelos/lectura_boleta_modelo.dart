import '../../capas/textos/textos_app.dart';
import '../../dominio/models/lectura_boleta.dart';

/// Traduce el cuerpo de `POST /api/v1/lector/validar`.
///
/// El 200 trae la boleta en `data`. El rechazo la trae en `errors`
/// y deja `data` en null.
class LecturaBoletaModelo {
  const LecturaBoletaModelo._();

  static LecturaBoleta desdeCuerpo(Map<String, dynamic> cuerpo) {
    final mensaje = _texto(cuerpo['message']) ?? TextosApp.noSePudoLeer;
    if (cuerpo['success'] == true) {
      final data = cuerpo['data'];
      if (data is! Map) {
        return LecturaBoleta(
          permitida: true,
          codigo: 'valida',
          mensaje: mensaje,
        );
      }
      final mapa = Map<String, dynamic>.from(data);
      return LecturaBoleta(
        permitida: mapa['permitido'] != false,
        codigo: _texto(mapa['resultado']) ?? 'valida',
        mensaje: mensaje,
        repetida: mapa['repetida'] == true,
        boleta: _boleta(mapa['boleta']),
        ingreso: _ingreso(mapa['ingreso']),
      );
    }
    final errores = cuerpo['errors'];
    final mapa = errores is Map
        ? Map<String, dynamic>.from(errores)
        : <String, dynamic>{};
    return LecturaBoleta(
      permitida: false,
      codigo: _texto(cuerpo['error_code']) ?? 'QR_INVALIDO',
      mensaje: mensaje,
      boleta: _boleta(mapa['boleta']),
      ingreso: _ingreso(mapa['primer_ingreso']),
      puerta: _puerta(mapa['puerta']),
      zonasPermitidas: _zonas(mapa['zonas_permitidas']),
    );
  }

  static BoletaLeida? _boleta(Object? valor) {
    if (valor is! Map) {
      return null;
    }
    final mapa = Map<String, dynamic>.from(valor);
    final zona = mapa['zona'];
    final titular = mapa['titular'];
    final boleta = BoletaLeida(
      codigo: _texto(mapa['codigo']),
      zona: zona is Map ? _texto(zona['nombre']) : null,
      ubicacion: _texto(mapa['ubicacion']),
      titular: titular is Map ? _texto(titular['nombre']) : null,
      documento: titular is Map ? _texto(titular['documento']) : null,
    );
    if (boleta.vacia) {
      return null;
    }
    return boleta;
  }

  static IngresoLeido? _ingreso(Object? valor) {
    if (valor is! Map) {
      return null;
    }
    final mapa = Map<String, dynamic>.from(valor);
    final ingreso = IngresoLeido(
      puerta: _puerta(mapa['puerta']),
      leidoEn: _texto(mapa['leido_en']),
    );
    if (ingreso.puerta == null && ingreso.leidoEn == null) {
      return null;
    }
    return ingreso;
  }

  static String? _puerta(Object? valor) {
    if (valor is String) {
      return _texto(valor);
    }
    if (valor is Map) {
      return _texto(valor['nombre']);
    }
    return null;
  }

  static List<String> _zonas(Object? valor) {
    if (valor is! List) {
      return const [];
    }
    final nombres = <String>[];
    for (final item in valor) {
      if (item is! Map) {
        continue;
      }
      final nombre = _texto(item['nombre']);
      if (nombre != null) {
        nombres.add(nombre);
      }
    }
    return nombres;
  }

  static String? _texto(Object? valor) {
    if (valor is! String) {
      return null;
    }
    final texto = valor.trim();
    if (texto.isEmpty) {
      return null;
    }
    return texto;
  }
}
