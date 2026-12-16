import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:toastification/toastification.dart';

import '../capas/textos/textos_app.dart';
import '../nucleo/preferencias/preferencias_locales.dart';
import '../presentation/bloc/lector_bloc.dart';
import '../presentation/sonido/control_sonido.dart';
import '../presentation/view/pagina_configurar.dart';
import '../presentation/widget/pantalla_inicio.dart';
import '../presentation/widget/visor_camara.dart';
import 'icono_temporada.dart';

class AkzesoApp extends StatelessWidget {
  const AkzesoApp({
    required this.bloc,
    this.preferencias,
    this.visor,
    super.key,
  });

  final LectorBloc bloc;
  final PreferenciasLocales? preferencias;
  final VisorQr? visor;

  @override
  Widget build(BuildContext context) {
    return IconoTemporada(
      child: BlocProvider.value(
        value: bloc,
        child: SonidoScope(
          preferencias: preferencias,
          child: ToastificationWrapper(
            child: MaterialApp(
              title: TextosApp.nombreApp,
              debugShowCheckedModeBanner: false,
              theme: ThemeData(
                useMaterial3: true,
                colorScheme: ColorScheme.fromSeed(
                  seedColor: const Color(0xFFEC5C00),
                ),
              ),
              builder: (context, child) {
                final ancho = MediaQuery.sizeOf(context).width;
                return DefaultTextStyle.merge(
                  style: const TextStyle(decoration: TextDecoration.none),
                  child: ToastificationConfigProvider(
                    config: ToastificationConfig(
                      alignment: Alignment.topCenter,
                      itemWidth: ancho < 480 ? ancho - 24 : 420,
                      maxTitleLines: 4,
                      animationDuration: const Duration(milliseconds: 280),
                      marginBuilder: (context, alignment) =>
                          const EdgeInsets.only(top: 12),
                    ),
                    child: child!,
                  ),
                );
              },
              home: PantallaInicio(child: PaginaConfigurar(visor: visor)),
            ),
          ),
        ),
      ),
    );
  }
}
