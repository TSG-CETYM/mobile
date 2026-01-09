import 'dart:convert';
import 'dart:developer';
import 'package:api_rest_flutter_mobile/api_rest.dart';
import 'package:api_rest_flutter_mobile/util/utils_data_api_rest.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_data_cloud_provider/flutter_data_cloud_provider.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:flutter_utils_providers/flutter_utils_providers.dart';
import 'package:yerba_mate_app/global/environment.dart';
part 'mis_auditorias_event.dart';
part 'mis_auditorias_state.dart';
part 'mis_auditorias_func.dart';
class MisAuditoriasBloc extends Bloc<MisAuditoriasEvent, MisAuditoriasState> {
  final ApiRest apiRest;
  final UtilsDataApiRest utilsDataApiRest;
  MisAuditoriasBloc({required this.apiRest, required this.utilsDataApiRest})
      : super(MisAuditoriasState()) {
    on<OnInitMisAuditorias>(_onInitMisAuditorias);
    on<OnObtenerMisAuditorias>(_onObtenerMisAuditorias);
    on<OnValidaMiAuditoria>(_onValidaMiAuditoria);
    on<OnGuardaMiAuditoria>(_onGuardaMiAuditoria);
    on<OnBorrarCacheMisAuditoria>(_onBorrarCacheMisAuditoria);
    on<OnVerificaSiPoseeAuditoriaActiva>(_onVerificaSiPoseeAuditoriaActiva);
    on<OnObtieneUltimoHistorialRegistro>(_onObtieneUltimoHistorialRegistro);
  }
  static const String blocOnInitMisAuditorias = 'blocOnInitMisAuditorias';
  static const String blocOnObtenerMisAuditorias = 'blocOnObtenerMisAuditorias';
  static const String blocOnValidaMiAuditoria = 'blocOnValidaMiAuditoria';
  static const String blocOnGuardaMiAuditoria = 'blocOnGuardaMiAuditoria';
  static const String blocOnBorrarCacheMisAuditoria =
      'OnBorrarCacheMisAuditoria';
  static const String blocOnVerificaSiPoseeAuditoriaActiva =
      'blocOnVerificaSiPoseeAuditoriaActiva';
  static const String blocOnObtieneUltimoHistorialRegistro =
      'blocOnObtieneUltimoHistorialRegistro';
  bool _checkColeccionIsSet(String actionName) {
    if (state.coleccion.isEmpty) {
      log('No se ha establecido la colección. Acción: $actionName');
      return false;
    }
    return true;
  }
  Future<void> _handleAction(
    String actionName,
    Emitter<MisAuditoriasState> emit,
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
  Future<void> _onInitMisAuditorias(
    OnInitMisAuditorias event,
    Emitter<MisAuditoriasState> emit,
  ) async {
    await _handleAction(blocOnInitMisAuditorias, emit, () async {
      final esquema = await apiRest.obtieneEsquema(
        valor: Environment.coleccionHistorialAuditoria,
      );
      await apiRest.cloudDb.eliminaCacheInCacheShpProvider(state.coleccion);
      emit(state.copyWith(
        coleccion: Environment.coleccionHistorialAuditoria,
        esquema: esquema,
        lstMisAuditorias: [],
        error: '',
        msj: '',
      ));
    });
  }
  Future<void> _onObtenerMisAuditorias(
    OnObtenerMisAuditorias event,
    Emitter<MisAuditoriasState> emit,
  ) async {
    if (!_checkColeccionIsSet(blocOnObtenerMisAuditorias)) {
      return;
    }
    await _handleAction(blocOnObtenerMisAuditorias, emit, () async {
      await apiRest.cloudDb.eliminaCacheInCacheShpProvider(state.coleccion);
      final lstMisAuditorias = await buscarRegistrosHistorialAuditoria(
        idUsuario: apiRest.cloudDb.dataShpProvider.idColeccionAuth,
      );
      emit(state.copyWith(
        lstMisAuditorias: lstMisAuditorias,
      ));
    });
  }
  Future<void> _onValidaMiAuditoria(
    OnValidaMiAuditoria event,
    Emitter<MisAuditoriasState> emit,
  ) async {
    if (!_checkColeccionIsSet(blocOnValidaMiAuditoria)) return;
    await _handleAction(blocOnValidaMiAuditoria, emit, () async {
      if (event.data.isEmpty) {
        throw Exception('No se ha establecido el valor de data');
      }
      final data = {...event.data};
      final respuesta = FlutterUtilsProvider.determinaValorCampo(
          ['respuestaUsuario'], data['data']);
      if ((respuesta ?? '').trim().isEmpty) {
        throw Exception('No se ha establecido el valor de respuesta');
      }
      final validacion = await utilsDataApiRest.validaDataInMap(
        esquema: state.esquema,
        mapaActualizado: {...event.data},
      );
      if (validacion[EnvironmentApiRest.error] != null) {
        throw Exception(validacion[EnvironmentApiRest.error]);
      }
      emit(state.copyWith(error: '', msj: '', data: data));
    });
  }
  Future<void> _onGuardaMiAuditoria(
      OnGuardaMiAuditoria event, Emitter<MisAuditoriasState> emit) async {
    await _handleAction(blocOnGuardaMiAuditoria, emit, () async {
      final data = {...state.data};
      final response = await getObtenerUsuariosAuditoria(
        idHistorialAuditoria: data[EnvironmentApiRest.idServer],
        respuestaUsuario: data['data']['respuestaUsuario'],
      );
      if (!response.containsKey(EnvironmentApiRest.dataOk)) {
        throw Exception(response[EnvironmentApiRest.error]);
      }
      emit(state.copyWith(
        data: data,
      ));
    });
  }
  Future<void> _onBorrarCacheMisAuditoria(
      OnBorrarCacheMisAuditoria event, Emitter<MisAuditoriasState> emit) async {
    await _handleAction(blocOnBorrarCacheMisAuditoria, emit, () async {
      await apiRest.cloudDb.eliminaCacheInCacheShpProvider(state.coleccion);
      emit(state.copyWith(
        lstMisAuditorias: [],
        error: '',
        msj: '',
      ));
    });
  }
  Future<void> _onVerificaSiPoseeAuditoriaActiva(
    OnVerificaSiPoseeAuditoriaActiva event,
    Emitter<MisAuditoriasState> emit,
  ) async {
    await _handleAction(blocOnVerificaSiPoseeAuditoriaActiva, emit, () async {
      final idRegistro = event.idRegistro;
      if (idRegistro.isEmpty) {
        throw Exception('No se ha establecido el valor de idRegistro');
      }
      await apiRest.cloudDb.eliminaCacheInCacheShpProvider(state.coleccion);
      final data = await buscarRegistroAuditoria(
          idUsuario: apiRest.cloudDb.dataShpProvider.idColeccionAuth,
          idRegistro: idRegistro);
      emit(state.copyWith(
        data: data,
      ));
    });
  }
  Future<void> _onObtieneUltimoHistorialRegistro(
    OnObtieneUltimoHistorialRegistro event,
    Emitter<MisAuditoriasState> emit,
  ) async {
    await _handleAction(blocOnObtieneUltimoHistorialRegistro, emit, () async {
      final idRegistro = event.idRegistro;
      if (idRegistro.isEmpty) {
        throw Exception('No se ha establecido el valor de idRegistro');
      }
      await apiRest.cloudDb.eliminaCacheInCacheShpProvider(state.coleccion);
      final data = await buscarUltimoRegistroAuditoria(
          idUsuario: apiRest.cloudDb.dataShpProvider.idColeccionAuth,
          idRegistro: idRegistro);
      emit(state.copyWith(
        dataUltimoHistorialRegistro: data,
      ));
    });
  }
}
