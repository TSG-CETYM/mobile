import 'dart:convert';
import 'dart:developer';
import 'package:api_rest_flutter_mobile/api_rest.dart';
import 'package:api_rest_flutter_mobile/util/utils_data_api_rest.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_models_provider/global/environment.dart';
part 'partida_inmobiliaria_event.dart';
part 'partida_inmobiliaria_state.dart';
part 'partida_inmobiliaria_func.dart';
class PartidaInmobiliariaBloc extends Bloc<PartidaInmobiliariaEvent, PartidaInmobiliariaState> {
  final ApiRest apiRest;
  final UtilsDataApiRest utilsDataApiRest;
  PartidaInmobiliariaBloc({required this.apiRest, required this.utilsDataApiRest}) : super(PartidaInmobiliariaState()) {
    on<OnBajaPartidaInmobiliaria>(_onBajaPartidaInmobiliaria);
  }
  static const String blocOnBajaPartidaInmobiliaria = 'OnBajaPartidaInmobiliaria';
  Future<void> _handleAction(
    String actionName,
    Emitter<PartidaInmobiliariaState> emit,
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
  Future<void> _onBajaPartidaInmobiliaria(
    OnBajaPartidaInmobiliaria event,
    Emitter<PartidaInmobiliariaState> emit,
  ) async {
    await _handleAction(
      blocOnBajaPartidaInmobiliaria,
      emit,
      () async {
        if (event.idPartida.isEmpty) {
          throw Exception('El ID de la partida inmobiliaria no puede estar vacío.');
        }
        if (event.observacion.trim().isEmpty) {
          throw Exception('La observación no puede estar vacía.');
        }
        await bajaPartidaInmobiliaria(
          event.idPartida,
          event.observacion,
        );
      },
    );
  }
}
