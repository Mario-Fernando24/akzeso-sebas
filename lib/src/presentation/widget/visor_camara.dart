import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../capas/textos/textos_app.dart';

/// Sustituye la cámara. Las pruebas lo usan para entregar un QR.
typedef VisorQr =
    Widget Function({
      required bool ocupado,
      required ValueChanged<String> alLeer,
    });

/// Acciones de la cámara que la pantalla puede pulsar.
class ControlCamara {
  Future<void> Function()? alternarLinterna;
  Future<void> Function()? cambiarCamara;
  Future<void> Function()? pausar;
  Future<void> Function()? reanudar;
}

/// Cámara que entrega el texto del QR de la puerta.
class VisorCamara extends StatefulWidget {
  const VisorCamara({
    required this.ocupado,
    required this.alLeer,
    this.control,
    this.boleta = false,
    super.key,
  });

  final bool ocupado;
  final ValueChanged<String> alLeer;
  final ControlCamara? control;

  /// Cuando es verdadero sigue leyendo boletas. Si no, envía el primer QR.
  final bool boleta;

  @override
  State<VisorCamara> createState() => _VisorCamaraState();
}

class _VisorCamaraState extends State<VisorCamara> {
  late final MobileScannerController _control;
  bool _enviado = false;
  bool _pausada = false;
  String? _ultimaBoleta;
  DateTime? _ultimaBoletaEn;

  @override
  void initState() {
    super.initState();
    _control = MobileScannerController(detectionSpeed: DetectionSpeed.normal);
    widget.control?.alternarLinterna = _linterna;
    widget.control?.cambiarCamara = _cambiar;
    widget.control?.pausar = _pausar;
    widget.control?.reanudar = _reanudar;
  }

  @override
  void didUpdateWidget(VisorCamara oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.ocupado && !widget.ocupado) {
      _enviado = false;
    }
  }

  Future<void> _linterna() async {
    try {
      await _control.toggleTorch();
    } catch (_) {
      // La linterna no está disponible en este equipo.
    }
  }

  Future<void> _cambiar() async {
    try {
      await _control.switchCamera();
    } catch (_) {
      // Este equipo no puede cambiar de cámara.
    }
  }

  Future<void> _pausar() async {
    _pausada = true;
    try {
      await _control.stop();
    } catch (_) {
      // La cámara ya estaba detenida.
    }
  }

  Future<void> _reanudar() async {
    _pausada = false;
    _ultimaBoletaEn = DateTime.now();
    try {
      await _control.start();
    } catch (_) {
      // La cámara ya estaba en marcha.
    }
  }

  @override
  void dispose() {
    final control = widget.control;
    if (control?.alternarLinterna == _linterna) {
      control?.alternarLinterna = null;
    }
    if (control?.cambiarCamara == _cambiar) {
      control?.cambiarCamara = null;
    }
    if (control?.pausar == _pausar) {
      control?.pausar = null;
    }
    if (control?.reanudar == _reanudar) {
      control?.reanudar = null;
    }
    _control.dispose();
    super.dispose();
  }

  void _alDetectar(BarcodeCapture captura) {
    if (widget.ocupado || _pausada) {
      return;
    }
    for (final codigo in captura.barcodes) {
      final texto = _textoBoleta(codigo);
      if (texto == null) {
        continue;
      }
      if (widget.boleta) {
        final ahora = DateTime.now();
        final repetida =
            texto == _ultimaBoleta &&
            _ultimaBoletaEn != null &&
            ahora.difference(_ultimaBoletaEn!) < const Duration(seconds: 2);
        if (repetida) {
          return;
        }
        _ultimaBoleta = texto;
        _ultimaBoletaEn = ahora;
        if (kDebugMode) {
          final muestra = texto.length <= 16 ? texto : texto.substring(0, 16);
          debugPrint('Boleta leída: $muestra…');
        }
      } else {
        if (_enviado) {
          return;
        }
        _enviado = true;
      }
      widget.alLeer(texto);
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      key: Key(widget.boleta ? 'qr_boleta' : 'qr_configuracion'),
      child: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(
            controller: _control,
            onDetect: _alDetectar,
            errorBuilder: (context, _) {
              return const ColoredBox(
                color: Colors.white,
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.all(12),
                    child: Text(
                      TextosApp.sinCamara,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xFF3F3F46), fontSize: 13),
                    ),
                  ),
                ),
              );
            },
          ),
          if (widget.ocupado)
            const ColoredBox(
              color: Color(0x88000000),
              child: Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }
}

/// Texto completo del QR, venga como cadena o como bytes.
String? _textoBoleta(Barcode codigo) {
  final candidatos = <String?>[
    codigo.rawValue,
    codigo.displayValue,
    _textoBytes(codigo.rawDecodedBytes),
  ];
  for (final candidato in candidatos) {
    final texto = _textoLimpio(candidato);
    if (texto != null) {
      return texto;
    }
  }
  return null;
}

String? _textoLimpio(String? bruto) {
  if (bruto == null) {
    return null;
  }
  var texto = bruto.trim();
  if (texto.startsWith('\uFEFF')) {
    texto = texto.substring(1).trim();
  }
  if (texto.isEmpty) {
    return null;
  }
  return texto;
}

String? _textoBytes(BarcodeBytes? datos) {
  final bytes = switch (datos) {
    DecodedBarcodeBytes(:final bytes) => bytes,
    DecodedVisionBarcodeBytes(:final bytes, :final rawBytes) =>
      bytes ?? rawBytes,
    null => null,
  };
  if (bytes == null || bytes.isEmpty) {
    return null;
  }
  try {
    return utf8.decode(bytes);
  } catch (_) {
    return null;
  }
}
