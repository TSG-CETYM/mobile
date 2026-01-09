import 'dart:async';
import 'package:api_rest_flutter_mobile/api_rest.dart';
import 'package:api_rest_flutter_mobile/util/utils_data_api_rest.dart';
import 'package:auth_api_rest_mobile/auth_api_rest.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/config_columna/config_columna_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/selector_archivo/selector_archivo_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/socket/socket_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/socket_web/w_socket_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/ubicacion/ubicacion_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/visualizador/visualizador_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/wizard/wizard_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/provider/eval_provider.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/provider/shp_dynamic_crud.dart';
import 'package:flutter_data_cloud_provider/flutter_data_cloud_provider.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:flutter_socket_provider/flutter_socket_provider.dart';
import 'package:flutter_socket_provider/flutter_wsocket_provider.dart';
import 'package:flutter_socket_provider/socket_data_provider.dart';
import 'package:flutter_socket_provider/wsocket_data_provider.dart';
import 'package:flutter_tflite_mobile/bloc/reconocimiento/reconocimiento_bloc.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:uuid/uuid.dart';
import 'package:view_ui_flutter/bloc/menu/menu_bloc.dart';
import 'package:view_ui_flutter/bloc/notificaciones/notificaciones_bloc.dart';
import 'package:view_ui_flutter/bloc/textfield_busqueda/textfield_busqueda_bloc.dart';
import 'package:view_ui_flutter/data/shp_ui.dart';
import 'package:yerba_mate_app/bloc/deposito/deposito_bloc.dart';
import 'package:yerba_mate_app/bloc/partida_inmobiliaria/partida_inmobiliaria_bloc.dart';
import 'package:yerba_mate_app/bloc/planta_procesamiento/planta_procesamiento_bloc.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/pesaje_bascula/pesaje_bascula_bloc.dart';
import 'package:yerba_mate_app/bloc/produccion_primaria/produccion_primaria_bloc.dart';
import 'package:yerba_mate_app/bloc/certificado_tipo_a/certificado_tipo_a_bloc.dart';
import 'package:yerba_mate_app/bloc/config_app/config_app_bloc.dart';
import 'package:yerba_mate_app/bloc/inventario_inicial/inventario_inicial_bloc.dart';
import 'package:yerba_mate_app/bloc/mis_auditorias/mis_auditorias_bloc.dart';
import 'package:yerba_mate_app/bloc/mis_documentos/mis_documentos_bloc.dart';
import 'package:yerba_mate_app/bloc/presentacion_ddjj/presentacion_ddjj_bloc.dart';
import 'package:yerba_mate_app/bloc/liquidacion/liquidacion_bloc.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/cosecha_hv/cosecha_hv_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/envasado/envasado_bloc.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/estacionamiento_ymc_fin_bloc/estacionamiento_ymc_fin_bloc.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/estacionamiento_ymc_inicio_bloc/estacionamiento_ymc_inicio_bloc.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/molienda/molienda_bloc.dart';
import 'package:yerba_mate_app/bloc/navegacion/navegacion_bloc.dart';
import 'package:yerba_mate_app/bloc/perfil_operador/perfil_operador_bloc.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/mis_transacciones/mis_transacciones_bloc.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/pesaje_hv/pesaje_hv_bloc.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/trazabiliad/trazabilidad_bloc.dart';
import 'package:yerba_mate_app/bloc/registro/registro_bloc.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/sapeco_secado_canchado_bloc/sapeco_secado_canchado_bloc.dart';
import 'package:yerba_mate_app/bloc/transferencia_administrador_propietario/transferencia_administrador_propietario_bloc.dart';
import 'package:yerba_mate_app/env/env.dart';
import 'package:yerba_mate_app/global/environment.dart';
import 'package:yerba_mate_app/global/theme.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/navegacion/navegacion_bloc.dart'
    as dynamic_crud;
import 'package:flutter_crud_esquemas_dynamicos_mobile/init_config.dart'
    as init_dynamic;
