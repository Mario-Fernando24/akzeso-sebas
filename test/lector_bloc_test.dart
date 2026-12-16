import 'package:boleteria_akzeso_/src/dominio/casos_de_uso/configurar_celular.dart';
import 'package:boleteria_akzeso_/src/dominio/casos_de_uso/validar_boleta.dart';
import 'package:boleteria_akzeso_/src/nucleo/error/fallo.dart';
import 'package:boleteria_akzeso_/src/presentation/bloc/lector_bloc.dart';
import 'package:boleteria_akzeso_/src/presentation/bloc/lector_estado.dart';
import 'package:boleteria_akzeso_/src/presentation/bloc/lector_evento.dart';
import 'package:flutter_test/flutter_test.dart';

import 'soporte/dobles_lector.dart';

void main() {
  test('guarda el token cuando el servicio configura el celular', () async {
    final repositorio = RepositorioLectorFalso();
    final preferenciasUsuario = PreferenciasUsuarioFalsas();
    final bloc = LectorBloc(
      configurarCelular: ConfigurarCelular(repositorio),
      validarBoleta: ValidarBoleta(repositorio),
      preferenciasUsuario: preferenciasUsuario,
    );
    addTearDown(bloc.close);

    final espera = expectLater(
      bloc.stream,
      emitsThrough(
        isA<LectorEstado>().having(
          (estado) => estado.configurado?.configuracion.puerta.nombre,
          'puerta',
          'Puerta Norte',
        ),
      ),
    );
    bloc.add(const CelularConfigurado('  c1.puerta  '));
    await espera;

    expect(repositorio.ultimoQr, 'c1.puerta');
    expect(preferenciasUsuario.guardada?.token, bloc.state.configurado?.token);
    expect(bloc.state.ocupado, isFalse);
    expect(bloc.state.error, isNull);
  });

  test(
    'muestra el mensaje del servicio cuando la puerta está inactiva',
    () async {
      final repositorio = _RepositorioQueFalla(
        const Fallo('La puerta está inactiva', codigo: 'PUERTA_INACTIVA'),
      );
      final bloc = LectorBloc(
        configurarCelular: ConfigurarCelular(repositorio),
        validarBoleta: ValidarBoleta(repositorio),
        preferenciasUsuario: PreferenciasUsuarioFalsas(),
      );
      addTearDown(bloc.close);

      bloc.add(const CelularConfigurado('c1.puerta'));
      await expectLater(
        bloc.stream,
        emitsThrough(
          isA<LectorEstado>()
              .having((estado) => estado.codigo, 'codigo', 'PUERTA_INACTIVA')
              .having(
                (estado) => estado.error,
                'error',
                'La puerta está inactiva',
              ),
        ),
      );
    },
  );
}

class _RepositorioQueFalla extends RepositorioLectorFalso {
  _RepositorioQueFalla(this.fallo);

  final Fallo fallo;

  @override
  Future<Never> configurar(String qrConfiguracion) async {
    throw fallo;
  }
}
