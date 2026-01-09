part of 'pesaje_bascula_bloc.dart';
extension on PesajeBasculaBloc {
  Future<Map<String, dynamic>> obtenerRegistrosPesajes({
    required Map<String, dynamic> esquema,
    required PaginadoModel paginado,
    required int skipActual,
    required Map<String, dynamic> filtro,
    required String estadoRegistro,
  }) async {
    final respuesta = await _obtenerRegistrosPesajes(
      filtroFechas: filtro,
      paginado: paginado,
      skipActual: skipActual,
      esquema: esquema,
      estadoRegistro: estadoRegistro,
    );
    return respuesta;
  }
  Future<Map<String, dynamic>> _obtenerRegistrosPesajes({
    required Map<String, dynamic> filtroFechas,
    required PaginadoModel paginado,
    required int skipActual,
    required Map<String, dynamic> esquema,
    required String estadoRegistro,
  }) async {
    final filtro = _construirFiltroFechasMongoDB(
        desde: filtroFechas[Environment.fechaDesde] ?? '',
        hasta: filtroFechas[Environment.fechaHasta] ?? '',
        claveFecha: Environment.fechaHoraPesaje);
    List<Map<String, dynamic>> condicionesAnd = [
      {EnvironmentApiRest.estado: estadoRegistro},
    ];
    if (filtro.isNotEmpty) {
      condicionesAnd.add(filtro);
    }
    final (:rtaConsultaApi, :lstData) = await utilsDataApiRest.obtenerDataBloc(
        esquema: esquema,
        params: {
          'consulta': jsonEncode({
            '\$and': condicionesAnd,
          })
        },
        limit: paginado.limit,
        skipActual: (skipActual * paginado.limit),
        argsLocalBD: [[], [], []],
        coleccion: Environment.coleccionRegistroPesaje,
        ordenar: jsonEncode({Environment.fechaHoraPesaje: -1}));
    final rawData = rtaConsultaApi[EnvironmentApiRest.data];
    final totalItems = rtaConsultaApi[EnvironmentApiRest.totalItems] ?? 0;
    List<Map<String, dynamic>> data = [];
    if (rawData != null) {
      if (rawData is List) {
        data = rawData.map((item) {
          if (item is Map) {
            return Map<String, dynamic>.from(item);
          }
          return <String, dynamic>{};
        }).where((item) {
          return !item.containsKey('total');
        }).toList();
      }
    }
    return {
      EnvironmentApiRest.data: data,
      EnvironmentApiRest.totalItems: totalItems,
    };
  }
  Map<String, dynamic> _construirFiltroFechasMongoDB(
      {String? desde,
      String? hasta,
      String claveFecha = 'data.fechaHoraPesaje'}) {
    desde = desde ?? '';
    hasta = hasta ?? '';
    if (desde.isEmpty && hasta.isEmpty) {
      return {};
    }
    Map<String, dynamic> filtro = {};
    if (desde.isNotEmpty && hasta.isNotEmpty) {
      filtro[claveFecha] = {
        '\$gte': {'\$date': desde},
        '\$lte': {
          '\$date': hasta.replaceAll('T00:00:00.000Z', 'T23:59:59.999Z')
        },
      };
    } else if (desde.isNotEmpty) {
      filtro[claveFecha] = {
        '\$gte': {'\$date': desde},
      };
    } else if (hasta.isNotEmpty) {
      filtro[claveFecha] = {
        '\$lte': {
          '\$date': hasta.replaceAll('T00:00:00.000Z', 'T23:59:59.999Z')
        },
      };
    }
    return filtro;
  }
  Future<Map<String, dynamic>> leeByIdRegistroPesaje({
    required String id,
  }) async {
    Map<String, dynamic> jsonParametros = <String, dynamic>{};
    final response = await apiRest.leeById<ColeccionObjBox>(
        coleccion: Environment.coleccionRegistroPesaje,
        consulta: '{"${EnvironmentApiRest.idColeccion}" : "$id"}',
        argsLocalBD: [],
        modeToWork: ModeToWork.online,
        modelo: ColeccionObjBox());
    final data = (response[EnvironmentApiRest.data] ?? ColeccionObjBox())
        as ColeccionObjBox;
    if (data.idServer.isEmpty) {
      throw 'No se encontró el registro';
    }
    if (data.estado != EstadoRegistro.activo.valor) return {};
    try {
      jsonParametros = data.tojson();
    } catch (e, stackTrace) {
      await Sentry.captureException(e, stackTrace: stackTrace);
      jsonParametros = <String, dynamic>{};
    }
    return jsonParametros;
  }
  Map<String, dynamic> _creeaCopiaEsquema(Map<String, dynamic> esquema) {
    final encode = jsonEncode({...esquema});
    return {...jsonDecode(encode)};
  }
  Future<Map<String, dynamic>> obtenerEsquemaFormularioDinamico(
      String idFormularioDynamico) async {
    if (idFormularioDynamico.isEmpty) {
      return {};
    }
    final consulta = {
      "coleccion": Environment.coleccionFormularioDinamicos,
      "consulta": jsonEncode({
        EnvironmentApiRest.idColeccion: idFormularioDynamico,
      }),
      "project": {"data.esquema": "\$data.esquema"}
    };
    final resp = await utilsDataApiRest.apiRest.cloudDb.rutaGenerica(
      timeout: 45,
      accion: 'POST',
      headers: {
        'Content-Type': 'application/json',
      },
      endPoint:
          '${utilsDataApiRest.apiRest.cloudDb.endpointApi}/api/coleccion/getKey',
      body: jsonEncode(consulta),
      runIsolate: !kIsWeb,
      hashQuery: '',
      coleccion: '',
    );
    if (resp.containsKey(EnvironmentApiRest.dataNOk)) {
      throw resp[EnvironmentApiRest.error];
    }
    if (resp[EnvironmentApiRest.data].isEmpty) {
      throw 'No se encontro el usuario logeado';
    }
    final data = resp[EnvironmentApiRest.data].first;
    if (data.isEmpty) {
      throw 'No se encontro el formulario dinamico con id $idFormularioDynamico';
    }
    final esquema = data['data']?['esquema'] ?? {};
    if (esquema.isEmpty) {
      return {};
    }
    return jsonDecode(esquema);
  }
  Map<String, dynamic> conbinaEsquemas(
      {required Map<String, dynamic> esquema,
      required Map<String, dynamic> esquemaFormularioDinamico}) {
    final Map<String, dynamic> esquemaFinal = {...esquema};
    for (final campo in esquemaFormularioDinamico.entries) {
      String pathBase = campo.key;
      final dataCampo = campo.value as Map<String, dynamic>;
      for (final propiedad in dataCampo.entries) {
        FlutterUtilsProvider.actualizarValorInData(
            FlutterUtilsProvider.descomponerKey('$pathBase.${propiedad.key}'),
            esquema,
            propiedad.value);
      }
    }
    return esquemaFinal;
  }
  Future<Uint8List> generaReporteUsuariosConCertificado({
    required String fDesde,
    required String fHasta,
  }) async {
    final resp = await apiRest.cloudDb.rutaGenerica(
      accion: 'POST',
      endPoint: '${apiRest.cloudDb.endpointApi}/api/informeRegistroPesaje',
      body: jsonEncode({
        'fechaDesde': fDesde,
        'fechaHasta': fHasta,
      }),
      runIsolate: !kIsWeb,
      hashQuery: '',
      coleccion: '',
    );
    if (resp.containsKey(EnvironmentApiRest.dataNOk) &&
        (!resp.containsKey(EnvironmentApiRest.status) ||
            resp[EnvironmentApiRest.status] != "200")) {
      throw 'Error al generar reporte de historial: ${resp[EnvironmentApiRest.error]}';
    }
    final raw = resp[EnvironmentApiRest.data] as String;
    const bom = [0xEF, 0xBB, 0xBF];
    final csvBytes = Uint8List.fromList([...bom, ...utf8.encode(raw)]);
    return csvBytes;
  }
  String _nombreArchivoCSV(String fDesde, String fHasta) {
    String rango = '';
    if (fDesde.isNotEmpty && fHasta.isNotEmpty) {
      final normalizedDesde =
          FlutterUtilsProvider.convertFromISODateTime(fDesde) ?? '';
      final normalizedHasta =
          FlutterUtilsProvider.convertFromISODateTime(fHasta) ?? '';
      rango = (normalizedDesde.isNotEmpty || normalizedHasta.isNotEmpty)
          ? '__${normalizedDesde.substring(0, 10)}_${normalizedHasta.substring(0, 10)}'
              .replaceAll(' ', '_')
          : '';
    }
    return 'historial_pesaje_$rango.csv';
  }
  bool _validarRangoFechas(String fechaDesde, String fechaHasta) {
    if (fechaDesde.isEmpty || fechaHasta.isEmpty) return true;
    try {
      final normalizedDesde =
          FlutterUtilsProvider.convertToSaveDateTime(fechaDesde);
      final normalizedHasta =
          FlutterUtilsProvider.convertToSaveDateTime(fechaHasta);
      if (normalizedDesde == null || normalizedHasta == null) return false;
      final dateDesde = DateTime.parse(normalizedDesde);
      final dateHasta = DateTime.parse(normalizedHasta);
      return dateDesde.isBefore(dateHasta) ||
          dateDesde.isAtSameMomentAs(dateHasta);
    } catch (e) {
      return false;
    }
  }
}
