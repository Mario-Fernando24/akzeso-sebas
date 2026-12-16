import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../capas/textos/textos_app.dart';
import '../bloc/lector_bloc.dart';
import '../bloc/lector_estado.dart';
import '../bloc/lector_evento.dart';
import '../widget/avisos.dart';
import '../widget/barra_navegacion.dart';
import '../widget/hoja_sonido.dart';
import '../widget/marca_version.dart';
import '../widget/resumen_configuracion.dart';
import '../widget/visor_camara.dart';
import 'pagina_lectura.dart';

class PaginaConfigurar extends StatefulWidget {
  const PaginaConfigurar({this.visor, super.key});

  /// Sustituye la cámara. Las pruebas lo usan para entregar un QR.
  final VisorQr? visor;

  @override
  State<PaginaConfigurar> createState() => _PaginaConfigurarState();
}

class _PaginaConfigurarState extends State<PaginaConfigurar> {
  final ControlCamara _control = ControlCamara();
  bool _otroQr = false;
  bool _leyendo = false;

  void _enviar(String qr) {
    context.read<LectorBloc>().add(CelularConfigurado(qr));
  }

  Future<void> _salir() async {
    final salir = await showDialog<bool>(
      context: context,
      builder: (contexto) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Text(
            TextosApp.salirTitulo,
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          content: const Text(TextosApp.salirAviso),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(contexto).pop(false),
              child: const Text(TextosApp.cancelar),
            ),
            FilledButton(
              onPressed: () => Navigator.of(contexto).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFEC5C00),
                shape: const StadiumBorder(),
              ),
              child: const Text(TextosApp.salir),
            ),
          ],
        );
      },
    );
    if (salir != true || !mounted) {
      return;
    }
    context.read<LectorBloc>().add(const CelularOlvidado());
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.popUntil((ruta) => ruta.isFirst);
    }
    setState(() {
      _leyendo = false;
      _otroQr = true;
    });
  }

  void _abrirSonido() {
    HojaSonido.abrir(context);
  }

  void _abrirEscaner() {
    if (widget.visor != null) {
      return;
    }
    final bloc = context.read<LectorBloc>();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF141414),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (contexto) {
        return BlocProvider.value(
          value: bloc,
          child: BlocBuilder<LectorBloc, LectorEstado>(
            builder: (context, estado) {
              return SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: const Color(0xFF525252),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        TextosApp.instruccionEscanerSheet,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: SizedBox(
                          height: 320,
                          width: double.infinity,
                          child: VisorCamara(
                            ocupado: estado.ocupado,
                            alLeer: (qr) {
                              Navigator.of(contexto).pop();
                              _enviar(qr);
                            },
                            control: _control,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _BotonCamara(
                            icono: Icons.flashlight_on_outlined,
                            alPulsar: () => _control.alternarLinterna?.call(),
                          ),
                          const SizedBox(width: 12),
                          _BotonCamara(
                            icono: Icons.cameraswitch_outlined,
                            alPulsar: () => _control.cambiarCamara?.call(),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _Colores.fondo,
      body: BlocConsumer<LectorBloc, LectorEstado>(
        listenWhen: (antes, ahora) {
          final listo =
              antes.ocupado &&
              !ahora.ocupado &&
              ahora.error == null &&
              ahora.configurado != null;
          return listo || ahora.error != null;
        },
        listener: (context, estado) {
          final mensaje = estado.error;
          if (mensaje != null) {
            Avisos.fallo(context, mensaje: mensaje, codigo: estado.codigo);
            return;
          }
          setState(() => _otroQr = false);
        },
        builder: (context, estado) {
          final configurado = estado.configurado;
          final mostrarFormulario = configurado == null || _otroQr;
          final Widget cuerpo;
          if (!mostrarFormulario && _leyendo) {
            cuerpo = PaginaLectura(
              estado: estado,
              visor: widget.visor,
              alCerrar: () {
                context.read<LectorBloc>().add(const LecturaOlvidada());
                setState(() => _leyendo = false);
              },
            );
          } else if (!mostrarFormulario) {
            cuerpo = ResumenConfiguracion(
              lector: configurado,
              conteo: estado.conteo,
              alSonido: _abrirSonido,
            );
          } else {
            cuerpo = SafeArea(
              child: _VincularPuerta(
                estado: estado,
                visor: widget.visor,
                alLeer: _enviar,
                alAbrirEscaner: _abrirEscaner,
                alSonido: _abrirSonido,
              ),
            );
          }
          return Stack(
            children: [
              Positioned.fill(child: cuerpo),
              if (configurado != null)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: BarraNavegacion(
                    leyendo: _leyendo && !mostrarFormulario,
                    alPuerta: () => setState(() {
                      _otroQr = false;
                      _leyendo = false;
                    }),
                    alLeer: () => setState(() {
                      _otroQr = false;
                      _leyendo = true;
                    }),
                    alSalir: _salir,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _VincularPuerta extends StatelessWidget {
  const _VincularPuerta({
    required this.estado,
    required this.visor,
    required this.alLeer,
    required this.alAbrirEscaner,
    required this.alSonido,
  });

  final LectorEstado estado;
  final VisorQr? visor;
  final ValueChanged<String> alLeer;
  final VoidCallback alAbrirEscaner;
  final VoidCallback alSonido;

  @override
  Widget build(BuildContext context) {
    final prueba = visor;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            height: 44,
            child: Stack(
              alignment: Alignment.center,
              children: [
                const _Marca(),
                Align(
                  alignment: Alignment.centerRight,
                  child: IconButton(
                    tooltip: TextosApp.sonido,
                    onPressed: alSonido,
                    icon: const Icon(
                      Icons.volume_up_rounded,
                      color: _Colores.naranja,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 36),
          const Text(
            TextosApp.tituloConfigurar,
            style: TextStyle(
              color: Color(0xFF1C1917),
              fontSize: 34,
              fontWeight: FontWeight.w800,
              height: 1.05,
              letterSpacing: -0.6,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            TextosApp.subtituloConfigurar,
            style: TextStyle(
              color: Color(0xFF8A847C),
              fontSize: 16,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 28),
          Center(
            child: _TarjetaEscaneo(
              ocupado: estado.ocupado,
              alAbrirEscaner: alAbrirEscaner,
              prueba: prueba == null
                  ? null
                  : prueba(ocupado: estado.ocupado, alLeer: alLeer),
            ),
          ),
          const Spacer(),
          _BotonEscanear(ocupado: estado.ocupado, alPulsar: alAbrirEscaner),
          const SizedBox(height: 24),
          const _IndicadorPasos(),
          const SizedBox(height: 16),
          const MarcaVersion(),
        ],
      ),
    );
  }
}

class _Marca extends StatelessWidget {
  const _Marca();

  @override
  Widget build(BuildContext context) {
    return const Text(
      TextosApp.nombreApp,
      style: TextStyle(
        color: _Colores.naranja,
        fontSize: 22,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.4,
      ),
    );
  }
}

class _BotonEscanear extends StatelessWidget {
  const _BotonEscanear({required this.ocupado, required this.alPulsar});

  final bool ocupado;
  final VoidCallback alPulsar;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: FilledButton(
        onPressed: ocupado ? null : alPulsar,
        style: FilledButton.styleFrom(
          backgroundColor: _Colores.naranja,
          disabledBackgroundColor: const Color(0xFFF0B48A),
          foregroundColor: Colors.white,
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        child: const Text(TextosApp.escanearPuerta),
      ),
    );
  }
}

class _TarjetaEscaneo extends StatelessWidget {
  const _TarjetaEscaneo({
    required this.ocupado,
    required this.alAbrirEscaner,
    this.prueba,
  });

  final bool ocupado;
  final VoidCallback alAbrirEscaner;
  final Widget? prueba;

  @override
  Widget build(BuildContext context) {
    final modoPrueba = prueba != null;
    final qr = modoPrueba
        ? prueba!
        : Semantics(
            button: true,
            label: TextosApp.tocEscanear,
            child: GestureDetector(
              key: const Key('vincular'),
              onTap: ocupado ? null : alAbrirEscaner,
              child: SizedBox(
                width: 198,
                height: 198,
                child: Stack(
                  fit: StackFit.expand,
                  alignment: Alignment.center,
                  children: [
                    _IlustracionQr(),
                    if (ocupado)
                      Center(
                        child: SizedBox(
                          width: 30,
                          height: 30,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.4,
                            color: _Colores.naranja,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
    return CustomPaint(
      foregroundPainter: const _EsquinasTarjeta(),
      child: Container(
        width: 260,
        height: modoPrueba ? null : 260,
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: const [
            BoxShadow(
              color: Color(0x14000000),
              blurRadius: 24,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: qr,
      ),
    );
  }
}

class _IlustracionQr extends StatelessWidget {
  const _IlustracionQr();

  @override
  Widget build(BuildContext context) {
    return const CustomPaint(painter: _PatronQr());
  }
}

class _PatronQr extends CustomPainter {
  const _PatronQr();

  @override
  void paint(Canvas canvas, Size size) {
    const modulos = 25;
    const margen = 14.0;
    final celda = (size.width - margen * 2) / modulos;
    final tinta = Paint()..color = const Color(0xFF9E9E9E);
    final claro = Paint()..color = Colors.white;
    final aleatorio = math.Random(4);

    bool esFinder(int fila, int col) {
      bool esquina(int f, int c) =>
          fila >= f && fila < f + 7 && col >= c && col < c + 7;
      return esquina(0, 0) ||
          esquina(0, modulos - 7) ||
          esquina(modulos - 7, 0);
    }

    bool esCentro(int fila, int col) {
      return fila >= 9 && fila <= 15 && col >= 9 && col <= 15;
    }

    for (var fila = 0; fila < modulos; fila++) {
      for (var col = 0; col < modulos; col++) {
        if (esFinder(fila, col) || esCentro(fila, col)) {
          continue;
        }
        if (!aleatorio.nextBool()) {
          continue;
        }
        final hueco = celda * 0.16;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(
              margen + col * celda + hueco,
              margen + fila * celda + hueco,
              celda - hueco * 2,
              celda - hueco * 2,
            ),
            Radius.circular(celda * 0.18),
          ),
          tinta,
        );
      }
    }

    void finder(int origenFila, int origenCol) {
      void bloque(int f, int c, int lado, Paint pintura) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(
              margen + (origenCol + c) * celda,
              margen + (origenFila + f) * celda,
              celda * lado,
              celda * lado,
            ),
            Radius.circular(celda * 0.45),
          ),
          pintura,
        );
      }

      bloque(0, 0, 7, tinta);
      bloque(1, 1, 5, claro);
      bloque(2, 2, 3, tinta);
    }

    finder(0, 0);
    finder(0, modulos - 7);
    finder(modulos - 7, 0);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _EsquinasTarjeta extends CustomPainter {
  const _EsquinasTarjeta();

  @override
  void paint(Canvas canvas, Size size) {
    const radio = 28.0;
    canvas.save();
    canvas.clipRRect(
      RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(radio)),
    );
    final pintura = Paint()
      ..color = _Colores.naranja
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    const largo = 18.0;
    const inset = 16.0;
    final w = size.width - inset;
    final h = size.height - inset;
    final trazo = Path()
      ..moveTo(inset, inset + largo)
      ..lineTo(inset, inset)
      ..lineTo(inset + largo, inset)
      ..moveTo(w - largo, inset)
      ..lineTo(w, inset)
      ..lineTo(w, inset + largo)
      ..moveTo(inset, h - largo)
      ..lineTo(inset, h)
      ..lineTo(inset + largo, h)
      ..moveTo(w - largo, h)
      ..lineTo(w, h)
      ..lineTo(w, h - largo);
    canvas.drawPath(trazo, pintura);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _IndicadorPasos extends StatelessWidget {
  const _IndicadorPasos();

  @override
  Widget build(BuildContext context) {
    return const FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _PasoNumero(numero: '1', etiqueta: TextosApp.pasoLeeQr, activo: true),
          _LineaPaso(),
          _PasoNumero(numero: '2', etiqueta: TextosApp.pasoConfigura),
          _LineaPaso(),
          _PasoNumero(numero: '3', etiqueta: TextosApp.pasoValida),
        ],
      ),
    );
  }
}

class _PasoNumero extends StatelessWidget {
  const _PasoNumero({
    required this.numero,
    required this.etiqueta,
    this.activo = false,
  });

  final String numero;
  final String etiqueta;
  final bool activo;

  @override
  Widget build(BuildContext context) {
    final texto = activo ? _Colores.naranja : const Color(0xFFA8A29E);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 26,
          height: 26,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: activo ? _Colores.naranja : const Color(0xFFE7E2DA),
            shape: BoxShape.circle,
          ),
          child: Text(
            numero,
            style: TextStyle(
              color: activo ? Colors.white : const Color(0xFFA8A29E),
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          etiqueta,
          style: TextStyle(
            color: texto,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _LineaPaso extends StatelessWidget {
  const _LineaPaso();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 1,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      color: const Color(0xFFE7E2DA),
    );
  }
}

class _BotonCamara extends StatelessWidget {
  const _BotonCamara({required this.icono, required this.alPulsar});

  final IconData icono;
  final VoidCallback alPulsar;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF262626),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: alPulsar,
        borderRadius: BorderRadius.circular(14),
        child: SizedBox(
          width: 52,
          height: 48,
          child: Icon(icono, color: Colors.white),
        ),
      ),
    );
  }
}

class _Colores {
  const _Colores._();

  static const Color fondo = Color(0xFFF7F4EF);
  static const Color naranja = Color(0xFFEC5C00);
}