class InitConfig {
  late AuthApiRest authApiRest;
  final ThemeCDM theme;
  UtilsDataApiRest? utilsDataApiRest;
  static InitConfig? _instance;
  String origenColeccion = '';
  bool soloColeccionesOrigen = false;
  bool inizializado = false;
  String _versionApp = '';
  int _horasExpiracionHV = 72;
  String get versionApp => _versionApp;
  int get horasExpiracionHV => _horasExpiracionHV;
  void setHorasExpiracionHV(int horas) {
    if (horas <= 0) return;
    _horasExpiracionHV = horas;
  }
  final Map<ProcesosIndustriales, List<double>>
  _porcentajesToleranciaPorProcesoIndustrial = {
    ProcesosIndustriales.cosecha: [
      ...ProcesosIndustriales.cosecha.porcentajeTolerancia,
    ],
    ProcesosIndustriales.pesaje: [
      ...ProcesosIndustriales.pesaje.porcentajeTolerancia,
    ],
    ProcesosIndustriales.sapecadoSecadoCanchado: [
      ...ProcesosIndustriales.sapecadoSecadoCanchado.porcentajeTolerancia,
    ],
    ProcesosIndustriales.estacionamientoInicio: [
      ...ProcesosIndustriales.estacionamientoInicio.porcentajeTolerancia,
    ],
    ProcesosIndustriales.estacionado: [
      ...ProcesosIndustriales.estacionado.porcentajeTolerancia,
    ],
    ProcesosIndustriales.molienda: [
      ...ProcesosIndustriales.molienda.porcentajeTolerancia,
    ],
    ProcesosIndustriales.envasado: [
      ...ProcesosIndustriales.envasado.porcentajeTolerancia,
    ],
    ProcesosIndustriales.transferencia: [
      ...ProcesosIndustriales.transferencia.porcentajeTolerancia,
    ],
    ProcesosIndustriales.ninguno: [
      ...ProcesosIndustriales.ninguno.porcentajeTolerancia,
    ],
  };
  factory InitConfig() {
    _instance ??= InitConfig._internal(
      theme: ThemeCDM.instance,
      debugMode: true,
    );
    return _instance!;
  }
  InitConfig._internal({required this.theme, required debugMode});
  void setPorcentajesToleranciaPorProcesoIndustrial(
    Map<ProcesosIndustriales, List<double>> porcentajes,
  ) {
    for (final item in porcentajes.keys) {
      _porcentajesToleranciaPorProcesoIndustrial[item] =
          porcentajes[item] ?? [];
    }
  }
  List<double> porcentajesToleranciaPorProcesoIndustrial(
    ProcesosIndustriales proceso,
  ) {
    return _porcentajesToleranciaPorProcesoIndustrial[proceso] ?? [];
  }
  Future<bool> init({
    required RedirectUri redirectUri,
    required String origenColeccion,
    required String coleccionFuncionesBackend,
    required bool soloColeccionesOrigen,
    required String coleccionAuth,
    bool debugMode = true,
  }) async {
    if (inizializado) return true;
    this.origenColeccion = origenColeccion;
    this.soloColeccionesOrigen = soloColeccionesOrigen;
    try {
      authApiRest = AuthApiRest(
        clientId: Env.clientId,
        clientSecret: Env.clientSecret,
        redirectUri: redirectUri,
        coleccionFuncionesBackend: coleccionFuncionesBackend,
        gestorData: GestorData.objectBox,
      );
      await init_dynamic.InitConfig().init(
        lstColeccionesExtrasAuth: [],
        coleccionAuth: coleccionAuth,
        clientId: Env.clientId,
        clientSecret: Env.clientSecret,
        redirectUri: RedirectUri.loginPost,
        coleccionFuncionesBackend: coleccionFuncionesBackend,
        origenColeccion: origenColeccion,
        soloColeccionesOrigen: soloColeccionesOrigen,
        endpointApi: Env.endpointApi,
        endpointAuth: Env.endpointAuth,
        endpointSocket: Env.endpointSocket,
      );
      theme.initTheme();
      await ShpUi().initPrefs();
      await authApiRest.init(
        endpointApi: Env.endpointApi,
        endpointAuth: Env.endpointAuth,
        endpointSocket: Env.endpointSocket,
      );
      utilsDataApiRest = UtilsDataApiRest(apiRest: authApiRest.apiRest!);
      const kAppVersion = String.fromEnvironment(
        'APP_VERSION',
        defaultValue: '1.7.50',
      );
      _versionApp = kAppVersion;
      if (_versionApp.contains('+')) {
        _versionApp = _versionApp.split('+').first;
      }
      inizializado = true;
    } catch (e, stackTrace) {
      await Sentry.captureException(e, stackTrace: stackTrace);
      CloudDb.logDebug('Error en initConfig: $e');
    }
    return true;
  }
  List blocInicio() => [
    BlocProvider(create: (context) => MenuBloc(shp: ShpUi())),
    BlocProvider(create: (context) => NotificacionesBloc()),
    BlocProvider(create: (context) => TextfieldBusquedaBloc()),
    BlocProvider(create: (context) => InfoUiAppBloc()),
    BlocProvider(
      create: (context) => WSocketBloc(
        wsocketDataProvider: FlutterWSocketProvider(
          wSocketDataProvider: WSocketDataProvider(),
        ),
      ),
    ),
    BlocProvider(create: (context) => UbicacionBloc()),
    BlocProvider(
      create: (context) =>
          SelectorArchivoBloc(configApp: init_dynamic.InitConfig()),
    ),
    BlocProvider(
      create: (context) => WizardBloc(
        apiRest: apiRest,
        utilsDataApiRest: utilsDataApiRest!,
        evalProvider: EvalProvider(),
      ),
    ),
    BlocProvider(
      create: (context) => ConfigColumnaBloc(shpDynamicCrud: ShpDynamicCrud()),
    ),
    BlocProvider(
      create: (context) => CosechaHvBloc(
        apiRest: apiRest,
        utilsDataApiRest: UtilsDataApiRest(apiRest: apiRest),
      ),
    ),
    BlocProvider(
      create: (context) => SapecoSecadoCanchadoBloc(
        apiRest: apiRest,
        utilsDataApiRest: UtilsDataApiRest(apiRest: apiRest),
      ),
    ),
    BlocProvider(
      create: (context) => EstacionamientoYmcInicioBloc(
        apiRest: apiRest,
        utilsDataApiRest: UtilsDataApiRest(apiRest: apiRest),
      ),
    ),
    BlocProvider(
      create: (context) => EstacionamientoYmcFinBloc(
        apiRest: apiRest,
        utilsDataApiRest: UtilsDataApiRest(apiRest: apiRest),
      ),
    ),
    BlocProvider(
      create: (context) => MoliendaBloc(
        apiRest: apiRest,
        utilsDataApiRest: UtilsDataApiRest(apiRest: apiRest),
      ),
    ),
    BlocProvider(
      create: (context) => EnvasadoBloc(
        apiRest: apiRest,
        utilsDataApiRest: UtilsDataApiRest(apiRest: apiRest),
      ),
    ),
    BlocProvider(
      create: (context) => PerfilOperadorBloc(
        evalProvider: EvalProvider(),
        apiRest: apiRest,
        utilsDataApiRest: UtilsDataApiRest(apiRest: apiRest),
      ),
    ),
    BlocProvider(create: (context) => NavegacionBloc()),
    BlocProvider(
      create: (context) =>
          dynamic_crud.NavegacionBloc(utilsDataApiRest: utilsDataApiRest!),
    ),
    BlocProvider(
      create: (context) => RegistroBloc(
        apiRest: apiRest,
        configApp: this,
        utilsDataApiRest: utilsDataApiRest!,
      ),
    ),
    BlocProvider(
      create: (context) =>
          ConfigAppBloc(apiRest: apiRest, utilsDataApiRest: utilsDataApiRest!),
    ),
    BlocProvider(
      create: (context) => InventarioInicialBloc(
        apiRest: apiRest,
        utilsDataApiRest: utilsDataApiRest!,
      ),
    ),
    BlocProvider(create: (context) => ReconocimientoBloc(apiRest: apiRest)),
    BlocProvider(
      create: (context) =>
          VisualizadorBloc(configApp: init_dynamic.InitConfig()),
    ),
    BlocProvider(
      create: (context) => SocketBloc(
        apiRest: apiRest,
        shpDynamicCrud: ShpDynamicCrud(),
        socketDataProvider: FlutterSocketProvider(
          socketDataProvider: SocketDataProvider(),
        ),
        endpointSocket: Env.endpointSocket,
        utilsDataApiRest: utilsDataApiRest!,
        uuid: Uuid(),
      ),
    ),
    BlocProvider(
      create: (context) =>
          PesajeHvBloc(apiRest: apiRest, utilsDataApiRest: utilsDataApiRest!),
    ),
    BlocProvider(
      create: (context) => PesajeBasculaBloc(
        apiRest: apiRest,
        utilsDataApiRest: utilsDataApiRest!,
      ),
    ),
    BlocProvider(
      create: (context) => PresentacionDDJJBloc(
        apiRest: authApiRest.apiRest!,
        utilsDataApiRest: UtilsDataApiRest(apiRest: authApiRest.apiRest!),
      ),
    ),
    BlocProvider(
      create: (context) => CertificadoTipoABloc(
        apiRest: authApiRest.apiRest!,
        utilsDataApiRest: UtilsDataApiRest(apiRest: authApiRest.apiRest!),
      ),
    ),
    BlocProvider(
      create: (context) => ProduccionPrimariaBloc(
        apiRest: authApiRest.apiRest!,
        utilsDataApiRest: UtilsDataApiRest(apiRest: authApiRest.apiRest!),
      ),
    ),
    BlocProvider(
      create: (context) => MisDocumentosBloc(
        apiRest: authApiRest.apiRest!,
        utilsDataApiRest: UtilsDataApiRest(apiRest: authApiRest.apiRest!),
      ),
    ),
    BlocProvider(
      create: (context) => TransferenciaAdministradorBloc(
        apiRest: apiRest,
        utilsDataApiRest: UtilsDataApiRest(apiRest: apiRest),
      ),
    ),
    BlocProvider(create: (context) => TrazabilidadBloc(apiRest: apiRest)),
    BlocProvider(
      create: (context) => MisTransaccionesBloc(
        apiRest: apiRest,
        utilsDataApiRest: UtilsDataApiRest(apiRest: apiRest),
      ),
    ),
    BlocProvider(
      create: (context) => LiquidacionBloc(
        apiRest: apiRest,
        utilsDataApiRest: utilsDataApiRest!,
      ),
    ),
    BlocProvider(
      create: (context) => MisAuditoriasBloc(
        apiRest: apiRest,
        utilsDataApiRest: utilsDataApiRest!,
      ),
    ),
    BlocProvider(
      create: (context) => PartidaInmobiliariaBloc(
        apiRest: apiRest,
        utilsDataApiRest: utilsDataApiRest!,
      ),
    ),
    BlocProvider(
      create: (context) => PlantaProcesamientoBloc(
        apiRest: apiRest,
        utilsDataApiRest: utilsDataApiRest!,
      ),
    ),
    BlocProvider(
      create: (context) =>
          DepositoBloc(apiRest: apiRest, utilsDataApiRest: utilsDataApiRest!),
    ),
  ];
  ApiRest get apiRest => authApiRest.apiRest!;
  ThemeCDM get themeData => theme;
  String get idColeccionAuth =>
      authApiRest.apiRest!.cloudDb.dataShpProvider.idColeccionAuth;
}
