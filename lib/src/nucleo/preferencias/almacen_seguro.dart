import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Secretos del teléfono. El token del lector entra por aquí, no por preferencias.
abstract class AlmacenSeguro {
  Future<String?> leer(String clave);

  Future<void> guardar(String clave, String valor);

  Future<void> borrar(String clave);
}

class AlmacenSeguroImpl implements AlmacenSeguro {
  const AlmacenSeguroImpl(this._segura);

  final FlutterSecureStorage _segura;

  @override
  Future<String?> leer(String clave) => _segura.read(key: clave);

  @override
  Future<void> guardar(String clave, String valor) {
    return _segura.write(key: clave, value: valor);
  }

  @override
  Future<void> borrar(String clave) => _segura.delete(key: clave);
}
