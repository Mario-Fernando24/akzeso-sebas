import 'package:flutter_bloc/flutter_bloc.dart';

import '../../capas/textos/textos_app.dart';
import '../../dominio/casos_de_uso/configurar_celular.dart';
import '../../dominio/casos_de_uso/validar_boleta.dart';
import '../../dominio/repositorios/preferencias_usuario.dart';
import '../../nucleo/error/fallo.dart';
import 'lector_estado.dart';
import 'lector_evento.dart';

/// Configura el celular con el QR de la puerta y lee boletas con el token.
class LectorBloc extends Bloc<LectorEvento, LectorEstado> {
  LectorBloc({
    required this.configurarCelular,
    required this.validarBoleta,
    required this.preferenciasUsuario,
  }) : super(const LectorEstado()) {
    on<ConfiguracionReanudada>(_alReanudar);
    on<CelularConfigurado>(_alConfigurar);
    on<BoletaLeida>(_alLeer);
    on<LecturaOlvidada>(_alOlvidar);
    on<CelularOlvidado>(_alOlvidarCelular);
    add(const ConfiguracionReanudada());
  }

  final ConfigurarCelular configurarCelular;
  final ValidarBoleta validarBoleta;
  final PreferenciasUsuario preferenciasUsuario;

  Future<void> _alReanudar(
    ConfiguracionReanudada evento,
    Emitter<LectorEstado> emit,
  ) async {
    final guardada = await preferenciasUsuario.leer();
    final conteo = await preferenciasUsuario.leerConteo();
    if (emit.isDone || (guardada == null && conteo.vacio)) {
      return;
    }
    emit(
      state.copiar(
        configurado: guardada,
        conteo: conteo,
        borrarError: true,
        borrarCodigo: true,
      ),
    );
  }

  Future<void> _alConfigurar(
    CelularConfigurado evento,
    Emitter<LectorEstado> emit,
  ) async {
    final qr = evento.qrConfiguracion.trim();
    if (qr.isEmpty) {
      emit(
        state.copiar(
          ocupado: false,
          error: TextosApp.qrObligatorio,
          borrarCodigo: true,
        ),
      );
      return;
    }
    emit(state.copiar(ocupado: true, borrarError: true, borrarCodigo: true));
    try {
      final configurado = await configurarCelular.llamar(qr);
      await preferenciasUsuario.guardar(configurado);
      if (emit.isDone) {
        return;
      }
      emit(
        state.copiar(
          ocupado: false,
          configurado: configurado,
          borrarError: true,
          borrarCodigo: true,
          borrarLectura: true,
        ),
      );
    } on Fallo catch (fallo) {
      emit(
        state.copiar(
          ocupado: false,
          error: fallo.mensaje,
          codigo: fallo.codigo,
          borrarCodigo: fallo.codigo == null,
        ),
      );
    }
  }

  Future<void> _alLeer(BoletaLeida evento, Emitter<LectorEstado> emit) async {
    final qr = evento.qr.trim();
    if (qr.isEmpty) {
      emit(
        state.copiar(
          ocupado: false,
          error: TextosApp.qrBoletaObligatorio,
          borrarCodigo: true,
          borrarLectura: true,
        ),
      );
      return;
    }
    final token = state.configurado?.token ?? '';
    if (token.isEmpty) {
      emit(
        state.copiar(
          ocupado: false,
          error: TextosApp.celularSinToken,
          codigo: 'DISPOSITIVO_NO_AUTENTICADO',
          borrarLectura: true,
        ),
      );
      return;
    }
    emit(state.copiar(ocupado: true, borrarError: true, borrarCodigo: true));
    try {
      final lectura = await validarBoleta.llamar(qr: qr, token: token);
      if (emit.isDone) {
        return;
      }
      final historial = [lectura, ...state.historial];
      final conteo = state.conteo.sumar(lectura);
      await preferenciasUsuario.guardarConteo(conteo);
      if (emit.isDone) {
        return;
      }
      emit(
        state.copiar(
          ocupado: false,
          lectura: lectura,
          historial: historial.length > 20
              ? historial.sublist(0, 20)
              : historial,
          conteo: conteo,
          borrarError: true,
          borrarCodigo: true,
        ),
      );
    } on Fallo catch (fallo) {
      emit(
        state.copiar(
          ocupado: false,
          error: fallo.mensaje,
          codigo: fallo.codigo,
          borrarCodigo: fallo.codigo == null,
        ),
      );
    }
  }

  void _alOlvidar(LecturaOlvidada evento, Emitter<LectorEstado> emit) {
    emit(
      state.copiar(borrarLectura: true, borrarError: true, borrarCodigo: true),
    );
  }

  Future<void> _alOlvidarCelular(
    CelularOlvidado evento,
    Emitter<LectorEstado> emit,
  ) async {
    await preferenciasUsuario.borrar();
    if (emit.isDone) {
      return;
    }
    emit(
      state.copiar(
        ocupado: false,
        borrarCelular: true,
        borrarError: true,
        borrarCodigo: true,
      ),
    );
  }
}
