import 'dart:convert';
import 'dart:developer';
import 'package:api_rest_flutter_mobile/api_rest.dart';
import 'package:api_rest_flutter_mobile/util/utils_data_api_rest.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_models_provider/global/environment.dart';
part 'deposito_event.dart';
part 'deposito_state.dart';
part 'deposito_func.dart';
class DepositoBloc extends Bloc<DepositoEvent, DepositoState> {
  final ApiRest apiRest;
  final UtilsDataApiRest utilsDataApiRest;
  DepositoBloc({required this.apiRest, required this.utilsDataApiRest})
      : super(DepositoState()) {
    on<OnBajaDeposito>(_onBajaDeposito);
  }
  static const String blocOnBajaDeposito = 'OnBajaDeposito';
  Future<void> _handleAction(
    String actionName,
    Emitter<DepositoState> emit,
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
  Future<void> _onBajaDeposito(
    OnBajaDeposito event,
    Emitter<DepositoState> emit,
  ) async {
    await _handleAction(
      blocOnBajaDeposito,
      emit,
      () async {
        if (event.idDeposito.isEmpty) {
          throw Exception('El ID del depósito no puede estar vacío.');
        }
        if (event.observacion.trim().isEmpty) {
          throw Exception('La observación no puede estar vacía.');
        }
        await bajaDeposito(
          event.idDeposito,
          event.observacion,
        );
      },
    );
  }
}
