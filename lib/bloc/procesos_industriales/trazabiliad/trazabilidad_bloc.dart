import 'dart:convert';
import 'dart:developer';
import 'package:api_rest_flutter_mobile/api_rest.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_data_cloud_provider/flutter_data_cloud_provider.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:flutter_utils_providers/flutter_utils_providers.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
part 'trazabilidad_event.dart';
part 'trazabilidad_state.dart';
class TrazabilidadBloc extends Bloc<TrazabilidadEvent, TrazabilidadState> {
  static const String blocOnObtenerTrazabilidad = 'OnObtenerTrazabilidad';
  final ApiRest apiRest;
  TrazabilidadBloc({
    required this.apiRest,
  }) : super(TrazabilidadState()) {
    on<OnObtenerTrazabilidad>(_onObtenerTrazabilidad);
  }
  Future<void> _handleAction(
    String actionName,
    Emitter<TrazabilidadState> emit,
    Future<void> Function() actionBody,
  ) async {
    if (state.isWorkingAccion[actionName] == true) return;
    final newWorkingAccion = {...state.isWorkingAccion, actionName: true};
    try {
      emit(state.copyWith(
        isWorking: newWorkingAccion.values.any((isWorking) => isWorking),
        isWorkingAccion: newWorkingAccion,
        accion: actionName,
        error: '',
        msj: '',
      ));
      await actionBody();
    } catch (e, stackTrace) {
      await Sentry.captureException(e, stackTrace: stackTrace);
      log('Error ($actionName): ${e.toString()}');
      emit(state.copyWith(
        error: e.toString(),
        msj: '',
        accion: actionName,
        idTranzaccion: '',
        trazabiliad: <String, dynamic>{},
      ));
    } finally {
      final doneWorkingAccion = {...state.isWorkingAccion, actionName: false};
      emit(state.copyWith(
        isWorking: doneWorkingAccion.values.any((isWorking) => isWorking),
        isWorkingAccion: doneWorkingAccion,
        accion: actionName,
      ));
    }
  }
  Future<void> _onObtenerTrazabilidad(
    OnObtenerTrazabilidad event,
    Emitter<TrazabilidadState> emit,
  ) async {
    await _handleAction(blocOnObtenerTrazabilidad, emit, () async {
      emit(state.copyWith(
        idTranzaccion: event.idTrazabilidad,
      ));
      if (event.idTrazabilidad.isEmpty) {
        throw 'No se ha proporcionado el id de la trazabilidad';
      }
      final resp = await apiRest.cloudDb.rutaGenerica(
          accion: 'POST',
          timeout: 45,
          endPoint: '${apiRest.cloudDb.endpointApi}/api/trazabilidad/',
          body: jsonEncode({'idTransaccion': event.idTrazabilidad}),
          runIsolate: !kIsWeb,
          hashQuery: '',
          coleccion: '');
      if (!resp.containsKey(EnvironmentApiRest.dataOk)) {
        throw 'Error al obtener informacion de la Trazabilidad: ${resp[EnvironmentApiRest.error]}';
      }
      if (resp[EnvironmentApiRest.data].isEmpty) {
        throw 'No se encontro informacion de la transaccion ${event.idTrazabilidad}';
      }
      final data = resp[EnvironmentApiRest.data].first;
      final resultado = agruparPorNivel(data);
      final unificado = unificarPorNivel(resultado);
      for (final entry in unificado.entries) {
        CloudDb.logDebug('--- Nivel ${entry.key} ---');
        for (final item in entry.value) {
          CloudDb.logDebug(jsonEncode(item['data']));
        }
      }
      emit(state.copyWith(
        trazabiliad: data,
        trazabiliadNew: unificado,
        idTranzaccion: event.idTrazabilidad,
      ));
    });
  }
  Map<String, List<Map<String, dynamic>>> agruparPorNivel(
      Map<String, dynamic> entrada) {
    final Map<String, List<Map<String, dynamic>>> porNivel = {};
    final trazabilidad = entrada['trazabilidad'] as Map<String, dynamic>;
    for (final nodo in trazabilidad.values) {
      _recorrerNodo(nodo as Map<String, dynamic>, porNivel);
    }
    return porNivel;
  }
  void _recorrerNodo(
    Map<String, dynamic> nodo,
    Map<String, List<Map<String, dynamic>>> destino,
  ) {
    final nivel = nodo['nivel'];
    if (nivel != null) {
      final keyNivel = nivel.toString();
      destino.putIfAbsent(keyNivel, () => []).add(nodo);
    }
    final origenes = nodo['origenes'];
    if (origenes is Map<String, dynamic>) {
      for (final hijo in origenes.values) {
        _recorrerNodo(hijo as Map<String, dynamic>, destino);
      }
    }
    final otrosLotes = nodo['otrosLotes'];
    if (otrosLotes is Map<String, dynamic>) {
      for (final hijo in otrosLotes.values) {
        _recorrerNodo(hijo as Map<String, dynamic>, destino);
      }
    }
  }
  Map<String, List<Map<String, dynamic>>> unificarPorNivel(
    Map<String, List<Map<String, dynamic>>> origen,
  ) {
    final Map<String, List<Map<String, dynamic>>> salida = {};
    origen.forEach((nivel, listaOriginal) {
      final Map<String, Map<String, dynamic>> index = {};
      for (final nodo in listaOriginal) {
        final data = Map<String, dynamic>.from(nodo['data'] ?? {});
        final dataFirma = Map<String, dynamic>.from(data)
          ..remove('cantidad')
          ..remove('fechaHora')
          ..remove('precioUnitario');
        final firma = jsonEncode(dataFirma);
        if (index.containsKey(firma)) {
          final existente = index[firma]!;
          final nuevaCant = (nodo['data']?['cantidad'] ?? 0) as num;
          final cantAcum = (existente['data']?['cantidad'] ?? 0) as num;
          existente['data']['cantidad'] = cantAcum + nuevaCant;
          final dataExistente = existente['data']?['fechaHora'] ?? '';
          final fechaExistentes = (dataExistente.length > 0 &&
                  dataExistente.length <= 10)
              ? dataExistente
              : FlutterUtilsProvider.convertFromISODate(dataExistente) ?? '';
          final fechaNueva = FlutterUtilsProvider.convertFromISODate(
                  nodo['data']?['fechaHora'] ?? '') ??
              '';
          existente['data']['fechaHora'] =
              (fechaExistentes.isEmpty || fechaExistentes == fechaNueva)
                  ? fechaNueva
                  : fechaExistentes + ', $fechaNueva';
        } else {
          index[firma] = Map<String, dynamic>.from(nodo);
        }
      }
      salida[nivel] = index.values.toList();
    });
    return salida;
  }
}
