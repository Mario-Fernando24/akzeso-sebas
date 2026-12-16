import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/fuentes/preferencias_usuario_local.dart';
import '../data/fuentes/fuente_lector_remota.dart';
import '../data/fuentes/lector_equipo.dart';
import '../data/repositorios/repositorio_lector_impl.dart';
import '../dominio/casos_de_uso/configurar_celular.dart';
import '../dominio/casos_de_uso/validar_boleta.dart';
import '../dominio/repositorios/preferencias_usuario.dart';
import '../nucleo/preferencias/almacen_seguro.dart';
import '../nucleo/preferencias/preferencias_locales.dart';
import '../nucleo/dio/cliente_dio.dart';
import '../presentation/bloc/lector_bloc.dart';

/// Arma las capas de afuera hacia adentro. Las pantallas no crean el cliente.
class Ensamble {
  Ensamble._(
    this._configurarCelular,
    this._validarBoleta,
    this._preferenciasUsuario,
    this.preferencias,
    this.seguro,
    this.dio,
  );

  factory Ensamble.local(SharedPreferences prefs, FlutterSecureStorage segura) {
    final preferencias = PreferenciasLocalesImpl(prefs);
    final seguro = AlmacenSeguroImpl(segura);
    final dio = crearDio();
    final preferenciasUsuario = PreferenciasUsuarioLocal(preferencias, seguro);
    final repositorio = RepositorioLectorImpl(
      FuenteLectorRemota(dio),
      LectorEquipoMovil(),
    );
    return Ensamble._(
      ConfigurarCelular(repositorio),
      ValidarBoleta(repositorio),
      preferenciasUsuario,
      preferencias,
      seguro,
      dio,
    );
  }

  /// El mismo almacén para el lector y para lo que se agregue después.
  final PreferenciasLocales preferencias;
  final AlmacenSeguro seguro;
  final Dio dio;
  final ConfigurarCelular _configurarCelular;
  final ValidarBoleta _validarBoleta;
  final PreferenciasUsuario _preferenciasUsuario;

  LectorBloc lectorBloc() {
    return LectorBloc(
      configurarCelular: _configurarCelular,
      validarBoleta: _validarBoleta,
      preferenciasUsuario: _preferenciasUsuario,
    );
  }
}
