part of 'transferencia_administrador_propietario_bloc.dart';
extension TransferenciaAdministradadorFunc on TransferenciaAdministradorBloc {
  dynamic _obtieneDataPorKey(
    Map<String, dynamic> data,
    String clave,
  ) {
    return FlutterUtilsProvider.determinaValorCampo(
      FlutterUtilsProvider.descomponerKey(clave),
      data[EnvironmentApiRest.data],
    );
  }
  void _actualiDataPorKey(
      Map<String, dynamic> data, String clave, dynamic valor) {
    FlutterUtilsProvider.actualizarValorInData(
        FlutterUtilsProvider.descomponerKey(clave),
        data[EnvironmentApiRest.data],
        valor);
  }
}
