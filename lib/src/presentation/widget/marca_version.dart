import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../capas/textos/textos_app.dart';

/// Muestra el versionName de Android, la versión visible: `1.0.0`.
class MarcaVersion extends StatelessWidget {
  const MarcaVersion({super.key});

  static const String visible = '1.0.0';

  static Future<String>? _version;

  static Future<String> _leer() {
    return _version ??= PackageInfo.fromPlatform()
        .then((info) => _nombre(info.version))
        .catchError((_) => visible);
  }

  static String _nombre(String version) {
    final nombre = version.split('+').first.trim();
    return nombre.isEmpty ? visible : nombre;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: _leer(),
      builder: (context, snapshot) {
        return Text(
          '${TextosApp.version} ${snapshot.data ?? MarcaVersion.visible}',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Color(0xFF8A847C),
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        );
      },
    );
  }
}
