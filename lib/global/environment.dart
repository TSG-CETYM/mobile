import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:flutter_utils_providers/flutter_utils_providers.dart';

enum MetodoDeValidacion {
  automatica('A', 'Automatica'),
  manual('M', 'Manual'),
  ninguno('', 'Ninguno');

  final String valor;
  final String descripcion;
  const MetodoDeValidacion(this.valor, this.descripcion);
  static MetodoDeValidacion fromString(String valor) {
    return MetodoDeValidacion.values.firstWhere(
      (type) => type.valor == valor,
      orElse: () => MetodoDeValidacion.ninguno,
    );
  }
}

enum EstadoTansferenciaAdministrador {
  pendiente('P', 'Pendiente'),
  espera('E', 'Espera'),
  aceptado('A', 'Aceptado'),
  rechazado('R', 'Rechazado'),
  cancelado('C', 'Cancelado');

  final String valor;
  final String descripcion;
  const EstadoTansferenciaAdministrador(this.valor, this.descripcion);
}

enum TipoPersona {
  fisica('FISICA', 'Fisica', 'Física'),
  juridica('JURIDICA', 'Juridica', 'Jurídica'),
  ninguno('', 'Ninguno', 'ninguno');

  final String valor;
  final String descripcion;
  final String literalArca;
  const TipoPersona(this.valor, this.descripcion, this.literalArca);
  static TipoPersona fromString(String valor) {
    return TipoPersona.values.firstWhere(
      (type) => type.valor == valor,
      orElse: () => TipoPersona.ninguno,
    );
  }
}

enum PlataformaOrigen {
  atm('ATM', 'ATM'),
  cetym('CeTYM', 'CeTYM'),
  ninguno('', 'Ninguno');

  final String valor;
  final String descripcion;
  const PlataformaOrigen(this.valor, this.descripcion);
  static PlataformaOrigen fromString(String valor) {
    return PlataformaOrigen.values.firstWhere(
      (type) => type.valor == valor,
      orElse: () => PlataformaOrigen.ninguno,
    );
  }
}

enum TipoProducto {
  hojaVerde('HV', 'Hoja Verde', Icons.eco_outlined),
  yerbaMateCanchada('YMC', 'Yerba Mate Canchada', Icons.grass),
  yerbaMateEstacionada('YME', 'Yerba Mate Estacionada', Icons.factory),
  yerbaMateMolida('YMM', 'Yerba Mate Molida', Icons.wind_power),
  yerbaMateFraccionada(
    'YMF',
    'Yerba Mate Fraccionada',
    Icons.inventory_2_outlined,
  ),
  ninguno('', 'Ninguno', Icons.task_alt);

  static TipoProducto fromString(String valor) {
    return TipoProducto.values.firstWhere(
      (type) => type.valor == valor,
      orElse: () => TipoProducto.ninguno,
    );
  }

  final String valor;
  final String descripcion;
  final IconData icono;
  const TipoProducto(this.valor, this.descripcion, this.icono);
}

enum ProcesosIndustriales {
  cosecha('CO', 'Cosecha', [0, 0], Icons.eco_outlined),
  pesaje('PE', 'Pesaje', [0, 30], Icons.grass),
  sapecadoSecadoCanchado('SE', 'Sapecado, Secado y Canchado', [
    62.55,
    68.75,
  ], Icons.grass),
  estacionamientoInicio('EI', 'Estacionamiento Inicio', [0, 0], Icons.factory),
  estacionado('ES', 'Estacionado', [0, 0], Icons.factory),
  molienda('MO', 'Molienda', [0, 2], Icons.wind_power),
  envasado('EN', 'Envasado', [0, 0], Icons.inventory_2_outlined),
  transferencia('TR', 'Transferencia', [0, 2], Icons.task_alt),
  ninguno('NI', 'Ninguno', [0, 0], Icons.task_alt);

  static ProcesosIndustriales fromString(String valor) {
    return ProcesosIndustriales.values.firstWhere(
      (type) => type.clave == valor,
      orElse: () => ProcesosIndustriales.ninguno,
    );
  }

