import '../models/lectura_boleta.dart';
import '../models/lector_configurado.dart';

/// Contrato del lector. El dominio no sabe si hay HTTP detrás.
abstract class RepositorioLector {
  Future<LectorConfigurado> configurar(String qrConfiguracion);

  Future<LecturaBoleta> validar({required String qr, required String token});
}
