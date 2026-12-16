import '../../dominio/models/lectura_boleta.dart';
import '../../dominio/models/lector_configurado.dart';
import '../../dominio/repositorios/repositorio_lector.dart';
import '../fuentes/fuente_lector_remota.dart';
import '../fuentes/lector_equipo.dart';

class RepositorioLectorImpl implements RepositorioLector {
  const RepositorioLectorImpl(this._fuente, this._equipo);

  final FuenteLectorRemota _fuente;
  final LectorEquipo _equipo;

  @override
  Future<LectorConfigurado> configurar(String qrConfiguracion) async {
    final equipo = await _equipo.leer();
    return _fuente.configurar(
      qrConfiguracion: qrConfiguracion,
      dispositivoIdentificador: equipo.identificador,
      dispositivoNombre: equipo.nombre,
      plataforma: equipo.plataforma,
    );
  }

  @override
  Future<LecturaBoleta> validar({required String qr, required String token}) {
    return _fuente.validar(qr: qr, token: token);
  }
}