  static List<ProcesosIndustriales> procesosIndustrialesPorTipoProducto(
    String tipo,
  ) {
    TipoProducto tipoProducto = TipoProducto.fromString(tipo);
    switch (tipoProducto) {
      case TipoProducto.hojaVerde:
        return [ProcesosIndustriales.cosecha, ProcesosIndustriales.pesaje];
      case TipoProducto.yerbaMateCanchada:
        return [
          ProcesosIndustriales.estacionamientoInicio,
          ProcesosIndustriales.sapecadoSecadoCanchado,
        ];
      case TipoProducto.yerbaMateEstacionada:
        return [ProcesosIndustriales.estacionado];
      case TipoProducto.yerbaMateMolida:
        return [ProcesosIndustriales.molienda];
      case TipoProducto.yerbaMateFraccionada:
        return [ProcesosIndustriales.envasado];
      case TipoProducto.ninguno:
        return [];
    }
  }

  static String claveFromProceso(String valor) {
    final prosceso = ProcesosIndustriales.fromString(valor);
    switch (prosceso) {
      case ProcesosIndustriales.cosecha:
        return 'cosecha';
      case ProcesosIndustriales.pesaje:
        return 'pesaje';
      case ProcesosIndustriales.sapecadoSecadoCanchado:
        return 'sapecadoSecadoCanchado';
      case ProcesosIndustriales.estacionamientoInicio:
        return 'estacionamientoInicio';
      case ProcesosIndustriales.estacionado:
        return 'estacionamientoFin';
      case ProcesosIndustriales.molienda:
        return 'molienda';
      case ProcesosIndustriales.envasado:
        return 'envasado';
      case ProcesosIndustriales.transferencia:
      case ProcesosIndustriales.ninguno:
        return '';
    }
  }

  final String clave;
  final String descripcion;
  final List<double> porcentajeTolerancia;
  final IconData icono;
  const ProcesosIndustriales(
    this.clave,
    this.descripcion,
    this.porcentajeTolerancia,
    this.icono,
  );
}

enum PerfilUsuario {
  productorPrimarioGenerico('PO', 'Productor Primario Generico', [], []),
  productorPrimario(
    'PP',
    'Productor Primario Yerba Mate',
    [TipoProducto.hojaVerde],
    [ProcesosIndustriales.cosecha],
  ),
  prestadorServicio(
    'PS',
    'Prestador de Servicios Cosecha y Flete',
    [TipoProducto.hojaVerde],
    [ProcesosIndustriales.cosecha],
  ),
  acopiador(
    'AC',
    'Acopiador',
    [TipoProducto.hojaVerde],
    [ProcesosIndustriales.cosecha],
  ),
  comercializador(
    'CO',
    'Comercializador',
    [
      TipoProducto.hojaVerde,
      TipoProducto.yerbaMateCanchada,
      TipoProducto.yerbaMateEstacionada,
      TipoProducto.yerbaMateMolida,
      TipoProducto.yerbaMateFraccionada,
    ],
    [
      ProcesosIndustriales.cosecha,
      ProcesosIndustriales.sapecadoSecadoCanchado,
      ProcesosIndustriales.estacionamientoInicio,
      ProcesosIndustriales.estacionado,
      ProcesosIndustriales.molienda,
      ProcesosIndustriales.envasado,
    ],
  ),
  secadero(
    'SE',
    'Secadero',
    [TipoProducto.hojaVerde, TipoProducto.yerbaMateCanchada],
    [
      ProcesosIndustriales.cosecha,
      ProcesosIndustriales.pesaje,
      ProcesosIndustriales.sapecadoSecadoCanchado,
    ],
  ),
  estacionador(
    'ES',
    'Prestador de servicio de estacionamiento acelerado',
    [TipoProducto.yerbaMateCanchada, TipoProducto.yerbaMateEstacionada],
    [
      ProcesosIndustriales.sapecadoSecadoCanchado,
      ProcesosIndustriales.estacionamientoInicio,
      ProcesosIndustriales.estacionado,
    ],
  ),
  molino(
    'MO',
    'Molinero',
    [
      TipoProducto.yerbaMateEstacionada,
      TipoProducto.yerbaMateMolida,
      TipoProducto.yerbaMateFraccionada,
    ],
    [
      ProcesosIndustriales.estacionado,
      ProcesosIndustriales.molienda,
      ProcesosIndustriales.envasado,
    ],
  ),
  fraccionador(
    'FR',
    'Fraccionador',
    [TipoProducto.yerbaMateMolida, TipoProducto.yerbaMateFraccionada],
    [ProcesosIndustriales.molienda, ProcesosIndustriales.envasado],
  ),
  ninguno('', 'Ninguno', [], []);

