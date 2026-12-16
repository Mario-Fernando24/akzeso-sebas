import 'package:flutter/material.dart';

import '../../capas/textos/textos_app.dart';
import '../../dominio/models/conteo_lecturas.dart';
import '../../dominio/models/lector_configurado.dart';
import 'marca_version.dart';

class ResumenConfiguracion extends StatelessWidget {
  const ResumenConfiguracion({
    required this.lector,
    required this.conteo,
    required this.alSonido,
    super.key,
  });

  final LectorConfigurado lector;
  final ConteoLecturas conteo;
  final VoidCallback alSonido;

  @override
  Widget build(BuildContext context) {
    final evento = lector.configuracion.evento;
    final puerta = lector.configuracion.puerta;
    final zonas = lector.configuracion.zonas;
    return ColoredBox(
      color: const Color(0xFFF7F4EF),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const SizedBox(height: 28),
            const Text(
              TextosApp.puertaConfigurada,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.4,
                color: Color(0xFF1C1917),
              ),
            ),
            const SizedBox(height: 10),
            _Estado(
              enLinea: lector.dispositivo.activo,
              plataforma: lector.dispositivo.plataforma,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 128),
                children: [
                  _TarjetaEvento(
                    etiqueta: _etiquetaEvento(evento.estado),
                    titulo: evento.nombre,
                    puerta: puerta.nombre,
                    zonas: zonas.map((zona) => zona.nombre).toList(),
                  ),
                  const SizedBox(height: 14),
                  _ControlLecturas(conteo: conteo),
                  const SizedBox(height: 14),
                  // _FilaSonido(alPulsar: alSonido),
                  const SizedBox(height: 18),
                  const MarcaVersion(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _etiquetaEvento(String estado) {
  return switch (estado) {
    'publicado' || 'activo' || 'en_curso' => TextosApp.eventoActivo,
    _ => estado,
  };
}

String _tituloListo(String plataforma) {
  return switch (plataforma) {
    'ios' => TextosApp.listoIphone,
    'android' => TextosApp.listoAndroid,
    _ => TextosApp.listoCelular,
  };
}

class _Estado extends StatelessWidget {
  const _Estado({required this.enLinea, required this.plataforma});

  final bool enLinea;
  final String plataforma;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (enLinea) ...[
            const Icon(Icons.circle, size: 8, color: Color(0xFF16A34A)),
            const SizedBox(width: 6),
            const Text(
              TextosApp.enLinea,
              style: TextStyle(
                color: Color(0xFF15803D),
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              '·',
              style: TextStyle(color: Color(0xFFD6D3D1), fontSize: 16),
            ),
            const SizedBox(width: 8),
          ],
          Text(
            _tituloListo(plataforma),
            style: const TextStyle(
              color: Color(0xFF8A847C),
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _ControlLecturas extends StatelessWidget {
  const _ControlLecturas({required this.conteo});

  final ConteoLecturas conteo;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            TextosApp.controlLecturas,
            style: TextStyle(color: Color(0xFFA8A29E), fontSize: 13),
          ),
          const SizedBox(height: 4),
          for (final fila in conteo.filas)
            _FilaConteo(
              etiqueta: _etiquetaConteo(fila.clave),
              total: fila.total,
              correcta: fila.clave == ConteoLecturas.correctas,
            ),
        ],
      ),
    );
  }
}

class _FilaConteo extends StatelessWidget {
  const _FilaConteo({
    required this.etiqueta,
    required this.total,
    required this.correcta,
  });

  final String etiqueta;
  final int total;
  final bool correcta;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox(
            width: 36,
            child: Text(
              '$total',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: correcta
                    ? const Color(0xFF15803D)
                    : const Color(0xFFC62828),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              etiqueta,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1C1917),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _etiquetaConteo(String clave) {
  return switch (clave) {
    ConteoLecturas.correctas => TextosApp.lecturasCorrectas,
    'QR_INVALIDO' || 'VALIDACION' => TextosApp.qrNoValido,
    'ZONA_NO_PERMITIDA' => TextosApp.localidadNoAdmitida,
    'YA_INGRESO' => TextosApp.yaIngreso,
    'PAGO_PENDIENTE' => TextosApp.pagoPendiente,
    'PUERTAS_CERRADAS' => TextosApp.puertasCerradas,
    'BOLETA_ANULADA' => TextosApp.boletaAnulada,
    'QR_REVOCADO' => TextosApp.qrReemplazado,
    'QR_OTRO_EVENTO' => TextosApp.otroEvento,
    'MAX_INGRESOS' => TextosApp.maximoIngresos,
    'EVENTO_CANCELADO' => TextosApp.eventoCancelado,
    'LIMITE_PETICIONES' => TextosApp.demasiadasLecturas,
    'DISPOSITIVO_NO_AUTENTICADO' => TextosApp.celularNoVinculado,
    'DISPOSITIVO_REVOCADO' => TextosApp.celularBloqueado,
    'CONFIGURACION_REVOCADA' => TextosApp.configuracionRevocada,
    'PUERTA_INACTIVA' => TextosApp.puertaInactiva,
    'EMPRESA_INACTIVA' => TextosApp.empresaSuspendida,
    _ => clave,
  };
}

class _FilaSonido extends StatelessWidget {
  const _FilaSonido({required this.alPulsar});

  final VoidCallback alPulsar;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: alPulsar,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: Color(0xFFFFF1E8),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.volume_up_rounded,
                  color: Color(0xFFEC5C00),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  TextosApp.sonido,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1C1917),
                  ),
                ),
              ),
              const Icon(Icons.chevron_right, color: Color(0xFFA8A29E)),
            ],
          ),
        ),
      ),
    );
  }
}

class _TarjetaEvento extends StatelessWidget {
  const _TarjetaEvento({
    required this.etiqueta,
    required this.titulo,
    required this.puerta,
    required this.zonas,
  });

  final String etiqueta;
  final String titulo;
  final String puerta;
  final List<String> zonas;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            etiqueta,
            style: const TextStyle(color: Color(0xFFA8A29E), fontSize: 13),
          ),
          const SizedBox(height: 8),
          Text(
            titulo,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              height: 1.15,
              letterSpacing: -0.4,
              color: Color(0xFF1C1917),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: const ShapeDecoration(
              color: Color(0xFFEC5C00),
              shape: StadiumBorder(),
            ),
            child: Text(
              puerta.toUpperCase(),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 13,
                letterSpacing: 0.3,
              ),
            ),
          ),
          if (zonas.isNotEmpty) ...[
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [for (final zona in zonas) _ChipZona(nombre: zona)],
            ),
          ] else ...[
            const SizedBox(height: 14),
            const Text(TextosApp.sinZonas),
          ],
        ],
      ),
    );
  }
}

class _ChipZona extends StatelessWidget {
  const _ChipZona({required this.nombre});

  final String nombre;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: const ShapeDecoration(
        color: Color(0xFFF3F1EE),
        shape: StadiumBorder(),
      ),
      child: Text(
        nombre,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          color: Color(0xFF57534E),
        ),
      ),
    );
  }
}
