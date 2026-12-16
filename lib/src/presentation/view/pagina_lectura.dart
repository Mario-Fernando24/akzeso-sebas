import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../capas/textos/textos_app.dart';
import '../../dominio/models/lectura_boleta.dart' hide BoletaLeida;
import '../bloc/lector_bloc.dart';
import '../bloc/lector_estado.dart';
import '../bloc/lector_evento.dart';
import '../sonido/control_sonido.dart';
import '../widget/avisos.dart';
import '../widget/hoja_sonido.dart';
import '../widget/resultado_lectura.dart';
import '../widget/visor_camara.dart';

/// Visor de boletas: la puerta arriba y las últimas lecturas abajo.
class PaginaLectura extends StatefulWidget {
  const PaginaLectura({
    required this.estado,
    required this.visor,
    required this.alCerrar,
    super.key,
  });

  final LectorEstado estado;
  final VisorQr? visor;
  final VoidCallback alCerrar;

  @override
  State<PaginaLectura> createState() => _PaginaLecturaState();
}

class _PaginaLecturaState extends State<PaginaLectura> {
  final ControlCamara _control = ControlCamara();
  var _enResultado = false;
  var _reanudarAlCerrar = true;

  void _avisar(LecturaBoleta lectura) {
    final aviso = lectura.permitida
        ? HapticFeedback.mediumImpact()
        : HapticFeedback.heavyImpact();
    aviso.catchError((_) {});
    SonidoScope.leer(context).tocar(lectura);
  }

  void _buscarCedula() {
    Avisos.fallo(context, mensaje: TextosApp.buscarCedulaAviso);
  }

  void _abrirDetalle(LecturaBoleta lectura) {
    if (_enResultado) {
      return;
    }
    _enResultado = true;
    _reanudarAlCerrar = true;
    _control.pausar?.call();
    final zonas =
        widget.estado.configurado?.configuracion.zonas
            .map((zona) => zona.nombre)
            .toList() ??
        const <String>[];
    Navigator.of(context)
        .push(
          PageRouteBuilder<void>(
            transitionDuration: const Duration(milliseconds: 460),
            reverseTransitionDuration: const Duration(milliseconds: 240),
            pageBuilder: (contexto, _, _) => ResultadoLectura(
              lectura: lectura,
              zonasAdmitidas: zonas,
              alOtra: () => Navigator.of(contexto).pop(),
              alCerrar: () {
                _reanudarAlCerrar = false;
                Navigator.of(contexto).pop();
                widget.alCerrar();
              },
            ),
            transitionsBuilder: (context, animacion, _, child) {
              final curva = animacion.status == AnimationStatus.reverse
                  ? Curves.easeInCubic
                  : Curves.easeOutCubic;
              final avance = curva.transform(animacion.value);
              return Opacity(
                opacity: avance,
                child: Transform.translate(
                  offset: Offset(0, 28 * (1 - avance)),
                  child: child,
                ),
              );
            },
          ),
        )
        .whenComplete(() {
          _enResultado = false;
          if (!mounted || !_reanudarAlCerrar) {
            return;
          }
          _control.reanudar?.call();
        });
  }

