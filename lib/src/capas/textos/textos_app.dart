/// Nombres de todo lo que la persona lee. Las pantallas no escriben frases sueltas.
class TextosApp {
  const TextosApp._();

  static const String nombreApp = 'AKZESO';
  static const String version = 'Versión';
  static const String splashLector = 'Lector de boletas';
  static const String splashLee = 'Lee';
  static const String splashValida = 'Valida';
  static const String splashAcceso = 'Acceso';
  static const String splashBoleta = 'BOLETA';
  static const String tituloConfigurar = 'Vincular puerta';
  static const String subtituloConfigurar =
      'Toca el código para abrir la cámara.';
  static const String escanearPuerta = 'Escanear QR de la puerta';
  static const String tocEscanear = 'Tocar para escanear';
  static const String instruccionEscanerSheet =
      'Apunta al QR de la puerta con el ícono de AKZESO';
  static const String pasoLeeQr = 'Lee QR';
  static const String pasoConfigura = 'Configura';
  static const String pasoValida = 'Valida';
  static const String sinCamara = 'No se pudo abrir la cámara.';
  static const String soloMovil =
      'Configura este lector desde un celular Android o iOS.';
  static const String sinDatosCelular = 'No se pudo leer este celular.';
  static const String avisoToken =
      'El token solo se entrega aquí. Configurar de nuevo crea otro y anula el anterior.';
  static const String qrConfiguracion = 'QR de la puerta';
  static const String pistaQr = 'c1....';
  static const String configurar = 'Configurar';
  static const String otroQr = 'Configurar con otro QR';
  static const String qrObligatorio =
      'El campo QR de configuración es obligatorio.';
  static const String qrInvalido = 'El QR de configuración no es válido';
  static const String puertaConfigurada = 'Puerta configurada';
  static const String controlLecturas = 'Control';
  static const String lecturasCorrectas = 'Correctas';
  static const String atras = 'Atrás';
  static const String enLinea = 'En línea';
  static const String listoIphone = 'iPhone listo como lector';
  static const String listoAndroid = 'Android listo como lector';
  static const String listoCelular = 'Celular listo como lector';
  static const String reglasDescargadas =
      'Reglas de acceso descargadas correctamente.';
  static const String eventoActivo = 'Evento activo';
  static const String puertaAsignada = 'Puerta asignada';
  static const String idDispositivo = 'ID Dispositivo';
  static const String localidadesAdmitidas =
      'Localidades admitidas en esta puerta';
  static const String iniciarLectura = 'Iniciar lectura de boletas';
  static const String dispositivoConfigurado = 'Dispositivo configurado';
  static const String tokenGuardado =
      'El token quedó guardado en este celular.';
  static const String evento = 'Evento';
  static const String puerta = 'Puerta';
  static const String zonas = 'Zonas';
  static const String celular = 'Celular';
  static const String acreditaciones = 'Acreditaciones permitidas';
  static const String sinZonas = 'Sin zonas de venta';
  static const String sinConexion = 'No hay conexión con el servicio.';
  static const String respuestaInvalida =
      'La respuesta del servicio no se pudo leer.';
  static const String noSePudoConfigurar = 'No se pudo configurar el celular.';
  static const String leyendo = 'Leyendo boletas';
  static const String apuntaBoleta = 'Apunta al QR de la boleta';
  static const String accesoPermitido = 'ACCESO PERMITIDO';
  static const String primerIngreso = 'Primer ingreso · QR firmado';
  static const String localidadNoAdmitida = 'LOCALIDAD NO ADMITIDA';
  static const String puertaIncorrecta =
      'Puerta incorrecta · Ingreso no registrado';
  static const String yaIngreso = 'YA INGRESÓ';
  static const String puertasCerradas = 'PUERTAS CERRADAS';
  static const String pagoPendiente = 'DEBE POR PAGAR';
  static const String debePorPagarAviso =
      'Debe por pagar · Ingreso no registrado';
  static const String boletaAnulada = 'BOLETA ANULADA';
  static const String qrReemplazado = 'QR REEMPLAZADO';
  static const String otroEvento = 'OTRO EVENTO';
  static const String maximoIngresos = 'MÁXIMO DE INGRESOS';
  static const String eventoCancelado = 'EVENTO CANCELADO';
  static const String qrNoValido = 'QR NO VÁLIDO';
  static const String demasiadasLecturas = 'DEMASIADAS LECTURAS';
  static const String celularNoVinculado = 'CELULAR NO VINCULADO';
  static const String celularBloqueado = 'CELULAR BLOQUEADO';
  static const String configuracionRevocada = 'CONFIGURACIÓN REVOCADA';
  static const String puertaInactiva = 'PUERTA INACTIVA';
  static const String empresaSuspendida = 'EMPRESA SUSPENDIDA';
  static const String localidad = 'Localidad';
  static const String ubicacion = 'Ubicación';
  static const String asistente = 'Asistente';
  static const String documento = 'Documento';
  static const String puertaValidacion = 'Puerta de validación';
  static const String horaIngreso = 'Hora de ingreso';
  static const String localidadBoleta = 'Localidad de la boleta';
  static const String puertaActual = 'Puerta actual';
  static const String codigoBoleta = 'Código boleta';
  static const String puertaHabilitada = 'Puerta habilitada para esta boleta';
  static const String ingresoRegistrado =
      'Ingreso registrado en tiempo real. Cualquier lectura duplicada de este QR será rechazada.';
  static const String soloAdmite = 'Esta puerta solo admite';
  static const String boletaSigueValida = 'Su boleta sigue válida.';
  static const String leerOtra = 'Leer otra boleta';
  static const String inicio = 'Inicio';
  static const String qrBoletaObligatorio =
      'El QR de la boleta es obligatorio.';
  static const String celularSinToken =
      'Este celular no está vinculado. Escanea el QR de la puerta.';
  static const String noSePudoLeer = 'No se pudo leer la boleta.';
  static const String admite = 'Admite';
  static const String validacionActiva = 'Validación criptográfica activa';
  static const String listoEscanear = 'Listo para escanear boleta';
  static const String unSoloIngreso = 'Un solo ingreso · Detección antifraude';
  static const String buscarCedula = 'Buscar cédula';
  static const String buscarCedulaAviso =
      'La búsqueda por cédula no está en el servicio. Lee el QR de la boleta.';
  static const String ultimasLecturas = 'Últimas lecturas en';
  static const String ritmoLectura = '240 lect/min';
  static const String noAdmitida = 'No admitida';
  static const String primerIngresoCorto = 'Primer ingreso';
  static const String entraPor = 'Entra por';
  static const String yaIngresoCorto = 'Ingreso no registrado';
  static const String leer = 'Leer';
  static const String salir = 'Salir';
  static const String cancelar = 'Cancelar';
  static const String salirTitulo = 'Quitar esta puerta';
  static const String salirAviso =
      'Se borra la puerta y el token de este celular. Vuelves a la pantalla para vincular.';
  static const String sonido = 'Sonido';
  static const String volumen = 'Volumen';
  static const String probarSonido = 'Probar';
  static const String sonidoExito = 'Acceso permitido';
  static const String sonidoError = 'Acceso denegado';
}
