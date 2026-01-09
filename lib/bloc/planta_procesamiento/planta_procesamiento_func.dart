part of 'planta_procesamiento_bloc.dart';
extension on PlantaProcesamientoBloc {
  Future<void> bajaPlantaProcesamiento(String idPlanta, String observacion) async {
    final resp = await apiRest.cloudDb.rutaGenerica(
      accion: 'POST',
      endPoint: '${apiRest.cloudDb.endpointApi}/api/anulaRegistro',
      body: jsonEncode({
        'idRegistroAAnular': idPlanta,
        'observacionUsuario': observacion,
      }),
      runIsolate: !kIsWeb,
      hashQuery: '',
      coleccion: '',
    );
    if (!resp.containsKey(EnvironmentApiRest.dataOk)) {
      throw 'Error al bloquear planta de procesamiento: ${resp[EnvironmentApiRest.error]}';
    }
  }
}
