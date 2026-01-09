import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:api_rest_flutter_mobile/api_rest.dart';
import 'package:api_rest_flutter_mobile/util/utils_data_api_rest.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_data_cloud_provider/flutter_data_cloud_provider.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:flutter_models_provider/model/objectbox/coleccion_objectbox_model.dart';
import 'package:flutter_utils_providers/flutter_utils_providers.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:yerba_mate_app/data/shared_preferences.dart';
import 'package:yerba_mate_app/global/environment.dart';
import 'package:yerba_mate_app/init_config.dart';
import 'recargar_pagina.dart';
part 'config_app_event.dart';
part 'config_app_state.dart';
part 'config_app_func.dart';
class ConfigAppBloc extends Bloc<ConfigAppEvent, ConfigAppState> {
  static const String onInitConfigApp = 'onInitConfigApp';
  static const String onVerificaVersion = 'onVerificaVersion';
  static const String onNotificaDeActualizacion = 'onNotificaDeActualizacion';
  static const String onNuevaNotificacion = 'onNuevaNotificacion';
  static const String dialogoEnVisualizacion = 'dialogoEnVisualizacion';
  static const String onActualizaAplicacion = 'OnActualizaAplicacion';
  static const String onInitPushNotificaciones = 'OnInitPushNotificaciones';
  static const String onNuevaNotificacionFirebase =
      'OnNuevaNotificacionFirebase';
  static const String onAnulaTokenFirebase = 'OnAnulaTokenFirebase';
  static const tiempoDefecto = 150;
  final Duration duracionTemporizador = const Duration(seconds: tiempoDefecto);
  ConfigAppBloc({required this.apiRest, required this.utilsDataApiRest})
    : super(ConfigAppState()) {
    on<OnInitConfigApp>(_onInitConfigApp);
    on<OnVerificaVersion>(_onVerificaVersion);
    on<OnNotificaDeActualizacion>(_onNotificaDeActualizacion);
    on<DialogoEnVisualizacion>(_onDialogoEnVisualizacion);
    on<OnActualizaAplicacion>(_onActualizaAplicacion);
    on<OnNuevaNotificacion>(_onNuevaNotificacion);
    on<OnInitPushNotificaciones>(_onInitPushNotificaciones);
    on<OnNuevaNotificacionFirebase>(_onNuevaNotificacionFirebase);
    on<OnAnulaTokenFirebase>(_onAnulaTokenFirebase);
  }
  final ApiRest apiRest;
  final UtilsDataApiRest utilsDataApiRest;
  final InitConfig initConfig = InitConfig();
  final shp = ShpTrazabilidad();
  Timer? timerVerificaVersion;
  Future<void> _onInitConfigApp(
    OnInitConfigApp event,
    Emitter<ConfigAppState> emit,
  ) async {
    emit(state.copyWith(isWorking: true, accion: onInitConfigApp, error: ''));
    try {
      await apiRest.cloudDb.eliminaCacheInCacheShpProvider(
        Environment.coleccionConfigApp,
      );
      final esquemaConfigApp = await apiRest.obtieneEsquema(
        valor: Environment.coleccionConfigApp,
      );
      final dataApp = await _obtenerRegistroConfigApp();
      String versionApp =
          FlutterUtilsProvider.determinaValorCampo([
            EnvironmentApiRest.data,
            'versionApp',
          ], dataApp) ??
          '';
      bool actualizacionObligatoria =
          FlutterUtilsProvider.determinaValorCampo([
            EnvironmentApiRest.data,
            'actualizacionObligatoria',
          ], dataApp) ??
          false;
      '';
      _cargarProcesosIndustriales(dataApp);
      _estableceFechaExpiracionHV(dataApp);
      final requiereActualizacion = (versionApp.startsWith('SYNC')
          ? false
          : versionApp != initConfig.versionApp);
      final version = versionApp.replaceAll('SYNC', '');
      emit(
        state.copyWith(
          esquema: esquemaConfigApp,
          isWorking: false,
          accion: onInitConfigApp,
          timerIniciado: false,
          tiempoActualizacion: _tiempoActualizacion(dataApp),
          requiereActualizacion: requiereActualizacion,
          actualizacionObligatoria: actualizacionObligatoria,
          versionApp: version,
          data: dataApp,
          error: '',
        ),
      );
    } catch (error, stackTrace) {
      await Sentry.captureException(error, stackTrace: stackTrace);
      emit(state.copyWith(accion: onInitConfigApp, error: error.toString()));
    } finally {
      emit(state.copyWith(isWorking: false, accion: onInitConfigApp));
    }
  }
  Future<void> _onVerificaVersion(
    OnVerificaVersion event,
    Emitter<ConfigAppState> emit,
  ) async {
    await _handleAction(onVerificaVersion, emit, () async {
      if (state.data.isEmpty) {
        throw 'No se ha inicializado la configuración de la aplicación.';
      }
      final dataResp = await _obtenerRegistroConfigApp();
      final String idUltimaNotificacionConfigApp =
          FlutterUtilsProvider.determinaValorCampo([
            EnvironmentApiRest.data,
            'ultimaNotificacion',
          ], dataResp) ??
          '';
      if (state.timerIniciado || timerVerificaVersion != null) return;
      final resp = verificaVersion(dataResp);
      final nuevaNotificacion = verificaNuevaNotificacion(
        idUltimaNotificacionConfigApp: idUltimaNotificacionConfigApp,
      );
      if (resp) {
        add(OnNotificaDeActualizacion());
      }
      if (nuevaNotificacion) {
        add(OnNuevaNotificacion());
      }
      timerVerificaVersion = Timer.periodic(Duration(minutes: 1), (_) async {
        CloudDb.logDebug(
          'Verificando versión de la aplicación cada ${state.tiempoActualizacion} minutos',
        );
        final dataRespActualizada = await _obtenerRegistroConfigApp();
        final String idUltimaNotificacionActualizada =
            FlutterUtilsProvider.determinaValorCampo([
              EnvironmentApiRest.data,
              'ultimaNotificacion',
            ], dataRespActualizada) ??
            '';
        final resp = verificaVersion(dataRespActualizada);
        final nuevaNotificacion = verificaNuevaNotificacion(
          idUltimaNotificacionConfigApp: idUltimaNotificacionActualizada,
        );
        if (resp) {
          add(OnNotificaDeActualizacion());
        }
        if (nuevaNotificacion) {
          add(OnNuevaNotificacion());
        }
      });
      emit(
        state.copyWith(
          error: '',
          accion: onVerificaVersion,
          timerIniciado: true,
        ),
      );
    });
  }
  Future<void> _onNotificaDeActualizacion(
    OnNotificaDeActualizacion event,
    Emitter<ConfigAppState> emit,
  ) async {
    await _handleAction(onNotificaDeActualizacion, emit, () async {
      await apiRest.cloudDb.eliminaCacheInCacheShpProvider(
        Environment.coleccionConfigApp,
      );
      final dataApp = await _obtenerRegistroConfigApp();
      String versionApp =
          FlutterUtilsProvider.determinaValorCampo([
            EnvironmentApiRest.data,
            'versionApp',
          ], dataApp) ??
          '';
      bool actualizacionObligatoria =
          FlutterUtilsProvider.determinaValorCampo([
            EnvironmentApiRest.data,
            'actualizacionObligatoria',
          ], dataApp) ??
          false;
      _cargarProcesosIndustriales(dataApp);
      final requiereActualizacion = (versionApp.startsWith('SYNC')
          ? false
          : versionApp != initConfig.versionApp);
      final version = versionApp.replaceAll('SYNC', '');
      emit(
        state.copyWith(
          data: dataApp,
          requiereActualizacion: requiereActualizacion,
          tiempoActualizacion: _tiempoActualizacion(dataApp),
          actualizacionObligatoria: actualizacionObligatoria,
          versionApp: version,
          error: '',
          accion: onNotificaDeActualizacion,
        ),
      );
    });
  }
  Future<void> _onNuevaNotificacion(
    OnNuevaNotificacion event,
    Emitter<ConfigAppState> emit,
  ) async {
    await _handleAction(onNuevaNotificacion, emit, () async {
      await apiRest.cloudDb.eliminaCacheInCacheShpProvider(
        Environment.coleccionNotificacion,
      );
      final String idNotificacion = shp.idUltimaNotificacion;
      final dataNotificacion = await _obtenerRegistroNotificacion(
        idServer: idNotificacion,
      );
      emit(
        state.copyWith(
          data: dataNotificacion,
          dataNotificacion: dataNotificacion,
          lanzarNotificacion: true,
        ),
      );
    });
  }
  Future<void> _onInitPushNotificaciones(
    OnInitPushNotificaciones event,
    Emitter<ConfigAppState> emit,
  ) async {
    await _handleAction(onInitPushNotificaciones, emit, () async {
    });
  }
  Future<void> _onNuevaNotificacionFirebase(
    OnNuevaNotificacionFirebase event,
    Emitter<ConfigAppState> emit,
  ) async {
    await _handleAction(onNuevaNotificacionFirebase, emit, () async {
      emit(state.copyWith(firebaseNotification: event.firebaseNotification));
    });
  }
  Future<void> _onDialogoEnVisualizacion(
    DialogoEnVisualizacion event,
    Emitter<ConfigAppState> emit,
  ) async {
    await _handleAction(dialogoEnVisualizacion, emit, () async {
      emit(
        state.copyWith(
          accion: dialogoEnVisualizacion,
          error: '',
          dialogoEnVisualizacion: event.mostrarDialogo,
        ),
      );
    });
  }
  Future<void> _onAnulaTokenFirebase(
    OnAnulaTokenFirebase event,
    Emitter<ConfigAppState> emit,
  ) async {
    await _handleAction(onAnulaTokenFirebase, emit, () async {
    });
  }
  Future<void> _onActualizaAplicacion(
    OnActualizaAplicacion event,
    Emitter<ConfigAppState> emit,
  ) async {
    await _handleAction(onActualizaAplicacion, emit, () async {
      if (state.data.isEmpty) {
        throw 'No se ha inicializado la configuración de la aplicación.';
      }
      await apiRest.cloudDb.eliminaCacheInCacheShpProvider();
      if (kIsWeb) {
        reloadPage();
      } else {
        final urlActualizacion = _urlActualizacionSegunPlataforma(state.data);
        final isValidUrl = Uri.tryParse(urlActualizacion)?.isAbsolute ?? false;
        if (!isValidUrl) {
          throw 'La URL de actualización no es válida: $urlActualizacion';
        }
        launchUrl(Uri.parse(urlActualizacion));
      }
      emit(state.copyWith(accion: onActualizaAplicacion, error: ''));
    });
  }
  Future<void> _handleAction(
    String actionName,
    Emitter<ConfigAppState> emit,
    Future<void> Function() actionBody,
  ) async {
    if (state.isWorkingAccion[actionName] == true) return;
    final newWorkingAccion = {...state.isWorkingAccion, actionName: true};
    emit(
      state.copyWith(isWorkingAccion: newWorkingAccion, accion: '', error: ''),
    );
    try {
      emit(state.copyWith(isWorking: true, accion: actionName, error: ''));
      await actionBody();
    } catch (error, stackTrace) {
      await Sentry.captureException(error, stackTrace: stackTrace);
      log('Error ($actionName): ${error.toString()}');
      emit(state.copyWith(error: error.toString(), accion: actionName));
    } finally {
      final doneWorkingAccion = {...state.isWorkingAccion, actionName: false};
      emit(
        state.copyWith(
          isWorking: false,
          isWorkingAccion: doneWorkingAccion,
          accion: actionName,
        ),
      );
    }
  }
}
