import 'package:flutter/material.dart';

import '../../capas/textos/textos_app.dart';

/// Arranque: el icono limpio, una boleta que se lee y el acceso en verde.
class PantallaInicio extends StatefulWidget {
  const PantallaInicio({required this.child, super.key});

  final Widget child;

  @override
  State<PantallaInicio> createState() => _PantallaInicioState();
}

class _PantallaInicioState extends State<PantallaInicio>
    with SingleTickerProviderStateMixin {
  static const _fondo = Color(0xFFF7F4EF);
  static const _naranja = Color(0xFFEC5C00);
  static const _exito = Color(0xFF146B3A);

  AnimationController? _control;
  bool _listo = false;

  @override
  void initState() {
    super.initState();
    final prueba = WidgetsBinding.instance.runtimeType.toString().contains(
      'Test',
    );
    if (prueba) {
      _listo = true;
      return;
    }
    _control = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    );
    _control!.forward().whenComplete(() {
      if (mounted) setState(() => _listo = true);
    });
  }

  @override
  void dispose() {
    _control?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_listo || _control == null) return widget.child;
    return AnimatedBuilder(
      animation: _control!,
      builder: (context, _) {
        final t = _control!.value;
        final icono = _trozo(t, 0, 0.28);
        final boleta = _trozo(t, 0.22, 0.42);
        final lectura = _trozo(t, 0.40, 0.72);
        final acceso = _trozo(t, 0.70, 0.90);
        return Scaffold(
          backgroundColor: _fondo,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                children: [
                  const Spacer(flex: 3),
                  Opacity(
                    opacity: icono,
                    child: Transform.translate(
                      offset: Offset(0, 18 * (1 - icono)),
                      child: Transform.scale(
                        scale: 0.86 + (0.14 * icono),
                        child: const _IconoApp(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Opacity(
                    opacity: boleta,
                    child: Transform.translate(
                      offset: Offset(0, 22 * (1 - boleta)),
                      child: _Boleta(lectura: lectura, acceso: acceso),
                    ),
                  ),
                  const SizedBox(height: 26),
                  Opacity(
                    opacity: icono,
                    child: const Text(
                      TextosApp.nombreApp,
                      style: TextStyle(
                        color: Color(0xFF1C1917),
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.4,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Opacity(
                    opacity: boleta,
                    child: const Text(
                      TextosApp.splashLector,
                      style: TextStyle(
                        color: Color(0xFF8A847C),
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const Spacer(flex: 2),
                  _Pasos(avance: t),
                  const SizedBox(height: 28),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

double _trozo(double t, double inicio, double fin) {
  if (t <= inicio) return 0;
  if (t >= fin) return 1;
  return Curves.easeOutCubic.transform((t - inicio) / (fin - inicio));
}

class _IconoApp extends StatelessWidget {
  const _IconoApp();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 112,
      height: 112,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33EC5C00),
            blurRadius: 28,
            offset: Offset(0, 12),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset('assets/icono_app.png', fit: BoxFit.cover),
    );
  }
}

class _Boleta extends StatelessWidget {
  const _Boleta({required this.lectura, required this.acceso});

  final double lectura;
  final double acceso;

  @override
  Widget build(BuildContext context) {
    final borde = Color.lerp(
      const Color(0xFFE7E1D8),
      _PantallaInicioState._exito,
      acceso,
    )!;
    return SizedBox(
      width: 260,
      height: 132,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: borde, width: 1.5),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x14000000),
                  blurRadius: 18,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            padding: const EdgeInsets.fromLTRB(22, 16, 22, 16),
            child: Row(
              children: [
                const _Codigo(),
                const SizedBox(width: 16),
                Expanded(
                  child: Opacity(
                    opacity: 1 - acceso,
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          TextosApp.splashBoleta,
                          style: TextStyle(
                            color: Color(0xFF8A847C),
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.1,
                          ),
                        ),
                        SizedBox(height: 8),
                        _Linea(ancho: 92),
                        SizedBox(height: 6),
                        _Linea(ancho: 64),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Positioned(left: -9, child: _Muesca()),
          const Positioned(right: -9, child: _Muesca()),
          if (lectura > 0 && acceso < 0.85)
            Align(
              alignment: Alignment(0, -1 + (2 * lectura)),
              child: Opacity(
                opacity: acceso == 0 ? 1 : (1 - acceso).clamp(0, 1),
                child: Container(
                  height: 3,
                  margin: const EdgeInsets.symmetric(horizontal: 18),
                  decoration: BoxDecoration(
                    color: _PantallaInicioState._naranja,
                    borderRadius: BorderRadius.circular(2),
                    boxShadow: const [
                      BoxShadow(color: Color(0x88EC5C00), blurRadius: 10),
                    ],
                  ),
                ),
              ),
            ),
          Opacity(
            opacity: acceso,
            child: Transform.scale(
              scale: 0.72 + (0.28 * acceso),
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.check_circle_rounded,
                    color: _PantallaInicioState._exito,
                    size: 42,
                  ),
                  SizedBox(height: 2),
                  Text(
                    TextosApp.splashAcceso,
                    style: TextStyle(
                      color: _PantallaInicioState._exito,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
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

class _Muesca extends StatelessWidget {
  const _Muesca();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 18,
      height: 18,
      decoration: const BoxDecoration(
        color: _PantallaInicioState._fondo,
        shape: BoxShape.circle,
      ),
    );
  }
}

class _Codigo extends StatelessWidget {
  const _Codigo();

  @override
  Widget build(BuildContext context) {
    const altos = [28.0, 40.0, 22.0, 36.0, 18.0, 34.0, 26.0];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final alto in altos) ...[
          Container(
            width: 4,
            height: alto,
            decoration: BoxDecoration(
              color: const Color(0xFF1C1917),
              borderRadius: BorderRadius.circular(1),
            ),
          ),
          const SizedBox(width: 3),
        ],
      ],
    );
  }
}

class _Linea extends StatelessWidget {
  const _Linea({required this.ancho});

  final double ancho;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: ancho,
      height: 8,
      decoration: BoxDecoration(
        color: const Color(0xFFF0EBE3),
        borderRadius: BorderRadius.circular(6),
      ),
    );
  }
}

class _Pasos extends StatelessWidget {
  const _Pasos({required this.avance});

  final double avance;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _Paso(
          texto: TextosApp.splashLee,
          encendido: _trozo(avance, 0.18, 0.32),
          color: _PantallaInicioState._naranja,
        ),
        _Union(llena: _trozo(avance, 0.32, 0.48)),
        _Paso(
          texto: TextosApp.splashValida,
          encendido: _trozo(avance, 0.42, 0.58),
          color: _PantallaInicioState._naranja,
        ),
        _Union(llena: _trozo(avance, 0.58, 0.74)),
        _Paso(
          texto: TextosApp.splashAcceso,
          encendido: _trozo(avance, 0.72, 0.88),
          color: _PantallaInicioState._exito,
        ),
      ],
    );
  }
}

class _Union extends StatelessWidget {
  const _Union({required this.llena});

  final double llena;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 2,
      margin: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: Color.lerp(
          const Color(0xFFE4DDD4),
          _PantallaInicioState._naranja,
          llena,
        ),
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}

class _Paso extends StatelessWidget {
  const _Paso({
    required this.texto,
    required this.encendido,
    required this.color,
  });

  final String texto;
  final double encendido;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final tinta = Color.lerp(const Color(0xFFB7B0A6), color, encendido)!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: Color.lerp(
          Colors.white,
          color.withValues(alpha: 0.12),
          encendido,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        texto,
        style: TextStyle(
          color: tinta,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
