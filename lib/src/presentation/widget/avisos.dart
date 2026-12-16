import 'package:flutter/material.dart';
import 'package:toastification/toastification.dart';

/// Avisos que aparecen encima de la pantalla y se van solos.
class Avisos {
  const Avisos._();

  static void fallo(
    BuildContext context, {
    required String mensaje,
    String? codigo,
  }) {
    toastification.dismissAll(delayForAnimation: false);
    toastification.show(
      context: context,
      type: ToastificationType.error,
      style: ToastificationStyle.flatColored,
      alignment: Alignment.topCenter,
      autoCloseDuration: const Duration(seconds: 5),
      animationDuration: const Duration(milliseconds: 200),
      animationBuilder: (context, animation, alignment, child) {
        return FadeTransition(opacity: animation, child: child);
      },
      title: Text(mensaje),
      description: codigo == null ? null : Text(codigo),
      showProgressBar: true,
      closeOnClick: true,
      dragToClose: true,
      borderRadius: BorderRadius.circular(16),
      primaryColor: const Color(0xFFDC2626),
      backgroundColor: Colors.white,
      foregroundColor: const Color(0xFF1A1A1A),
    );
  }
}
