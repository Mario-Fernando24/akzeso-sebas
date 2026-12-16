/// Lo que la pantalla le pide al lector.
sealed class LectorEvento {
  const LectorEvento();
}

/// Al abrir la app, recupera el celular ya configurado.
class ConfiguracionReanudada extends LectorEvento {
  const ConfiguracionReanudada();
}

/// El QR `c1.` de la puerta ya está en la pantalla.
class CelularConfigurado extends LectorEvento {
  const CelularConfigurado(this.qrConfiguracion);

  final String qrConfiguracion;
}

/// El QR de una boleta ya está en la cámara.
class BoletaLeida extends LectorEvento {
  const BoletaLeida(this.qr);

  final String qr;
}

/// La persona va a apuntar a otra boleta.
class LecturaOlvidada extends LectorEvento {
  const LecturaOlvidada();
}

/// Quita la puerta y el token de este celular.
class CelularOlvidado extends LectorEvento {
  const CelularOlvidado();
}