  static PerfilUsuario fromString(String valor) {
    return PerfilUsuario.values.firstWhere(
      (type) => type.valor == valor,
      orElse: () => PerfilUsuario.ninguno,
    );
  }

  static bool validaPerfil(PerfilUsuario perfil, TipoProducto tipoProducto) {
    return perfil.productos.contains(tipoProducto);
  }

  static bool validaProceso(PerfilUsuario perfil, String proceso) {
    final ProcesosIndustriales procesoEnum = ProcesosIndustriales.fromString(
      proceso,
    );
    return perfil.procesosIndustriales.contains(procesoEnum);
  }

  final String valor;
  final String descripcion;
  final List<TipoProducto> productos;
  final List<ProcesosIndustriales> procesosIndustriales;
  const PerfilUsuario(
    this.valor,
    this.descripcion,
    this.productos,
    this.procesosIndustriales,
  );
}

enum TipoUsuarioEnContrato { propietario, administrador, nunguno }

enum EstadoContrato {
  pendiente('P'),
  aprobado('A'),
  rechazado('R'),
  cancelado('C'),
  ninguno('N');

  static EstadoContrato fromString(String valor) {
    return EstadoContrato.values.firstWhere(
      (type) => type.valor == valor,
      orElse: () => EstadoContrato.ninguno,
    );
  }

  final String valor;
  const EstadoContrato(this.valor);
}

enum DestinoImagen {
  privado('privado'),
  publico('publico');

  final String valor;
  const DestinoImagen(this.valor);
}

enum PasoActual {
  general,
  productoProceso,
  deposito,
  lote,
  fecha,
  datosFinales,
}

enum Temporalidad {
  semanal('semanal', 'Semana'),
  mensual('mensual', 'Mes'),
  anual('anual', 'Anio');

  final String valor;
  final String valorConsulta;
  const Temporalidad(this.valor, this.valorConsulta);
  static Temporalidad fromString(String valor) {
    return Temporalidad.values.firstWhere(
      (type) => type.valor == valor,
      orElse: () => Temporalidad.anual,
    );
  }
}

enum TipoDocumentoGenerado {
  produccionPrimaria('PP', 'Producción Primaria'),
  certificadoA('CA', 'Certificado A'),
  ninguno('', 'Ninguno');

  final String valor;
  final String descripcion;
  const TipoDocumentoGenerado(this.valor, this.descripcion);
  static TipoDocumentoGenerado fromString(String valor) {
    return TipoDocumentoGenerado.values.firstWhere(
      (type) => type.valor == valor,
      orElse: () => TipoDocumentoGenerado.ninguno,
    );
  }
}

enum Extremo { inicio, fin }

