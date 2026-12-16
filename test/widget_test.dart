import 'package:boleteria_akzeso_/src/aplicacion/app.dart';
import 'package:boleteria_akzeso_/src/capas/textos/textos_app.dart';
import 'package:boleteria_akzeso_/src/dominio/casos_de_uso/configurar_celular.dart';
import 'package:boleteria_akzeso_/src/dominio/casos_de_uso/validar_boleta.dart';
import 'package:boleteria_akzeso_/src/presentation/bloc/lector_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toastification/toastification.dart';

import 'soporte/datos_configurado.dart';
import 'soporte/dobles_lector.dart';

void main() {
  testWidgets('pide el QR de la puerta', (tester) async {
    final bloc = _bloc();
    addTearDown(bloc.close);

    await tester.pumpWidget(AkzesoApp(bloc: bloc, visor: _visorPrueba));
    await tester.pump();

    expect(find.text(TextosApp.tituloConfigurar), findsOneWidget);
    expect(find.text(TextosApp.pasoLeeQr), findsOneWidget);
    expect(find.text(TextosApp.tocEscanear), findsNothing);
    expect(find.byKey(const Key('qr_configuracion')), findsOneWidget);
    expect(find.text(TextosApp.tokenGuardado), findsNothing);
  });

  testWidgets('avisa con un toast si falta el QR', (tester) async {
    final bloc = _bloc();
    addTearDown(bloc.close);
    addTearDown(() => toastification.dismissAll(delayForAnimation: false));

    await tester.pumpWidget(AkzesoApp(bloc: bloc, visor: _visorPrueba));
    await tester.pump();

    await tester.tap(find.byKey(const Key('configurar')));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    final aviso = find.text(TextosApp.qrObligatorio);
    expect(aviso, findsOneWidget);
    expect(tester.getTopLeft(aviso).dy, greaterThanOrEqualTo(0));

    toastification.dismissAll(delayForAnimation: false);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  });

  testWidgets('muestra la puerta cuando el celular queda configurado', (
    tester,
  ) async {
    final bloc = _bloc();
    addTearDown(bloc.close);

    await tester.pumpWidget(AkzesoApp(bloc: bloc, visor: _visorPrueba));
    await tester.enterText(
      find.byKey(const Key('qr_configuracion')),
      'c1.puerta',
    );
    await tester.tap(find.byKey(const Key('configurar')));
    await tester.pumpAndSettle();

    expect(find.text(TextosApp.puertaConfigurada), findsOneWidget);
    expect(find.text(TextosApp.atras), findsNothing);
    expect(find.text(TextosApp.iniciarLectura), findsNothing);
    expect(find.text(TextosApp.sonido), findsOneWidget);
    expect(find.text(TextosApp.listoAndroid), findsOneWidget);
    expect(find.text('PUERTA NORTE'), findsOneWidget);
    expect(find.textContaining('Clásico Nacional'), findsOneWidget);
    expect(find.text('Platea'), findsOneWidget);
    expect(find.text('General'), findsOneWidget);
    expect(find.text(lectorDeMuestra().token), findsNothing);
    expect(find.byKey(const Key('qr_configuracion')), findsNothing);
  });

  testWidgets('recupera el celular guardado sin volver a configurar', (
    tester,
  ) async {
    final preferenciasUsuario = PreferenciasUsuarioFalsas()
      ..guardada = lectorDeMuestra();
    final bloc = _bloc(preferenciasUsuario: preferenciasUsuario);
    addTearDown(bloc.close);

    await tester.pumpWidget(AkzesoApp(bloc: bloc, visor: _visorPrueba));
    await tester.pumpAndSettle();

    expect(find.text('PUERTA NORTE'), findsOneWidget);
    expect(find.byKey(const Key('qr_configuracion')), findsNothing);
  });

  testWidgets('muestra el acceso cuando la boleta entra', (tester) async {
    final repositorio = RepositorioLectorFalso();
    final bloc = _bloc(
      repositorio: repositorio,
      preferenciasUsuario: PreferenciasUsuarioFalsas()
        ..guardada = lectorDeMuestra(),
    );
    addTearDown(bloc.close);

    await tester.pumpWidget(AkzesoApp(bloc: bloc, visor: _visorPrueba));
    await tester.pumpAndSettle();
    await tester.tap(find.text(TextosApp.leer));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('qr_configuracion')), 'qr-vip');
    await tester.tap(find.byKey(const Key('configurar')));
    await tester.pumpAndSettle();

    expect(find.text(TextosApp.accesoPermitido), findsOneWidget);
    expect(find.text(TextosApp.primerIngreso), findsOneWidget);
    expect(find.text('VIP'), findsOneWidget);
    expect(find.text('FILA C · SILLA 12'), findsOneWidget);
    expect(find.text('Camila Mendoza'), findsOneWidget);
    expect(find.text('CC 1.020.844.319'), findsOneWidget);
    expect(find.text('Puerta VIP'), findsOneWidget);
    expect(find.text('19:42:08'), findsOneWidget);
    expect(find.text(TextosApp.ingresoRegistrado), findsOneWidget);
    expect(repositorio.ultimoQrBoleta, 'qr-vip');
    expect(repositorio.ultimoToken, lectorDeMuestra().token);
  });

  testWidgets('muestra la localidad cuando la puerta no la admite', (
    tester,
  ) async {
    final bloc = _bloc(
      repositorio: RepositorioLectorFalso()..lectura = lecturaZona(),
      preferenciasUsuario: PreferenciasUsuarioFalsas()
        ..guardada = lectorDeMuestra(),
    );
    addTearDown(bloc.close);

    await tester.pumpWidget(AkzesoApp(bloc: bloc, visor: _visorPrueba));
    await tester.pumpAndSettle();
    await tester.tap(find.text(TextosApp.leer));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('qr_configuracion')),
      'qr-general',
    );
    await tester.tap(find.byKey(const Key('configurar')));
    await tester.pumpAndSettle();

    expect(find.text(TextosApp.localidadNoAdmitida), findsOneWidget);
    expect(find.text(TextosApp.puertaIncorrecta), findsOneWidget);
    expect(find.text('GENERAL'), findsOneWidget);
    expect(find.text('PUERTA VIP'), findsOneWidget);
    expect(find.text('M*************'), findsOneWidget);
    expect(find.text('**********201'), findsOneWidget);
    expect(
      find.text(
        '${TextosApp.soloAdmite} General. ${TextosApp.boletaSigueValida}',
      ),
      findsOneWidget,
    );
    expect(find.text(TextosApp.accesoPermitido), findsNothing);
  });

  testWidgets('cuenta las lecturas y salir las borra', (tester) async {
    final preferencias = PreferenciasUsuarioFalsas()
      ..guardada = lectorDeMuestra();
    final bloc = _bloc(
      repositorio: RepositorioLectorFalso()..lectura = lecturaZona(),
      preferenciasUsuario: preferencias,
    );
    addTearDown(bloc.close);

    await tester.pumpWidget(AkzesoApp(bloc: bloc, visor: _visorPrueba));
    await tester.pumpAndSettle();
    await tester.tap(find.text(TextosApp.leer));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('qr_configuracion')),
      'qr-general',
    );
    await tester.tap(find.byKey(const Key('configurar')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(TextosApp.inicio));
    await tester.pumpAndSettle();

    expect(find.text(TextosApp.lecturasCorrectas), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
    expect(find.text(TextosApp.localidadNoAdmitida), findsOneWidget);
    expect(find.text('1'), findsOneWidget);

    await tester.tap(find.text(TextosApp.salir));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, TextosApp.salir));
    await tester.pumpAndSettle();

    expect(preferencias.conteo.vacio, isTrue);
    expect(find.text(TextosApp.controlLecturas), findsNothing);
  });

  testWidgets('salir borra la puerta y vuelve a vincular', (tester) async {
    final preferencias = PreferenciasUsuarioFalsas()
      ..guardada = lectorDeMuestra();
    final bloc = _bloc(preferenciasUsuario: preferencias);
    addTearDown(bloc.close);

    await tester.pumpWidget(AkzesoApp(bloc: bloc, visor: _visorPrueba));
    await tester.pumpAndSettle();
    await tester.tap(find.text(TextosApp.salir));
    await tester.pumpAndSettle();

    expect(find.text(TextosApp.salirAviso), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, TextosApp.salir));
    await tester.pumpAndSettle();

    expect(find.text(TextosApp.tituloConfigurar), findsOneWidget);
    expect(find.text('PUERTA NORTE'), findsNothing);
    expect(preferencias.guardada, isNull);
  });

  testWidgets('el sonido se apaga, baja y se prueba por resultado', (
    tester,
  ) async {
    final bloc = _bloc();
    addTearDown(bloc.close);

    await tester.pumpWidget(AkzesoApp(bloc: bloc, visor: _visorPrueba));
    await tester.pump();
    await tester.tap(find.byTooltip(TextosApp.sonido));
    await tester.pumpAndSettle();

    expect(find.text(TextosApp.volumen), findsOneWidget);
    expect(find.text(TextosApp.sonidoExito), findsOneWidget);
    expect(find.text(TextosApp.yaIngreso), findsOneWidget);
    expect(find.text(TextosApp.pagoPendiente), findsOneWidget);
    expect(find.text(TextosApp.localidadNoAdmitida), findsOneWidget);
    expect(find.text(TextosApp.sonidoError), findsOneWidget);

    await tester.tap(find.byTooltip(TextosApp.probarSonido).first);
    await tester.pump();
  });
}

