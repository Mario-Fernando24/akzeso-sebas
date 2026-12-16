import 'lectura_boleta.dart';

/// Cuántas boletas salieron bien y cuántas cayeron en cada rechazo.
class ConteoLecturas {
  const ConteoLecturas([this.porCodigo = const {}]);

  static const String correctas = 'correctas';

  final Map<String, int> porCodigo;

  bool get vacio => porCodigo.isEmpty;

  ConteoLecturas sumar(LecturaBoleta lectura) {
    final clave = lectura.permitida ? correctas : lectura.codigo;
    final siguiente = Map<String, int>.from(porCodigo);
    siguiente[clave] = (siguiente[clave] ?? 0) + 1;
    return ConteoLecturas(siguiente);
  }

  /// Correctas siempre van primero. Después, cada rechazo que ya ocurrió.
  List<({String clave, int total})> get filas {
    final lista = <({String clave, int total})>[
      (clave: correctas, total: porCodigo[correctas] ?? 0),
    ];
    for (final entrada in porCodigo.entries) {
      if (entrada.key == correctas || entrada.value <= 0) {
        continue;
      }
      lista.add((clave: entrada.key, total: entrada.value));
    }
    return lista;
  }

  Map<String, int> aMapa() => Map<String, int>.from(porCodigo);

  factory ConteoLecturas.desde(Object? datos) {
    if (datos is! Map) {
      return const ConteoLecturas();
    }
    final mapa = <String, int>{};
    for (final entrada in datos.entries) {
      final clave = entrada.key;
      final valor = entrada.value;
      if (clave is! String || valor is! num || valor <= 0) {
        continue;
      }
      mapa[clave] = valor.toInt();
    }
    return ConteoLecturas(mapa);
  }
}
