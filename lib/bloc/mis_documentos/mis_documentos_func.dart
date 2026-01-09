part of 'mis_documentos_bloc.dart';
extension MisDocumentosFunc on MisDocumentosBloc {
  Map<String, dynamic> consultaPersonalizada(
      Map<String, dynamic> consultaParams,
      Map<String, dynamic> consultaPersonalizada) {
    if (consultaPersonalizada.isEmpty) {
      return consultaParams;
    }
    Map<String, dynamic> consulta = {...jsonDecode(consultaParams['consulta'])};
    if (consulta.isEmpty) {
      return {'consulta': jsonEncode(consultaPersonalizada)};
    }
    return {
      'consulta': jsonEncode({
        '\$and': [consulta, consultaPersonalizada]
      })
    };
  }
  Future<void> _descargarArchivos(
      List<Map<String, dynamic>> lstDataArchivos) async {
    for (final registro in lstDataArchivos) {
      try {
        Map<String, dynamic>? url = FlutterUtilsProvider.determinaValorCampo(
            [EnvironmentApiRest.data, 'url'], registro);
        if (url == null || url.isEmpty) {
          continue;
        }
        final dat = await loadPdf(url.values.first);
        if (dat.isEmpty) {
          continue;
        }
        late ArchivoModel archivoModel = ArchivoModel(
            idServer: registro[EnvironmentApiRest.idServer],
            archivo: Uint8List(0));
        if (dat != Uint8List(0)) {
          archivoModel.archivo = dat;
        }
        add(OnActualizaInformacionArchivoModel(archivo: archivoModel));
      } catch (e) {
        continue;
      }
    }
  }
  Future<Uint8List> loadPdf(String url) async {
    try {
      final bytes = await _loadFile(url);
      if (bytes == null) {
        return Uint8List(0);
      }
      return bytes;
    } catch (e, stackTrace) {
      await Sentry.captureException(e, stackTrace: stackTrace);
      return Uint8List(0);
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
}