Widget _visorPrueba({
  required bool ocupado,
  required ValueChanged<String> alLeer,
}) {
  return _CampoQr(ocupado: ocupado, alLeer: alLeer);
}

class _CampoQr extends StatefulWidget {
  const _CampoQr({required this.ocupado, required this.alLeer});

  final bool ocupado;
  final ValueChanged<String> alLeer;

  @override
  State<_CampoQr> createState() => _CampoQrState();
}

class _CampoQrState extends State<_CampoQr> {
  final TextEditingController _qr = TextEditingController();

  @override
  void dispose() {
    _qr.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextField(key: const Key('qr_configuracion'), controller: _qr),
        FilledButton(
          key: const Key('configurar'),
          onPressed: widget.ocupado ? null : () => widget.alLeer(_qr.text),
          child: const Text(TextosApp.configurar),
        ),
      ],
    );
  }
}

LectorBloc _bloc({
  RepositorioLectorFalso? repositorio,
  PreferenciasUsuarioFalsas? preferenciasUsuario,
}) {
  final repo = repositorio ?? RepositorioLectorFalso();
  return LectorBloc(
    configurarCelular: ConfigurarCelular(repo),
    validarBoleta: ValidarBoleta(repo),
    preferenciasUsuario: preferenciasUsuario ?? PreferenciasUsuarioFalsas(),
  );
}
