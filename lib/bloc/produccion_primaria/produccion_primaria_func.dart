part of 'produccion_primaria_bloc.dart';
extension PresentacionCertificadoProduccionPrimariaFunc
    on ProduccionPrimariaBloc {
  Future<Map<String, dynamic>> _generarCertificado(
    Map<String, dynamic> data,
  ) async {
    final resp = await apiRest.cloudDb.rutaGenerica(
      accion: 'POST',
      headers: {'Content-Type': 'application/json'},
      endPoint:
          '${apiRest.cloudDb.endpointApi}/api/certificadoProduccionPrimaria',
      body: jsonEncode(data),
      runIsolate: !kIsWeb,
      hashQuery: '',
      coleccion: '',
    );
    if (!resp.containsKey(EnvironmentApiRest.dataOk)) {
      throw 'Error: ${resp[EnvironmentApiRest.error]}';
    }
    return resp;
  }
  dynamic _obtieneDataPorKey(Map<String, dynamic> data, String clave) {
    return FlutterUtilsProvider.determinaValorCampo(
      FlutterUtilsProvider.descomponerKey(clave),
      data[EnvironmentApiRest.data],
    );
  }
  Future<(String, String)> _verificaSiPoseeArchivo(
    String idServerProduccionPrimaria,
  ) async {
    String urlPdf = '';
    String nombreArchivo = '';
    final (:rtaConsultaApi, :lstData) = await utilsDataApiRest.obtenerDataBloc(
      esquema: state.esquemaDocumentosVigentes,
      params: {
        'consulta': jsonEncode({
          'data.idUsuario': apiRest.cloudDb.dataShpProvider.idColeccionAuth,
          'data.tipoDocumento': TipoDocumentoGenerado.produccionPrimaria.valor,
          'data.idRegistroRelacion': idServerProduccionPrimaria,
        }),
      },
      limit: 1,
      skipActual: 0,
      argsLocalBD: [[], [], []],
      coleccion: Environment.coleccionDocumentosVigentes,
    );
    if (lstData.isNotEmpty) {
      final data = lstData.first;
      Map<String, dynamic> urlAdjunto = _obtieneDataPorKey(data, 'url');
      urlPdf = urlAdjunto.values.first;
      nombreArchivo = urlAdjunto.keys.first;
    }
    return (urlPdf, nombreArchivo);
  }
  Future<List<String>> _obtenerListaProduccionesPrimarias() async {
    final resp = await apiRest.cloudDb.rutaGenerica(
      accion: 'POST',
      endPoint: '${apiRest.cloudDb.endpointApi}/api/agrupacionDinamica',
      body: jsonEncode({
        "coleccion": Environment.coleccionProduccionPrimaria,
        "pasos": [
          {
            "filtra": {
              "and": [
                {
                  "campo": "data.idUsuario",
                  "operador": "eq",
                  "valor": apiRest.cloudDb.dataShpProvider.idColeccionAuth,
                },
                {
                  "campo": "estado",
                  "operador": "in",
                  "valor": [
                    ...EstadoRegistro.values
                        .where(
                          (e) =>
                              e != EstadoRegistro.bloqueado &&
                              e != EstadoRegistro.ninguno &&
                              e != EstadoRegistro.procesandoFinalizado,
                        )
                        .map((e) => e.valor),
                  ],
                },
              ],
            },
          },
          {
            "ordena": {"campo": "creadoEl", "direccion": "desc"},
          },
          {
            "agrupa": {
              "por": ["data.idUsuario", "data.idPartidaInmobiliaria"],
              "operaciones": {"max": "_id"},
            },
          },
          {
            "proyecta": {
              "alias": {
                "idUsuario": "\$_id.data_idUsuario",
                "idPartidaInmobiliaria": "\$_id.data_idPartidaInmobiliaria",
                "idProduccionPrimaria_ultimo": "\$max",
              },
              "excluye": ["_id"],
            },
          },
        ],
      }),
      runIsolate: !kIsWeb,
      hashQuery: '',
      coleccion: '',
    );
    if (resp.containsKey('data') &&
        resp['data'] is List &&
        resp['data'].isNotEmpty) {
      List<String> lstIdPartida = [];
      for (final item in resp['data']) {
        if (item is Map<String, dynamic> &&
            item["idProduccionPrimaria_ultimo"] != null) {
          lstIdPartida.add('${item["idProduccionPrimaria_ultimo"]}');
        }
      }
      return lstIdPartida;
    }
    return [];
  }
  Future<Map<String, dynamic>> _dataPDF({
    required Map<String, dynamic> dataPartida,
    required Map<String, dynamic> datProduccionPrimaria,
  }) async {
    final dataUsuario = await _dataUsuario();
    final dataProduccionPrimaria = await _dataProduccionPrimaria(
      datProduccionPrimaria: datProduccionPrimaria,
      dataPartida: dataPartida,
    );
    return {
      ...dataUsuario,
      "actividades": [...dataProduccionPrimaria],
    };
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
      throw 'No se encontró la Razón Social';
    }
    if (cuit.isEmpty) {
      throw 'No se encontró el cuit';
    }
    if (dni.isEmpty) {
      throw 'No se encontró el DNI';
    }
    return {"razonSocial": razonSocial, "dni": dni, "cuit": cuit};
  }
  Future<List<Map<String, dynamic>>> _dataProduccionPrimaria({
    required Map<String, dynamic> dataPartida,
    required Map<String, dynamic> datProduccionPrimaria,
  }) async {
    List<Map<String, dynamic>> dataProduccionPrimaria = [];
    if (datProduccionPrimaria.isEmpty ||
        !datProduccionPrimaria.containsKey('actividadVinculada') ||
        datProduccionPrimaria['actividadVinculada'].isEmpty) {
      throw 'No se encontró la actividad vinculada';
    }
    if (!datProduccionPrimaria.containsKey('idPartidaInmobiliaria') ||
        datProduccionPrimaria['idPartidaInmobiliaria'].trim().isEmpty) {
      throw 'No se encontró la partida inmobiliaria';
    }
    if (!dataPartida.containsKey('idLocalidad') ||
        dataPartida['idLocalidad'].trim().isEmpty) {
      throw 'No se encontró la localidad';
    }
    final dataLocaliadad = await _leeById(
      coleccion: Environment.coleccionLocalidad,
      id: dataPartida['idLocalidad'],
    );
    List<Map<String, dynamic>> actividades = [
      ...datProduccionPrimaria['actividadVinculada'],
    ];
    for (final actividad in actividades) {
      dataProduccionPrimaria.add(
        await _formateaDataActividad(
          dataActividadPP: actividad,
          dataPartida: {...dataPartida},
          dataLocalidad: dataLocaliadad,
        ),
      );
    }
    _validaTotalPartidaConActividades(
      dataPartida: dataPartida,
      lstDataProduccionPrimaria: dataProduccionPrimaria,
    );
    return dataProduccionPrimaria;
  }
  void _validaTotalPartidaConActividades({
    required Map<String, dynamic> dataPartida,
    required List<Map<String, dynamic>> lstDataProduccionPrimaria,
  }) {
    double totalHectareasPartida =
        double.tryParse(
          '${FlutterUtilsProvider.determinaValorCampo(["totalHectareas"], dataPartida) ?? 0.0}',
        ) ??
        0.0;
    if (totalHectareasPartida == 0.0) {
      throw 'No se encontró el total de hectareas de la partida';
    }
    double totalHectareasActividades = 0.0;
    for (final actividad in lstDataProduccionPrimaria) {
      double hectareas =
          double.tryParse(
            '${FlutterUtilsProvider.determinaValorCampo(["hectareas"], actividad) ?? 0.0}',
          ) ??
          0.0;
      totalHectareasActividades += hectareas;
    }
    if (totalHectareasActividades == 0.0) {
      throw 'No se encontró el total de hectareas de las actividades';
    }
  }
  Future<Map<String, dynamic>> _formateaDataActividad({
    required Map<String, dynamic> dataActividadPP,
    required Map<String, dynamic> dataPartida,
    required Map<String, dynamic> dataLocalidad,
  }) async {
    Map<String, dynamic> dataActividad = {};
    String idActividadVinculada =
        '${dataActividadPP['idActividadVinculadaATM'] ?? ''}';
    String municipio = '${dataLocalidad['descripcionLocalidad'] ?? ''}';
    String seccion = '${dataPartida['seccion'] ?? ''}';
    String numeroPartida = '${dataPartida['numeroPartida'] ?? ''}';
    String lote = '${dataPartida['lote'] ?? ''}';
    String totalHectareas = '${dataActividadPP['totalHectareas'] ?? ''}';
    if (idActividadVinculada.isEmpty) {
      throw 'No se encontró la actividad vinculada';
    }
    if (totalHectareas.isEmpty) {
      throw 'No se encontró el total de hectareas';
    }
    if (municipio.isEmpty) {
      throw 'No se encontró el municipio';
    }
    if (seccion.isEmpty) {
      throw 'No se encontró la sección';
    }
    if (numeroPartida.isEmpty) {
      throw 'No se encontró el número de partida';
    }
    if (lote.isEmpty) {
      throw 'No se encontró el lote';
    }
    String descripcionActividad = '';
    String actividad = '';
    final dataActividadVinculada = await _leeById(
      coleccion: Environment.coleccionActividadVinculadaATM,
      id: idActividadVinculada,
    );
    if (dataActividadVinculada.isEmpty) {
      throw 'No se encontró la actividad vinculada';
    }
    if (dataActividadVinculada["idActividadAtm"].isEmpty) {
      throw 'No se encontró la actividad ATM';
    }
    final dataAtm = await _leeById(
      coleccion: Environment.coleccionActividadATM,
      id: dataActividadVinculada['idActividadAtm'],
    );
    descripcionActividad = '${dataAtm["descripcionActividadAtm"] ?? ''}';
    actividad = '${dataAtm['codigoAtm'] ?? ''}';
    if (actividad.isEmpty) {
      throw 'No se encontró la actividad ATM';
    }
    if (descripcionActividad.isEmpty) {
      throw 'No se encontró la descripción de la actividad ATM';
    }
    dataActividad = {
      "nomenclador": "DGR_2018",
      "actividad": actividad,
      "descripcion": descripcionActividad,
      "hectareas": totalHectareas,
      "municipio": municipio,
      "partida": numeroPartida,
      "lote": lote,
      "seccion": seccion,
    };
    return dataActividad;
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
      modelo: ColeccionObjBox(),
    );
    final data =
        (response[EnvironmentApiRest.data] ?? ColeccionObjBox())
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
}
