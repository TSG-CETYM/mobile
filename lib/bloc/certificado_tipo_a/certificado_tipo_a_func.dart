part of 'certificado_tipo_a_bloc.dart';
extension CertificadoTipoAFunc on CertificadoTipoABloc {
  Future<Map<String, dynamic>> _generarCertificado(
      Map<String, dynamic> data) async {
    final resp = await apiRest.cloudDb.rutaGenerica(
      timeout: 45,
      accion: 'POST',
      headers: {
        'Content-Type': 'application/json',
      },
      endPoint: '${apiRest.cloudDb.endpointApi}/api/certificadoA',
      body: jsonEncode(data),
      runIsolate: !kIsWeb,
      hashQuery: '',
      coleccion: '',
    );
    return resp;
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
  Future<List<Map<String, dynamic>>>
      _obtenerActividadesVinculadasParaCertificar(
          Map<String, dynamic> esquemaDocumentoVigentes) async {
    List<String> lstIdProduccionPrimaria =
        await _lstIdProduccionPrimariaConCertificado(esquemaDocumentoVigentes);
    List<Map<String, dynamic>> lstDataActividadesVinculadas = [
      ...await _obtenerDataProduccionPrimaria(lstIdProduccionPrimaria)
    ];
    if (lstDataActividadesVinculadas.isEmpty) {
      return [];
    }
    final actividadesVinculadas = await _obtenerLstActividadesVinculadas(
        lstDataActividadesVinculadas: lstDataActividadesVinculadas);
    final dataProduccionPrimaria = await _dataActividades(
        actividadesVinculadas, lstDataActividadesVinculadas);
    return dataProduccionPrimaria;
  }
  Future<List<String>> _lstIdProduccionPrimariaConCertificado(
      Map<String, dynamic> esquemaDocumentoVigentes) async {
    List<String> lstIdProduccionPrimariaConCertificado = [];
    final (:rtaConsultaApi, :lstData) = await utilsDataApiRest.obtenerDataBloc(
      esquema: esquemaDocumentoVigentes,
      params: {
        'consulta': jsonEncode({
          'data.idUsuario': apiRest.cloudDb.dataShpProvider.idColeccionAuth,
          'data.tipoDocumento': TipoDocumentoGenerado.produccionPrimaria.valor,
          'data.coleccion': Environment.coleccionProduccionPrimaria
        })
      },
      limit: 999,
      skipActual: 0,
      argsLocalBD: [[], [], []],
      coleccion: Environment.coleccionDocumentosVigentes,
    );
    if (lstData.isNotEmpty) {
      for (final data in lstData) {
        String idProduccionPrimaria =
            _obtieneDataPorKey(data, 'idRegistroRelacion') ?? '';
        if (idProduccionPrimaria.isNotEmpty) {
          lstIdProduccionPrimariaConCertificado.add(idProduccionPrimaria);
        }
      }
    }
    return lstIdProduccionPrimariaConCertificado;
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
  Future<List<Map<String, dynamic>>> _obtenerDataProduccionPrimaria(
      List<String> lstIdProduccionPrimaria) async {
    if (lstIdProduccionPrimaria.isEmpty) {
      return [];
    }
    final fechaActual = DateTime.now().toUtc();
    final formateador = DateFormat("yyyy-MM-dd'T'HH:mm:ss.SSS'Z'");
    final fechaFormateada = formateador.format(fechaActual);
    final lstData = await _obtenerRegistros(
      consulta: {
        EnvironmentApiRest.estado: EstadoRegistro.activo.valor,
        '${EnvironmentApiRest.data}.idUsuario':
            apiRest.cloudDb.dataShpProvider.idColeccionAuth,
        "data.fechaVencimiento": {
          "\$gt": {"\$date": fechaFormateada}
        },
        '_id': {
          '\$in': lstIdProduccionPrimaria,
        },
      },
      coleccion: Environment.coleccionProduccionPrimaria,
    );
    return await _filtraActividadesVinculadas(lstData);
  }
  Future<List<Map<String, dynamic>>> _obtenerLstActividadesVinculadas(
      {required List<Map<String, dynamic>>
          lstDataActividadesVinculadas}) async {
    List<String> lstIdActividadesVinculadas = [];
    if (lstDataActividadesVinculadas.isEmpty) {
      throw 'No se encontraron actividades vinculadas';
    }
    for (final actividad in lstDataActividadesVinculadas) {
      final idActividadVinculadaATM = FlutterUtilsProvider.determinaValorCampo(
          ['idActividadVinculadaATM'], actividad);
      if (idActividadVinculadaATM != null &&
          idActividadVinculadaATM.isNotEmpty &&
          !lstDataActividadesVinculadas.contains(idActividadVinculadaATM)) {
        lstIdActividadesVinculadas.add(idActividadVinculadaATM);
      }
    }
    final lstData = await _obtenerRegistros(
      consulta: {
        EnvironmentApiRest.estado: EstadoRegistro.activo.valor,
        EnvironmentApiRest.idColeccion: {'\$in': lstIdActividadesVinculadas},
      },
      coleccion: Environment.coleccionActividadVinculadaATM,
    );
    return lstData;
  }
  Future<List<Map<String, dynamic>>> _obtenerRegistros(
      {required String coleccion,
      required Map<String, dynamic> consulta}) async {
    final rtaConsultaApi = await utilsDataApiRest.obtenerData(
      consulta: jsonEncode(consulta),
      limit: '999',
      skip: '0',
      argsLocalBD: [[], [], []],
      coleccion: coleccion,
    );
    if (rtaConsultaApi.containsKey(EnvironmentApiRest.dataNOk)) {
      throw rtaConsultaApi[EnvironmentApiRest.error];
    }
    final List<Map<String, dynamic>> lstData =
        (rtaConsultaApi[EnvironmentApiRest.data].length > 0)
            ? [...rtaConsultaApi[EnvironmentApiRest.data]]
            : [];
    return lstData;
  }
  Future<List<Map<String, dynamic>>> _filtraActividadesVinculadas(
    List<Map<String, dynamic>> lstProduccionPrimaria,
  ) async {
    List<Map<String, dynamic>> dataActividadesVinculadas = [];
    for (final productoPrimario in lstProduccionPrimaria) {
      final data = FlutterUtilsProvider.determinaValorCampo(
              [EnvironmentApiRest.data, 'actividadVinculada'],
              productoPrimario) ??
          [];
      final idProduccionPrimaria = FlutterUtilsProvider.determinaValorCampo(
          [EnvironmentApiRest.idServer], productoPrimario);
      String idPartida = FlutterUtilsProvider.determinaValorCampo(
              [EnvironmentApiRest.data, "idPartidaInmobiliaria"],
              productoPrimario) ??
          '';
      if (idPartida.isEmpty) {
        throw 'No se encontro la partida inmobiliaria';
      }
      final dataPartida = await _leeById(
        coleccion: Environment.coleccionPartidaInmobiliaria,
        id: idPartida,
        verificaEstado: true,
      );
      if (dataPartida.isNotEmpty) {
        String idLocalidad = FlutterUtilsProvider.determinaValorCampo(
                ["idLocalidad"], dataPartida) ??
            '';
        if (idLocalidad.isEmpty) {
          throw 'No se encontro la localidad de la partida inmobiliaria';
        }
        final dataLocalidad = await _leeById(
            coleccion: Environment.coleccionLocalidad, id: idLocalidad);
        String idDepartamento = FlutterUtilsProvider.determinaValorCampo(
                ["idDepartamento"], dataLocalidad) ??
            '';
        if (idDepartamento.isEmpty) {
          throw 'No se encontro el departamento de la partida inmobiliaria';
        }
        final dataDepartamento = await _leeById(
            coleccion: Environment.coleccionDepartamento, id: idDepartamento);
        String descripcionPartida = FlutterUtilsProvider.determinaValorCampo(
                ["descripcion"], dataPartida) ??
            '';
        String seccion = '${FlutterUtilsProvider.determinaValorCampo([
                  'seccion'
                ], dataPartida) ?? ''}';
        String lote = '${FlutterUtilsProvider.determinaValorCampo([
                  'lote'
                ], dataPartida) ?? ''}';
        if (data != null && data.isNotEmpty) {
          for (final actividad in data) {
            if (actividad is Map<String, dynamic>) {
              final idActividad = actividad['idActividadVinculadaATM'];
              dataActividadesVinculadas.add({
                'dataPartida': dataPartida,
                'dataActividad': actividad,
                'dataLocalidad': dataLocalidad,
                'dataDepartamento': dataDepartamento,
                'idProduccionPrimaria': idProduccionPrimaria,
                'idActividadVinculadaATM': idActividad,
                'descripcionPartida':
                    '$descripcionPartida (Seccion: $seccion, Lote: $lote)',
              });
            }
          }
        }
      }
    }
    return dataActividadesVinculadas;
  }
  Map<String, String> _cargarDataParaATM(
      {required Map<String, dynamic> dataPartida,
      required Map<String, dynamic> dataActividadVinculada,
      required String codigoActividadATM,
      required Map<String, dynamic> dataLocalidad,
      required Map<String, dynamic> dataDepartamento}) {
    return {
      "codActividad": codigoActividadATM,
      "codDepartamento":
          _obtieneData('codigoDepartamentoATM', dataDepartamento),
      "numPartida": _obtieneDataPartida('numeroPartida', dataPartida),
      "hectareas": _obtieneData("totalHectareas", dataActividadVinculada),
      "lote": _obtieneDataPartida('lote', dataPartida),
      "seccion": _obtieneDataPartida('seccion', dataPartida),
      "obsGeoref": _obtieneDataPartida('ubicacionGeo', dataPartida),
      "codMunicipio": _obtieneData('codigoLocalidadATM', dataLocalidad),
      "codPostal": _obtieneDataPartida('codigoPostal', dataPartida),
      "calle": _obtieneDataPartida('calle', dataPartida),
      "numero": _obtieneDataPartida('numero', dataPartida),
    };
  }
  String _obtieneDataPartida(String clave, Map<String, dynamic> partida) {
    String descripcion =
        FlutterUtilsProvider.determinaValorCampo(['descripcion'], partida) ??
            '';
    String clavePartida =
        '${FlutterUtilsProvider.determinaValorCampo([clave], partida) ?? ''}';
    if (clavePartida.isEmpty) {
      throw 'En la partida: "$descripcion"  falta establecer el valor para $clave';
    }
    return clavePartida;
  }
  String _obtieneData(String clave, Map<String, dynamic> data) {
    String clavePartida =
        '${FlutterUtilsProvider.determinaValorCampo([clave], data) ?? ''}';
    if (clavePartida.isEmpty) {
      throw 'No se pudo obtener el valor de $clave para generar los datos de ATM';
    }
    return clavePartida;
  }
  Future<Map<String, dynamic>> _dataPDF(
      {required List<Map<String, dynamic>> lstActividadesVinculadas}) async {
    final dataUsuario = await _dataUsuario();
    final (actividades, lstIdActividadesVinculadas, dataParaAtm) =
        await _formateaDataActividades(lstActividadesVinculadas, dataUsuario);
    return {
      'pdf': {
        ...dataUsuario,
        "actividades": [...actividades],
      },
      'atm': {...dataParaAtm},
      "certificadoA": [...lstIdActividadesVinculadas]
    };
  }
  Future<
          (
            List<Map<String, dynamic>> actividades,
            List<String> lstIdActividadesVinculadas,
            Map<String, dynamic> dataParaAtm
          )>
      _formateaDataActividades(
          List<Map<String, dynamic>> lstActividadesVinculadas,
          Map<String, dynamic> dataUsuario) async {
    List<String> lstIdActividadesVinculadas = [];
    List<Map<String, dynamic>> actividades = [];
    Map<String, dynamic> dataParaATM = {};
    dataParaATM['cuit'] =
        FlutterUtilsProvider.determinaValorCampo(['cuit'], dataUsuario);
    List<Map<String, dynamic>> lstActividadesParaAtm = [];
    for (final actividad in lstActividadesVinculadas) {
      final idActividadVinculadaATM = FlutterUtilsProvider.determinaValorCampo(
          ["idActividadVinculadaATM"], actividad);
      final nomenclador =
          FlutterUtilsProvider.determinaValorCampo(['nomenclador'], actividad);
      final codigo =
          FlutterUtilsProvider.determinaValorCampo(['codigo'], actividad);
      final actividadDesc =
          FlutterUtilsProvider.determinaValorCampo(['actividad'], actividad);
      final principal =
          FlutterUtilsProvider.determinaValorCampo(['principal'], actividad);
      final idProduccionPrimaria = FlutterUtilsProvider.determinaValorCampo(
          ['idProduccionPrimaria'], actividad);
      if (!lstIdActividadesVinculadas.contains(idActividadVinculadaATM)) {
        lstIdActividadesVinculadas.add(idActividadVinculadaATM);
      }
      lstActividadesParaAtm.add({
        ..._cargarDataParaATM(
            dataPartida: actividad['dataPartida'],
            dataActividadVinculada: actividad['dataActividad'],
            codigoActividadATM: codigo,
            dataLocalidad: actividad['dataLocalidad'],
            dataDepartamento: actividad['dataDepartamento'])
      });
      actividades.add({
        'nomenclador': nomenclador,
        'codigo': codigo,
        'actividad': actividadDesc,
        'principal': principal,
        'idProduccionPrimaria': idProduccionPrimaria,
        'idActividadVinculadaATM': idActividadVinculadaATM,
      });
    }
    dataParaATM['actividades'] = lstActividadesParaAtm;
    return (actividades, lstIdActividadesVinculadas, dataParaATM);
  }
  Future<Map<String, dynamic>> _dataUsuario() async {
    String idUsuario = apiRest.cloudDb.dataShpProvider.idColeccionAuth;
    final dataUsuario = await _leeById(
      coleccion: Environment.coleccionUsuario,
      id: idUsuario,
    );
    String razonSocial = '${dataUsuario['denominacion'] ?? ''}';
    String cuit = '${dataUsuario['cuit'] ?? ''}';
    String idLocalidad = FlutterUtilsProvider.determinaValorCampo(
            ["direccion", "idLocalidad"], dataUsuario) ??
        '';
    if (razonSocial.isEmpty) {
      throw 'No se encontró la Razón Social';
    }
    if (cuit.isEmpty) {
      throw 'No se encontró el cuit';
    }
    return {
      "razonSocial": razonSocial,
      "cuit": cuit,
      "idLocalidad": idLocalidad,
    };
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
      if (data.estado == EstadoRegistro.bloqueado.valor) return {};
    }
    try {
      jsonParametros = jsonDecode(data.data);
    } catch (e, stackTrace) {
      await Sentry.captureException(e, stackTrace: stackTrace);
      jsonParametros = <String, dynamic>{};
    }
    return jsonParametros;
  }
  Future<List<Map<String, dynamic>>> _dataActividades(
      List<Map<String, dynamic>> lstActividadesVinculadas,
      List<Map<String, dynamic>> lstDataActividadesVinculadas) async {
    List<Map<String, dynamic>> lstActividadATMFormateada = [];
    for (final actividad in lstDataActividadesVinculadas) {
      Map<String, dynamic> dataActividad = lstActividadesVinculadas.firstWhere(
          (e) =>
              e[EnvironmentApiRest.idServer] ==
              actividad["idActividadVinculadaATM"],
          orElse: () => {});
      if (dataActividad.isEmpty) continue;
      final idActividad = FlutterUtilsProvider.determinaValorCampo(
          [EnvironmentApiRest.data, 'idActividadAtm'], dataActividad);
      final idProduccionPrimaria = FlutterUtilsProvider.determinaValorCampo(
          ["idProduccionPrimaria"], actividad);
      final actividadPrincipal = FlutterUtilsProvider.determinaValorCampo(
              [EnvironmentApiRest.data, 'actividadPrincipal'], dataActividad) ??
          false;
      if (idActividad != null && idActividad.isNotEmpty) {
        final respActividad = await _obtenerActividaesATM(idActividad);
        if (respActividad.isEmpty) continue;
        lstActividadATMFormateada.add({
          ...actividad,
          ...respActividad,
          'principal': actividadPrincipal ? 'SI' : 'NO',
          'idActividadAtm': idActividad,
          EnvironmentApiRest.idServer: '$idProduccionPrimaria$idActividad',
        });
      }
    }
    return lstActividadATMFormateada;
  }
  Future<Map<String, dynamic>> _obtenerActividaesATM(
      String idActividadAtm) async {
    final actividad = await _leeById(
      coleccion: Environment.coleccionActividadATM,
      id: idActividadAtm,
    );
    String tipoActividad = FlutterUtilsProvider.determinaValorCampo(
            ['tipoActividad'], actividad) ??
        '';
    if (tipoActividad.isEmpty || tipoActividad == 'OTR') {
      return {};
    }
    return {
      'nomenclador': 'DGR_2018',
      'codigo':
          FlutterUtilsProvider.determinaValorCampo(['codigoAtm'], actividad),
      'actividad': FlutterUtilsProvider.determinaValorCampo(
          ['descripcionActividadAtm'], actividad),
    };
  }
}
