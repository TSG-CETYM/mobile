import 'dart:developer';
import 'package:flutter_utils_providers/flutter_utils_providers.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
class Utils {
  static void actualizarValorInData(
      List<String> keys, dynamic item, dynamic nuevoValor) async {
    if (item == null || keys.isEmpty) return;
    try {
      for (int i = 0; i < keys.length; i++) {
        final key = keys[i];
        final ultimaKey = i == keys.length - 1;
        if (ultimaKey) {
          item[key] = nuevoValor;
        } else {
          if (item[key] != null) {
            item = item[key];
          }
        }
      }
    } catch (error, stackTrace) {
      await Sentry.captureException(error, stackTrace: stackTrace);
      log('actualizarValorInData() $keys Error al actualizar el valor del campo: $error');
    }
  }
  static dynamic determinaEstructuraContenedoraDelKey(
      List<String> keys, dynamic data) async {
    if (data == null || data.isEmpty || keys.isEmpty) {
      return ([], <String, dynamic>{});
    }
    try {
      for (int index = 0; index < keys.length; index++) {
        final key = keys[index];
        if (FlutterUtilsProvider.esUnMapa(data[key])) {
          data = data[key];
          continue;
        }
        if (FlutterUtilsProvider.esUnaListaDeMapas(data[key])) {
          data = data[key];
        }
        break;
      }
      return data;
    } catch (error, stackTrace) {
      await Sentry.captureException(error, stackTrace: stackTrace);
      log('determinaEstructuraContenedoraDelKey $keys Error al obtener la estructura de ${keys.last} $error');
      return ([], '');
    }
  }
  static (bool, double) validaPorcejate(
    double cantidadTotal,
    double nuevaCantidad,
    double porcetajeInferiorTolerancia,
    double porcetajeSuperiorTolerancia,
  ) {
    if (cantidadTotal == 0) return (false, 0);
    final double absCambio = FlutterUtilsProvider.redondeo(
        '${(((nuevaCantidad - cantidadTotal) / cantidadTotal) * 100).abs()}',
        2);
    return (
      absCambio >= porcetajeInferiorTolerancia &&
          absCambio <= porcetajeSuperiorTolerancia,
      absCambio
    );
  }
}
