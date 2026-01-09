part of 'presentacion_ddjj_bloc.dart';
extension PresentacionDdjjFunc on PresentacionDDJJBloc {
  Future<Map<String, dynamic>> _generarCertificado(
      Map<String, dynamic> data) async {
    final resp = await apiRest.cloudDb.rutaGenerica(
      accion: 'POST',
      headers: {
        'Content-Type': 'application/json',
      },
      endPoint: '${apiRest.cloudDb.endpointApi}/api/TODO/',
      body: jsonEncode(data),
      runIsolate: !kIsWeb,
      hashQuery: '',
      coleccion: '',
    );
    if (!resp.containsKey(EnvironmentApiRest.dataOk)) {
      throw 'Error al procesar la Liquidacion: ${resp[EnvironmentApiRest.error]}';
    }
    return resp;
  }
  dynamic _obtieneDataPorKey(
    Map<String, dynamic> data,
    String clave,
  ) {
    return FlutterUtilsProvider.determinaValorCampo(
      FlutterUtilsProvider.descomponerKey(clave),
      data[EnvironmentApiRest.data],
    );
  }
  Future<void> loadPdf(String url) async {
    try {
      final bytes = await _loadFile(url);
      if (bytes == null) {
        throw 'Error al cargar el PDF';
      }
      final tempDir = await getTemporaryDirectory();
      final filePath = '${tempDir.path}/documento.pdf';
      final file = File(filePath);
      await file.writeAsBytes(bytes, flush: true);
      await SharePlus.instance.share(
          ShareParams(text: 'Te comparto este PDF', files: [XFile(filePath)]));
    } catch (e, stackTrace) {
      await Sentry.captureException(e, stackTrace: stackTrace);
      CloudDb.logDebug("Error al compartir el PDF: $e");
    }
  }
  Future<Uint8List?> _loadFile(String url) async {
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      return response.bodyBytes;
    } else {
      throw "Error al descargar el PDF: ${response.statusCode} - ${response.body}";
    }
  }
  Future<String> _verificaSiPoseeArchivo(String idServerDDJJ) async {
    String urlPdf = '';
    final (:rtaConsultaApi, :lstData) = await utilsDataApiRest.obtenerDataBloc(
      esquema: state.esquemaDocumentoUsuario,
      params: {
        'consulta': jsonEncode({
          'data.${Environment.misDocumentosKeyIdServer}': idServerDDJJ,
          'data.${Environment.misDocumentosKeyColeccion}':
              Environment.coleccionDdjjProductorPrimario,
        })
      },
      limit: 1,
      skipActual: 0,
      argsLocalBD: [[], [], []],
      coleccion: Environment.coleccionDocumentosUsuario,
    );
    if (lstData.isNotEmpty) {
      final data = lstData.first;
      Map<String, dynamic> urlAdjunto =
          _obtieneDataPorKey(data, Environment.misDocumentosKeyUrlAdjuto);
      urlPdf = urlAdjunto.values.first;
    }
    return urlPdf;
  }
  Future<Map<String, dynamic>> _dataPDF(
      {required String idDdjjProductorPrimario}) async {
    final dataUsuario = await _dataUsuario();
    final respEstimacionAnual = await _leeById(
      coleccion: Environment.coleccionDdjjProductorPrimario,
      id: idDdjjProductorPrimario,
    );
    return {
      ...dataUsuario,
      ...await _dataCabecera(respEstimacionAnual),
      "actividades": [...await _dataActividades(respEstimacionAnual)],
    };
  }
  Future<Map<String, dynamic>> _dataCabecera(
      Map<String, dynamic> dataEstimacionAnual) async {
    String ano = '${FlutterUtilsProvider.determinaValorCampo([
          'anoDDJJ'
        ], dataEstimacionAnual)}';
    String numeroRENSPA = '${FlutterUtilsProvider.determinaValorCampo([
          'numeroRENSPA'
        ], dataEstimacionAnual)}';
    String accesoInternet = '${FlutterUtilsProvider.determinaValorCampo([
          'accesoInternet'
        ], dataEstimacionAnual)}';
    String idAccesoAgua = '${FlutterUtilsProvider.determinaValorCampo([
          'idAccesoAgua'
        ], dataEstimacionAnual)}';
    if (accesoInternet == 'true') {
      accesoInternet = 'SI';
    } else {
      accesoInternet = 'NO';
    }
    final accesoAgua = await _leeById(
      coleccion: Environment.coleccionAccesoAgua,
      id: idAccesoAgua,
    );
    String descripcionAccesoAgua = '${FlutterUtilsProvider.determinaValorCampo([
          'descripcion'
        ], accesoAgua)}';
    return {
      "ano": ano,
      "numeroRENSPA": numeroRENSPA,
      "accesoInternet": accesoInternet,
      "accesoAgua": descripcionAccesoAgua,
    };
  }
  Future<List<Map<String, dynamic>>> _dataActividades(
      Map<String, dynamic> dataEstimacionAnual) async {
    List<Map<String, dynamic>> actividades = [];
    return actividades;
  }
  Future<Map<String, dynamic>> _leeById({
    required String coleccion,
    required String id,
    bool verificaEstado =
        false,
  }) async {
    Map<String, dynamic> jsonParametros = <String, dynamic>{};
    final response = await apiRest.leeById<ColeccionObjBox>(
        coleccion: coleccion,
        consulta: '{"${EnvironmentApiRest.idColeccion}" : "$id"}',
        argsLocalBD: [],
        modeToWork: ModeToWork.online,
        modelo: ColeccionObjBox());
    final data = (response[EnvironmentApiRest.data] ?? ColeccionObjBox())
        as ColeccionObjBox;
    if (data.idServer.isEmpty) {
      throw 'No se encontró el registro';
    }
    if (verificaEstado) {
      if (data.estado == EstadoRegistro.bloqueado.valor) {
        throw 'La partida inmobiliaria se encuentra bloqueada';
      } else if (data.estado != EstadoRegistro.activo.valor) {
        throw 'La partida inmobiliaria aun no fue validada por el Ministerio del Agro y la Producción';
      }
    }
    try {
      jsonParametros = jsonDecode(data.data);
    } catch (e, stackTrace) {
      await Sentry.captureException(e, stackTrace: stackTrace);
      jsonParametros = <String, dynamic>{};
    }
    return jsonParametros;
  }
  Future<Map<String, dynamic>> _dataUsuario() async {
    String idUsuario = apiRest.cloudDb.dataShpProvider.idColeccionAuth;
    final dataUsuario = await _leeById(
      coleccion: Environment.coleccionUsuario,
      id: idUsuario,
    );
    String razonSocial = '${dataUsuario['denominacion'] ?? ''}';
    String cuit = '${dataUsuario['cuit'] ?? ''}';
    String dni = '${dataUsuario['nroDocumento'] ?? ''}';
    dni = Environment.formateaDocumento(dni);
    cuit = Environment.formateaCuit(cuit);
    if (razonSocial.isEmpty) {
      throw 'No se encontró la razon social';
    }
    if (cuit.isEmpty) {
      throw 'No se encontró el cuit';
    }
    if (dni.isEmpty) {
      throw 'No se encontró el dni';
    }
    return {
      "razonSocial": razonSocial,
      "dni": dni,
      "cuit": cuit,
    };
  }
}
