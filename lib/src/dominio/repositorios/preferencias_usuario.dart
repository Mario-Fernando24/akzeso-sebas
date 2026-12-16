import '../models/conteo_lecturas.dart';
import '../models/lector_configurado.dart';

/// Preferencias del usuario en este celular: identificador, puerta y token.
/// El dominio no elige si se guardan en disco o en memoria.
abstract class PreferenciasUsuario {
  Future<String?> leerIdentificador();

  Future<void> guardarIdentificador(String identificador);

  Future<LectorConfigurado?> leer();

  Future<void> guardar(LectorConfigurado configuracion);

  Future<ConteoLecturas> leerConteo();

  Future<void> guardarConteo(ConteoLecturas conteo);

  Future<void> borrar();
}
