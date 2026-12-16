import '../models/lectura_boleta.dart';
import '../repositorios/repositorio_lector.dart';

/// Envía el QR de una boleta con el token de este celular.
class ValidarBoleta {
  const ValidarBoleta(this._repositorio);

  final RepositorioLector _repositorio;

  Future<LecturaBoleta> llamar({required String qr, required String token}) {
    return _repositorio.validar(qr: qr.trim(), token: token);
  }
}
