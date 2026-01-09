part of 'partida_inmobiliaria_bloc.dart';
extension on PartidaInmobiliariaBloc {
  Future<void> bajaPartidaInmobiliaria(String idPartida, String observacion) async {
    final resp = await apiRest.cloudDb.rutaGenerica(
      accion: 'POST',
      endPoint: '${apiRest.cloudDb.endpointApi}/api/anulaRegistro',
      body: jsonEncode({
        'idRegistroAAnular': idPartida,
        'observacionUsuario': observacion,
      }),
      runIsolate: !kIsWeb,
      hashQuery: '',
      coleccion: '',
    );
     if (!resp.containsKey(EnvironmentApiRest.dataOk)) {
      throw 'Error al obtener registros Auditoria: ${resp[EnvironmentApiRest.error]}';
    }
  }
}
