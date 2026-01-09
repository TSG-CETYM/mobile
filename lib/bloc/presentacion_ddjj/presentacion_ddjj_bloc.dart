import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:flutter_data_cloud_provider/flutter_data_cloud_provider.dart';
import 'package:http/http.dart' as http;
import 'package:api_rest_flutter_mobile/api_rest.dart';
import 'package:api_rest_flutter_mobile/util/utils_data_api_rest.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:flutter_models_provider/model/objectbox/coleccion_objectbox_model.dart';
import 'package:flutter_utils_providers/flutter_utils_providers.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:yerba_mate_app/global/environment.dart';
part 'presentacion_ddjj_event.dart';
part 'presentacion_ddjj_state.dart';
part 'presentacion_ddjj_func.dart';
class PresentacionDDJJBloc
    extends Bloc<PresentacionDDJJEvent, PresentacionDDJJState> {
  static const String blocOnInitPresentacionDDJJ = 'OnInitPresentacionDDJJ';
  static const String blocOnGeneracionCertificado = 'OnGeneracionCertificado';
  static const String blocOnLeeDDJJProduccionPrimaria =
      'OnLeeDDJJProduccionPrimaria';
  final ApiRest apiRest;
  final UtilsDataApiRest utilsDataApiRest;
  PresentacionDDJJBloc({
    required this.apiRest,
    required this.utilsDataApiRest,
  }) : super(PresentacionDDJJState()) {
    on<OnInitPresentacionDDJJ>(_onInitPresentacionDDJJ);
    on<OnGeneracionCertificado>(_onGeneracionCertificado);
    on<OnLeeDDJJProduccionPrimaria>(_onLeeDDJJProduccionPrimaria);
  }
  Future<void> _onInitPresentacionDDJJ(
      OnInitPresentacionDDJJ event, Emitter<PresentacionDDJJState> emit) async {
    try {
      emit(state.copyWith(
        isWorking: true,
        error: '',
        msj: '',
        accion: blocOnInitPresentacionDDJJ,
      ));
      final esquemaDDJJ = await apiRest.obtieneEsquema(
          valor: Environment.coleccionDdjjProductorPrimario);
      final esquemaDocumentoUsuario = await apiRest.obtieneEsquema(
          valor: Environment.coleccionDocumentosUsuario);
      emit(state.copyWith(
        isWorking: false,
        esquemaDDJJ: esquemaDDJJ,
        esquemaDocumentoUsuario: esquemaDocumentoUsuario,
        error: '',
        msj: '',
        accion: blocOnInitPresentacionDDJJ,
      ));
    } catch (error, stackTrace) {
      await Sentry.captureException(error, stackTrace: stackTrace);
      emit(state.copyWith(
        isWorking: false,
        error: error.toString(),
        msj: '',
        accion: blocOnInitPresentacionDDJJ,
      ));
    }
  }
  Future<void> _handleAction(
    String actionName,
    Emitter<PresentacionDDJJState> emit,
    Future<void> Function() actionBody,
  ) async {
    if (state.isWorkingAccion[actionName] == true) return;
    final newWorkingAccion = {...state.isWorkingAccion, actionName: true};
    emit(state.copyWith(
      isWorkingAccion: newWorkingAccion,
      accion: '',
      error: '',
      msj: '',
    ));
    try {
      emit(state.copyWith(
        isWorking: true,
        accion: actionName,
        error: '',
        msj: '',
      ));
      await actionBody();
    } catch (error, stackTrace) {
      await Sentry.captureException(error, stackTrace: stackTrace);
      log('Error ($actionName): ${error.toString()}');
      emit(state.copyWith(
        error: error.toString(),
        msj: '',
        accion: actionName,
      ));
    } finally {
      final doneWorkingAccion = {...state.isWorkingAccion, actionName: false};
      emit(state.copyWith(
        isWorking: false,
        isWorkingAccion: doneWorkingAccion,
        accion: actionName,
      ));
    }
  }
  Future<void> _onGeneracionCertificado(OnGeneracionCertificado event,
      Emitter<PresentacionDDJJState> emit) async {
    await _handleAction(blocOnGeneracionCertificado, emit, () async {
      final respCertificado = await _generarCertificado({
        "pdf": await _dataPDF(
            idDdjjProductorPrimario: event.idDdjjProductorPrimario),
        "documentosUsuario": {
          "origen": {
            "coleccion": Environment.coleccionDdjjProductorPrimario,
            "idServer": event.idDdjjProductorPrimario,
          }
        }
      });
      String urlCertificadoFirmada = '';
      if (respCertificado[EnvironmentApiRest.data].isNotEmpty) {
        final data = respCertificado[EnvironmentApiRest.data].first;
        final dataImagen = FlutterUtilsProvider.determinaValorCampo(
                ['data', 'urlAdjunto'], data) ??
            '';
        if (dataImagen is String) {
          if (dataImagen.isNotEmpty) {
            Map<String, dynamic> dataImg = {...jsonDecode(dataImagen)};
            urlCertificadoFirmada = dataImg.values.first;
          }
        }
        if (dataImagen is Map) {
          if (dataImagen.isNotEmpty) {
            urlCertificadoFirmada = dataImagen.values.first;
          }
        }
        await apiRest.cloudDb.eliminaCacheInCacheShpProvider(
            Environment.coleccionDdjjProductorPrimario);
        await apiRest.cloudDb.eliminaCacheInCacheShpProvider(
            Environment.coleccionDocumentosUsuario);
      }
      emit(state.copyWith(
        error: '',
        dataCertificado: respCertificado,
        urlCertificadoFirmada: urlCertificadoFirmada,
        accion: blocOnGeneracionCertificado,
      ));
    });
  }
  Future<void> _onLeeDDJJProduccionPrimaria(OnLeeDDJJProduccionPrimaria event,
      Emitter<PresentacionDDJJState> emit) async {
    await _handleAction(blocOnLeeDDJJProduccionPrimaria, emit, () async {
      await apiRest.cloudDb.eliminaCacheInCacheShpProvider(
          Environment.coleccionDdjjProductorPrimario);
      await apiRest.cloudDb.eliminaCacheInCacheShpProvider(
          Environment.coleccionDocumentosUsuario);
      final ddjProduccionPrimaria = {
        ...await utilsDataApiRest.leerRegistroData(
          value: event.idDdjjProductorPrimario,
          key: TipoId.idServer.name,
          coleccion: Environment.coleccionDdjjProductorPrimario,
        )
      };
      final resp = await _verificaSiPoseeArchivo(
          ddjProduccionPrimaria[EnvironmentApiRest.idServer]);
      emit(state.copyWith(
        error: '',
        poseeDeclaracionDDJJFirmada: resp.isNotEmpty,
        data: ddjProduccionPrimaria,
        msj: 'Se termino el proceso de lectura de la Declaracion Jurada',
        accion: blocOnLeeDDJJProduccionPrimaria,
      ));
    });
  }
}
