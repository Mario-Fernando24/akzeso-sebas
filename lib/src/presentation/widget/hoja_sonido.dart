import 'package:flutter/material.dart';

import '../../capas/textos/textos_app.dart';
import '../sonido/ajustes_sonido.dart';
import '../sonido/control_sonido.dart';

class HojaSonido {
  static Future<void> abrir(BuildContext context) {
    final control = SonidoScope.of(context);
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFF7F4EF),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (contexto) {
        return AnimatedBuilder(
          animation: control,
          builder: (contexto, _) {
            return _Cuerpo(control: control);
          },
        );
      },
    );
  }
}

class _Cuerpo extends StatelessWidget {
  const _Cuerpo({required this.control});

  final ControlSonido control;

  @override
  Widget build(BuildContext context) {
    final ajustes = control.ajustes;
    final abajo = MediaQuery.paddingOf(context).bottom;
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 12, 20, 16 + abajo),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFE7E5E4),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    TextosApp.sonido,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1C1917),
                    ),
                  ),
                ),
                Switch(
                  value: ajustes.activo,
                  activeThumbColor: Colors.white,
                  activeTrackColor: const Color(0xFFEC5C00),
                  onChanged: (valor) async {
                    await control.cambiar(ajustes.copiar(activo: valor));
                    if (!valor) {
                      await control.silenciar();
                      return;
                    }
                    if (control.ajustes.exito) {
                      await control.probar(TipoSonido.exito);
                    }
                  },
                ),
              ],
            ),
            Text(
              TextosApp.volumen,
              style: TextStyle(
                color: ajustes.activo
                    ? const Color(0xFF57534E)
                    : const Color(0xFFA8A29E),
                fontWeight: FontWeight.w700,
              ),
            ),
            Slider(
              value: ajustes.volumen,
              activeColor: const Color(0xFFEC5C00),
              onChanged: ajustes.activo ? control.alMoverVolumen : null,
              onChangeEnd: ajustes.activo ? control.alSoltarVolumen : null,
            ),
            _Fila(
              titulo: TextosApp.sonidoExito,
              activo: ajustes.exito,
              maestro: ajustes.activo,
              icono: Icons.check_rounded,
              tinta: const Color(0xFFDCFCE7),
              marca: const Color(0xFF15803D),
              alCambiar: (valor) => control.alternar(TipoSonido.exito, valor),
              alProbar: () => control.probar(TipoSonido.exito),
            ),
            _Fila(
              titulo: TextosApp.yaIngreso,
              activo: ajustes.yaIngreso,
              maestro: ajustes.activo,
              icono: Icons.replay_rounded,
              tinta: const Color(0xFFFEE2E2),
              marca: const Color(0xFFC62828),
              alCambiar: (valor) =>
                  control.alternar(TipoSonido.yaIngreso, valor),
              alProbar: () => control.probar(TipoSonido.yaIngreso),
            ),
            _Fila(
              titulo: TextosApp.pagoPendiente,
              activo: ajustes.pago,
              maestro: ajustes.activo,
              icono: Icons.payments_outlined,
              tinta: const Color(0xFFFFEDD5),
              marca: const Color(0xFFC2410C),
              alCambiar: (valor) => control.alternar(TipoSonido.pago, valor),
              alProbar: () => control.probar(TipoSonido.pago),
            ),
            _Fila(
              titulo: TextosApp.localidadNoAdmitida,
              activo: ajustes.zona,
              maestro: ajustes.activo,
              icono: Icons.place_outlined,
              tinta: const Color(0xFFFEE2E2),
              marca: const Color(0xFFB91C1C),
              alCambiar: (valor) => control.alternar(TipoSonido.zona, valor),
              alProbar: () => control.probar(TipoSonido.zona),
            ),
            _Fila(
              titulo: TextosApp.sonidoError,
              activo: ajustes.error,
              maestro: ajustes.activo,
              icono: Icons.error_outline_rounded,
              tinta: const Color(0xFFF5F5F4),
              marca: const Color(0xFF57534E),
              alCambiar: (valor) => control.alternar(TipoSonido.error, valor),
              alProbar: () => control.probar(TipoSonido.error),
            ),
          ],
        ),
      ),
    );
  }
}

class _Fila extends StatelessWidget {
  const _Fila({
    required this.titulo,
    required this.activo,
    required this.maestro,
    required this.icono,
    required this.tinta,
    required this.marca,
    required this.alCambiar,
    required this.alProbar,
  });

  final String titulo;
  final bool activo;
  final bool maestro;
  final IconData icono;
  final Color tinta;
  final Color marca;
  final ValueChanged<bool> alCambiar;
  final VoidCallback alProbar;

  @override
  Widget build(BuildContext context) {
    final suena = maestro && activo;
    final texto = suena ? const Color(0xFF1C1917) : const Color(0xFFA8A29E);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(color: tinta, shape: BoxShape.circle),
                child: Icon(icono, size: 20, color: suena ? marca : texto),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  titulo,
                  maxLines: 2,
                  style: TextStyle(fontWeight: FontWeight.w700, color: texto),
                ),
              ),
              IconButton(
                tooltip: TextosApp.probarSonido,
                onPressed: suena ? alProbar : null,
                icon: Icon(
                  Icons.play_arrow_rounded,
                  color: suena
                      ? const Color(0xFFEC5C00)
                      : const Color(0xFFD6D3D1),
                ),
              ),
              Switch(
                value: activo,
                activeThumbColor: Colors.white,
                activeTrackColor: const Color(0xFFEC5C00),
                onChanged: maestro ? alCambiar : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