  @override
  Widget build(BuildContext context) {
    final lector = widget.estado.configurado;
    final puerta = lector?.configuracion.puerta.nombre ?? '';
    final zonas = lector?.configuracion.zonas.map((zona) => zona.nombre) ?? [];
    final admite = zonas.isEmpty ? TextosApp.sinZonas : zonas.join(' · ');
    final ajustes = SonidoScope.of(context).ajustes;
    final sonido = ajustes.activo && ajustes.volumen > 0;
    return BlocListener<LectorBloc, LectorEstado>(
      listenWhen: (antes, ahora) =>
          ahora.historial.length > antes.historial.length,
      listener: (context, estado) {
        if (_enResultado) {
          return;
        }
        final lectura = estado.historial.first;
        _avisar(lectura);
        _abrirDetalle(lectura);
      },
      child: ColoredBox(
        color: const Color(0xFF111111),
        child: Stack(
          fit: StackFit.expand,
          children: [
            _Camara(
              ocupado: widget.estado.ocupado,
              visor: widget.visor,
              control: _control,
              alLeer: (qr) => context.read<LectorBloc>().add(BoletaLeida(qr)),
            ),
            const IgnorePointer(child: CustomPaint(painter: _EsquinasMarco())),
            const IgnorePointer(
              child: Align(
                alignment: Alignment(0, -0.28),
                child: _LineaEscaneo(),
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  _Barra(puerta: puerta, alCerrar: widget.alCerrar),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 18, 24, 0),
                      child: Text(
                        '${TextosApp.admite} $admite',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  _Controles(
                    // sonido: sonido,
                    alLinterna: () => _control.alternarLinterna?.call(),
                    // alSonido: () => HojaSonido.abrir(context),
                    // alBuscar: _buscarCedula,
                  ),
                  const SizedBox(height: 118),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Barra extends StatelessWidget {
  const _Barra({required this.puerta, required this.alCerrar});

  final String puerta;
  final VoidCallback alCerrar;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: IconButton(
              onPressed: alCerrar,
              icon: const Icon(
                Icons.chevron_left,
                color: Colors.white,
                size: 30,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 64),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: const ShapeDecoration(
                color: Colors.white,
                shape: StadiumBorder(),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.circle, size: 9, color: Color(0xFF16A34A)),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      puerta.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF1C1917),
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Camara extends StatelessWidget {
  const _Camara({
    required this.ocupado,
    required this.visor,
    required this.control,
    required this.alLeer,
  });

  final bool ocupado;
  final VisorQr? visor;
  final ControlCamara control;
  final ValueChanged<String> alLeer;

  @override
  Widget build(BuildContext context) {
    final prueba = visor;
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: Color(0xFF1A1A1A)),
        if (prueba == null)
          VisorCamara(
            ocupado: ocupado,
            alLeer: alLeer,
            control: control,
            boleta: true,
          )
        else
          Center(
            child: prueba(ocupado: ocupado, alLeer: alLeer),
          ),
      ],
    );
  }
}

class _LineaEscaneo extends StatelessWidget {
  const _LineaEscaneo();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 3,
      margin: const EdgeInsets.symmetric(horizontal: 52),
      decoration: BoxDecoration(
        color: const Color(0xFFEC5C00),
        borderRadius: BorderRadius.circular(2),
        boxShadow: const [BoxShadow(color: Color(0x99EC5C00), blurRadius: 8)],
      ),
    );
  }
}

class _EsquinasMarco extends CustomPainter {
  const _EsquinasMarco();

  @override
  void paint(Canvas canvas, Size size) {
    final pintura = Paint()
      ..color = const Color(0xFFEC5C00)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    const largo = 54.0;
    const lado = 36.0;
    const arriba = 128.0;
    final abajo = size.height - 168;
    final derecha = size.width - lado;
    final trazo = Path()
      ..moveTo(lado, arriba + largo)
      ..lineTo(lado, arriba)
      ..lineTo(lado + largo, arriba)
      ..moveTo(derecha - largo, arriba)
      ..lineTo(derecha, arriba)
      ..lineTo(derecha, arriba + largo)
      ..moveTo(lado, abajo - largo)
      ..lineTo(lado, abajo)
      ..lineTo(lado + largo, abajo)
      ..moveTo(derecha - largo, abajo)
      ..lineTo(derecha, abajo)
      ..lineTo(derecha, abajo - largo);
    canvas.drawPath(trazo, pintura);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _Controles extends StatelessWidget {
  const _Controles({
    // required this.sonido,
    required this.alLinterna,
    // required this.alSonido,
    // required this.alBuscar,
  });

  // final bool sonido;
  final VoidCallback alLinterna;
  // final VoidCallback alSonido;
  // final VoidCallback alBuscar;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _Circulo(icono: Icons.flashlight_on_outlined, alPulsar: alLinterna),
        const SizedBox(width: 12),
        // _Circulo(
        //   icono: sonido ? Icons.volume_up_rounded : Icons.volume_off_rounded,
        //   alPulsar: alSonido,
        // ),
        // const SizedBox(width: 18),
        // _Circulo(icono: Icons.search, alPulsar: alBuscar),
      ],
    );
  }
}

class _Circulo extends StatelessWidget {
  const _Circulo({required this.icono, required this.alPulsar});

  final IconData icono;
  final VoidCallback alPulsar;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 6,
      shadowColor: const Color(0x66000000),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: alPulsar,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 56,
          height: 56,
          child: Icon(icono, color: const Color(0xFF1C1917)),
        ),
      ),
    );
  }
}
