import 'package:shared_preferences/shared_preferences.dart';

/// Textos guardados en el teléfono. No sabe de lector, token ni pantallas.
abstract class PreferenciasLocales {
  Future<String?> leer(String clave);

  Future<void> guardar(String clave, String valor);

  Future<void> borrar(String clave);
}

class PreferenciasLocalesImpl implements PreferenciasLocales {
  const PreferenciasLocalesImpl(this._prefs);

  final SharedPreferences _prefs;

  @override
  Future<String?> leer(String clave) async => _prefs.getString(clave);

  @override
  Future<void> guardar(String clave, String valor) {
    return _prefs.setString(clave, valor);
  }

  @override
  Future<void> borrar(String clave) {
    return _prefs.remove(clave);
  }
}
