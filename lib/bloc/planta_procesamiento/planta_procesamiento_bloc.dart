import 'dart:convert';
import 'dart:developer';
import 'package:api_rest_flutter_mobile/api_rest.dart';
import 'package:api_rest_flutter_mobile/util/utils_data_api_rest.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_models_provider/global/environment.dart';
part 'planta_procesamiento_event.dart';
part 'planta_procesamiento_state.dart';
part 'planta_procesamiento_func.dart';
class PlantaProcesamientoBloc
    extends Bloc<PlantaProcesamientoEvent, PlantaProcesamientoState> {
  final ApiRest apiRest;
  final UtilsDataApiRest utilsDataApiRest;
  PlantaProcesamientoBloc({required this.apiRest, required this.utilsDataApiRest})
      : super(PlantaProcesamientoState()) {
    on<OnBajaPlantaProcesamiento>(_onBajaPlantaProcesamiento);
  }
  static const String blocOnBajaPlantaProcesamiento =
      'OnBajaPlantaProcesamiento';
  Future<void> _handleAction(
    String actionName,
    Emitter<PlantaProcesamientoState> emit,
    Future<void> Function() actionBody,
  ) async {
    if (state.isWorkingAccion[actionName] == true) return;
    final newWorkingAccion = {...state.isWorkingAccion, actionName: true};
    try {
      emit(state.copyWith(
        isWorking: newWorkingAccion.values.any((isWorking) => isWorking),
        isWorkingAccion: newWorkingAccion,
        accion: actionName,
      ));
      await actionBody();
    } catch (e) {
      log('Error ($actionName): ${e.toString()}');
      emit(state.copyWith(error: e.toString(), msj: '', accion: actionName));
    } finally {
      final doneWorkingAccion = {...state.isWorkingAccion, actionName: false};
      emit(state.copyWith(
        isWorking: doneWorkingAccion.values.any((isWorking) => isWorking),
        isWorkingAccion: doneWorkingAccion,
        accion: actionName,
      ));
    }
  }
  Future<void> _onBajaPlantaProcesamiento(
    OnBajaPlantaProcesamiento event,
    Emitter<PlantaProcesamientoState> emit,
  ) async {
    await _handleAction(
      blocOnBajaPlantaProcesamiento,
      emit,
      () async {
        if (event.idPlanta.isEmpty) {
          throw Exception(
              'El ID de la planta de procesamiento no puede estar vacío.');
        }
        if (event.observacion.trim().isEmpty) {
          throw Exception('La observación no puede estar vacía.');
        }
        await bajaPlantaProcesamiento(
          event.idPlanta,
          event.observacion,
        );
      },
    );
  }
}
