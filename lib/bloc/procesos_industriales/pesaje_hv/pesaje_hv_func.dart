part of 'pesaje_hv_bloc.dart';
extension PesajeHvFunc on PesajeHvBloc {
  bool agregarLote({
    required List<Map<String, dynamic>> lstData,
    required List<Map<String, dynamic>> listaIdQR,
    required Map<String, dynamic> lote,
  }) {
    final exists = lstData.any((e) =>
        e[EnvironmentApiRest.idServer] == lote[EnvironmentApiRest.idServer]);
    if (exists) return false;
    lstData.add(lote);
    final cantidad = FlutterUtilsProvider.determinaValorCampo(
          FlutterUtilsProvider.descomponerKey(
            Environment.transaccionKeyCantidad,
          ),
          lote[EnvironmentApiRest.data],
        ) ??
        0;
    listaIdQR.add({
      Environment.transferenciaIdTransaccion: lote[EnvironmentApiRest.idServer],
      'cantidad': cantidad
    });
    return true;
  }
}
