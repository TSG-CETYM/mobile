part of 'config_app_bloc.dart';
extension ConfigAppFunc on ConfigAppBloc {
  bool verificaVersion(Map<String, dynamic> dataResp) {
    final creadoElState = FlutterUtilsProvider.determinaValorCampo(
        [EnvironmentApiRest.creadoEl], state.data);
    final creadoElResp = FlutterUtilsProvider.determinaValorCampo(
        [EnvironmentApiRest.creadoEl], dataResp);
    final versionResp = FlutterUtilsProvider.determinaValorCampo(
        [EnvironmentApiRest.data, 'versionApp'], dataResp);
    return creadoElState != creadoElResp ||
        versionResp != initConfig.versionApp;
  }
  bool verificaNuevaNotificacion({
    required String idUltimaNotificacionConfigApp,
  }) {
    log('---------- >> idUltimaNotificacionConfigApp $idUltimaNotificacionConfigApp');
    log('---------- >> shp.idUltimaNotificacion ${shp.idUltimaNotificacion}');
    final String idUltimaNotificacionApp = shp.idUltimaNotificacion;
    bool nuevaNotificacion = idUltimaNotificacionConfigApp.isNotEmpty &&
        idUltimaNotificacionConfigApp != idUltimaNotificacionApp;
    if (nuevaNotificacion) {
      shp.idUltimaNotificacion = idUltimaNotificacionConfigApp;
    }
    return nuevaNotificacion;
  }
  Future<Map<String, dynamic>> _obtenerRegistroConfigApp() async {
     await apiRest.cloudDb
          .eliminaCacheInCacheShpProvider(Environment.coleccionConfigApp);
    final rtaConsultaApi = await utilsDataApiRest.obtenerData<ColeccionObjBox>(
        coleccion: Environment.coleccionConfigApp,
        consulta: jsonEncode(
            {EnvironmentApiRest.estado: EstadoRegistro.activo.valor}),
        argsLocalBD: [[], [], []],
        skip: '0',
        limit: '1');
    if (rtaConsultaApi.containsKey(EnvironmentApiRest.dataNOk)) {
      throw rtaConsultaApi[EnvironmentApiRest.error];
    }
    final List<Map<String, dynamic>> lstData =
        (rtaConsultaApi[EnvironmentApiRest.data].length > 0)
            ? [...rtaConsultaApi[EnvironmentApiRest.data]]
            : [];
    if (lstData.isNotEmpty) {
      return lstData.first;
    }
    return {};
  }
  Future<Map<String, dynamic>> _obtenerRegistroNotificacion(
      {required String idServer}) async {
    final rtaConsultaApi = {
        ...await utilsDataApiRest.leerRegistroData(
          value: idServer,
          key: TipoId.idServer.name,
          coleccion: Environment.coleccionNotificacion,
        )
      };
    return rtaConsultaApi;
  }
  String _urlActualizacionSegunPlataforma(Map<String, dynamic> dataApp) {
    if (!kIsWeb) {
      if (Platform.isAndroid) {
        return FlutterUtilsProvider.determinaValorCampo(
                [EnvironmentApiRest.data, 'urlAndroid'], dataApp) ??
            '';
      } else if (Platform.isIOS) {
        return FlutterUtilsProvider.determinaValorCampo(
                [EnvironmentApiRest.data, 'urlIos'], dataApp) ??
            '';
      }
    }
    return '';
  }
  void _cargarProcesosIndustriales(Map<String, dynamic> data) {
    final dataProcesos = FlutterUtilsProvider.determinaValorCampo(
            [EnvironmentApiRest.data, 'porcentajeTolerancia'], data) ??
        [];
    Map<ProcesosIndustriales, List<double>> procesosIndustriales = {};
    if (dataProcesos is List) {
      for (final item in dataProcesos) {
        String estado = FlutterUtilsProvider.determinaValorCampo(
                [EnvironmentApiRest.estado], item) ??
            '';
        if (estado != EstadoRegistro.activo.valor) continue;
        String procesoIndustrial = FlutterUtilsProvider.determinaValorCampo(
                ['procesoIndustrial'], item) ??
            '';
        ProcesosIndustriales proceso =
            ProcesosIndustriales.fromString(procesoIndustrial);
        double porcentajeDesde = double.tryParse(
                '${FlutterUtilsProvider.determinaValorCampo([
                          'porcentajeDesde'
                        ], item) ?? 0.0}') ??
            0.0;
        double porcentajeHasta = double.tryParse(
                '${FlutterUtilsProvider.determinaValorCampo([
                          'porcentajeHasta'
                        ], item) ?? 0.0}') ??
            0.0;
        procesosIndustriales[proceso] = [porcentajeDesde, porcentajeHasta];
      }
    }
    initConfig
        .setPorcentajesToleranciaPorProcesoIndustrial(procesosIndustriales);
  }
  void _estableceFechaExpiracionHV(Map<String, dynamic> dataApp) {
    String horasExpiracionHV = FlutterUtilsProvider.determinaValorCampo(
            [EnvironmentApiRest.data, 'horasExpiracionHV'], dataApp) ??
        '';
    initConfig.setHorasExpiracionHV(int.tryParse(horasExpiracionHV) ?? 72);
  }
  int _tiempoActualizacion(Map<String, dynamic> dataApp) {
    String tiempoData = '${FlutterUtilsProvider.determinaValorCampo([
              EnvironmentApiRest.data,
              'intervaloSincronizacion'
            ], dataApp) ?? ConfigAppBloc.tiempoDefecto}';
    return int.tryParse(tiempoData) ?? ConfigAppBloc.tiempoDefecto;
  }
}
