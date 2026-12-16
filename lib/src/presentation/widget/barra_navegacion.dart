import 'package:flutter/material.dart';

import '../../capas/textos/textos_app.dart';

/// Barra flotante: la puerta, la lectura y la salida.
class BarraNavegacion extends StatelessWidget {
  const BarraNavegacion({
    required this.leyendo,
    required this.alPuerta,
    required this.alLeer,
    required this.alSalir,
    super.key,
  });

  final bool leyendo;
  final VoidCallback alPuerta;
  final VoidCallback alLeer;
  final VoidCallback alSalir;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 10),
        child: SizedBox(
          height: 92,
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              Container(
                height: 68,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x1F000000),
                      blurRadius: 24,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _Destino(
                        icono: Icons.meeting_room_outlined,
                        etiqueta: TextosApp.puerta,
                        activo: !leyendo,
                        alPulsar: alPuerta,
                      ),
                    ),
                    const SizedBox(width: 76),
                    Expanded(
                      child: _Destino(
                        icono: Icons.logout_rounded,
                        etiqueta: TextosApp.salir,
                        activo: false,
                        alPulsar: alSalir,
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                top: 0,
                child: _Leer(activo: leyendo, alPulsar: alLeer),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Leer extends StatelessWidget {
  const _Leer({required this.activo, required this.alPulsar});

  final bool activo;
  final VoidCallback alPulsar;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: alPulsar,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Material(
            color: const Color(0xFFEC5C00),
            elevation: activo ? 6 : 2,
            shadowColor: const Color(0x66EC5C00),
            shape: const CircleBorder(),
            child: const SizedBox(
              width: 58,
              height: 58,
              child: Icon(
                Icons.qr_code_scanner_rounded,
                color: Colors.white,
                size: 28,
              ),
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            TextosApp.leer,
            style: TextStyle(
              color: Color(0xFFEC5C00),
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _Destino extends StatelessWidget {
  const _Destino({
    required this.icono,
    required this.etiqueta,
    required this.activo,
    required this.alPulsar,
  });

  final IconData icono;
  final String etiqueta;
  final bool activo;
  final VoidCallback alPulsar;

  @override
  Widget build(BuildContext context) {
    final color = activo ? const Color(0xFFEC5C00) : const Color(0xFFA8A29E);
    return InkWell(
      onTap: alPulsar,
      borderRadius: BorderRadius.circular(24),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icono, color: color, size: 24),
            const SizedBox(height: 2),
            Text(
              etiqueta,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
