part of 'mis_auditorias_bloc.dart';
extension on MisAuditoriasBloc {
  Future<List<Map<String, dynamic>>> buscarRegistrosHistorialAuditoria(
      {required String idUsuario}) async {
    String coleccion = state.coleccion;
    Map<String, dynamic> params = {};
    params['consulta'] = json.encode({
      "\$and": [
        {"data.idUsuario": idUsuario},
      ]
    });
    final String concatenar = jsonEncode([
      {
        "from": "usuarioAdministracion",
        "localField": "data.responsable",
        "foreignField": "_id",
        "as": "responsable_dynamicValue",
        "project": {
          "responsable": {
            "\$concat": ["\$data.apellido", " ", "\$data.nombre"]
          }
        }
      },
      {
        "from": "usuario",
        "localField": "data.idRegistro",
        "foreignField": "_id",
        "as": "usuario_dynamicValue",
        "project": {"usuario": "\$data.denominacion"}
      },
      {
        "from": "partidaInmobiliaria",
        "localField": "data.idRegistro",
        "foreignField": "_id",
        "as": "partidaInmobiliaria_dynamicValue",
        "project": {"partidaInmobiliaria": "\$data.descripcion"}
      },
      {
        "from": "plantaProcesamiento",
        "localField": "data.idRegistro",
        "foreignField": "_id",
        "as": "plantaProcesamiento_dynamicValue",
        "project": {"plantaProcesamiento": "\$data.descripcion"}
      },
      {
        "from": "deposito",
        "localField": "data.idRegistro",
        "foreignField": "_id",
        "as": "deposito_dynamicValue",
        "project": {"deposito": "\$data.descripcion"}
      }
    ]);
    Map<String, dynamic>? project = {
      "creadoEl": "\$creadoEl",
      "estado": "\$estado",
      "idAuth": "\$idAuth",
      "coleccionAuth": "\$coleccionAuth",
      "data.coleccionAuditoria": "\$data.coleccionAuditoria",
      "data.idRegistro": "\$data.idRegistro",
      "data.motivo": "\$data.motivo",
      "data.observaciones": "\$data.observaciones",
      "data.fecha": "\$data.fecha",
      "data.estadoAuditoria": "\$data.estadoAuditoria",
      "data.responsable": "\$data.responsable",
      "data.idUsuario": "\$data.idUsuario",
      "data.usuario_dynamicValue": "\$usuario_dynamicValue.usuario",
      "data.responsable_dynamicValue": "\$responsable_dynamicValue.responsable",
      "data.partidaInmobiliaria_dynamicValue":
          "\$partidaInmobiliaria_dynamicValue.partidaInmobiliaria",
      "data.plantaProcesamiento_dynamicValue":
          "\$plantaProcesamiento_dynamicValue.plantaProcesamiento",
      "data.deposito_dynamicValue": "\$deposito_dynamicValue.deposito",
    };
    final lstData = await utilsDataApiRest.obtenerData(
      consulta: params['consulta'],
      limit: '20',
      ordenar: jsonEncode({
        'creadoEl': -1,
      }),
      concatenar: concatenar,
      project: project,
      skip: '0',
      argsLocalBD: [],
      coleccion: coleccion,
    );
    final lstDataFormateada =
        normalizeDynamicValues(lstData[EnvironmentApiRest.data] ?? {});
    return lstDataFormateada;
  }
  List<Map<String, dynamic>> normalizeDynamicValues(
    List<Map<String, dynamic>> data,
  ) =>
      data.map((m) => _normalizeMap(m)).toList();
  Map<String, dynamic> _normalizeMap(Map<String, dynamic> source) {
    final Map<String, dynamic> result = {};
    source.forEach((key, value) {
      if (key.toLowerCase().endsWith('dynamicvalue') &&
          value is List &&
          value.isNotEmpty) {
        result[key] = value.first;
      } else if (value is Map) {
        result[key] = _normalizeMap(Map<String, dynamic>.from(value));
      } else if (value is List) {
        result[key] = value
            .map((e) =>
                e is Map ? _normalizeMap(Map<String, dynamic>.from(e)) : e)
            .toList();
      } else {
        result[key] = value;
      }
    });
    return result;
  }
  Future<Map<String, dynamic>> buscarRegistroAuditoria(
      {required String idUsuario, required String idRegistro}) async {
    final esquema = await apiRest.obtieneEsquema(
      valor: Environment.coleccionHistorialAuditoria,
    );
    Map<String, dynamic> params = {};
    params['consulta'] = json.encode({
      "\$and": [
        {
          "data.idUsuario": idUsuario,
        },
        {"data.idRegistro": idRegistro}
      ]
    });
    final (:rtaConsultaApi, :lstData) = await utilsDataApiRest.obtenerDataBloc(
      esquema: esquema,
      params: params,
      limit: 20,
      ordenar: jsonEncode({
        'creadoEl': -1,
      }),
      skipActual: 0,
      argsLocalBD: [],
      coleccion: Environment.coleccionHistorialAuditoria,
    );
    final lstDataFormateada = utilsDataApiRest.formateaRespuesta(
      lstData,
      esquema,
    );
    if (lstDataFormateada.isEmpty) {
      return {};
    }
    Map<String, dynamic> data = {...lstDataFormateada.first};
    EstadoRegistro estado = EstadoRegistro.fromString(
        FlutterUtilsProvider.determinaValorCampo(
                [EnvironmentApiRest.data, 'estadoAuditoria'], data) ??
            '');
    switch (estado) {
      case EstadoRegistro.suspendido:
        return data;
      case EstadoRegistro.preAprobado:
      case EstadoRegistro.aRevision:
      case EstadoRegistro.activo:
      case EstadoRegistro.bloqueado:
      case EstadoRegistro.enRevision:
      case EstadoRegistro.waiting:
      case EstadoRegistro.procesandoFinalizado:
      case EstadoRegistro.ninguno:
        return {};
    }
  }
  Future<Map<String, dynamic>> buscarUltimoRegistroAuditoria(
      {required String idUsuario, required String idRegistro}) async {
    final esquema = await apiRest.obtieneEsquema(
      valor: Environment.coleccionHistorialAuditoria,
    );
    Map<String, dynamic> params = {};
    params['consulta'] = json.encode({
      "\$and": [
        {
          "data.idUsuario": idUsuario,
        },
        {"data.idRegistro": idRegistro}
      ]
    });
    final (:rtaConsultaApi, :lstData) = await utilsDataApiRest.obtenerDataBloc(
      esquema: esquema,
      params: params,
      limit: 20,
      ordenar: jsonEncode({
        'creadoEl': -1,
      }),
      skipActual: 0,
      argsLocalBD: [],
      coleccion: Environment.coleccionHistorialAuditoria,
    );
    final lstDataFormateada = utilsDataApiRest.formateaRespuesta(
      lstData,
      esquema,
    );
    if (lstDataFormateada.isEmpty) {
      return {};
    }
    Map<String, dynamic> data = {...lstDataFormateada.first};
    return data;
  }
  Future<Map<String, dynamic>> getObtenerUsuariosAuditoria(
      {required String idHistorialAuditoria,
      required String respuestaUsuario}) async {
    final resp = await apiRest.cloudDb.rutaGenerica(
      accion: 'POST',
      endPoint: '${apiRest.cloudDb.endpointApi}/api/respuestaAuditoria',
      body: jsonEncode({
        'idHistorialAuditoria': idHistorialAuditoria,
        'respuestaUsuario': respuestaUsuario,
      }),
      runIsolate: !kIsWeb,
      hashQuery: '',
      coleccion: '',
    );
    return resp;
  }
}
