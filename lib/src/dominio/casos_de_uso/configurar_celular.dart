import '../models/lector_configurado.dart';
import '../repositorios/repositorio_lector.dart';

/// Cambia el QR `c1.` de la puerta por el token de este celular.
class ConfigurarCelular {
  const ConfigurarCelular(this._repositorio);

  final RepositorioLector _repositorio;

  Future<LectorConfigurado> llamar(String qrConfiguracion) {
    return _repositorio.configurar(qrConfiguracion.trim());
  }
}
