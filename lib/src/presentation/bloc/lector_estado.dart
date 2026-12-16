import '../../dominio/models/conteo_lecturas.dart';
import '../../dominio/models/lectura_boleta.dart';
import '../../dominio/models/lector_configurado.dart';

/// Estado de configurar este celular y de leer boletas.
class LectorEstado {
  const LectorEstado({
    this.ocupado = false,
    this.error,
    this.codigo,
    this.configurado,
    this.lectura,
    this.historial = const [],
    this.conteo = const ConteoLecturas(),
  });

  final bool ocupado;
  final String? error;
  final String? codigo;
  final LectorConfigurado? configurado;
  final LecturaBoleta? lectura;
  final List<LecturaBoleta> historial;
  final ConteoLecturas conteo;

  bool get hayCelular => configurado != null;

  LectorEstado copiar({
    bool? ocupado,
    String? error,
    bool borrarError = false,
    String? codigo,
    bool borrarCodigo = false,
    LectorConfigurado? configurado,
    bool borrarCelular = false,
    LecturaBoleta? lectura,
    bool borrarLectura = false,
    List<LecturaBoleta>? historial,
    ConteoLecturas? conteo,
  }) {
    return LectorEstado(
      ocupado: ocupado ?? this.ocupado,
      error: borrarError ? null : error ?? this.error,
      codigo: borrarCodigo ? null : codigo ?? this.codigo,
      configurado: borrarCelular ? null : configurado ?? this.configurado,
      lectura: borrarCelular || borrarLectura ? null : lectura ?? this.lectura,
      historial: borrarCelular ? const [] : historial ?? this.historial,
      conteo: borrarCelular ? const ConteoLecturas() : conteo ?? this.conteo,
    );
  }
}