class Environment {
  static const String test = 'test';
  static const String produccion = 'produccion';
  static const origenColeccion = 'usuario';
  static const coleccionFuncionesBackend = 'funcionesBackend';
  static const String mostrarTabla = 'mostrarTabla';
  static const String noValue = 'NO_VALUE';
  static const String idFuncionBackendProcesoAtomicoYerba =
      '67ab8da731db6700bcd24998';
  static const String idFuncionEnviaMail = '67c19beac6292cb04baf14fe';
  static const String idFuncionBackendProcesoAtomicoDDJJ =
      '67d1897cbca52bebed93e470';
  static const String idTipoDocumentoCuit = '67b8cab312c21a19b7b11f0a';
  static const String idTipoDocumentoDni = '67b8cab312c21a19b7b11f14';
  static const String transaccionesOrigen = 'transaccionesOrigen';
  static const String loteQRAgregadoOK = 'Lote agregado correctamente';
  static const camposGenericosParaProject = {
    EnvironmentApiRest.creadoEl: '\$${EnvironmentApiRest.creadoEl}',
    EnvironmentApiRest.estado: '\$${EnvironmentApiRest.estado}',
    EnvironmentApiRest.idAuth: '\$${EnvironmentApiRest.idAuth}',
    EnvironmentApiRest.coleccionAuth: '\$${EnvironmentApiRest.coleccionAuth}',
  };
  static const coleccionUsuario = 'usuario';
  static const coleccionActividadATM = 'actividadATM';
  static const coleccionActividadVinculadaATM = 'actividadVinculadaATM';
  static const coleccionFirma = 'firma';
  static const coleccionFormularioDinamicos = 'formularioDinamicos';
  static const coleccionProducto = 'producto';
  static const coleccionLotes = 'partidaInmobiliaria';
  static const coleccionTransaccion = 'transaccion';
  static const coleccionCosecha = 'cosecha';
  static const coleccionMetodoCosecha = 'metodoCosecha';
  static const coleccionPlantaProcesamiento = 'plantaProcesamiento';
  static const coleccionActividadProductiva = 'actividadProductiva';
  static const coleccionDeposito = 'deposito';
  static const coleccionPartidaInmobiliaria = 'partidaInmobiliaria';
  static const coleccionTransaferenciaAdministrador =
      'transaferenciaAdministrador';
  static const coleccionDdjjProductorPrimario = 'estimacionProduccion';
  static const coleccionProduccionPrimaria = 'produccionPrimaria';
  static const coleccionTransaccionVenta = 'transaccionVenta';
  static const coleccionLiquidacion = 'liquidacion';
  static const coleccionDocumentosUsuario = 'documentosUsuario';
  static const colecionTipoIvaPersona = 'tipoIvaPersona';
  static const coleccionValidacionIdentidad = 'validacionIdentidad';
  static const coleccionLocalidad = 'localidad';
  static const coleccionDepartamento = 'departamento';
  static const coleccionCertificadoA = 'certificadoA';
  static const coleccionDelegacion = 'delegacion';
  static const coleccionAccesoAgua = 'accesoAgua';
  static const coleccionConfigApp = 'cetymConfig';
  static const coleccionNotificacion = 'notificacion';
  static const coleccionDocumentosVigentes = 'documentosVigentes';
  static const coleccionRegistroPesaje = 'registroPesaje';
  static const coleccionHistorialAuditoria = 'historialAuditoria';
  static const usuarioKeyPerfilUsuario = 'perfilUsuario';
  static const usuarioKeyEstadoUsuario = 'estadoUsuario';
  static const usuarioKeyDenominacion = 'denominacion';
  static const registroKeyEmail = 'email';
  static const registroKeyCuit = 'cuit';
  static const textoFrenteDNI = 'textoFrente';
  static const textoDorsoDNI = 'textoDorso';
  static const datosPefilUsuarioKeyDireccion = 'direccion';
  static const partidaInmobiliariaKeyidUsuario = 'idUsuario';
  static const partidaInmobiliariaKeyDescripcion = 'descripcion';
  static const partidaInmobiliariaLote = 'lote';
  static const partidaInmobiliariaParcela = 'parcela';
  static const partidaInmobiliariaSeccion = 'seccion';
  static const partidaInmobiliariaIdLocalidad = 'idLocalidad';
  static const partidaInmobiliariaIdLocalidadDynamic =
      'idLocalidad_dynamicValue';
  static const plantaProcesamientoKeyIdUsuario = 'idUsuario';
  static const plantaProcesamientoKeyIdActividadProductivaVinculada =
      'idActividadProductivaVinculada';
  static const plantaProcesamientoKeyEstadoPlantaProcesamiento =
      'estadoPlantaProcesamiento';
  static const plantaProcesamientoKeyDescripcion = 'descripcion';
  static const depositoKeyIdUsuario = 'idUsuario';
  static const depositoKeyIdPlantaProcesamiento = 'idPlantaProcesamiento';
  static const depositoKeyDescripcion = 'descripcion';
  static const depositoKeyIdPlantaProcesamientoDynamic =
      'idPlantaProcesamiento_dynamicValue';
  static const actividadProductivaKeyPerfilUsuario = 'perfilUsuario';
  static const transaccionKeyIdPropietario = 'idPropietario';
  static const transaccionKeyIdPropietarioDynamic =
      'idPropietario_dynamicValue';
  static const transaccionKeyIdAdministrador = 'idAdministrador';
  static const transaccionKeyIdAdministradorDynamic =
      'idAdministrador_dynamicValue';
  static const transaccionKeyIdPrestadorServicio = 'idPrestadorServicio';
  static const transaccionKeyIdPrestadorServicioDynamic =
      'idPrestadorServicio_dynamicValue';
  static const transaccionKeyEstadoProcesamiento = 'estadoProcesamiento';
  static const transaccionKeyEstadoProcesamientoDynamic =
      'estadoProcesamiento_dynamicValue';
  static const transaccionKeyProducto = 'producto';
  static const transaccionKeyCantidad = 'cantidad';
  static const transaccionKeyFecha = 'fechaHora';
  static const transaccionKeyIdOrigen = 'idOrigen';
  static const transaccionKeyIdPrecioUnitario = 'precioUnitario';
  static const transaccionKeyFechaElaboracion = 'fechaElaboracion';
  static const transferenciaEstadoAceptacion = 'estadoAceptacion';
  static const transferenciaEstadoValidacion = 'estadoValidacion';
  static const transferenciaDetalle = 'detalle';
  static const transferenciaIdTransaccion = 'idTransaccion';
  static const transaccionKeyCosecha = 'cosecha';
  static const transaccionKeyIdLoteOrigen = 'cosecha.idLoteOrigen';
  static const transaccionKeyIdLoteOrigenDynamic =
      'cosecha.idLoteOrigen_dynamicValue';
  static const transaccionKeyIdMetodoCosecha = 'cosecha.idMetodoCosecha';
  static const transaccionKeyPesaje = 'pesaje';
  static const transaccionKeyPesajeIdSecadero = 'pesaje.idSecadero';
  static const transaccionKeyPesajeIdSecaderoDynamic =
      'pesaje.idSecadero_dynamicValue';
  static const transaccionKeyPesajeIdDeposito = 'pesaje.idDeposito';
  static const transaccionKeyPesajeIdDepositoDynamic =
      'pesaje.idDeposito_dynamicValue';
  static const transaccionKeyPesajeIdRegistroPesaje = 'pesaje.idRegistroPesaje';
  static const transaccionKeySapecadoSecadoCanchado = 'sapecadoSecadoCanchado';
  static const transaccionKeySapecoIdSecadero =
      'sapecadoSecadoCanchado.idSecadero';
  static const transaccionKeySapecoIdSecaderoDynamic =
      'sapecadoSecadoCanchado.idSecadero_dynamicValue';
  static const transaccionKeySapecoIdDeposito =
      'sapecadoSecadoCanchado.idDeposito';
  static const transaccionKeySapecoIdDepositoDynamic =
      'sapecadoSecadoCanchado.idDeposito_dynamicValue';
  static const transaccionKeyEstacionamientoInicio = 'estacionamientoInicio';
  static const transaccionKeyEstacionamientoInicioIdPlantaEstacionado =
      'estacionamientoInicio.idPlantaEstacionado';
  static const transaccionKeyEstacionamientoInicioIdPlantaEstacionadoDynamic =
      'estacionamientoInicio.idPlantaEstacionado_dynamicValue';
  static const transaccionKeyEstacionamientoInicioIdDeposito =
      'estacionamientoInicio.idDeposito';
  static const transaccionKeyEstacionamientoInicioIdDepositoDynamic =
      'estacionamientoInicio.idDeposito_dynamicValue';
  static const transaccionKeyEstacionamientoFin = 'estacionamientoFin';
  static const transaccionKeyEstacionamientoFinIdPlantaEstacionado =
      'estacionamientoFin.idPlantaEstacionado';
  static const transaccionKeyEstacionamientoFinIdPlantaEstacionadoDynamic =
      'estacionamientoFin.idPlantaEstacionado_dynamicValue';
  static const transaccionKeyEstacionamientoFinIdDeposito =
      'estacionamientoFin.idDeposito';
  static const transaccionKeyEstacionamientoFinIdDepositoDynamic =
      'estacionamientoFin.idDeposito_dynamicValue';
  static const transaccionKeyEstacionamientoFinPeriodoEstacionamiento =
      'estacionamientoFin.periodoEstacionamiento';
  static const transaccionKeyMolienda = 'molienda';
  static const transaccionKeyMoliendaIdPlantaMolienda =
      'molienda.idPlantaMolienda';
  static const transaccionKeyMoliendaIdPlantaMoliendaDynamic =
      'molienda.idPlantaMolienda_dynamicValue';
  static const transaccionKeyMoliendaIdDeposito = 'molienda.idDeposito';
  static const transaccionKeyMoliendaIdDepositoDynamic =
      'molienda.idDeposito_dynamicValue';
  static const transaccionKeyMoliendaPorcentajeDescarte =
      'molienda.porcentajeDescarte';
  static const transaccionKeyMoliendaPorcentajeAgregado =
      'molienda.porcentajeAgregado';
  static const transaccionKeyEnvasado = 'envasado';
  static const transaccionKeyEnvasadoIdPlantaEnvasado =
      'envasado.idPlantaFraccionadora';
  static const transaccionKeyEnvasadoIdPlantaEnvasadoDynamic =
      'envasado.idPlantaFraccionadora_dynamicValue';
  static const transaccionKeyEnvasadoIdDeposito = 'envasado.idDeposito';
  static const transaccionKeyEnvasadoIdDepositoDynamic =
      'envasado.idDeposito_dynamicValue';
  static const transaccionKeyFirmaAutorizada = 'firma.firmaAutorizada';
  static const ddjjProductorPrimarioKeyIdUsuario = 'idUsuario';
  static const ddjjProductorPrimarioKeyAnoDDJJ = 'anoDDJJ';
  static const ddjjProductorPrimarioKeyActividades = 'actividades';
  static const ddjjProductorPrimarioKeyIdProduccionPrimaria =
      'idProduccionPrimaria';
  static const produccionPrimariaIdActividadVinculadaATM =
      'idActividadVinculadaATM';
  static const produccionPrimariaIdActividadVinculadaATMDynamic =
      'idActividadVinculadaATM_dynamicValue';
  static const produccionPrimariaIdPartidaInmobiliaria =
      'idPartidaInmobiliaria';
  static const produccionPrimariaIdPartidaInmobiliariaDynamic =
      'idPartidaInmobiliaria_dynamicValue';
  static const produccionPrimariaIdActividadMAgro = 'idActividadMAgro';
  static const produccionPrimariaIdActividadMAgroDynamic =
      'idActividadMAgro_dynamicValue';
  static const produccionPrimariaHectareas = 'totalHectareas';
  static const actividadVinculadaATMIdActividadAtm = 'idActividadAtm';
  static const actividadATMperfilUsuario = 'perfilUsuario';
  static const transaccionVentaIdComprador = 'idComprador';
  static const keyEstadoAuditoria = 'estadoAuditoria';
  static const keyColeccionAuditoria = 'coleccionAuditoria';
  static const liquidacionIdVendedor = 'idVendedor';
  static const liquidacionIdComprador = 'idComprador';
  static const liquidacionProducto = 'producto';
  static const liquidacionImporte = 'importeTotal';
  static const liquidacionFecha = 'fecha';
  static const liquidacionEnCtaCte = 'liquidacionEnCtaCte';
  static const liquidacionFactura = 'facturaGenerada';
  static const transaccionKeyIdCompradorDynamic = 'idComprador_dynamicValue';
  static const transaccionKeyDataFecha = 'data.fecha';
  static const misDocumentosKeyIdUsuario = 'idUsuario';
  static const misDocumentosKeyUrlAdjuto = 'urlAdjunto';
  static const misDocumentosKeyColeccion = 'origen.coleccion';
  static const misDocumentosKeyIdServer = 'origen.idServer';
  static const List<String> literalSeleccion = [
    'Seleccionar',
    'Desmarcar Todos',
    'Anular Seleccion',
  ];
  static const String registroPesajeIdAdministrador = 'idAdministrador';
  static const String registroPesajeIdSecadero = 'idSecadero';
  static const String registroPesajeIdDeposito = 'idDeposito';
  static const String registroPesajePesoBruto = 'pesoBruto';
  static const String registroPesajePesoTara = 'pesoNeto';
  static const String urlTerminosCondiciones = 'https://cetym.ar/privacidad';
  static const String literalTerminosCondiciones = 'Términos y condiciones';
  static const String fraseValidacionEliminarCuenta = 'ELIMINAR CUENTA';
  static const String fechaDesde = 'fDesde';
  static const String fechaHasta = 'fHasta';
  static const String fechaHoraPesaje = 'data.fechaHoraPesaje';
  static final fullDateRegex = RegExp(
    r"^(?:(?:31(\/|-|\.)(?:0?[13578]|1[02])\1|(?:(?:29|30)(\/|-|\.)(?:0?[13-9]|1[0-2])\2))(?:(?:1[6-9]|[2-9]\d)?\d{2})$|^(?:29(\/|-|\.)0?2\3(?:(?:(?:1[6-9]|[2-9]\d)?(?:0[48]|[2468][048]|[13579][26])|(?:(?:16|[2468][048]|[3579][26])00))))$|^(?:0?[1-9]|1\d|2[0-8])(\/|-|\.)(?:(?:0?[1-9])|(?:1[0-2]))\4(?:(?:1[6-9]|[2-9]\d)?\d{2})$)",
  );
  static String formateaCuit(String cuit) {
    if (cuit.isEmpty) {
      return '';
    }
    String cuitSinFormateado = cuit.replaceAll(RegExp(r'[^0-9]'), '');
    if (cuitSinFormateado.length == 11) {
      return '${cuitSinFormateado.substring(0, 2)}-${cuitSinFormateado.substring(2, 10)}-${cuitSinFormateado.substring(10)}';
    }
    if (cuitSinFormateado.length == 10) {
      return '${cuitSinFormateado.substring(0, 2)}-${cuitSinFormateado.substring(2, 8)}-${cuitSinFormateado.substring(8)}';
    }
    return '';
  }

