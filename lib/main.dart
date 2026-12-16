import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'src/aplicacion/app.dart';
import 'src/aplicacion/ensamble.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final ensamble = Ensamble.local(prefs, const FlutterSecureStorage());
  runApp(
    AkzesoApp(bloc: ensamble.lectorBloc(), preferencias: ensamble.preferencias),
  );
}

