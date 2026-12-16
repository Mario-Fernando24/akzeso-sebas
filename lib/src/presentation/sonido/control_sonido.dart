import 'package:flutter/widgets.dart';

import '../../dominio/models/lectura_boleta.dart';
import '../../nucleo/preferencias/preferencias_locales.dart';
import 'ajustes_sonido.dart';
import 'sonido_lectura.dart';

/// Volumen y qué resultados suenan. Se guarda en el teléfono.
class ControlSonido extends ChangeNotifier {
  ControlSonido(PreferenciasLocales? preferencias, {SonidoLectura? reproductor})
    : _almacen = AjustesSonidoLocal(preferencias),
      _reproductor = reproductor ?? SonidoLectura();

  final AjustesSonidoLocal _almacen;
  final SonidoLectura _reproductor;
  AjustesSonido ajustes = const AjustesSonido();
  var _vivo = true;

  Future<void> cargar() async {
    final leidos = await _almacen.leer();
    if (!_vivo) {
      return;
    }
    ajustes = leidos;
    notifyListeners();
  }

  Future<void> cambiar(AjustesSonido nuevo, {bool guardar = true}) async {
    ajustes = nuevo;
    if (_vivo) {
      notifyListeners();
    }
    if (guardar) {
      await _almacen.guardar(nuevo);
    }
  }

  Future<void> tocar(LecturaBoleta lectura) async {
    final tipo = _tipo(lectura);
    if (!ajustes.activo || !ajustes.suena(tipo)) {
      return;
    }
    await _reproductor.tocar(lectura, volumen: ajustes.volumen);
  }

  Future<void> probar(TipoSonido tipo) async {
    if (!ajustes.activo || !ajustes.suena(tipo)) {
      await silenciar();
      return;
    }
    final volumen = ajustes.volumen <= 0 ? 1.0 : ajustes.volumen;
    await _reproductor.tocarTipo(tipo, volumen: volumen);
  }

  Future<void> alternar(TipoSonido tipo, bool encendido) async {
    await cambiar(_con(tipo, encendido));
    if (!ajustes.activo || !encendido) {
      await silenciar();
      return;
    }
    await probar(tipo);
  }

  Future<void> alMoverVolumen(double volumen) async {
    ajustes = ajustes.copiar(volumen: volumen);
    if (_vivo) {
      notifyListeners();
    }
    if (!ajustes.activo) {
      await _reproductor.cortar();
      return;
    }
    await _reproductor.previsualizar(volumen);
  }

  Future<void> alSoltarVolumen(double volumen) async {
    ajustes = ajustes.copiar(volumen: volumen);
    if (_vivo) {
      notifyListeners();
    }
    await _almacen.guardar(ajustes);
    await _reproductor.cortar();
    if (ajustes.activo && ajustes.exito && volumen > 0) {
      await _reproductor.tocarTipo(TipoSonido.exito, volumen: volumen);
    }
  }

  Future<void> silenciar() => _reproductor.cortar();

  void cerrar() {
    _vivo = false;
    _reproductor.cerrar();
  }

  AjustesSonido _con(TipoSonido tipo, bool encendido) {
    return switch (tipo) {
      TipoSonido.exito => ajustes.copiar(exito: encendido),
      TipoSonido.yaIngreso => ajustes.copiar(yaIngreso: encendido),
      TipoSonido.pago => ajustes.copiar(pago: encendido),
      TipoSonido.zona => ajustes.copiar(zona: encendido),
      TipoSonido.error => ajustes.copiar(error: encendido),
    };
  }

  TipoSonido _tipo(LecturaBoleta lectura) {
    if (lectura.permitida) {
      return TipoSonido.exito;
    }
    return switch (lectura.codigo) {
      'YA_INGRESO' => TipoSonido.yaIngreso,
      'PAGO_PENDIENTE' => TipoSonido.pago,
      'ZONA_NO_PERMITIDA' => TipoSonido.zona,
      _ => TipoSonido.error,
    };
  }
}

class SonidoScope extends StatefulWidget {
  const SonidoScope({super.key, this.preferencias, required this.child});

  final PreferenciasLocales? preferencias;
  final Widget child;

  static ControlSonido of(BuildContext context) {
    final alcance = context
        .dependOnInheritedWidgetOfExactType<_SonidoHeredado>();
    assert(alcance != null, 'SonidoScope no envuelve esta pantalla');
    return alcance!.control;
  }

  static ControlSonido leer(BuildContext context) {
    final elemento = context
        .getElementForInheritedWidgetOfExactType<_SonidoHeredado>();
    final alcance = elemento?.widget as _SonidoHeredado?;
    assert(alcance != null, 'SonidoScope no envuelve esta pantalla');
    return alcance!.control;
  }

  @override
  State<SonidoScope> createState() => _SonidoScopeState();
}

class _SonidoScopeState extends State<SonidoScope> {
  late final ControlSonido _control = ControlSonido(widget.preferencias);

  @override
  void initState() {
    super.initState();
    _control.addListener(_avisar);
    _control.cargar();
  }

  void _avisar() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _control.removeListener(_avisar);
    _control.cerrar();
    _control.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _SonidoHeredado(control: _control, child: widget.child);
  }
}

class _SonidoHeredado extends InheritedWidget {
  const _SonidoHeredado({required this.control, required super.child});

  final ControlSonido control;

  @override
  bool updateShouldNotify(_SonidoHeredado anterior) => true;
}
