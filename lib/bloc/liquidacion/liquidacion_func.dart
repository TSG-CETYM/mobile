part of 'liquidacion_bloc.dart';
extension on LiquidacionBloc {
  Future<(List<Map<String, dynamic>>, dynamic)>
      buscarTransaccionVentaSinLiquidar(
          {required Map<String, dynamic> params,
          required PaginadoModel paginado}) async {
    String coleccion = state.coleccion;
    final String concatenar = jsonEncode([
      {
        "from": "usuario",
        "localField": "data.idVendedor",
        "foreignField": "_id",
        "as": "idVendedor_dynamicValue",
        "project": {
          "denominacion": "\$data.denominacion",
          "cuit": "\$data.cuit"
        }
      },
    ]);
    Map<String, dynamic>? project = {
      "creadoEl": "\$creadoEl",
      "estado": "\$estado",
      "idAuth": "\$idAuth",
      "coleccionAuth": "\$coleccionAuth",
      "data.fecha": "\$data.fecha",
      "data.idVendedor": "\$data.idVendedor",
      "data.producto": "\$data.producto",
      "data.cantidad": "\$data.cantidad",
      "data.precioUnitarioEstablecido": "\$data.precioUnitarioEstablecido",
      "data.idVendedor_dynamicValue": "\$idVendedor_dynamicValue.denominacion",
      "data.cuit_dynamicValue": "\$idVendedor_dynamicValue.cuit",
    };
    final lstData = await utilsDataApiRest.obtenerData(
      consulta: params['consulta'],
      limit: paginado.limit.toString(),
      concatenar: concatenar,
      project: project,
      skip: paginado.skip.toString(),
      argsLocalBD: [],
      coleccion: coleccion,
    );
    final lstDataFormateada =
        normalizeDynamicValues(lstData[EnvironmentApiRest.data] ?? {});
    final totalItems = lstData[EnvironmentApiRest.totalItems] ?? 0;
    return (lstDataFormateada, totalItems);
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
  Future<Map<String, dynamic>> revertirLiquidaciones(
      {required List<String> idsLiquidaciones}) async {
    final resp = await apiRest.cloudDb.rutaGenerica(
      accion: 'POST',
      endPoint: '${apiRest.cloudDb.endpointApi}/api/revierteLiquidacion',
      body: jsonEncode({
        'idsLiquidaciones': idsLiquidaciones,
      }),
      runIsolate: !kIsWeb,
      hashQuery: '',
      coleccion: '',
    );
    if (!resp.containsKey(EnvironmentApiRest.dataOk)) {
      throw 'Error al obtener liquidaciones: ${resp[EnvironmentApiRest.error]}';
    }
    return resp;
  }
  Future<Uint8List> generaReporteLiquidaciones({
    required String fDesde,
    required String fHasta,
    List<String> idsVendedor = const [],
  }) async {
    final resp = await apiRest.cloudDb.rutaGenerica(
      accion: 'POST',
      endPoint: '${apiRest.cloudDb.endpointApi}/api/informeLiquidacion',
      body: jsonEncode({
        'fechaDesde': fDesde,
        'fechaHasta': fHasta,
        'idsVendedor': idsVendedor,
      }),
      runIsolate: !kIsWeb,
      hashQuery: '',
      coleccion: '',
    );
    if (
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
    return 'liquidacion_$rango.csv';
  }
}
