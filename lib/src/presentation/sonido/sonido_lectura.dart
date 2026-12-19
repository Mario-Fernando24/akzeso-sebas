import 'dart:math' as math;
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../dominio/models/lectura_boleta.dart';
import 'ajustes_sonido.dart';

/// El beep de la boleta correcta. El beep de error, para todo lo demás.
class SonidoLectura {
  static const String _beepExito = 'sonidos/beep.mp3';
  static const String _beepError = 'sonidos/beep_e.mp3';
  SonidoLectura({AudioPlayer? reproductor, AudioContext? contexto})
    : _reproductor = reproductor ?? AudioPlayer(),
      _contexto = contexto ?? _altavoz;

  final AudioPlayer _reproductor;
  final AudioContext _contexto;
  var _listo = false;
  var _enBucle = false;
  var _abriendo = false;
  var _sesion = 0;
  double? _volumenPedido;
  Uint8List? _bucle;

  static final AudioContext _altavoz = AudioContext(
    android: const AudioContextAndroid(
      isSpeakerphoneOn: false,
      audioMode: AndroidAudioMode.normal,
      stayAwake: false,
      contentType: AndroidContentType.sonification,
      usageType: AndroidUsageType.media,
      audioFocus: AndroidAudioFocus.gain,
    ),
    iOS: AudioContextIOS(category: AVAudioSessionCategory.playback),
  );

  Future<void> tocar(LecturaBoleta lectura, {required double volumen}) {
    return tocarTipo(_tipo(lectura), volumen: volumen);
  }

  Future<void> tocarTipo(TipoSonido tipo, {required double volumen}) async {
    final nivel = volumen.clamp(0.0, 1.0);
    if (nivel <= 0 || _enPrueba) {
      return;
    }
    _sesion++;
    _enBucle = false;
    try {
      await _asegurar();
      await _reproductor.setReleaseMode(ReleaseMode.release);
      await _parar();
      await _reproductor.play(_fuente(tipo), volume: nivel, ctx: _contexto);
    } catch (error) {
      debugPrint('No se pudo tocar el sonido: $error');
    }
  }

  /// Mantiene un tono y solo cambia el volumen mientras se mueve la barra.
  Future<void> previsualizar(double volumen) async {
    if (_enPrueba) {
      return;
    }
    final nivel = volumen.clamp(0.0, 1.0);
    _volumenPedido = nivel;
    if (nivel <= 0) {
      await cortar();
      return;
    }
    if (_enBucle) {
      await _reproductor.setVolume(nivel);
      return;
    }
    if (_abriendo) {
      return;
    }
    final sesion = _sesion;
    _abriendo = true;
    try {
      await _asegurar();
      if (sesion != _sesion) {
        return;
      }
      await _reproductor.setReleaseMode(ReleaseMode.loop);
      await _parar();
      if (sesion != _sesion) {
        return;
      }
      final pedido = _volumenPedido ?? nivel;
      await _reproductor.play(
        BytesSource(_tonoContinuo(), mimeType: 'audio/wav'),
        volume: pedido,
        ctx: _contexto,
      );
      if (sesion != _sesion) {
        await _parar();
        return;
      }
      _enBucle = true;
      final ultimo = _volumenPedido;
      if (ultimo != null && ultimo != pedido) {
        await _reproductor.setVolume(ultimo);
      }
    } catch (error) {
      _enBucle = false;
      debugPrint('No se pudo previsualizar el sonido: $error');
    } finally {
      _abriendo = false;
    }
  }

  Future<void> cortar() async {
    _sesion++;
    _enBucle = false;
    _volumenPedido = null;
    if (_enPrueba) {
      return;
    }
    try {
      await _reproductor.setReleaseMode(ReleaseMode.release);
      await _parar();
    } catch (error) {
      debugPrint('No se pudo cortar el sonido: $error');
    }
  }

