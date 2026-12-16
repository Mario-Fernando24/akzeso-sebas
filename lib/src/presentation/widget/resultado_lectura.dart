import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../capas/textos/textos_app.dart';
import '../../dominio/models/lectura_boleta.dart';

/// Pantalla verde o roja después de leer una boleta.
class ResultadoLectura extends StatefulWidget {
  const ResultadoLectura({
    required this.lectura,
    required this.alOtra,
    required this.alCerrar,
    this.zonasAdmitidas = const [],
    super.key,
  });

  final LecturaBoleta lectura;
  final VoidCallback alOtra;
  final VoidCallback alCerrar;

  /// Localidades que esta puerta admite, según la configuración del celular.
  final List<String> zonasAdmitidas;

  @override
  State<ResultadoLectura> createState() => _ResultadoLecturaState();
}

class _ResultadoLecturaState extends State<ResultadoLectura>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entrada;

  @override
  void initState() {
    super.initState();
    _entrada = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 760),
    )..forward();
  }

  @override
  void dispose() {
    _entrada.dispose();
    super.dispose();
  }

  double _tramo(double inicio, double fin) {
    final crudo = ((_entrada.value - inicio) / (fin - inicio)).clamp(0.0, 1.0);
    return Curves.easeOutCubic.transform(crudo);
  }

  Widget _aparecer({
    required double inicio,
    required double fin,
    required Offset desde,
    required Widget child,
  }) {
    final avance = _tramo(inicio, fin);
    return Opacity(
      opacity: avance,
      child: Transform.translate(
        offset: Offset(desde.dx * (1 - avance), desde.dy * (1 - avance)),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lectura = widget.lectura;
    final alOtra = widget.alOtra;
    final zonasAdmitidas = widget.zonasAdmitidas;
    final permitida = lectura.permitida;
    final zona = lectura.codigo == 'ZONA_NO_PERMITIDA';
    final header = permitida
        ? const Color(0xFF146B3A)
        : const Color(0xFFC62828);
    final aviso = _avisoPuerta(lectura, zonasAdmitidas);
    final filas = permitida
        ? _filasPermitida(lectura)
        : zona
        ? _filasZona(lectura)
        : _filasRechazo(lectura);
    return Scaffold(
      backgroundColor: const Color(0xFFF7F4EF),
      body: AnimatedBuilder(
        animation: _entrada,
        builder: (context, _) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _aparecer(
                inicio: 0,
                fin: 0.46,
                desde: const Offset(0, -28),
                child: _Arco(
                  color: header,
                  permitida: permitida,
                  titulo: _titulo(lectura),
                  chip: _chip(lectura),
                  entrada: _entrada,
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (filas.isNotEmpty || permitida)
                        _aparecer(
                          inicio: 0.3,
                          fin: 0.74,
                          desde: const Offset(0, 36),
                          child: _Tarjeta(
                            children: [
                              ...filas,
                              if (permitida) ...[
                                const SizedBox(height: 8),
                                const _Aviso(
                                  color: Color(0xFFE7F6EC),
                                  borde: Color(0xFFD1FAE5),
                                  tinta: Color(0xFF166534),
                                  icono: Icons.check_circle,
                                  texto: TextosApp.ingresoRegistrado,
                                ),
                                const SizedBox(height: 8),
                              ],
                            ],
                          ),
                        ),
                      if (aviso != null) ...[
                        const SizedBox(height: 14),
                        _aparecer(
                          inicio: 0.5,
                          fin: 0.88,
                          desde: const Offset(0, 24),
                          child: _Aviso(
                            color: const Color(0xFFFDECEC),
                            borde: const Color(0xFFF8D0D0),
                            tinta: const Color(0xFFB42318),
                            icono: Icons.error_outline,
                            texto: aviso,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              _aparecer(
                inicio: 0.62,
                fin: 1,
                desde: const Offset(0, 16),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                    child: Column(
                      children: [
                        SizedBox(
                          width: double.infinity,
                          height: 54,
                          child: FilledButton(
                            onPressed: alOtra,
                            style: FilledButton.styleFrom(
                              backgroundColor: header,
                              foregroundColor: Colors.white,
                              shape: const StadiumBorder(),
                              textStyle: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            child: const Text(TextosApp.leerOtra),
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          height: 54,
                          child: OutlinedButton(
                            onPressed: widget.alCerrar,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: header,
                              side: BorderSide(color: header, width: 1.6),
                              shape: const StadiumBorder(),
                              textStyle: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            child: const Text(TextosApp.inicio),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Arco extends StatelessWidget {
  const _Arco({
    required this.color,
    required this.permitida,
    required this.titulo,
    required this.chip,
    required this.entrada,
  });

  final Color color;
  final bool permitida;
  final String titulo;
  final String chip;
  final Animation<double> entrada;

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: const _RecorteArco(),
      child: ColoredBox(
        color: color,
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 56),
            child: Column(
              children: [
                _Sello(permitida: permitida, entrada: entrada),
                const SizedBox(height: 16),
                Text(
                  titulo,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.4,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.sizeOf(context).width - 72,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white, width: 1.4),
                  ),
                  child: Text(
                    chip,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      height: 1.25,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Sello extends StatelessWidget {
  const _Sello({required this.permitida, required this.entrada});

  final bool permitida;
  final Animation<double> entrada;

  @override
  Widget build(BuildContext context) {
    final t = entrada.value;
    final crecimiento = Curves.elasticOut.transform(
      ((t - 0.08) / 0.48).clamp(0.0, 1.0),
    );
    final pulso = ((t - 0.05) / 0.42).clamp(0.0, 1.0);
    final tinta = permitida ? const Color(0xFF146B3A) : const Color(0xFFC62828);
    return Transform.translate(
      offset: Offset(permitida ? 0 : _sacudida(t), 0),
      child: SizedBox(
        width: 120,
        height: 120,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Opacity(
              opacity: (1 - pulso) * 0.45,
              child: Transform.scale(
                scale: 0.7 + pulso * 0.9,
                child: const SizedBox(
                  width: 84,
                  height: 84,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ),
            Transform.scale(
              scale: crecimiento,
              child: Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(
                  color: permitida
                      ? const Color(0xFFE7F6EC)
                      : const Color(0xFFFFF5F5),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  permitida ? Icons.check_rounded : Icons.block_rounded,
                  size: 46,
                  color: tinta,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

double _sacudida(double t) {
  if (t < 0.42 || t > 0.78) {
    return 0;
  }
  final local = (t - 0.42) / 0.36;
  return math.sin(local * math.pi * 4) * (1 - local) * 14;
}

class _RecorteArco extends CustomClipper<Path> {
  const _RecorteArco();

  @override
  Path getClip(Size size) {
    return Path()
      ..moveTo(0, 0)
      ..lineTo(0, size.height * 0.9)
      ..quadraticBezierTo(
        size.width / 2,
        size.height,
        size.width,
        size.height * 0.9,
      )
      ..lineTo(size.width, 0)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _Tarjeta extends StatelessWidget {
  const _Tarjeta({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE7E5E4)),
      ),
      child: Column(children: children),
    );
  }
}

class _Dato extends StatelessWidget {
  const _Dato({
    required this.etiqueta,
    required this.valor,
    this.enfasis = false,
  });

  final String etiqueta;
  final String? valor;
  final bool enfasis;

  @override
  Widget build(BuildContext context) {
    return _Linea(
      etiqueta: etiqueta,
      valor: Text(
        valor == null || valor!.isEmpty ? '—' : valor!,
        textAlign: TextAlign.right,
        style: TextStyle(
          color: enfasis ? const Color(0xFF2563EB) : const Color(0xFF1C1917),
          fontSize: 16,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _Linea extends StatelessWidget {
  const _Linea({required this.etiqueta, required this.valor});

  final String etiqueta;
  final Widget valor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFE7E5E4))),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            etiqueta,
            style: const TextStyle(color: Color(0xFF78716C), fontSize: 13),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Align(alignment: Alignment.centerRight, child: valor),
          ),
        ],
      ),
    );
  }
}

class _Aviso extends StatelessWidget {
  const _Aviso({
    required this.color,
    required this.borde,
    required this.tinta,
    required this.icono,
    required this.texto,
  });

  final Color color;
  final Color borde;
  final Color tinta;
  final IconData icono;
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borde),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icono, size: 18, color: tinta),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              texto,
              style: TextStyle(
                color: tinta,
                fontSize: 14,
                height: 1.35,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

List<Widget> _filasPermitida(LecturaBoleta lectura) {
  final boleta = lectura.boleta;
  final ingreso = lectura.ingreso;
  return [
    _Dato(etiqueta: TextosApp.localidad, valor: _mayus(boleta?.zona)),
    _Dato(
      etiqueta: TextosApp.ubicacion,
      valor: _mayus(boleta?.ubicacion),
      enfasis: true,
    ),
    _Dato(etiqueta: TextosApp.asistente, valor: boleta?.titular),
    _Dato(etiqueta: TextosApp.documento, valor: boleta?.documento),
    _Dato(etiqueta: TextosApp.puerta, valor: ingreso?.puerta),
    _Dato(etiqueta: TextosApp.horaIngreso, valor: _hora(ingreso?.leidoEn)),
  ];
}

List<Widget> _filasZona(LecturaBoleta lectura) {
  final boleta = lectura.boleta;
  return [
    _Linea(
      etiqueta: TextosApp.localidad,
      valor: Align(
        alignment: Alignment.centerRight,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: const ShapeDecoration(
            color: Color(0xFFF8D0D0),
            shape: StadiumBorder(),
          ),
          child: Text(
            _mayus(boleta?.zona) ?? '—',
            style: const TextStyle(
              color: Color(0xFF9F1239),
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    ),
    _Dato(etiqueta: TextosApp.puertaActual, valor: _mayus(lectura.puerta)),
    _Dato(
      etiqueta: TextosApp.asistente,
      valor: _ocultarNombre(boleta?.titular),
    ),
    _Dato(
      etiqueta: TextosApp.codigoBoleta,
      valor: _ocultarFinal(boleta?.codigo),
    ),
  ];
}

List<Widget> _filasRechazo(LecturaBoleta lectura) {
  final boleta = lectura.boleta;
  final ingreso = lectura.ingreso;
  return [
    if (boleta?.zona != null)
      _Dato(etiqueta: TextosApp.localidad, valor: _mayus(boleta?.zona)),
    if (boleta?.ubicacion != null)
      _Dato(etiqueta: TextosApp.ubicacion, valor: boleta?.ubicacion),
    if (boleta?.titular != null)
      _Dato(
        etiqueta: TextosApp.asistente,
        valor: _ocultarNombre(boleta?.titular),
      ),
    if (boleta?.documento != null)
      _Dato(
        etiqueta: TextosApp.documento,
        valor: _ocultarFinal(boleta?.documento),
      ),
    if (boleta?.codigo != null)
      _Dato(
        etiqueta: TextosApp.codigoBoleta,
        valor: _ocultarFinal(boleta?.codigo),
      ),
    if (ingreso?.puerta != null)
      _Dato(etiqueta: TextosApp.puerta, valor: ingreso?.puerta),
    if (ingreso?.leidoEn != null)
      _Dato(etiqueta: TextosApp.horaIngreso, valor: _hora(ingreso?.leidoEn)),
  ];
}

String? _avisoPuerta(LecturaBoleta lectura, List<String> zonasConfiguradas) {
  if (lectura.codigo != 'ZONA_NO_PERMITIDA') {
    return null;
  }
  final zonas = lectura.zonasPermitidas.isNotEmpty
      ? lectura.zonasPermitidas
      : zonasConfiguradas;
  if (zonas.isEmpty) {
    return TextosApp.boletaSigueValida;
  }
  return '${TextosApp.soloAdmite} ${_unir(zonas)}. ${TextosApp.boletaSigueValida}';
}

String _unir(List<String> nombres) {
  if (nombres.length == 1) {
    return nombres.first;
  }
  if (nombres.length == 2) {
    return '${nombres[0]} y ${nombres[1]}';
  }
  final inicio = nombres.sublist(0, nombres.length - 1).join(', ');
  return '$inicio y ${nombres.last}';
}

String _titulo(LecturaBoleta lectura) {
  if (lectura.permitida) {
    return TextosApp.accesoPermitido;
  }
  return switch (lectura.codigo) {
    'ZONA_NO_PERMITIDA' => TextosApp.localidadNoAdmitida,
    'YA_INGRESO' => TextosApp.yaIngreso,
    'PUERTAS_CERRADAS' => TextosApp.puertasCerradas,
    'PAGO_PENDIENTE' => TextosApp.pagoPendiente,
    'BOLETA_ANULADA' => TextosApp.boletaAnulada,
    'QR_REVOCADO' => TextosApp.qrReemplazado,
    'QR_OTRO_EVENTO' => TextosApp.otroEvento,
    'MAX_INGRESOS' => TextosApp.maximoIngresos,
    'EVENTO_CANCELADO' => TextosApp.eventoCancelado,
    'QR_INVALIDO' || 'VALIDACION' => TextosApp.qrNoValido,
    'LIMITE_PETICIONES' => TextosApp.demasiadasLecturas,
    'DISPOSITIVO_NO_AUTENTICADO' => TextosApp.celularNoVinculado,
    'DISPOSITIVO_REVOCADO' => TextosApp.celularBloqueado,
    'CONFIGURACION_REVOCADA' => TextosApp.configuracionRevocada,
    'PUERTA_INACTIVA' => TextosApp.puertaInactiva,
    'EMPRESA_INACTIVA' => TextosApp.empresaSuspendida,
    _ => lectura.mensaje.toUpperCase(),
  };
}

String _chip(LecturaBoleta lectura) {
  if (lectura.permitida) {
    return lectura.repetida ? lectura.mensaje : TextosApp.primerIngreso;
  }
  return switch (lectura.codigo) {
    'ZONA_NO_PERMITIDA' => TextosApp.puertaIncorrecta,
    'PAGO_PENDIENTE' => TextosApp.debePorPagarAviso,
    'YA_INGRESO' => TextosApp.yaIngresoCorto,
    _ => lectura.mensaje,
  };
}

String? _ocultarNombre(String? texto) {
  final letras = texto?.trim().characters;
  if (letras == null || letras.isEmpty) {
    return null;
  }
  if (letras.length == 1) {
    return letras.string;
  }
  return '${letras.first}${'*' * (letras.length - 1)}';
}

String? _ocultarFinal(String? texto) {
  final letras = texto?.trim().characters;
  if (letras == null || letras.isEmpty) {
    return null;
  }
  if (letras.length <= 3) {
    return letras.string;
  }
  final visibles = letras.getRange(letras.length - 3).string;
  return '${'*' * (letras.length - 3)}$visibles';
}

String? _mayus(String? texto) {
  if (texto == null || texto.isEmpty) {
    return null;
  }
  return texto.toUpperCase();
}

String? _hora(String? iso) {
  if (iso == null) {
    return null;
  }
  final marca = iso.indexOf('T');
  if (marca < 0 || iso.length < marca + 9) {
    return iso;
  }
  return iso.substring(marca + 1, marca + 9);
}
