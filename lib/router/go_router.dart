import 'package:api_rest_flutter_mobile/util/utils_data_api_rest.dart';
import 'package:auth_api_rest_mobile/bloc/auth/auth_bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/dynamic_crud/dynamic_crud_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/stream_data/stream_data_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/wizard/wizard_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/provider/eval_provider.dart';
import 'package:flutter_data_cloud_provider/flutter_data_cloud_provider.dart';
import 'package:flutter_data_shp_provider/flutter_data_shp_provider.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:flutter_tflite_mobile/view/camara_view.dart' as camara_sdk;
import 'package:flutter_tflite_mobile/view/document_detection/camara_para_documento.dart';
import 'package:flutter_tflite_mobile/view/face_detection/face_detector_view.dart';
import 'package:funciones_servicios_dart_flutter_mobile/funciones_servicios.dart';
import 'package:go_router/go_router.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:view_ui_flutter/bloc/menu/menu_bloc.dart';
import 'package:view_ui_flutter/pages/no_page_found_view.dart';
import 'package:view_ui_flutter/utils/reg_exp_utils_cdm.dart';
import 'package:yerba_mate_app/bloc/liquidacion/liquidacion_bloc.dart';
import 'package:yerba_mate_app/bloc/mis_auditorias/mis_auditorias_bloc.dart';
import 'package:yerba_mate_app/bloc/perfil_operador/perfil_operador_bloc.dart';
import 'package:yerba_mate_app/bloc/presentacion_ddjj/presentacion_ddjj_bloc.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/cosecha_hv/cosecha_hv_bloc.dart';
import 'package:yerba_mate_app/bloc/navegacion/navegacion_bloc.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/mis_transacciones/mis_transacciones_bloc.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/pesaje_hv/pesaje_hv_bloc.dart';
import 'package:yerba_mate_app/global/environment.dart';
import 'package:yerba_mate_app/init_config.dart';
import 'package:yerba_mate_app/utils/utils_ui.dart';
import 'package:yerba_mate_app/view/login/login_sdk/login_sdk.dart';
import 'package:yerba_mate_app/view/login/login_view.dart';
import 'package:yerba_mate_app/view/auth/registro_personas/tarjetas_registro/personas_fisicas/persona_fisica.dart';
import 'package:yerba_mate_app/view/auth/registro_personas/tarjetas_registro/personas_fisicas/registro_no_disponible_web.dart';
import 'package:yerba_mate_app/view/auth/registro_personas/tarjetas_registro/personas_juridicas/persona_juridica.dart';
import 'package:yerba_mate_app/view/contactos_soporte_app/contactos_soporte_view.dart';
import 'package:yerba_mate_app/view/datos_perfil_usuario/actividades_vinculadas_atm.dart';
import 'package:yerba_mate_app/view/datos_perfil_usuario/archivos_validacion_view.dart';
import 'package:yerba_mate_app/view/datos_perfil_usuario/contenido_inicial_perfil_usuario/contenido_inicial_perfil_usuario.dart';
import 'package:yerba_mate_app/view/datos_perfil_usuario/datos_perfil_usuario.dart';
import 'package:yerba_mate_app/view/datos_perfil_usuario/restablecer_contrasena_view.dart';
import 'package:yerba_mate_app/view/datos_perfil_usuario/validacion_correo_electronico_view.dart';
import 'package:yerba_mate_app/view/escaner_qr/escaner_qr.dart';
import 'package:yerba_mate_app/view/home_page.dart';
import 'package:yerba_mate_app/view/informacion_app/informacion_app_view.dart';
import 'package:yerba_mate_app/view/inicio/home_view.dart';
import 'package:yerba_mate_app/view/inventario_inicial/admin_inventario.dart/admin_inventario_inicial.dart';
import 'package:yerba_mate_app/view/inventario_inicial/ficha_envasado_inventario_inicial.dart';
import 'package:yerba_mate_app/view/inventario_inicial/ficha_estacionamiento_fin_inventario_inicial.dart';
import 'package:yerba_mate_app/view/inventario_inicial/ficha_estacionamiento_inicio_inicial.dart';
import 'package:yerba_mate_app/view/inventario_inicial/ficha_molienda_inventario_inicial.dart';
import 'package:yerba_mate_app/view/inventario_inicial/ficha_yerba_mate_canchada_inventario_inicial.dart';
import 'package:yerba_mate_app/view/loading_view.dart';
import 'package:yerba_mate_app/view/login/login_page.dart';
import 'package:yerba_mate_app/view/auth/registro_personas/registro_personas.dart';
import 'package:yerba_mate_app/view/olvide_contrasena/codigo_otp_verificacion.dart';
import 'package:yerba_mate_app/view/olvide_contrasena/formulario_nueva_contrasena.dart';
import 'package:yerba_mate_app/view/olvide_contrasena/email_form.dart';
import 'package:yerba_mate_app/view/vistas/certificado_tipo_a/admin_certificado_tipo_a.dart';
import 'package:yerba_mate_app/view/vistas/documentos_pdf/documentos_pdf_view.dart';
import 'package:yerba_mate_app/view/vistas/liquidacion/liquidacion/admin_liquidacion_view.dart';
import 'package:yerba_mate_app/view/vistas/liquidacion/liquidacion/ficha_liquidacion_view.dart';
import 'package:yerba_mate_app/view/vistas/liquidacion/transaccionVenta/lista_transaccion/lista_transaccion_venta.dart';
import 'package:yerba_mate_app/view/vistas/liquidacion/transaccionVenta/filtro_transaccion_venta/transaccion_venta.dart';
import 'package:yerba_mate_app/view/vistas/mis_auditorias/mis_auditorias.dart';
import 'package:yerba_mate_app/view/vistas/pesaje_bascula/historial_pesaje_bascula_view.dart';
import 'package:yerba_mate_app/view/vistas/pesaje_bascula/pesaje_bascula_fichas.dart';
import 'package:yerba_mate_app/view/vistas/pesaje_bascula/pesaje_bascula_view.dart';
import 'package:yerba_mate_app/view/vistas/pesaje_sapecado/pesaje/seleccion_tipo_pesaje.dart';
import 'package:yerba_mate_app/widgets/mas_opciones_view.dart';
import 'package:yerba_mate_app/view/vistas/cosecha/cosecha_prestador/ficha_cosecha_prestador_view.dart';
import 'package:yerba_mate_app/view/vistas/cosecha/cosecha_secadero/ficha_cosecha_secadero.dart';
import 'package:yerba_mate_app/view/vistas/cosecha/acceso_cosecha.dart';
import 'package:yerba_mate_app/view/vistas/cosecha/cosecha_productor/ficha_cosecha_productor_view.dart';
import 'package:yerba_mate_app/view/vistas/data_partida_inmobiliaria/admin_partida_inmobiliaria_view.dart';
import 'package:yerba_mate_app/view/vistas/data_partida_inmobiliaria/ficha_partida_inmobiliaria_view.dart';
import 'package:yerba_mate_app/view/vistas/accesos_operador.dart';
import 'package:yerba_mate_app/view/vistas/ddjj_productor_primario/admin_ddjj_productor_primario_view.dart';
import 'package:yerba_mate_app/view/vistas/ddjj_productor_primario/ficha_ddjj_productor_primario_view.dart';
import 'package:yerba_mate_app/view/vistas/deposito/admin_deposito_view.dart';
import 'package:yerba_mate_app/view/vistas/deposito/ficha_deposito_view.dart';
import 'package:yerba_mate_app/view/vistas/envasado/lista_lotes_molienda.dart';
import 'package:yerba_mate_app/view/vistas/envasado/ficha_envasado.dart';
import 'package:yerba_mate_app/view/vistas/estacionamiento_fin/ficha_estacionamiento_fin.dart';
import 'package:yerba_mate_app/view/vistas/estacionamiento_fin/lista_estacionamiento_inicio.dart';
import 'package:yerba_mate_app/view/vistas/estacionamiento_inicio/ficha_estacionamiento_inicio.dart';
import 'package:yerba_mate_app/view/vistas/estacionamiento_inicio/lista_lotes_secadero.dart';
import 'package:yerba_mate_app/view/vistas/load_ficha_dinamica_page.dart';
import 'package:yerba_mate_app/view/vistas/molienda/lista_lotes_estacionado.dart';
import 'package:yerba_mate_app/view/vistas/molienda/ficha_molienda.dart';
import 'package:yerba_mate_app/view/vistas/pesaje_sapecado/pesaje/ficha_pesaje.dart';
import 'package:yerba_mate_app/view/vistas/pesaje_sapecado/pesaje/ficha_pesaje_propietario.dart';
import 'package:yerba_mate_app/view/vistas/pesaje_sapecado/pesaje/lista_lotes_pesaje.dart';
import 'package:yerba_mate_app/view/vistas/pesaje_sapecado/sapecado/ficha_sapecado_humedad_alcanzada.dart';
import 'package:yerba_mate_app/view/vistas/pesaje_sapecado/sapecado/lote_hoja_verde.dart';
import 'package:yerba_mate_app/view/vistas/planta_procesamiento/admin_planta_procesamiento_view.dart';
import 'package:yerba_mate_app/view/vistas/planta_procesamiento/ficha_planta_procesamiento_view.dart';
import 'package:yerba_mate_app/view/vistas/produccion_primaria/admin_produccion_primaria_view.dart';
import 'package:yerba_mate_app/view/vistas/produccion_primaria/ficha_produccion_primaria_view.dart';
import 'package:yerba_mate_app/view/vistas/accesos_productor_primario.dart';
import 'package:yerba_mate_app/view/vistas/transferencia_administrador/ficha_transferencia_administrador.dart';
import 'package:yerba_mate_app/view/vistas/transferencia_administrador/lista_transacciones_a_transferir_administrador.dart';
import 'package:yerba_mate_app/view/vistas/transferencia_propietario/ficha_transferencia_propietario.dart';
import 'package:yerba_mate_app/view/vistas/transferencia_propietario/lista_transacciones_a_transferir_propietario.dart';
import 'package:yerba_mate_app/widgets/mis_liquidaciones.dart';
import 'package:yerba_mate_app/widgets/mis_lotes_yerba.dart';
import 'package:yerba_mate_app/widgets/notificaciones_cetym.dart';
import 'package:yerba_mate_app/widgets/procesos_industriales.dart';
import 'package:yerba_mate_app/widgets/search_bar_mobile.dart';
enum Rutas {
  inicio(Gorouter.inicio, 'Inicio', [], []),
  certificadoProduccionPrimaria(
    Gorouter.certificadoProduccionPrimaria,
    'Certificado Producción Primaria',
    [
      Gorouter.inicio,
      Gorouter.datosProductorPrimario,
      Gorouter.certificadoProduccionPrimaria,
    ],
    ['PP', 'PO'],
  ),
  documentosPDF(Gorouter.documentosPDF, 'Documentos', [
    Gorouter.inicio,
    Gorouter.datosProductorPrimario,
    Gorouter.documentosPDF,
  ], []),
  plantaProcesamiento(
    Gorouter.adminPlantaProcesamiento,
    'Planta Procesamiento',
    [
      Gorouter.inicio,
      Gorouter.datosOperador,
      Gorouter.adminPlantaProcesamiento,
    ],
    ['SE', 'MO', 'FR', 'ES'],
    isAdminView: true,
  ),
  fichaPlantaProcesamiento(
    Gorouter.fichaPlantaProcesamiento,
    ' Ficha planta procesamiento',
    [
      Gorouter.inicio,
      Gorouter.datosOperador,
      Gorouter.adminPlantaProcesamiento,
      Gorouter.fichaPlantaProcesamiento,
    ],
    ['SE', 'MO', 'FR', 'ES'],
  ),
  datosProductosPrimarios(
    Gorouter.datosProductorPrimario,
    'Productor Primario',
    [Gorouter.inicio, Gorouter.datosProductorPrimario],
    ['PP', 'PO'],
  ),
  adminPartidaInmobiliaria(
    Gorouter.adminPartidaInmobiliaria,
    'Partida Inmobiliaria',
    [
      Gorouter.inicio,
      Gorouter.datosProductorPrimario,
      Gorouter.adminPartidaInmobiliaria,
    ],
    ['PP', 'PO'],
    isAdminView: true,
  ),
  fichaPartidaInmobiliaria(
    Gorouter.fichaPartidaInmobiliaria,
    'Ficha partida inmobiliaria',
    [
      Gorouter.inicio,
      Gorouter.datosProductorPrimario,
      Gorouter.adminPartidaInmobiliaria,
      Gorouter.fichaPartidaInmobiliaria,
    ],
    ['PP', 'PO'],
  ),
  adminProduccionPrimaria(
    Gorouter.adminProduccionPrimaria,
    'Producción Primaria',
    [
      Gorouter.inicio,
      Gorouter.datosProductorPrimario,
      Gorouter.adminProduccionPrimaria,
    ],
    ['PP', 'PO'],
    isAdminView: true,
  ),
  fichaProduccionPrimaria(
    Gorouter.fichaProduccionPrimaria,
    'Ficha producción primaria',
    [
      Gorouter.inicio,
      Gorouter.datosProductorPrimario,
      Gorouter.adminProduccionPrimaria,
      Gorouter.fichaProduccionPrimaria,
    ],
    ['PP', 'PO'],
  ),
  adminCertificadoA(
    Gorouter.adminCertificadoTipoA,
    'Certificado tipo A',
    [
      Gorouter.inicio,
      Gorouter.datosProductorPrimario,
      Gorouter.adminCertificadoTipoA,
    ],
    ['PP', 'PO'],
    isAdminView: true,
  ),
  loteHojaVerdeSapecadoSecadoCanchado(
    Gorouter.loteHojaVerdeSapecadoSecadoCanchado,
    'Lote hoja verde',
    [Gorouter.inicio, Gorouter.loteHojaVerdeSapecadoSecadoCanchado],
    ['SE'],
  ),
  fichaSapecado(
    Gorouter.fichaSapecadoHumedadAlcanzada,
    'Canchado',
    [
      Gorouter.inicio,
      Gorouter.loteHojaVerdeSapecadoSecadoCanchado,
      Gorouter.fichaSapecadoHumedadAlcanzada,
    ],
    ['SE'],
  ),
  seleccionTipoPesaje(
    Gorouter.seleccionTipoPesaje,
    'Tipo de Pesaje',
    [Gorouter.inicio, Gorouter.seleccionTipoPesaje],
    ['SE'],
  ),
  escanerQr(
    Gorouter.escanerQr,
    'Escáner QR',
    [Gorouter.inicio, Gorouter.seleccionTipoPesaje, Gorouter.escanerQr],
    ['SE'],
  ),
  fichaPesajeQr(
    Gorouter.fichaPesajeQr,
    'Escáner QR',
    [
      Gorouter.inicio,
      Gorouter.seleccionTipoPesaje,
      Gorouter.escanerQr,
      Gorouter.fichaPesajeQr,
    ],
    ['SE'],
  ),
  fichaPesajePropietario(
    Gorouter.fichaPesajePropietario,
    'Ficha Pesaje Propietario',
    [
      Gorouter.inicio,
      Gorouter.seleccionTipoPesaje,
      Gorouter.fichaPesajePropietario,
    ],
    ['SE'],
  ),
  listaLotesPesaje(
    Gorouter.listaLotesPesaje,
    'Pesaje ',
    [
      Gorouter.inicio,
      Gorouter.fichaPesajePropietario,
      Gorouter.listaLotesPesaje,
    ],
    ['SE'],
  ),
  fichaPesaje(
    Gorouter.fichaPesaje,
    'Ficha Pesaje',
    [
      Gorouter.inicio,
      Gorouter.fichaPesajePropietario,
      Gorouter.listaLotesPesaje,
      Gorouter.fichaPesaje,
    ],
    ['SE'],
  ),
  lotesecaderoEstacionamientoInicio(
    Gorouter.seleccionLstPesajes,
    'Estacionamiento',
    [Gorouter.inicio, Gorouter.seleccionLstPesajes],
    ['ES'],
  ),
  fichaEstacionamientoInicio(
    Gorouter.datosEstacionamientoInicio,
    'Inicio del Estacionamiento',
    [
      Gorouter.inicio,
      Gorouter.seleccionLstPesajes,
      Gorouter.datosEstacionamientoInicio,
    ],
    ['ES'],
  ),
  seleccionEstacionamientoInicio(
    Gorouter.seleccionEstacionamientoInicio,
    'Estacionamiento',
    [Gorouter.inicio, Gorouter.seleccionEstacionamientoInicio],
    ['ES'],
  ),
  datosEstacionamientoFin(
    Gorouter.datosEstacionamientoFin,
    'Fin del Estacionamiento',
    [
      Gorouter.inicio,
      Gorouter.seleccionEstacionamientoInicio,
      Gorouter.datosEstacionamientoFin,
    ],
    ['ES'],
  ),
  filtroParaMolienda(
    Gorouter.filtroParaMolienda,
    ' Molienda',
    [Gorouter.inicio, Gorouter.filtroParaMolienda],
    ['MO'],
  ),
  datosMolienda(
    Gorouter.datosMolienda,
    'Datos de la Molienda',
    [Gorouter.inicio, Gorouter.filtroParaMolienda, Gorouter.datosMolienda],
    ['MO'],
  ),
  filtroParaEnvasado(
    Gorouter.filtroParaEnvasado,
    'Envasado',
    [Gorouter.inicio, Gorouter.filtroParaEnvasado],
    ['FR'],
  ),
  datosEnvasado(
    Gorouter.datosEnvasado,
    'Datos del Envasado',
    [Gorouter.inicio, Gorouter.filtroParaEnvasado, Gorouter.datosEnvasado],
    ['FR'],
  ),
  cosechaProductor(
    Gorouter.datosCosecha,
    'Acceso cosecha',
    [Gorouter.inicio, Gorouter.datosCosecha],
    ['PP', 'SE', 'PS'],
  ),
  fichaCosecha(
    Gorouter.fichaCosechaProductor,
    'Cosecha Productor Primario',
    [Gorouter.inicio, Gorouter.datosCosecha, Gorouter.fichaCosechaProductor],
    ['PP'],
  ),
  cosechaSecadero(
    Gorouter.datosCosecha,
    'Cosecha Secadero',
    [Gorouter.inicio, Gorouter.datosCosecha],
    ['SE'],
  ),
  fichaCosechaSecadero(
    Gorouter.fichaCosechaSecadero,
    'Cosecha Secadero',
    [Gorouter.inicio, Gorouter.datosCosecha, Gorouter.fichaCosechaSecadero],
    ['SE'],
  ),
  cosechaPrestador(
    Gorouter.datosCosecha,
    'Cosecha Prestador',
    [Gorouter.inicio, Gorouter.datosCosecha],
    ['PS'],
  ),
  fichaCosechaPrestador(
    Gorouter.fichaCosechaPrestador,
    'Cosecha Prestador',
    [Gorouter.inicio, Gorouter.datosCosecha, Gorouter.fichaCosechaPrestador],
    ['PS'],
  ),
  listaLoteYerba(
    Gorouter.misLotesYerba,
    'Mis lotes de Yerba',
    [Gorouter.inicio, Gorouter.misLotesYerba],
    ['PP', 'PS', 'SE', 'MO', 'FR', 'ES', 'CO'],
  ),
  listaLiquidaciones(
    Gorouter.misLiquidaciones,
    'Mis liquidaciones',
    [Gorouter.inicio, Gorouter.misLiquidaciones],
    ['PP', 'SE', 'MO', 'FR', 'ES', 'CO'],
  ),
  certificado(Gorouter.certificado, 'Certificado', [
    Gorouter.inicio,
    Gorouter.datosProductorPrimario,
    Gorouter.certificado,
  ], []),
  ddjjProductorPrimario(
    Gorouter.adminDDJJProductorPrimario,
    'Producción anual',
    [
      Gorouter.inicio,
      Gorouter.datosProductorPrimario,
      Gorouter.adminDDJJProductorPrimario,
    ],
    ['PP', 'PO'],
    isAdminView: true,
  ),
  fichaddjjProductorPrimario(
    Gorouter.fichaDDJJProductorPrimario,
    'Ficha Producción Anual',
    [
      Gorouter.inicio,
      Gorouter.datosProductorPrimario,
      Gorouter.adminDDJJProductorPrimario,
      Gorouter.fichaDDJJProductorPrimario,
    ],
    ['PP', 'PO'],
  ),
  datosOperador(
    Gorouter.datosOperador,
    'Operador',
    [Gorouter.inicio, Gorouter.datosOperador],
    ['SE', 'MO', 'FR', 'ES'],
  ),
  deposito(
    Gorouter.adminDeposito,
    'Depósito',
    [Gorouter.inicio, Gorouter.datosOperador, Gorouter.adminDeposito],
    ['SE', 'MO', 'FR', 'ES'],
    isAdminView: true,
  ),
  fichaDeposito(
    Gorouter.fichaDeposito,
    'Ficha depósito',
    [
      Gorouter.inicio,
      Gorouter.datosOperador,
      Gorouter.adminDeposito,
      Gorouter.fichaDeposito,
    ],
    ['SE', 'MO', 'FR', 'ES'],
  ),
  listaTransaccionesATransferir(
    Gorouter.listaTransaccionesATransferir,
    'Transferencia administrador',
    [Gorouter.inicio, Gorouter.listaTransaccionesATransferir],
    ['SE', 'MO', 'FR', 'ES'],
    isAdminView: true,
  ),
  fichaTransferenciaAdministrador(
    Gorouter.fichaTransferenciaAdministrador,
    'Transferencia administrador',
    [
      Gorouter.inicio,
      Gorouter.listaTransaccionesATransferir,
      Gorouter.fichaTransferenciaAdministrador,
    ],
    ['SE', 'MO', 'FR', 'ES'],
    isAdminView: true,
  ),
  listaTransaccionesATransferirPropietario(
    Gorouter.listaTransaccionesATransferirPropietario,
    'Transferir Lotes de Yerba',
    [Gorouter.inicio, Gorouter.listaTransaccionesATransferirPropietario],
    ['PP', 'SE', 'MO', 'FR', 'ES', 'CO'],
    isAdminView: true,
  ),
  fichaTransferenciaPropietario(
    Gorouter.fichaTransferenciaPropietario,
    'Ficha de Transferencia',
    [
      Gorouter.inicio,
      Gorouter.listaTransaccionesATransferirPropietario,
      Gorouter.fichaTransferenciaPropietario,
    ],
    ['PP', 'SE', 'MO', 'FR', 'ES', 'CO'],
    isAdminView: true,
  ),
  inventarioInicial(
    Gorouter.inventarioInicial,
    'Inventario',
    [Gorouter.inicio, Gorouter.inventarioInicial],
    ['SE', 'ES', 'MO', 'FR', 'CO'],
  ),
  fichaYMC(
    Gorouter.fichaYMCInicial,
    'Yerba Mate Canchada',
    [Gorouter.inicio, Gorouter.inventarioInicial, Gorouter.fichaYMCInicial],
    ['SE'],
  ),
  fichaYMCPRInicial(
    Gorouter.fichaYMCPEInicial,
    'Yerba Mate Canchada en Proceso de Estacionado',
    [Gorouter.inicio, Gorouter.inventarioInicial, Gorouter.fichaYMCPEInicial],
    ['ES'],
  ),
  fichaYME(
    Gorouter.fichaYMEInicial,
    'Yerba Mate Estacionada',
    [Gorouter.inicio, Gorouter.inventarioInicial, Gorouter.fichaYMEInicial],
    ['ES'],
  ),
  fichaYMM(
    Gorouter.fichaYMMInicial,
    'Yerba Mate Molida',
    [Gorouter.inicio, Gorouter.inventarioInicial, Gorouter.fichaYMMInicial],
    ['MO'],
  ),
  fichaYMF(
    Gorouter.fichaYMFInicial,
    'Yerba Mate Fraccionada',
    [Gorouter.inicio, Gorouter.inventarioInicial, Gorouter.fichaYMFInicial],
    ['FR'],
  ),
  masOpcionesView(Gorouter.masOpcionesView, 'Más Opciones', [
    Gorouter.inicio,
    Gorouter.masOpcionesView,
  ], []),
  procesosIndustriales(Gorouter.procesosIndustriales, 'Procesos industriales', [
    Gorouter.inicio,
    Gorouter.procesosIndustriales,
  ], []),
  searchBarMobile(Gorouter.searchBarMobile, '', [
    Gorouter.inicio,
    Gorouter.searchBarMobile,
  ], []),
  notificationCetYMMobile(Gorouter.notificationCeTYMMobile, 'Notificaciones', [
    Gorouter.inicio,
    Gorouter.notificationCeTYMMobile,
  ], []),
  contenidoInicialPerfilUsuario(
    Gorouter.contenidoInicialPerfilUsuario,
    'Perfil',
    [Gorouter.inicio, Gorouter.contenidoInicialPerfilUsuario],
    [],
  ),
  datosPerfilUsuario(Gorouter.datosPerfilUsuarios, 'Mis Datos', [
    Gorouter.inicio,
    Gorouter.contenidoInicialPerfilUsuario,
    Gorouter.datosPerfilUsuarios,
  ], []),
  contactoSoporte(Gorouter.contactoSoporte, 'Contacto Soporte', [
    Gorouter.inicio,
    Gorouter.contactoSoporte,
  ], []),
  informacionApp(Gorouter.informacionApp, 'Info. de la Aplicación', [
    Gorouter.inicio,
    Gorouter.informacionApp,
  ], []),
  actividadProductivaUsuario(
    Gorouter.actividadProductivaUsuario,
    'Actividad Productiva',
    [
      Gorouter.inicio,
      Gorouter.contenidoInicialPerfilUsuario,
      Gorouter.actividadProductivaUsuario,
    ],
    [],
  ),
  archivosPerfilUsuario(
    Gorouter.archivosPerfilUsuarios,
    'Mis archivos de validacón',
    [
      Gorouter.inicio,
      Gorouter.contenidoInicialPerfilUsuario,
      Gorouter.archivosPerfilUsuarios,
    ],
    [],
  ),
  validarEmail(Gorouter.validarEmail, 'Correo electrónico', [
    Gorouter.inicio,
    Gorouter.contenidoInicialPerfilUsuario,
    Gorouter.validarEmail,
  ], []),
  restablecerContrasena(
    Gorouter.restablecerContrasena,
    'Cambio de contraseña',
    [
      Gorouter.inicio,
      Gorouter.contenidoInicialPerfilUsuario,
      Gorouter.restablecerContrasena,
    ],
    [],
  ),
  listaTransaccionVenta(
    Gorouter.listaTransaccionVenta,
    'Transacciones',
    [Gorouter.inicio, Gorouter.listaTransaccionVenta],
    ['PO', 'PS', 'AC', 'CO', 'SE', 'ES', 'MO', 'FR'],
  ),
  transaccionVenta(
    Gorouter.transaccionVenta,
    'Transacciones a liquidar',
    [
      Gorouter.inicio,
      Gorouter.listaTransaccionVenta,
      Gorouter.transaccionVenta,
    ],
    [],
  ),
  misAuditorias(
    Gorouter.misAuditorias,
    'Mis Auditorias',
    [Gorouter.inicio, Gorouter.misAuditorias],
    [],
  ),
  miPartidaInmobiliaria(
    Gorouter.fichaPartidaInmobiliariaAuditoria,
    'Auditoria Partida Inmobiliaria',
    [
      Gorouter.inicio,
      Gorouter.misAuditorias,
      Gorouter.fichaPartidaInmobiliariaAuditoria,
    ],
    [],
  ),
  miPlantaProcesamiento(
    Gorouter.fichaPlantaProcesamientoAuditoria,
    'Auditoria Planta de Procesamiento',
    [
      Gorouter.inicio,
      Gorouter.misAuditorias,
      Gorouter.fichaPlantaProcesamientoAuditoria,
    ],
    [],
  ),
  miDeposito(Gorouter.fichaDepositoAuditoria, 'Auditoria Deposito', [
    Gorouter.inicio,
    Gorouter.misAuditorias,
    Gorouter.fichaDepositoAuditoria,
  ], []),
  miPerfil(
    Gorouter.fichaAuditoriaUsuario,
    'Auditoria Usuario',
    [Gorouter.inicio, Gorouter.misAuditorias, Gorouter.fichaAuditoriaUsuario],
    [],
  ),
  liquidacion(
    Gorouter.adminLiquidacion,
    'Liquidación',
    [Gorouter.inicio, Gorouter.adminLiquidacion],
    ['PO', 'PS', 'AC', 'CO', 'SE', 'ES', 'MO', 'FR'],
    isAdminView: true,
  ),
  fichaLiquidacion(
    Gorouter.fichaLiquidacion,
    'Ficha Liquidación',
    [Gorouter.inicio, Gorouter.adminLiquidacion, Gorouter.fichaLiquidacion],
    ['SE', 'MO', 'FR', 'ES'],
  ),
  adminPesajeBascula(
    Gorouter.adminPesajeBascula,
    'Pesaje Báscula',
    [Gorouter.inicio, Gorouter.adminPesajeBascula],
    ['SE'],
    isAdminView: true,
  ),
  fichaPesajeBascula(
    Gorouter.fichaPesajeBascula,
    'Ficha Pesaje Báscula',
    [Gorouter.inicio, Gorouter.adminPesajeBascula, Gorouter.fichaPesajeBascula],
    ['SE'],
  ),
  estableceTara(
    Gorouter.estableceTara,
    'Ficha Establecer Tara',
    [Gorouter.inicio, Gorouter.adminPesajeBascula, Gorouter.estableceTara],
    ['SE'],
  ),
  historialRegistroPesajeBascula(
    Gorouter.historialRegistroPesajeBascula,
    'Historial Registro Báscula',
    [Gorouter.inicio, Gorouter.historialRegistroPesajeBascula],
    ['SE'],
  );
  final String ruta;
  final bool isAdminView;
  final String titulo;
  final List<String> navegacion;
  final List<String> perfilValido;
  const Rutas(
    this.ruta,
    this.titulo,
    this.navegacion,
    this.perfilValido, {
    this.isAdminView = false,
  });
  static String tituloPorRuta(String ruta) {
    final rutaEncontrada = Rutas.values.firstWhere(
      (element) => element.ruta == ruta,
      orElse: () => inicio,
    );
    return rutaEncontrada.titulo;
  }
  static String rutaPorTitulo(String titulo) {
    final rutaEncontrada = Rutas.values.firstWhere(
      (element) => element.titulo == titulo,
      orElse: () => inicio,
    );
    return rutaEncontrada.ruta;
  }
  static List<String> navegacionPorRuta(String ruta) {
    final rutaEncontrada = Rutas.values.firstWhere(
      (element) => element.ruta == ruta,
      orElse: () => inicio,
    );
    return rutaEncontrada.navegacion;
  }
  static List<String> perfilValidoPorRuta(String ruta) {
    final rutaEncontrada = Rutas.values.firstWhere(
      (element) => element.ruta == ruta,
      orElse: () => inicio,
    );
    return rutaEncontrada.perfilValido;
  }
}
class Gorouter {
  final DataShpProvider shp = DataShpProvider();
  static const String loading = '/loading';
  static const String login = '/login';
  static const String loginSDK = '/loginSDK';
  static const String registro = '/registro';
  static const String registroPersonaFisica = '/registroPersonaFisica';
  static const String camara = '/camara';
  static const String video = '/video';
  static const String camaraSKD = '/camaracamaraSKD';
  static const String registroPersonaJuridica = '/registroPersonaJuridica';
  static const String inicio = '/inicio';
  static const String datosProductorPrimario = '/datosProductorPrimario';
  static const String datosCosecha = '/datosCosecha';
  static const String datosOperador = '/datosOperador';
  static const String adminPartidaInmobiliaria = '/adminPartidaInmobiliaria';
  static const String fichaPartidaInmobiliaria = '/fichaPartidaInmobiliaria';
  static const String adminProduccionPrimaria = '/adminProduccionPrimaria';
  static const String fichaProduccionPrimaria = '/fichaProduccionPrimaria';
  static const String adminCertificadoTipoA = '/adminCertificadoTipoA';
  static const String loteHojaVerdeSapecadoSecadoCanchado =
      '/loteHojaVerdeSapecadoSecadoCanchado';
  static const String fichaSapecadoHumedadAlcanzada =
      '/fichaSapecadoHumedadAlcanzada';
  static const String seleccionLstPesajes = '/lstPesajes';
  static const String datosEstacionamientoInicio =
      '/datosEstacionamientoInicio';
  static const String seleccionEstacionamientoInicio =
      '/seleccionEstacionamientoInicio';
  static const String datosEstacionamientoFin = '/datosEstacionamientoFin';
  static const String seleccionTipoPesaje = '/seleccionTipoPesaje';
  static const String fichaPesajePropietario = '/fichaPesajePropietario';
  static const String listaLotesPesaje = '/listaLotesPesaje';
  static const String fichaPesaje = '/fichaPesaje';
  static const String fichaPesajeQr = '/fichaPesajeQr';
  static const String filtroParaMolienda = '/filtroParaMolienda';
  static const String datosMolienda = '/datosMolienda';
  static const String filtroParaEnvasado = '/filtroParaEnvasado';
  static const String datosEnvasado = '/datosEnvasado';
  static const String certificado = '/certificado';
  static const String contenidoInicialPerfilUsuario =
      '/contenidoInicialPerfilUsuario';
  static const String datosPerfilUsuarios = '/datosPerfilUsuario';
  static const String actividadProductivaUsuario =
      '/actividadProductivaUsuario';
  static const String archivosPerfilUsuarios = '/archivosPerfilUsuario';
  static const String validarEmail = '/validarEmail';
  static const String restablecerContrasena = '/restablecerContrasena';
  static const String contactoSoporte = '/contactoSoporte';
  static const String contactoSoporteLogin = '/contactoSoporteLogin';
  static const String informacionApp = '/informacionApp';
  static const String olvideContrasena = '/olvideContrasena';
  static const String codigoOTPVerificacion = '/codigoOTPVerificacion';
  static const String formularioNuevaContrasena = '/formularioNuevaContrasena';
  static const String documentosPDF = '/documentosPDF';
  static const String certificadoProduccionPrimaria =
      '/certificadoProduccionPrimaria';
  static const String adminDDJJProductorPrimario =
      '/adminDDJJProductorPrimario';
  static const String fichaDDJJProductorPrimario =
      '/fichaDDJJProductorPrimario';
  static const String adminPlantaProcesamiento = '/adminPlantaProcesamiento';
  static const String fichaPlantaProcesamiento = '/fichaPlantaProcesamiento';
  static const String listaTransaccionesATransferir =
      '/listaTransaccionesATransferir';
  static const String fichaTransferenciaAdministrador =
      '/fichaTransferenciaAdministrador';
  static const String listaTransaccionesATransferirPropietario =
      '/listaTransaccionesATransferirPropietario';
  static const String fichaTransferenciaPropietario =
      '/fichaTransferenciaPropietario';
  static const String adminDeposito = '/adminDeposito';
  static const String fichaDeposito = '/fichaDeposito';
  static const String adminCosechaProductor = '/adminCosechaProductor';
  static const String fichaCosechaProductor = '/fichaCosechaProductor';
  static const String adminCosechaSecadero = '/adminCosechaSecadero';
  static const String fichaCosechaSecadero = '/fichaCosechaSecadero';
  static const String adminCosechaPrestador = '/adminCosechaPrestador';
  static const String fichaCosechaPrestador = '/fichaCosechaPrestador';
  static const String misLotesYerba = '/misLotesYerba';
  static const String misLiquidaciones = '/misLiquidaciones';
  static const String inventarioInicial = '/inventarioInicial';
  static const String fichaYMCInicial = '/fichaYMCInicial';
  static const String fichaYMCPEInicial = '/fichaYMCPEInicial';
  static const String fichaYMEInicial = '/fichaYMEInicial';
  static const String fichaYMMInicial = '/fichaYMMInicial';
  static const String fichaYMFInicial = '/fichaYMFInicial';
  static const String listaTransaccionVenta = '/listaTransaccionVenta';
  static const String transaccionVenta = '/transaccionVenta';
  static const String adminLiquidacion = '/adminLiquidacion';
  static const String fichaLiquidacion = '/fichaLiquidacion';
  static const String misAuditorias = '/misAuditorias';
  static const String fichaPlantaProcesamientoAuditoria =
      '/fichaPlantaProcesamientoAuditoria';
  static const String fichaPartidaInmobiliariaAuditoria =
      '/fichaPartidaInmobiliariaAuditoria';
  static const String fichaDepositoAuditoria = '/fichaDepositoAuditoria';
  static const String fichaAuditoriaUsuario = '/fichaAuditoriaUsuario';
  static const String masOpcionesView = '/masOpcionesView';
  static const String procesosIndustriales = '/procesosIndustriales';
  static const String searchBarMobile = '/searchBarMobile';
  static const String notificationCeTYMMobile = '/notificationCeTYMMobile';
  static const String escanerQr = '/escanerQr';
  static const String adminPesajeBascula = '/adminPesajeBascula';
  static const String fichaPesajeBascula = '/fichaPesajeBascula';
  static const String estableceTara = '/estableceTara';
  static const String historialRegistroPesajeBascula =
      '/historialRegistroPesajeBascula';
  final InitConfig config = InitConfig();
  static GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>(
    debugLabel: 'root',
  );
  static BuildContext? contextoGoRouter() {
    return rootNavigatorKey.currentState?.context;
  }
  late GoRouter router;
  static Widget buildMultiBlocProvider(Widget Function(BuildContext) builder) {
    final config = InitConfig();
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => StreamDataBloc(
            evalProvider: EvalProvider(),
            utilsDataApiRest: config.utilsDataApiRest!,
            idAuth: config.apiRest.cloudDb.dataShpProvider.idColeccionAuth,
            coleccionAuth: config.apiRest.cloudDb.dataShpProvider.coleccionAuth,
          ),
        ),
        BlocProvider(
          create: (context) => DynamicCrudBloc(
            evalProvider: EvalProvider(),
            apiRest: config.apiRest,
            utilsDataApiRest: UtilsDataApiRest(apiRest: config.apiRest),
            funcionesServicios: FuncionesServicios(apiRest: config.apiRest),
          ),
        ),
      ],
      child: Builder(
        builder: (context) => BlocListener<WizardBloc, WizardState>(
          listenWhen: (previous, current) =>
              current.isWorking &&
              current.accion == WizardBloc.onModificaFormularioColeccion,
          listener: (context, state) {
          },
          child: Builder(builder: builder),
        ),
      ),
    );
  }
  void initGorouter() {
    router = GoRouter(
      initialLocation: loading,
      navigatorKey: rootNavigatorKey,
      errorPageBuilder: (context, state) {
        CloudDb.logDebug('ErrorPageBuilder: ${state.error}');
        return transicionPagina(
          state: state,
          child: const Material(child: NoPageFoundView()),
        );
      },
      routes: <RouteBase>[
        ShellRoute(
          pageBuilder: (BuildContext context, GoRouterState state, child) {
            return transicionPagina(
              state: state,
              child: LayoutBuilder(
                builder: (context, contrains) {
                  return LoginPage(child: child);
                },
              ),
            );
          },
          routes: <RouteBase>[
            GoRoute(
              name: login,
              path: login,
              pageBuilder: (BuildContext context, GoRouterState state) {
                return transicionPagina(state: state, child: const LoginView());
              },
            ),
            GoRoute(
              name: loginSDK,
              path: loginSDK,
              pageBuilder: (BuildContext context, GoRouterState state) {
                return transicionPagina(
                  state: state,
                  child: LoginScreen(
                    keyLogin: shp.keyLogin,
                    initConfig: InitConfig(),
                  ),
                );
              },
            ),
            GoRoute(
              name: olvideContrasena,
              path: olvideContrasena,
              pageBuilder: (BuildContext context, GoRouterState state) {
                return transicionPagina(
                  state: state,
                  child: OlvideContrasena(),
                );
              },
            ),
            GoRoute(
              name: codigoOTPVerificacion,
              path: codigoOTPVerificacion,
              pageBuilder: (BuildContext context, GoRouterState state) {
                return transicionPagina(
                  state: state,
                  child: CodigoOTPVerificacion(),
                );
              },
            ),
            GoRoute(
              name: formularioNuevaContrasena,
              path: formularioNuevaContrasena,
              pageBuilder: (BuildContext context, GoRouterState state) {
                return transicionPagina(
                  state: state,
                  child: FormularioNuevaContrasena(),
                );
              },
            ),
            GoRoute(
              name: contactoSoporteLogin,
              path: contactoSoporteLogin,
              pageBuilder: (BuildContext context, GoRouterState state) {
                return transicionPagina(
                  state: state,
                  child: ContactoSoporteView(),
                );
              },
            ),
            GoRoute(
              name: loading,
              path: loading,
              pageBuilder: (BuildContext context, GoRouterState state) {
                return transicionPagina(
                  state: state,
                  child: const LoadingView(),
                );
              },
            ),
            GoRoute(
              name: registro,
              path: registro,
              pageBuilder: (BuildContext context, GoRouterState state) {
                return transicionPagina(
                  state: state,
                  child: const RegistroPersonas(),
                );
              },
            ),
            GoRoute(
              name: registroPersonaFisica,
              path: registroPersonaFisica,
              pageBuilder: (BuildContext context, GoRouterState state) {
                if (kIsWeb) {
                  return transicionPagina(
                    state: state,
                    child: const RegistroNoDisponibleWeb(),
                  );
                }
                return transicionPagina(
                  state: state,
                  child: const PersonaFisica(),
                );
              },
            ),
            GoRoute(
              path: camara,
              pageBuilder: (BuildContext context, GoRouterState state) {
                return transicionPagina(
                  state: state,
                  child: const CamaraParaDocumento(redireccion: inicio),
                );
              },
            ),
            GoRoute(
              path: camaraSKD,
              pageBuilder: (BuildContext context, GoRouterState state) {
                return transicionPagina(
                  state: state,
                  child: const camara_sdk.CamaraView(),
                );
              },
            ),
            GoRoute(
              path: video,
              pageBuilder: (BuildContext context, GoRouterState state) {
                return transicionPagina(
                  state: state,
                  child: const FaceDetectorView(),
                );
              },
            ),
            GoRoute(
              name: registroPersonaJuridica,
              path: registroPersonaJuridica,
              pageBuilder: (BuildContext context, GoRouterState state) {
                return transicionPagina(
                  state: state,
                  child: const PersonaJuridica(),
                );
              },
            ),
          ],
        ),
        ShellRoute(
          pageBuilder: (BuildContext context, GoRouterState state, child) {
            return transicionPagina(
              state: state,
              child: LayoutBuilder(
                builder: (context, contrains) {
                  return HomePage(child: child);
                },
              ),
            );
          },
          routes: <RouteBase>[
            ShellRoute(
              pageBuilder: (BuildContext context, GoRouterState state, child) {
                return transicionPagina(
                  state: state,
                  child: LoadFichaDinamicaPage(child: child),
                );
              },
              routes: [
                GoRoute(
                  path: fichaCosechaProductor,
                  pageBuilder: (BuildContext context, GoRouterState state) {
                    if (state.extra == null) {
                      context.customGo(Gorouter.inicio);
                      return transicionPagina(
                        state: state,
                        child: SizedBox.shrink(),
                      );
                    }
                    return transicionPagina(
                      state: state,
                      child: buildMultiBlocProvider((p0) {
                        return Builder(
                          builder: (context) {
                            return FichaCosechaProductorView();
                          },
                        );
                      }),
                    );
                  },
                ),
                GoRoute(
                  path: fichaCosechaSecadero,
                  pageBuilder: (BuildContext context, GoRouterState state) {
                    if (state.extra == null) {
                      context.customGo(Gorouter.inicio);
                      return transicionPagina(
                        state: state,
                        child: SizedBox.shrink(),
                      );
                    }
                    return transicionPagina(
                      state: state,
                      child: buildMultiBlocProvider((p0) {
                        return FichaCosechaView();
                      }),
                    );
                  },
                ),
                GoRoute(
                  path: fichaCosechaPrestador,
                  pageBuilder: (BuildContext context, GoRouterState state) {
                    if (state.extra == null) {
                      context.customGo(Gorouter.inicio);
                      return transicionPagina(
                        state: state,
                        child: SizedBox.shrink(),
                      );
                    }
                    return transicionPagina(
                      state: state,
                      child: buildMultiBlocProvider((p0) {
                        return FichaCosechaPrestadorView();
                      }),
                    );
                  },
                ),
                GoRoute(
                  path: fichaPesaje,
                  pageBuilder: (BuildContext context, GoRouterState state) {
                    if (state.extra == null) {
                      context.customGo(Gorouter.inicio);
                      return transicionPagina(
                        state: state,
                        child: SizedBox.shrink(),
                      );
                    }
                    return transicionPagina(
                      state: state,
                      child: buildMultiBlocProvider((p0) => FichaPesaje()),
                    );
                  },
                ),
                GoRoute(
                  path: fichaPesajeQr,
                  pageBuilder: (BuildContext context, GoRouterState state) {
                    if (state.extra == null) {
                      context.customGo(Gorouter.inicio);
                      return transicionPagina(
                        state: state,
                        child: SizedBox.shrink(),
                      );
                    }
                    return transicionPagina(
                      state: state,
                      child: buildMultiBlocProvider((p0) => FichaPesaje()),
                    );
                  },
                ),
                GoRoute(
                  path: misLotesYerba,
                  pageBuilder: (BuildContext context, GoRouterState state) {
                    return transicionPagina(
                      state: state,
                      child: buildMultiBlocProvider((p0) => MisLotesYerba()),
                    );
                  },
                ),
                GoRoute(
                  path: misLiquidaciones,
                  pageBuilder: (BuildContext context, GoRouterState state) {
                    return transicionPagina(
                      state: state,
                      child: buildMultiBlocProvider((p0) => MisLiquidaciones()),
                    );
                  },
                ),
                GoRoute(
                  path: fichaSapecadoHumedadAlcanzada,
                  pageBuilder: (BuildContext context, GoRouterState state) {
                    return transicionPagina(
                      state: state,
                      child: buildMultiBlocProvider(
                        (p0) => FichaSapecadoHumedadAlcanzada(),
                      ),
                    );
                  },
                ),
                GoRoute(
                  path: datosEstacionamientoInicio,
                  pageBuilder: (BuildContext context, GoRouterState state) {
                    return transicionPagina(
                      state: state,
                      child: buildMultiBlocProvider(
                        (p0) => FichaEstacionamientoInicio(),
                      ),
                    );
                  },
                ),
                GoRoute(
                  path: datosEstacionamientoFin,
                  pageBuilder: (BuildContext context, GoRouterState state) {
                    return transicionPagina(
                      state: state,
                      child: buildMultiBlocProvider(
                        (p0) => FichaEstacionamientoFin(),
                      ),
                    );
                  },
                ),
                GoRoute(
                  path: datosMolienda,
                  pageBuilder: (BuildContext context, GoRouterState state) {
                    return transicionPagina(
                      state: state,
                      child: buildMultiBlocProvider((p0) => FichaMolienda()),
                    );
                  },
                ),
                GoRoute(
                  path: datosEnvasado,
                  pageBuilder: (BuildContext context, GoRouterState state) {
                    return transicionPagina(
                      state: state,
                      child: buildMultiBlocProvider((p0) => FichaEnvasado()),
                    );
                  },
                ),
                GoRoute(
                  path: fichaYMCInicial,
                  pageBuilder: (BuildContext context, GoRouterState state) {
                    return transicionPagina(
                      state: state,
                      child: buildMultiBlocProvider(
                        (p0) => FichaYerbaMateCanchadaInventarioInicial(),
                      ),
                    );
                  },
                ),
                GoRoute(
                  path: fichaYMCPEInicial,
                  pageBuilder: (BuildContext context, GoRouterState state) {
                    return transicionPagina(
                      state: state,
                      child: buildMultiBlocProvider(
                        (p0) => FichaEstacionamientoInicioInventarioInicial(),
                      ),
                    );
                  },
                ),
                GoRoute(
                  path: fichaYMEInicial,
                  pageBuilder: (BuildContext context, GoRouterState state) {
                    return transicionPagina(
                      state: state,
                      child: buildMultiBlocProvider(
                        (p0) => FichaEstacionamientoFinInventarioInicial(),
                      ),
                    );
                  },
                ),
                GoRoute(
                  path: fichaYMMInicial,
                  pageBuilder: (BuildContext context, GoRouterState state) {
                    return transicionPagina(
                      state: state,
                      child: buildMultiBlocProvider(
                        (p0) => FichaMoliendaInventarioInicial(),
                      ),
                    );
                  },
                ),
                GoRoute(
                  path: fichaYMFInicial,
                  pageBuilder: (BuildContext context, GoRouterState state) {
                    return transicionPagina(
                      state: state,
                      child: buildMultiBlocProvider(
                        (p0) => FichaEnvasadoInventarioInicial(),
                      ),
                    );
                  },
                ),
                GoRoute(
                  path: fichaTransferenciaAdministrador,
                  pageBuilder: (BuildContext context, GoRouterState state) {
                    return transicionPagina(
                      state: state,
                      child: buildMultiBlocProvider(
                        (p0) => FichaTransferenciaAdministrador(),
                      ),
                    );
                  },
                ),
                GoRoute(
                  name: datosPerfilUsuarios,
                  path: datosPerfilUsuarios,
                  pageBuilder: (BuildContext context, GoRouterState state) {
                    return transicionPagina(
                      state: state,
                      child: buildMultiBlocProvider(
                        (p0) => DatosPerfilUsuario(),
                      ),
                    );
                  },
                ),
                GoRoute(
                  name: fichaAuditoriaUsuario,
                  path: fichaAuditoriaUsuario,
                  pageBuilder: (BuildContext context, GoRouterState state) {
                    return transicionPagina(
                      state: state,
                      child: buildMultiBlocProvider(
                        (p0) => DatosPerfilUsuario(),
                      ),
                    );
                  },
                ),
                GoRoute(
                  path: fichaTransferenciaPropietario,
                  pageBuilder: (BuildContext context, GoRouterState state) {
                    return transicionPagina(
                      state: state,
                      child: buildMultiBlocProvider(
                        (p0) => FichaTransferenciaPropietario(),
                      ),
                    );
                  },
                ),
              ],
            ),
            GoRoute(
              name: inicio,
              path: inicio,
              pageBuilder: (BuildContext context, GoRouterState state) {
                return transicionPagina(state: state, child: const HomeView());
              },
            ),
            GoRoute(
              name: datosProductorPrimario,
              path: datosProductorPrimario,
              pageBuilder: (BuildContext context, GoRouterState state) {
                return transicionPagina(
                  state: state,
                  child: DatosProductosPrimarios(initConfig: config),
                );
              },
            ),
            GoRoute(
              name: datosOperador,
              path: datosOperador,
              pageBuilder: (BuildContext context, GoRouterState state) {
                return transicionPagina(
                  state: state,
                  child: const DatosOperador(),
                );
              },
            ),
            GoRoute(
              name: datosCosecha,
              path: datosCosecha,
              pageBuilder: (BuildContext context, GoRouterState state) {
                return transicionPagina(
                  state: state,
                  child: const DatosCosecha(),
                );
              },
            ),
            GoRoute(
              name: contenidoInicialPerfilUsuario,
              path: contenidoInicialPerfilUsuario,
              pageBuilder: (BuildContext context, GoRouterState state) {
                return transicionPagina(
                  state: state,
                  child: ContenidoInicialPerfilUsuarioView(),
                );
              },
            ),
            GoRoute(
              name: contactoSoporte,
              path: contactoSoporte,
              pageBuilder: (BuildContext context, GoRouterState state) {
                return transicionPagina(
                  state: state,
                  child: ContactoSoporteView(),
                );
              },
            ),
            GoRoute(
              name: informacionApp,
              path: informacionApp,
              pageBuilder: (BuildContext context, GoRouterState state) {
                return transicionPagina(
                  state: state,
                  child: InfoAppSection(config: InitConfig()),
                );
              },
            ),
            GoRoute(
              name: actividadProductivaUsuario,
              path: actividadProductivaUsuario,
              pageBuilder: (BuildContext context, GoRouterState state) {
                return transicionPagina(
                  state: state,
                  child: ActividadProductiva(),
                );
              },
            ),
            GoRoute(
              path: archivosPerfilUsuarios,
              pageBuilder: (BuildContext context, GoRouterState state) {
                return transicionPagina(
                  state: state,
                  child: ArchivosValidacionView(),
                );
              },
            ),
            GoRoute(
              name: validarEmail,
              path: validarEmail,
              pageBuilder: (BuildContext context, GoRouterState state) {
                return transicionPagina(
                  state: state,
                  child: ValidacionCorreoElectronicoView(),
                );
              },
            ),
            GoRoute(
              name: restablecerContrasena,
              path: restablecerContrasena,
              pageBuilder: (BuildContext context, GoRouterState state) {
                return transicionPagina(
                  state: state,
                  child: RestablecerContrasenaView(),
                );
              },
            ),
            GoRoute(
              name: documentosPDF,
              path: documentosPDF,
              pageBuilder: (BuildContext context, GoRouterState state) {
                return transicionPagina(
                  state: state,
                  child: DocumentosPDFView(),
                );
              },
            ),
            GoRoute(
              name: masOpcionesView,
              path: masOpcionesView,
              pageBuilder: (BuildContext context, GoRouterState state) {
                return transicionPagina(state: state, child: MasOpcionesView());
              },
            ),
            GoRoute(
              name: procesosIndustriales,
              path: procesosIndustriales,
              pageBuilder: (BuildContext context, GoRouterState state) {
                return transicionPagina(
                  state: state,
                  child: ProcesosIndustrialesView(),
                );
              },
            ),
            GoRoute(
              name: searchBarMobile,
              path: searchBarMobile,
              pageBuilder: (BuildContext context, GoRouterState state) {
                return transicionPagina(state: state, child: SearchBarMobile());
              },
            ),
            GoRoute(
              name: notificationCeTYMMobile,
              path: notificationCeTYMMobile,
              pageBuilder: (BuildContext context, GoRouterState state) {
                return transicionPagina(
                  state: state,
                  child: NotificacionesCeTYM.mobile(),
                );
              },
            ),
            GoRoute(
              name: escanerQr,
              path: escanerQr,
              pageBuilder: (BuildContext context, GoRouterState state) {
                return transicionPagina(
                  state: state,
                  child: const QrScanPage(),
                );
              },
            ),
            GoRoute(
              path: adminPartidaInmobiliaria,
              pageBuilder: (BuildContext context, GoRouterState state) {
                return transicionPagina(
                  state: state,
                  child: buildMultiBlocProvider((context) {
                    if (state.extra == null) {
                      context.customGo(Gorouter.inicio);
                      return SizedBox.shrink();
                    }
                    final extra = state.extra as (String, String);
                    return AdminPartidaInmobiliariaView(
                      modoBuscador: false,
                      coleccion: extra.$1,
                      idFuncionBackend: extra.$2,
                      paramsConsulta: <String, dynamic>{
                        'data.idUsuario': config.idColeccionAuth,
                      },
                    );
                  }),
                );
              },
            ),
            GoRoute(
              name: fichaPartidaInmobiliaria,
              path: fichaPartidaInmobiliaria,
              pageBuilder: (BuildContext context, GoRouterState state) {
                if (state.extra == null) {
                  context.customGo(Gorouter.inicio);
                  return transicionPagina(
                    state: state,
                    child: SizedBox.shrink(),
                  );
                }
                final (crudBloc, streamDataBloc) =
                    state.extra as (DynamicCrudBloc, StreamDataBloc);
                return transicionPagina(
                  state: state,
                  child: FichaPartidaInmobiliariaView(
                    dynamicCrudBloc: crudBloc,
                    streamDataBloc: streamDataBloc,
                  ),
                );
              },
            ),
            GoRoute(
              path: adminProduccionPrimaria,
              pageBuilder: (BuildContext context, GoRouterState state) {
                return transicionPagina(
                  state: state,
                  child: buildMultiBlocProvider((context) {
                    if (state.extra == null) {
                      context.customGo(Gorouter.inicio);
                      return SizedBox.shrink();
                    }
                    final extra = state.extra as (String, String);
                    return AdminProduccionPrimaria(
                      modoBuscador: false,
                      coleccion: extra.$1,
                      idFuncionBackend: extra.$2,
                      paramsConsulta: <String, dynamic>{
                        'data.idUsuario': config.idColeccionAuth,
                      },
                    );
                  }),
                );
              },
            ),
            GoRoute(
              name: fichaProduccionPrimaria,
              path: fichaProduccionPrimaria,
              pageBuilder: (BuildContext context, GoRouterState state) {
                if (state.extra == null) {
                  context.customGo(Gorouter.inicio);
                  return transicionPagina(
                    state: state,
                    child: SizedBox.shrink(),
                  );
                }
                final (crudBloc, streamDataBloc) =
                    state.extra as (DynamicCrudBloc, StreamDataBloc);
                return transicionPagina(
                  state: state,
                  child: FichaProduccionPrimariaView(
                    dynamicCrudBloc: crudBloc,
                    streamDataBloc: streamDataBloc,
                  ),
                );
              },
            ),
            GoRoute(
              path: adminPesajeBascula,
              pageBuilder: (BuildContext context, GoRouterState state) {
                return transicionPagina(
                  state: state,
                  child: buildMultiBlocProvider((context) {
                    if (state.extra == null) {
                      context.customGo(Gorouter.inicio);
                      return SizedBox.shrink();
                    }
                    final extra = state.extra as (String, String);
                    return PesajeBasculaView(
                      coleccion: extra.$1,
                      idFuncionBackend: extra.$2,
                      paramsConsulta: <String, dynamic>{},
                      modoBuscador: false,
                    );
                  }),
                );
              },
            ),
            GoRoute(
              name: fichaPesajeBascula,
              path: fichaPesajeBascula,
              pageBuilder: (BuildContext context, GoRouterState state) {
                if (state.extra == null) {
                  context.customGo(Gorouter.inicio);
                  return transicionPagina(
                    state: state,
                    child: SizedBox.shrink(),
                  );
                }
                final (crudBloc, streamDataBloc) =
                    state.extra as (DynamicCrudBloc, StreamDataBloc);
                return transicionPagina(
                  state: state,
                  child: FichaPesajeBascula(
                    dynamicCrudBloc: crudBloc,
                    streamDataBloc: streamDataBloc,
                  ),
                );
              },
            ),
            GoRoute(
              name: estableceTara,
              path: estableceTara,
              pageBuilder: (BuildContext context, GoRouterState state) {
                if (state.extra == null) {
                  context.customGo(Gorouter.inicio);
                  return transicionPagina(
                    state: state,
                    child: SizedBox.shrink(),
                  );
                }
                final (crudBloc, streamDataBloc) =
                    state.extra as (DynamicCrudBloc, StreamDataBloc);
                return transicionPagina(
                  state: state,
                  child: FichaPesajeBascula(
                    dynamicCrudBloc: crudBloc,
                    streamDataBloc: streamDataBloc,
                  ),
                );
              },
            ),
            GoRoute(
              name: historialRegistroPesajeBascula,
              path: historialRegistroPesajeBascula,
              pageBuilder: (BuildContext context, GoRouterState state) =>
                  transicionPagina(
                    state: state,
                    child: buildMultiBlocProvider(
                      (p0) => HistorialPesajeBasculaView(),
                    ),
                  ),
            ),
            GoRoute(
              path: adminCertificadoTipoA,
              pageBuilder: (BuildContext context, GoRouterState state) {
                return transicionPagina(
                  state: state,
                  child: buildMultiBlocProvider((context) {
                    return AdminCertificadoTipoA();
                  }),
                );
              },
            ),
            GoRoute(
              path: adminDDJJProductorPrimario,
              pageBuilder: (BuildContext context, GoRouterState state) {
                return transicionPagina(
                  state: state,
                  child: buildMultiBlocProvider((context) {
                    if (state.extra == null) {
                      context.customGo(Gorouter.inicio);
                      return SizedBox.shrink();
                    }
                    final extra = state.extra as (String, String);
                    return AdminDDJJProductorPrimario(
                      modoBuscador: false,
                      coleccion: extra.$1,
                      idFuncionBackend: extra.$2,
                      paramsConsulta: <String, dynamic>{
                        'data.idUsuario': config.idColeccionAuth,
                      },
                    );
                  }),
                );
              },
            ),
            GoRoute(
              name: fichaDDJJProductorPrimario,
              path: fichaDDJJProductorPrimario,
              pageBuilder: (BuildContext context, GoRouterState state) {
                if (state.extra == null) {
                  context.customGo(Gorouter.inicio);
                  return transicionPagina(
                    state: state,
                    child: SizedBox.shrink(),
                  );
                }
                final (crudBloc, streamDataBloc) =
                    state.extra as (DynamicCrudBloc, StreamDataBloc);
                return transicionPagina(
                  state: state,
                  child: FichaDDJJProductorPrimarioView(
                    dynamicCrudBloc: crudBloc,
                    streamDataBloc: streamDataBloc,
                  ),
                );
              },
            ),
            GoRoute(
              path: adminPlantaProcesamiento,
              pageBuilder: (BuildContext context, GoRouterState state) {
                return transicionPagina(
                  state: state,
                  child: buildMultiBlocProvider((context) {
                    if (state.extra == null) {
                      context.customGo(Gorouter.inicio);
                      return SizedBox.shrink();
                    }
                    final extra = state.extra as (String, String);
                    return AdminPlantaProcesamiento(
                      modoBuscador: false,
                      coleccion: extra.$1,
                      idFuncionBackend: extra.$2,
                      paramsConsulta: <String, dynamic>{
                        'data.idUsuario': config.idColeccionAuth,
                      },
                    );
                  }),
                );
              },
            ),
            GoRoute(
              name: fichaPlantaProcesamiento,
              path: fichaPlantaProcesamiento,
              pageBuilder: (BuildContext context, GoRouterState state) {
                if (state.extra == null) {
                  context.customGo(Gorouter.inicio);
                  return transicionPagina(
                    state: state,
                    child: SizedBox.shrink(),
                  );
                }
                final (crudBloc, streamDataBloc) =
                    state.extra as (DynamicCrudBloc, StreamDataBloc);
                return transicionPagina(
                  state: state,
                  child: FichaPlantaProcesamientoView(
                    dynamicCrudBloc: crudBloc,
                    streamDataBloc: streamDataBloc,
                  ),
                );
              },
            ),
            GoRoute(
              path: adminDeposito,
              pageBuilder: (BuildContext context, GoRouterState state) {
                return transicionPagina(
                  state: state,
                  child: buildMultiBlocProvider((context) {
                    if (state.extra == null) {
                      context.customGo(Gorouter.inicio);
                      return SizedBox.shrink();
                    }
                    final extra = state.extra as (String, String);
                    return AdminDeposito(
                      modoBuscador: false,
                      coleccion: extra.$1,
                      idFuncionBackend: extra.$2,
                      paramsConsulta: <String, dynamic>{
                        'data.idUsuario': config.idColeccionAuth,
                      },
                    );
                  }),
                );
              },
            ),
            GoRoute(
              name: fichaDeposito,
              path: fichaDeposito,
              pageBuilder: (BuildContext context, GoRouterState state) {
                if (state.extra == null) {
                  context.customGo(Gorouter.inicio);
                  return transicionPagina(
                    state: state,
                    child: SizedBox.shrink(),
                  );
                }
                final (crudBloc, streamDataBloc) =
                    state.extra as (DynamicCrudBloc, StreamDataBloc);
                return transicionPagina(
                  state: state,
                  child: FichaDeposito(
                    dynamicCrudBloc: crudBloc,
                    streamDataBloc: streamDataBloc,
                  ),
                );
              },
            ),
            GoRoute(
              name: fichaPlantaProcesamientoAuditoria,
              path: fichaPlantaProcesamientoAuditoria,
              pageBuilder: (BuildContext context, GoRouterState state) {
                if (state.extra == null) {
                  context.customGo(Gorouter.inicio);
                  return transicionPagina(
                    state: state,
                    child: SizedBox.shrink(),
                  );
                }
                final (crudBloc, streamDataBloc) =
                    state.extra as (DynamicCrudBloc, StreamDataBloc);
                return transicionPagina(
                  state: state,
                  child: FichaPlantaProcesamientoView(
                    dynamicCrudBloc: crudBloc,
                    streamDataBloc: streamDataBloc,
                  ),
                );
              },
            ),
            GoRoute(
              name: fichaPartidaInmobiliariaAuditoria,
              path: fichaPartidaInmobiliariaAuditoria,
              pageBuilder: (BuildContext context, GoRouterState state) {
                if (state.extra == null) {
                  context.customGo(Gorouter.inicio);
                  return transicionPagina(
                    state: state,
                    child: SizedBox.shrink(),
                  );
                }
                final (crudBloc, streamDataBloc) =
                    state.extra as (DynamicCrudBloc, StreamDataBloc);
                return transicionPagina(
                  state: state,
                  child: FichaPartidaInmobiliariaView(
                    dynamicCrudBloc: crudBloc,
                    streamDataBloc: streamDataBloc,
                  ),
                );
              },
            ),
            GoRoute(
              name: fichaDepositoAuditoria,
              path: fichaDepositoAuditoria,
              pageBuilder: (BuildContext context, GoRouterState state) {
                if (state.extra == null) {
                  context.customGo(Gorouter.inicio);
                  return transicionPagina(
                    state: state,
                    child: SizedBox.shrink(),
                  );
                }
                final (crudBloc, streamDataBloc) =
                    state.extra as (DynamicCrudBloc, StreamDataBloc);
                return transicionPagina(
                  state: state,
                  child: FichaDeposito(
                    dynamicCrudBloc: crudBloc,
                    streamDataBloc: streamDataBloc,
                  ),
                );
              },
            ),
            GoRoute(
              path: adminLiquidacion,
              pageBuilder: (BuildContext context, GoRouterState state) {
                return transicionPagina(
                  state: state,
                  child: buildMultiBlocProvider((context) {
                    if (state.extra == null) {
                      context.customGo(Gorouter.inicio);
                      return SizedBox.shrink();
                    }
                    final extra = state.extra as (String, String);
                    return AdminLiquidacion(
                      modoBuscador: false,
                      coleccion: extra.$1,
                      idFuncionBackend: extra.$2,
                      paramsConsulta: <String, dynamic>{
                        'estado': 'A',
                        'data.idComprador': config.idColeccionAuth,
                      },
                    );
                  }),
                );
              },
            ),
            GoRoute(
              name: fichaLiquidacion,
              path: fichaLiquidacion,
              pageBuilder: (BuildContext context, GoRouterState state) {
                if (state.extra == null) {
                  context.customGo(Gorouter.inicio);
                  return transicionPagina(
                    state: state,
                    child: SizedBox.shrink(),
                  );
                }
                final (crudBloc, streamDataBloc) =
                    state.extra as (DynamicCrudBloc, StreamDataBloc);
                return transicionPagina(
                  state: state,
                  child: FichaLiquidacion(
                    dynamicCrudBloc: crudBloc,
                    streamDataBloc: streamDataBloc,
                  ),
                );
              },
            ),
            GoRoute(
              path: loteHojaVerdeSapecadoSecadoCanchado,
              pageBuilder: (BuildContext context, GoRouterState state) {
                return transicionPagina(
                  state: state,
                  child: buildMultiBlocProvider((context) {
                    return const LoteHojaVerdeSapecadoSecadoCanchado();
                  }),
                );
              },
            ),
            GoRoute(
              name: seleccionTipoPesaje,
              path: seleccionTipoPesaje,
              pageBuilder: (BuildContext context, GoRouterState state) {
                return transicionPagina(
                  state: state,
                  child: SeleccionTipoPesaje(),
                );
              },
            ),
            GoRoute(
              path: fichaPesajePropietario,
              pageBuilder: (BuildContext context, GoRouterState state) {
                return transicionPagina(
                  state: state,
                  child: buildMultiBlocProvider(
                    (p0) => FichaPesajePropietarioView(),
                  ),
                );
              },
            ),
            GoRoute(
              name: listaLotesPesaje,
              path: listaLotesPesaje,
              pageBuilder: (BuildContext context, GoRouterState state) {
                return transicionPagina(state: state, child: ListaLotePesaje());
              },
            ),
            GoRoute(
              path: seleccionLstPesajes,
              pageBuilder: (BuildContext context, GoRouterState state) {
                return transicionPagina(
                  state: state,
                  child: buildMultiBlocProvider((p0) => ListaLoteSecadero()),
                );
              },
            ),
            GoRoute(
              path: seleccionEstacionamientoInicio,
              pageBuilder: (BuildContext context, GoRouterState state) {
                return transicionPagina(
                  state: state,
                  child: buildMultiBlocProvider(
                    (p0) => ListaEstacionamientoInicio(),
                  ),
                );
              },
            ),
            GoRoute(
              path: listaTransaccionesATransferir,
              pageBuilder: (BuildContext context, GoRouterState state) {
                return transicionPagina(
                  state: state,
                  child: buildMultiBlocProvider(
                    (p0) => ListaTransaccionesATransferirAdministrador(),
                  ),
                );
              },
            ),
            GoRoute(
              path: listaTransaccionesATransferirPropietario,
              pageBuilder: (BuildContext context, GoRouterState state) {
                return transicionPagina(
                  state: state,
                  child: buildMultiBlocProvider(
                    (p0) => ListaTransaccionesATransferirPropietario(),
                  ),
                );
              },
            ),
            GoRoute(
              path: filtroParaMolienda,
              pageBuilder: (BuildContext context, GoRouterState state) {
                return transicionPagina(
                  state: state,
                  child: buildMultiBlocProvider(
                    (p0) => ListaLotesEstacionado(),
                  ),
                );
              },
            ),
            GoRoute(
              name: filtroParaEnvasado,
              path: filtroParaEnvasado,
              pageBuilder: (BuildContext context, GoRouterState state) {
                return transicionPagina(
                  state: state,
                  child: buildMultiBlocProvider((p0) => ListaLotesMolienda()),
                );
              },
            ),
            GoRoute(
              path: inventarioInicial,
              pageBuilder: (BuildContext context, GoRouterState state) {
                return transicionPagina(
                  state: state,
                  child: buildMultiBlocProvider(
                    (p0) => AdminInventarioInicial(),
                  ),
                );
              },
            ),
            GoRoute(
              path: listaTransaccionVenta,
              pageBuilder: (BuildContext context, GoRouterState state) {
                return transicionPagina(
                  state: state,
                  child: ListaTransaccionVenta(),
                );
              },
            ),
            GoRoute(
              path: transaccionVenta,
              pageBuilder: (BuildContext context, GoRouterState state) {
                return transicionPagina(
                  state: state,
                  child: TransaccionVenta(),
                );
              },
            ),
            GoRoute(
              path: misAuditorias,
              pageBuilder: (BuildContext context, GoRouterState state) {
                return transicionPagina(
                  state: state,
                  child: buildMultiBlocProvider((p0) => MisAuditorias()),
                );
              },
            ),
          ],
        ),
      ],
      redirect: (BuildContext context, GoRouterState state) async {
        try {
          final authState = context.read<AuthBloc>().state;
          CloudDb.logDebug('=======>>> ruta: ${state.matchedLocation}');
          final bool isLoginPage =
              RegExpUtilsView.verificarSiContiene(PosicionTexto.termina, [
                '/',
                login,
                loginSDK,
                olvideContrasena,
                codigoOTPVerificacion,
                formularioNuevaContrasena,
                contactoSoporteLogin,
                registro,
                loading,
                registroPersonaFisica,
                registroPersonaJuridica,
                camara,
                camaraSKD,
                video,
              ], state.matchedLocation);
          context.read<MenuBloc>().add(
            OnSeleccionMenuEvent(rutaActual: state.matchedLocation),
          );
          if (!authState.isLoggedIn && isLoginPage) {
            return null;
          } else if (!authState.isLoggedIn) {
            return loading;
          }
          if (isLoginPage &&
              !shp.keyLogin.startsWith(EnvironmentApiRest.userFlutter)) {
            return inicio;
          }
          CloudDb.logDebug(
            'Ruta::> ${state.matchedLocation} .... tine Permiso::> ${UtilsUi.rutaHabilitada(ruta: state.matchedLocation, usuarioAuth: authState.usuarioAuth)}',
          );
          if (!UtilsUi.rutaHabilitada(
            ruta: state.matchedLocation,
            usuarioAuth: authState.usuarioAuth,
          )) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                backgroundColor: Colors.red,
                content: Text('No tiene permiso para acceder a esta ruta'),
              ),
            );
            return inicio;
          }
          ejecutaEvento(
            ruta: state.matchedLocation,
            context: context,
            usuarioAuth: authState.usuarioAuth,
          );
          return null;
        } catch (e, stackTrace) {
          await Sentry.captureException(e, stackTrace: stackTrace);
          return null;
        }
      },
    );
  }
  static void ejecutaEvento({
    required String ruta,
    required BuildContext context,
    InitConfig? config,
    required Map<String, dynamic> usuarioAuth,
  }) {
    if (ruta == datosCosecha) {
      context.read<CosechaHvBloc>().add(OnInitCosechaHv(usuarioAuth));
    }
    if (ruta == inicio) {
      context.read<MisTransaccionesBloc>().add(
        OnInitMisTransacciones(usuarioAuth),
      );
      context.read<PesajeHvBloc>().add(OnInitPesajeHv());
      if (listaConPerfilesUsuario(
        usuarioAuth,
      ).contains(PerfilUsuario.productorPrimario.valor)) {
        context.read<CosechaHvBloc>().add(OnInitCosechaHv(usuarioAuth));
      }
    }
    context.read<MenuBloc>().add(OnSeleccionMenuEvent(rutaActual: ruta));
  }
  static List<dynamic> listaConPerfilesUsuario(
    Map<String, dynamic> usuarioAuth,
  ) {
    List<dynamic> perfilesUsuario = [];
    final data = usuarioAuth[EnvironmentApiRest.data];
    final dataMap = (data is Map<String, dynamic>) ? data : <String, dynamic>{};
    final perfiles = dataMap['perfilUsuario'];
    if (perfiles is List) {
      perfilesUsuario = perfiles;
    } else {
      perfilesUsuario = [];
    }
    return perfilesUsuario;
  }
  static Page transicionPagina({
    required Widget child,
    required GoRouterState state,
  }) => CustomTransitionPage<void>(
    child: child,
    name: state.name,
    transitionsBuilder:
        (
          BuildContext context,
          Animation<double> animation,
          Animation<double> secondaryAnimation,
          Widget child,
        ) => FadeTransition(opacity: animation, child: child),
  );
}
extension CustomNavigation on BuildContext {
  void customGo(String location, {Object? extra}) {
    loadView(location);
    GoRouter.of(this).go(location, extra: extra);
  }
  Future<void> customPush(String location, {Object? extra}) async {
    loadView(location);
    await GoRouter.of(this).push(location, extra: extra);
  }
  void customPop(String location) {
    loadView(location);
    if (GoRouter.of(this).canPop()) {
      GoRouter.of(this).pop();
    } else {
      GoRouter.of(this).go(location);
    }
  }
  void loadView(String location) {
    if (location == Gorouter.inicio) {
      Gorouter.contextoGoRouter()?.read<MenuBloc>().add(
        OnSeleccionMenuEvent(menuSeleccionado: 0, rutaActual: Gorouter.inicio),
      );
    }
    if (location == Gorouter.fichaCosechaProductor) {
      Gorouter.contextoGoRouter()?.read<WizardBloc>().add(
        OnModificaFormularioColeccion(
          idFormulario: VistasApp.cosechaProductor.idFormulario,
        ),
      );
    }
    if (location == Gorouter.fichaCosechaSecadero) {
      Gorouter.contextoGoRouter()?.read<WizardBloc>().add(
        OnModificaFormularioColeccion(
          idFormulario: VistasApp.cosechaSecadero.idFormulario,
        ),
      );
    }
    if (location == Gorouter.fichaCosechaPrestador) {
      Gorouter.contextoGoRouter()?.read<WizardBloc>().add(
        OnModificaFormularioColeccion(
          idFormulario: VistasApp.cosechaPrestador.idFormulario,
        ),
      );
    }
    if (location == Gorouter.fichaPesaje ||
        location == Gorouter.fichaPesajeQr) {
      Gorouter.contextoGoRouter()?.read<WizardBloc>().add(
        OnModificaFormularioColeccion(
          idFormulario: VistasApp.pesajeFicha.idFormulario,
        ),
      );
    }
    if (location == Gorouter.fichaSapecadoHumedadAlcanzada ||
        location == Gorouter.fichaYMCInicial) {
      Gorouter.contextoGoRouter()?.read<WizardBloc>().add(
        OnModificaFormularioColeccion(
          idFormulario: VistasApp.sapecadoHumedadAlcanzada.idFormulario,
        ),
      );
    }
    if (location == Gorouter.datosEstacionamientoInicio ||
        location == Gorouter.fichaYMCPEInicial) {
      Gorouter.contextoGoRouter()?.read<WizardBloc>().add(
        OnModificaFormularioColeccion(
          idFormulario: VistasApp.datosHumedadSecadero.idFormulario,
        ),
      );
    }
    if (location == Gorouter.datosEstacionamientoFin ||
        location == Gorouter.fichaYMEInicial) {
      Gorouter.contextoGoRouter()?.read<WizardBloc>().add(
        OnModificaFormularioColeccion(
          idFormulario: VistasApp.datosEstacionamientoFin.idFormulario,
        ),
      );
    }
    if (location == Gorouter.datosMolienda ||
        location == Gorouter.fichaYMMInicial) {
      Gorouter.contextoGoRouter()?.read<WizardBloc>().add(
        OnModificaFormularioColeccion(
          idFormulario: VistasApp.datosMolienda.idFormulario,
        ),
      );
    }
    if (location == Gorouter.datosEnvasado ||
        location == Gorouter.fichaYMFInicial) {
      Gorouter.contextoGoRouter()?.read<WizardBloc>().add(
        OnModificaFormularioColeccion(
          idFormulario: VistasApp.datosEnvasado.idFormulario,
        ),
      );
    }
    if (location == Gorouter.filtroParaEnvasado) {
      Gorouter.contextoGoRouter()?.read<WizardBloc>().add(
        OnModificaFormularioColeccion(
          idFormulario: VistasApp.filtroParaEnvasado.idFormulario,
        ),
      );
    }
    if (location == Gorouter.adminDDJJProductorPrimario) {
      Gorouter.contextoGoRouter()?.read<WizardBloc>().add(
        OnModificaFormularioColeccion(
          idFormulario: VistasApp.ddjjProductorPrimario.idFormulario,
        ),
      );
      Gorouter.contextoGoRouter()?.read<PresentacionDDJJBloc>().add(
        OnInitPresentacionDDJJ(),
      );
    }
    if (location == Gorouter.adminDeposito ||
        location == Gorouter.fichaDeposito ||
        location == Gorouter.fichaDepositoAuditoria) {
      Gorouter.contextoGoRouter()?.read<WizardBloc>().add(
        OnModificaFormularioColeccion(
          idFormulario: VistasApp.deposito.idFormulario,
        ),
      );
      Gorouter.contextoGoRouter()?.read<MisAuditoriasBloc>().add(
        OnInitMisAuditorias(),
      );
    }
    if (location == Gorouter.adminLiquidacion ||
        location == Gorouter.fichaLiquidacion) {
      Gorouter.contextoGoRouter()?.read<WizardBloc>().add(
        OnModificaFormularioColeccion(
          idFormulario: VistasApp.liquidacion.idFormulario,
        ),
      );
    }
    if (location == Gorouter.adminPlantaProcesamiento ||
        location == Gorouter.fichaPlantaProcesamientoAuditoria ||
        location == Gorouter.fichaPlantaProcesamiento) {
      Gorouter.contextoGoRouter()?.read<MisAuditoriasBloc>().add(
        OnInitMisAuditorias(),
      );
      Gorouter.contextoGoRouter()?.read<WizardBloc>().add(
        OnModificaFormularioColeccion(
          idFormulario: VistasApp.plantaProcesamiento.idFormulario,
        ),
      );
    }
    if (location == Gorouter.adminPartidaInmobiliaria ||
        location == Gorouter.fichaPartidaInmobiliariaAuditoria ||
        location == Gorouter.fichaPartidaInmobiliaria) {
      Gorouter.contextoGoRouter()?.read<MisAuditoriasBloc>().add(
        OnInitMisAuditorias(),
      );
      Gorouter.contextoGoRouter()?.read<WizardBloc>().add(
        OnModificaFormularioColeccion(
          idFormulario: VistasApp.partidaInmobiliaria.idFormulario,
        ),
      );
    }
    if (location == Gorouter.adminProduccionPrimaria ||
        location == Gorouter.fichaProduccionPrimaria) {
      Gorouter.contextoGoRouter()?.read<WizardBloc>().add(
        OnModificaFormularioColeccion(
          idFormulario: VistasApp.produccionPrimaria.idFormulario,
        ),
      );
    }
    if (location == Gorouter.loteHojaVerdeSapecadoSecadoCanchado) {
      Gorouter.contextoGoRouter()?.read<WizardBloc>().add(
        OnModificaFormularioColeccion(
          idFormulario: VistasApp.filtroParaSapecadoSecadoCanchado.idFormulario,
        ),
      );
    }
    if (location == Gorouter.filtroParaMolienda) {
      Gorouter.contextoGoRouter()?.read<WizardBloc>().add(
        OnModificaFormularioColeccion(
          idFormulario: VistasApp.filtroParaMolienda.idFormulario,
        ),
      );
    }
    if (location == Gorouter.seleccionEstacionamientoInicio) {
      Gorouter.contextoGoRouter()?.read<WizardBloc>().add(
        OnModificaFormularioColeccion(
          idFormulario: VistasApp.busquedaEstacionamientoInicio.idFormulario,
        ),
      );
    }
    if (location == Gorouter.seleccionLstPesajes) {
      Gorouter.contextoGoRouter()?.read<WizardBloc>().add(
        OnModificaFormularioColeccion(
          idFormulario: VistasApp.secaderoInicio.idFormulario,
        ),
      );
    }
    if (location == Gorouter.listaTransaccionesATransferir) {
      Gorouter.contextoGoRouter()?.read<WizardBloc>().add(
        OnModificaFormularioColeccion(
          idFormulario:
              VistasApp.filtroParaTransferenciaAdministrador.idFormulario,
        ),
      );
    }
    if (location == Gorouter.fichaTransferenciaAdministrador) {
      Gorouter.contextoGoRouter()?.read<WizardBloc>().add(
        OnModificaFormularioColeccion(
          idFormulario: VistasApp.datosTransferenciaAdministrador.idFormulario,
        ),
      );
    }
    if (location == Gorouter.listaTransaccionesATransferirPropietario) {
      Gorouter.contextoGoRouter()?.read<WizardBloc>().add(
        OnModificaFormularioColeccion(
          idFormulario:
              VistasApp.filtroParaTransferenciaAdministrador.idFormulario,
        ),
      );
    }
    if (location == Gorouter.datosPerfilUsuarios ||
        location == Gorouter.fichaAuditoriaUsuario) {
      Gorouter.contextoGoRouter()?.read<WizardBloc>().add(
        OnModificaFormularioColeccion(
          idFormulario: VistasApp.datosPerfilUsuario.idFormulario,
        ),
      );
      Gorouter.contextoGoRouter()?.read<MisAuditoriasBloc>().add(
        OnInitMisAuditorias(),
      );
    }
    if (location == Gorouter.actividadProductivaUsuario) {
      Gorouter.contextoGoRouter()?.read<PerfilOperadorBloc>().add(
        OnObtieneActividadesVinculadas(),
      );
    }
    if (location == Gorouter.fichaTransferenciaPropietario) {
      Gorouter.contextoGoRouter()?.read<WizardBloc>().add(
        OnModificaFormularioColeccion(
          idFormulario: VistasApp.datosTransferenciaPropietario.idFormulario,
        ),
      );
    }
    if (location == Gorouter.misLiquidaciones) {
      Gorouter.contextoGoRouter()?.read<MisTransaccionesBloc>().add(
        OnObtenerMisLiquidaciones(
          avanPage: AvanPage.initial,
          criterio: CriterioPeticion.like,
          params: <String, dynamic>{},
        ),
      );
    }
    if (location == Gorouter.listaTransaccionVenta) {
      Gorouter.contextoGoRouter()?.read<LiquidacionBloc>().add(
        OnObtenerTransaccionesVentaSinLiquidar(
          criterio: CriterioPeticion.like,
          avanPage: AvanPage.initial,
          params: <String, dynamic>{},
        ),
      );
    }
  }
}