  static String formateaDocumento(String doc) {
    if (doc.isEmpty) {
      return '';
    }
    String digitos = doc.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitos.isEmpty) {
      return '';
    }
    final regex = RegExp(r'\B(?=(\d{3})+(?!\d))');
    return digitos.replaceAll(regex, '.');
  }

  static bool bloqueaEdicionRegistro(Map<String, dynamic> data) {
    String estadoValor =
        FlutterUtilsProvider.determinaValorCampo([
          EnvironmentApiRest.estado,
        ], data) ??
        '';
    EstadoRegistro estadoRegistro = EstadoRegistro.fromString(estadoValor);
    switch (estadoRegistro) {
      case EstadoRegistro.activo:
        return true;
      case EstadoRegistro.bloqueado:
        return true;
      case EstadoRegistro.enRevision:
        return true;
      case EstadoRegistro.aRevision:
        return true;
      case EstadoRegistro.preAprobado:
        return false;
      case EstadoRegistro.suspendido:
        return false;
      case EstadoRegistro.waiting:
        return true;
      case EstadoRegistro.procesandoFinalizado:
        return true;
      case EstadoRegistro.ninguno:
        return false;
    }
  }

  static Map<String, dynamic> consultaFecha({
    required String fDesde,
    required String fHasta,
    required Map<String, dynamic> paramsConsulta,
    String claveCampo = "data.fechaElaboracion",
  }) {
    Map<String, dynamic> query = {};
    fDesde = FlutterUtilsProvider.convertToSaveDateTime(fDesde) ?? '';
    fHasta = FlutterUtilsProvider.convertToSaveDateTime(fHasta) ?? '';
    if (fDesde.isNotEmpty && fHasta.isNotEmpty) {
      query[claveCampo] = {
        "\$gte": {"\$date": fDesde},
        "\$lte": {
          "\$date": fHasta.replaceAll('T00:00:00.000Z', 'T23:59:59.999Z'),
        },
      };
    } else if (fDesde.isNotEmpty) {
      query[claveCampo] = {
        "\$gte": {"\$date": fDesde},
      };
    } else if (fHasta.isNotEmpty) {
      query[claveCampo] = {
        "\$lte": {
          "\$date": fHasta.replaceAll('T00:00:00.000Z', 'T23:59:59.999Z'),
        },
      };
    }
    if (query.isNotEmpty) {
      Map<String, dynamic> queryConsulta = {
        "\$and": [jsonDecode(paramsConsulta['consulta']), query],
      };
      paramsConsulta['consulta'] = jsonEncode(queryConsulta);
    }
    return paramsConsulta;
  }

  static void cargaPerfilUsuario({
    required Map<String, dynamic> params,
    required PerfilUsuario perfil,
    required String idUsuario,
  }) {
    switch (perfil) {
      case PerfilUsuario.productorPrimario:
        params[Environment.transaccionKeyIdPropietario] = idUsuario;
        break;
      case PerfilUsuario.prestadorServicio:
        params[Environment.transaccionKeyIdPrestadorServicio] = idUsuario;
        break;
      case PerfilUsuario.comercializador:
        params[Environment.transaccionKeyIdPropietario] = idUsuario;
        break;
      default:
        break;
    }
  }

  static double spacing = 10.0;
  static double runSpacing = 10.0;
  static double horizontalParentPadding = spacing;
  static double itemsPorFila(
    BoxConstraints constrains,
    InfoUiAppState stateUi,
  ) {
    int itemsPerRow;
    switch (stateUi.screenType) {
      case ScreenType.expanded:
        itemsPerRow = 3;
        break;
      case ScreenType.medium:
        itemsPerRow = 2;
        break;
      default:
        itemsPerRow = 1;
    }
    final double widthAvailableForWrap = max(
      0.0,
      constrains.maxWidth - Environment.horizontalParentPadding,
    );
    final double totalHorizontalSpacingInWrap = max(
      0.0,
      itemsPerRow > 1 ? (itemsPerRow - 1) * Environment.spacing : 0.0,
    );
    return itemsPerRow > 0
        ? max(
            0.0,
            (widthAvailableForWrap - totalHorizontalSpacingInWrap) /
                itemsPerRow,
          )
        : 0.0;
  }
}

enum TipoImagen {
  dniFrente('dniFrente', 'Documento (Frente)'),
  dniDorso('dniDorso', 'Documento (Dorso)'),
  selfieCerca('selfieCerca', 'Selfie (Cerca)'),
  selfieLejos('selfieLejos', 'Selfie (Lejos)'),
  selfieDni('selfieConDni', 'Selfie (Con DNI)'),
  contratoSocial('contratoSocial', 'Contrato Social'),
  unknown('unknown', 'Imagen Validacion');

  final String clave;
  final String titulo;
  const TipoImagen(this.clave, this.titulo);
  static String getTitulo(String clave) {
    return TipoImagen.values
        .firstWhere(
          (element) => element.clave == clave,
          orElse: () => TipoImagen.unknown,
        )
        .titulo;
  }

  static TipoImagen fromString(String clave) {
    return TipoImagen.values.firstWhere(
      (type) => type.clave == clave,
      orElse: () => TipoImagen.unknown,
    );
  }
}
