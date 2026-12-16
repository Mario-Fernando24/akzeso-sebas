import 'package:android_id/android_id.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';

import '../../capas/textos/textos_app.dart';
import '../../nucleo/error/fallo.dart';

/// Datos del celular que pide `POST /api/v1/lector/configurar`.
class Equipo {
  const Equipo({
    required this.identificador,
    required this.nombre,
    required this.plataforma,
  });

  final String identificador;
  final String nombre;
  final String plataforma;
}

abstract class LectorEquipo {
  Future<Equipo> leer();
}

/// Lee el device id, el nombre y si el celular es Android o iOS.
class LectorEquipoMovil implements LectorEquipo {
  LectorEquipoMovil({
    DeviceInfoPlugin? dispositivos,
    AndroidId? androidId,
    TargetPlatform? plataforma,
  }) : _dispositivos = dispositivos ?? DeviceInfoPlugin(),
       _androidId = androidId ?? const AndroidId(),
       _plataforma = plataforma ?? defaultTargetPlatform;

  final DeviceInfoPlugin _dispositivos;
  final AndroidId _androidId;
  final TargetPlatform _plataforma;

  @override
  Future<Equipo> leer() async {
    switch (_plataforma) {
      case TargetPlatform.android:
        final android = await _dispositivos.androidInfo;
        final id = await _androidId.getId();
        return Equipo(
          identificador: _exigir(id ?? ''),
          nombre: _nombre(android.name, android.model),
          plataforma: 'android',
        );
      case TargetPlatform.iOS:
        final ios = await _dispositivos.iosInfo;
        return Equipo(
          identificador: _exigir(ios.identifierForVendor ?? ''),
          nombre: _nombre(ios.name, ios.modelName),
          plataforma: 'ios',
        );
      default:
        throw const Fallo(TextosApp.soloMovil);
    }
  }

  String _exigir(String valor) {
    final texto = valor.trim();
    if (texto.isEmpty) {
      throw const Fallo(TextosApp.sinDatosCelular);
    }
    return texto;
  }

  String _nombre(String propio, String modelo) {
    final visible = propio.trim();
    if (visible.isNotEmpty) {
      return visible;
    }
    final comercial = modelo.trim();
    if (comercial.isNotEmpty) {
      return comercial;
    }
    throw const Fallo(TextosApp.sinDatosCelular);
  }
}
