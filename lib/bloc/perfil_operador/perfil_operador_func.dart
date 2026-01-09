part of 'perfil_operador_bloc.dart';
extension PerfilOperadorFunc on PerfilOperadorBloc {
  static dynamic obtieneDataPorKey(
    Map<String, dynamic> data,
    String clave,
  ) {
    return FlutterUtilsProvider.determinaValorCampo(
      FlutterUtilsProvider.descomponerKey(clave),
      data,
    );
  }
  Future<ColeccionObjBox> _guardarColeccion(
      {required String coleccion,
      required Map<String, dynamic> data,
      String idFuncionBackend = ''}) async {
    ColeccionObjBox coleccionObjBox = ColeccionObjBox(
        coleccion: coleccion,
        idServer: data[EnvironmentApiRest.idServer],
        idMobile: data[EnvironmentApiRest.idMobile],
        data: jsonEncode(data[EnvironmentApiRest.data]),
        dataOriginal: data[EnvironmentApiRest.dataOriginal],
        estado: data[EnvironmentApiRest.estado],
        creadoEl: data[EnvironmentApiRest.creadoEl],
        idAuth: data[EnvironmentApiRest.idAuth],
        coleccionAuth: config.origenColeccion,
        eTransfer: data[EnvironmentApiRest.eTransfer]);
    final response = await apiRest.actualizar(
        data: coleccionObjBox,
        versionData: '1',
        idFuncionBackend: idFuncionBackend);
    if (!response.containsKey(EnvironmentApiRest.dataOk)) {
      throw response[EnvironmentApiRest.error];
    }
    coleccionObjBox = response[EnvironmentApiRest.data];
    return coleccionObjBox;
  }
  static List<String> lstActividadesProductivas(
      List<Map<String, dynamic>> lstActividadesATM) {
    List<String> lstActividadesProductivas = [];
    for (final actividad in lstActividadesATM) {
      String idActividad = actividad['idActividadAtm'] ?? '';
      if (idActividad.isNotEmpty &&
          !lstActividadesProductivas.contains(idActividad)) {
        lstActividadesProductivas.add(idActividad);
      }
    }
    return lstActividadesProductivas;
  }
  Future<List<Map<String, dynamic>>> _obtenerActividades() async {
    Map<String, dynamic> params = {
      'consulta': jsonEncode({
        '${EnvironmentApiRest.data}.idUsuario':
            apiRest.cloudDb.dataShpProvider.idColeccionAuth,
        EnvironmentApiRest.estado: EstadoRegistro.activo.valor
      })
    };
    final esquema = await apiRest.obtieneEsquema(
      valor: Environment.coleccionActividadVinculadaATM,
    );
    final (:rtaConsultaApi, :lstData) = await utilsDataApiRest.obtenerDataBloc(
      esquema: esquema,
      params: params,
      limit: 999,
      skipActual: 0,
      argsLocalBD: [[], [], []],
      coleccion: Environment.coleccionActividadVinculadaATM,
    );
    return lstData;
  }
  List<Map<String, dynamic>> _obtenerActividadesPorOrigen(
      {required List<Map<String, dynamic>> lstData,
      required PlataformaOrigen plataforma}) {
    List<Map<String, dynamic>> actividades = [];
    for (final actividad in lstData) {
      final origen = FlutterUtilsProvider.determinaValorCampo(
              [EnvironmentApiRest.data, "plataformaOrigen"], actividad) ??
          '';
      if (origen == plataforma.valor) {
        actividades.add({
          ...actividad[EnvironmentApiRest.data] ?? {},
          EnvironmentApiRest.estado: actividad[EnvironmentApiRest.estado] ?? ''
        });
      }
    }
    return actividades;
  }
  Map<String, dynamic> _armarDataNuevaActividad(Map<String, dynamic> data) {
    String idActividadAtm = FlutterUtilsProvider.determinaValorCampo(
            [EnvironmentApiRest.idServer], data) ??
        '';
    String plataforma = FlutterUtilsProvider.determinaValorCampo(
            [EnvironmentApiRest.data, 'modulo'], data) ??
        '';
    if (plataforma == "OTRO") {
      plataforma = 'ATM';
    }
    List<String> perfilUsuario = [
      ...FlutterUtilsProvider.determinaValorCampo(
              [EnvironmentApiRest.data, "perfilUsuario"], data) ??
          []
    ];
    bool actividadPrincipal = false;
    String idUsuario = apiRest.cloudDb.dataShpProvider.idColeccionAuth;
    List<Map<String, dynamic>> idActividadAtmDynamicValue = [
      {
        "descripcionActividadAtm": FlutterUtilsProvider.determinaValorCampo(
                [EnvironmentApiRest.data, "descripcionActividadAtm"], data) ??
            ''
      }
    ];
    return {
      'idActividadAtm': idActividadAtm,
      'plataformaOrigen': plataforma,
      'actividadPrincipal': actividadPrincipal,
      'idUsuario': idUsuario,
      'idActividadAtm_dynamicValue': idActividadAtmDynamicValue,
      'perfilUsuario': perfilUsuario,
    };
  }
  List<Map<String, dynamic>> _preparaRegistrosGuardar() {
    List<Map<String, dynamic>> lstRegistros = [];
    for (final item in state.actividadesVinculadaCETYM) {
      if (item[EnvironmentApiRest.estado] == null) {
        lstRegistros.add({
          'idUsuario': item['idUsuario'],
          'idActividadAtm': item['idActividadAtm'],
          'plataformaOrigen': item['plataformaOrigen'],
          'actividadPrincipal': item['actividadPrincipal'],
        });
      }
    }
    for (final item in state.dataActividadVinculadasATM) {
      if (item[EnvironmentApiRest.estado] == null) {
        lstRegistros.add({
          'idUsuario': item['idUsuario'],
          'idActividadAtm': item['idActividadAtm'],
          'plataformaOrigen': item['plataformaOrigen'],
          'actividadPrincipal': item['actividadPrincipal'],
        });
      }
    }
    return lstRegistros;
  }
  List<String> _preparaNuevasPerfilesUsuario(Map<String, dynamic> usuario) {
    List<String> lstRegistros = [];
    for (final item in state.actividadesVinculadaCETYM) {
      if (item[EnvironmentApiRest.estado] == null) {
        lstRegistros.addAll([...item['perfilUsuario'] ?? []]);
      }
    }
    for (final item in state.dataActividadVinculadasATM) {
      if (item[EnvironmentApiRest.estado] == null) {
        lstRegistros.addAll([...item['perfilUsuario'] ?? []]);
      }
    }
    lstRegistros = [
      ...FlutterUtilsProvider.determinaValorCampo(
              [EnvironmentApiRest.data, 'perfilUsuario'], usuario) ??
          [],
      ...lstRegistros
    ];
    lstRegistros = lstRegistros.toSet().toList();
    return lstRegistros;
  }
  Future<void> _guardarActividadesVinculadas(
      {required List<Map<String, dynamic>> lstRegistros,
      required List<String> nuevosPerfiles}) async {
    final resp = await apiRest.cloudDb.rutaGenerica(
        timeout: 45,
        accion: 'POST',
        endPoint:
            '${apiRest.cloudDb.endpointApi}/api/registraNuevasActividades',
        body: jsonEncode({
          "actividadVinculadaATM": lstRegistros,
          "nuevosPerfiles": nuevosPerfiles
        }),
        runIsolate: !kIsWeb,
        hashQuery: '',
        coleccion: '');
    if (!resp.containsKey(EnvironmentApiRest.dataOk)) {
      throw 'Error al guardar la información del usuario: ${resp[EnvironmentApiRest.error]}';
    }
  }
  Map<String, dynamic> _preparaParaGuardar(
      {required Map<String, dynamic> data,
      required String coleccion,
      required Map<String, dynamic> esquema}) {
    final decodedKeys =
        FlutterUtilsProvider.obtieneKeysJsonString(mapa: esquema);
    final dataJson = FlutterUtilsProvider.decodeMapJson(data);
    return {
      EnvironmentApiRest.coleccion: coleccion,
      EnvironmentApiRest.versionColeccion: "1",
      EnvironmentApiRest.data:
          FlutterUtilsProvider.encodeMapJson(dataJson, decodedKeys)
    };
  }
  void validaDataImagenes(Map<String, dynamic> data) {
    TipoPersona tipo = TipoPersona.fromString(
        FlutterUtilsProvider.determinaValorCampo(
                [EnvironmentApiRest.data, 'tipoPersona'], state.data) ??
            '');
    switch (tipo) {
      case TipoPersona.juridica:
        _validaKey(data, 'contratoSocial', 'El contrato social es requerido');
      case TipoPersona.fisica:
        _validaKey(data, 'dniFrente', 'Se requiere la imagen del dni frente');
        _validaKey(data, 'dniDorso', 'Se requiere la imagen del dni dorso');
        _validaKey(data, 'selfieCerca', 'Se requiere una selfie cerca');
        _validaKey(data, 'selfieLejos', 'Se requiere una selfie lejos');
        _validaKey(data, 'selfieConDni', 'Se requiere una selfie con dni');
      case TipoPersona.ninguno:
        throw 'Tipo de persona no valido';
    }
  }
  void _validaKey(Map<String, dynamic> data, String key, String msjError) {
    dynamic dniFrente = FlutterUtilsProvider.determinaValorCampo(
            [EnvironmentApiRest.data, key], data) ??
        '';
    if (dniFrente is String) {
      dniFrente = jsonDecode(dniFrente);
    }
    if (dniFrente.isEmpty) {
      throw msjError;
    }
  }
  Future<String> _subeImagen(
      {required String nombre, required Uint8List archivo}) async {
    UploadSession uploadSesion = apiRest.cloudDb.flutterHttpProvider
        .createUploadSession(
            file: archivo,
            token: apiRest.cloudDb.dataShpProvider.token,
            imagenNombre: '$nombre.png',
            urlStreaming:
                '${apiRest.cloudDb.endpointApi}${EnvironmentApiRest.rutaUploadFile}/streaming',
            urlPart:
                '${apiRest.cloudDb.endpointApi}${EnvironmentApiRest.rutaUploadFile}/');
    final idTransaccion = await uploadSesion.subirArchivo(runIsolate: true);
    return await uploadSesion.finalizarTransaccion(idTransaccion);
  }
  void actualiDataPorKey(Map<String, dynamic> data, String clave, dynamic valor,
      [Map<String, dynamic>? campoConDataAdicional]) {
    FlutterUtilsProvider.actualizarValorInData(
        FlutterUtilsProvider.descomponerKey(clave),
        data[EnvironmentApiRest.data],
        valor);
  }
  Future<void> getEliminaCuentaUsuario() async {
    final resp = await apiRest.cloudDb.rutaGenerica(
      accion: 'POST',
      endPoint: '${apiRest.cloudDb.endpointApi}/api/eliminaUsuario',
      body: jsonEncode({
        'id': apiRest.cloudDb.dataShpProvider.idColeccionAuth,
        'origen': 'APP',
      }),
      runIsolate: !kIsWeb,
      hashQuery: '',
      coleccion: '',
    );
    if (!resp.containsKey(EnvironmentApiRest.dataOk)) {
      throw 'Error al eliminar cuenta usuario: ${resp[EnvironmentApiRest.error]}';
    }
  }
}
