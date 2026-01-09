part of 'deposito_bloc.dart';
extension on DepositoBloc {
  Future<void> bajaDeposito(String idDeposito, String observacion) async {
    final resp = await apiRest.cloudDb.rutaGenerica(
      accion: 'POST',
      endPoint: '${apiRest.cloudDb.endpointApi}/api/anulaRegistro',
      body: jsonEncode({
        'idRegistroAAnular': idDeposito,
        'observacionUsuario': observacion,
      }),
      runIsolate: !kIsWeb,
      hashQuery: '',
      coleccion: '',
    );
    if (!resp.containsKey(EnvironmentApiRest.dataOk)) {
      throw 'Error al bloquear depósito: ${resp[EnvironmentApiRest.error]}';
    }
  }
}
