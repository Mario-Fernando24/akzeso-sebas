import 'dart:convert';

import '../../nucleo/preferencias/preferencias_locales.dart';

/// Qué resultado suena, y a qué volumen.
enum TipoSonido { exito, yaIngreso, pago, zona, error }

class AjustesSonido {
  const AjustesSonido({
    this.activo = true,
    this.volumen = 1,
    this.exito = true,
    this.yaIngreso = true,
    this.pago = true,
    this.zona = true,
    this.error = true,
  });

  final bool activo;
  final double volumen;
  final bool exito;
  final bool yaIngreso;
  final bool pago;
  final bool zona;
  final bool error;

  bool suena(TipoSonido tipo) {
    return switch (tipo) {
      TipoSonido.exito => exito,
      TipoSonido.yaIngreso => yaIngreso,
      TipoSonido.pago => pago,
      TipoSonido.zona => zona,
      TipoSonido.error => error,
    };
  }

  AjustesSonido copiar({
    bool? activo,
    double? volumen,
    bool? exito,
    bool? yaIngreso,
    bool? pago,
    bool? zona,
    bool? error,
  }) {
    return AjustesSonido(
      activo: activo ?? this.activo,
      volumen: volumen ?? this.volumen,
      exito: exito ?? this.exito,
      yaIngreso: yaIngreso ?? this.yaIngreso,
      pago: pago ?? this.pago,
      zona: zona ?? this.zona,
      error: error ?? this.error,
    );
  }

  Map<String, Object> aMapa() {
    return {
      'activo': activo,
      'volumen': volumen,
      'exito': exito,
      'yaIngreso': yaIngreso,
      'pago': pago,
      'zona': zona,
      'error': error,
    };
  }

  factory AjustesSonido.desde(String texto) {
    final datos = jsonDecode(texto);
    if (datos is! Map) {
      return const AjustesSonido();
    }
    bool bandera(String clave, bool base) {
      final valor = datos[clave];
      return valor is bool ? valor : base;
    }

    final volumen = datos['volumen'];
    return AjustesSonido(
      activo: bandera('activo', true),
      volumen: volumen is num ? volumen.toDouble().clamp(0, 1) : 1,
      exito: bandera('exito', true),
      yaIngreso: bandera('yaIngreso', true),
      pago: bandera('pago', true),
      zona: bandera('zona', true),
      error: bandera('error', true),
    );
  }
}

class AjustesSonidoLocal {
  const AjustesSonidoLocal(this._preferencias);

  static const String clave = 'ajustes_sonido';

  final PreferenciasLocales? _preferencias;

  Future<AjustesSonido> leer() async {
    final preferencias = _preferencias;
    if (preferencias == null) {
      return const AjustesSonido();
    }
    final texto = await preferencias.leer(clave);
    if (texto == null || texto.isEmpty) {
      return const AjustesSonido();
    }
    try {
      return AjustesSonido.desde(texto);
    } on FormatException {
      return const AjustesSonido();
    }
  }

  Future<void> guardar(AjustesSonido ajustes) async {
    final preferencias = _preferencias;
    if (preferencias == null) {
      return;
    }
    await preferencias.guardar(clave, jsonEncode(ajustes.aMapa()));
  }
}
