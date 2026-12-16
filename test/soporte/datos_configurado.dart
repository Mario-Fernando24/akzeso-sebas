import 'package:boleteria_akzeso_/src/data/modelos/lector_configurado_modelo.dart';
import 'package:boleteria_akzeso_/src/dominio/models/lector_configurado.dart';

/// `data` del ejemplo 200 de `POST /api/v1/lector/configurar`.
Map<String, dynamic> datosConfigurado() {
  return {
    'token': 'q8ZcV1kP3mT9xY2bN7rL5wQ1hJ4sD6fG8kA0zE2vC9uR3tB',
    'dispositivo': {
      'id': 3,
      'identificador': '3f1c2a9e-7b1d-4c55-9a0e-2d7c1f0b8e11',
      'nombre': 'Puerta Norte - Celular 1',
      'plataforma': 'android',
      'evento_id': 12,
      'puerta_id': 7,
      'puerta_version': 1,
      'activo': true,
      'configurado_en': '2026-12-20T15:02:11-05:00',
      'ultimo_uso_en': '2026-12-20T15:02:11-05:00',
      'creado_en': '2026-12-20T15:02:11-05:00',
    },
    'configuracion': {
      'version': 1,
      'evento': {
        'id': 12,
        'nombre': 'Clásico Nacional',
        'estado': 'publicado',
        'fecha_inicio': '2026-12-20T19:00:00-05:00',
        'fecha_fin': '2026-12-20T23:00:00-05:00',
        'fecha_apertura_puertas': '2026-12-20T16:30:00-05:00',
        'escenario': {'id': 4, 'nombre': 'Estadio Atanasio Girardot'},
      },
      'puerta': {
        'id': 7,
        'nombre': 'Puerta Norte',
        'descripcion': 'Acceso tribuna norte',
      },
      'zonas': [
        {'id': 21, 'nombre': 'Platea', 'tipo': 'venta'},
        {'id': 23, 'nombre': 'General', 'tipo': 'venta'},
      ],
      'acreditaciones': {
        'permitidas': true,
        'todas': false,
        'zona_ids': [4],
      },
      'generado_en': '2026-12-20T15:02:11-05:00',
    },
  };
}

LectorConfigurado lectorDeMuestra() {
  return LectorConfiguradoModelo.desdeMapa(datosConfigurado());
}