  Future<void> _asegurar() async {
    if (_listo) {
      return;
    }
    await _reproductor.setAudioContext(_contexto);
    await _reproductor.setPlayerMode(PlayerMode.mediaPlayer);
    _listo = true;
  }

  Future<void> _parar() async {
    try {
      await _reproductor.stop();
    } catch (_) {}
  }

  Future<void> cerrar() => _reproductor.dispose();

  bool get _enPrueba {
    return WidgetsBinding.instance.runtimeType.toString().contains('Test');
  }

  TipoSonido _tipo(LecturaBoleta lectura) {
    return lectura.permitida ? TipoSonido.exito : TipoSonido.error;
  }

  Source _fuente(TipoSonido tipo) {
    return switch (tipo) {
      TipoSonido.exito => AssetSource(_beepExito),
      TipoSonido.error => AssetSource(_beepError),
    };
  }

  Uint8List _tonoContinuo() {
    return _bucle ??= _acorde();
  }

  /// El acorde de cuando la boleta entra.
  Uint8List _acorde() {
    return _ondaNotas(const [
      (523.0, 659.0, 70),
      (659.0, 784.0, 70),
      (784.0, 1046.0, 180),
    ]);
  }

  Uint8List _ondaNotas(List<(double, double, int)> notas) {
    const tasa = 22050;
    var total = 0;
    for (final nota in notas) {
      total += (tasa * nota.$3 / 1000).round();
    }
    final pcm = Int16List(total);
    var inicio = 0;
    for (final nota in notas) {
      final muestras = (tasa * nota.$3 / 1000).round();
      for (var i = 0; i < muestras; i++) {
        final t = i / tasa;
        final golpe = i < 180 ? 1 - i / 180 : 0.0;
        final ataque = i < 40 ? i / 40 : 1.0;
        final resto = 1 - (i / muestras);
        final caida = 0.72 + 0.28 * math.pow(resto, 0.5);
        final cuerpo = _duro(2 * math.pi * nota.$1 * t);
        final segunda = nota.$2 == 0 ? 0.0 : _duro(2 * math.pi * nota.$2 * t);
        final mezcla = nota.$2 == 0 ? cuerpo : (cuerpo + segunda) / 2;
        final muestra = ((mezcla * 0.84 + golpe * 0.05) * ataque * caida).clamp(
          -1.0,
          1.0,
        );
        pcm[inicio + i] = (muestra * 32767).round();
      }
      inicio += muestras;
    }
    return _wav(pcm, tasa);
  }

  double _duro(double fase) {
    final seno = math.sin(fase);
    final cuadrada = seno >= 0 ? 1.0 : -1.0;
    return seno * 0.4 + cuadrada * 0.6;
  }

  Uint8List _wav(Int16List pcm, int tasa) {
    final datos = pcm.length * 2;
    final bytes = BytesBuilder();
    bytes.add('RIFF'.codeUnits);
    bytes.add(_entero(36 + datos));
    bytes.add('WAVE'.codeUnits);
    bytes.add('fmt '.codeUnits);
    bytes.add(_entero(16));
    bytes.add(_corto(1));
    bytes.add(_corto(1));
    bytes.add(_entero(tasa));
    bytes.add(_entero(tasa * 2));
    bytes.add(_corto(2));
    bytes.add(_corto(16));
    bytes.add('data'.codeUnits);
    bytes.add(_entero(datos));
    final crudo = ByteData(datos);
    for (var i = 0; i < pcm.length; i++) {
      crudo.setInt16(i * 2, pcm[i], Endian.little);
    }
    bytes.add(crudo.buffer.asUint8List());
    return bytes.toBytes();
  }

  List<int> _entero(int valor) {
    final datos = ByteData(4)..setUint32(0, valor, Endian.little);
    return datos.buffer.asUint8List();
  }

  List<int> _corto(int valor) {
    final datos = ByteData(2)..setUint16(0, valor, Endian.little);
    return datos.buffer.asUint8List();
  }
}
