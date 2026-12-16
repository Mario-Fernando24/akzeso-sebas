import 'package:dynamic_icon_changer/dynamic_icon_changer.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Cambia el icono del celular según la fecha. Diciembre lleva gorro,
/// enero una estrella, febrero un corazón y finales de octubre un sombrero.
class IconoTemporada extends StatefulWidget {
  const IconoTemporada({required this.child, super.key});

  final Widget child;

  @override
  State<IconoTemporada> createState() => _IconoTemporadaState();
}

class _IconoTemporadaState extends State<IconoTemporada> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      aplicarIconoDeTemporada();
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

Future<void> aplicarIconoDeTemporada() async {
  if (kIsWeb || !kReleaseMode) return;
  final anio = DateTime.now().year;
  try {
    await DynamicIconChanger().handleAutomaticIconChange(
      festivals: {
        'christmas': [_rango(anio, 12, 1, 12, 31)],
        'newyear': [_rango(anio, 1, 1, 1, 31)],
        'love': [_rango(anio, 2, 10, 2, 14)],
        'halloween': [_rango(anio, 10, 25, 10, 31)],
      },
      defaultIcon: 'Default',
      androidActiveAliases: const [
        '.MainActivityDefault',
        '.MainActivityChristmas',
        '.MainActivityNewyear',
        '.MainActivityLove',
        '.MainActivityHalloween',
      ],
      relaunch: false,
    );
  } catch (error) {
    debugPrint('Icono de temporada: $error');
  }
}

/// El plugin exige que la fecha esté estrictamente dentro del rango.
DateTimeRange _rango(
  int anio,
  int mesInicio,
  int diaInicio,
  int mesFin,
  int diaFin,
) {
  return DateTimeRange(
    start: DateTime(
      anio,
      mesInicio,
      diaInicio,
    ).subtract(const Duration(seconds: 1)),
    end: DateTime(anio, mesFin, diaFin, 23, 59, 59),
  );
}
