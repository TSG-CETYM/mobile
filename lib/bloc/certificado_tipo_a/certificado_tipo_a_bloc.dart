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
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:yerba_mate_app/data/data_provider.dart';
import 'package:yerba_mate_app/global/environment.dart';
part 'certificado_tipo_a_event.dart';
part 'certificado_tipo_a_state.dart';
part 'certificado_tipo_a_func.dart';

class CertificadoTipoABloc
    extends Bloc<CertificadoTipoAEvent, CertificadoTipoAState> {
  static const String blocOnInitCertificadoTipoA = 'CertificadoTipoA';
  static const String blocOnGeneracionCertificado = 'OnGeneracionCertificado';
  final ApiRest apiRest;
  final UtilsDataApiRest utilsDataApiRest;
  CertificadoTipoABloc({required this.apiRest, required this.utilsDataApiRest})
    : super(CertificadoTipoAState()) {
    on<OnInitCertificadoTipoA>(_onInitCertificadoTipoA);
    on<OnGeneracionCertificado>(_onGeneracionCertificado);
  }
  Future<void> _onInitCertificadoTipoA(
    OnInitCertificadoTipoA event,
    Emitter<CertificadoTipoAState> emit,
  ) async {
    try {
      emit(
        state.copyWith(
          isWorking: true,
          error: '',
          accion: blocOnInitCertificadoTipoA,
          lstActividadesVinculadas: [],
        ),
      );
      final esquemaDocumentosVigentes = await apiRest.obtieneEsquema(
        valor: Environment.coleccionDocumentosVigentes,
      );
      final lstActividadesVinculadas =
          await _obtenerActividadesVinculadasParaCertificar(
            esquemaDocumentosVigentes,
          );
      emit(
        state.copyWith(
          isWorking: false,
          esquemaDocumentoVigentes: esquemaDocumentosVigentes,
          lstActividadesVinculadas: lstActividadesVinculadas,
          error: '',
          accion: blocOnInitCertificadoTipoA,
        ),
      );
    } catch (error, stackTrace) {
      await Sentry.captureException(error, stackTrace: stackTrace);
      emit(
        state.copyWith(
          isWorking: false,
          error: error.toString(),
          accion: blocOnInitCertificadoTipoA,
        ),
      );
    }
  }

  Future<void> _handleAction(
    String actionName,
    Emitter<CertificadoTipoAState> emit,
    Future<void> Function() actionBody,
  ) async {
    if (state.isWorkingAccion[actionName] == true) return;
    final newWorkingAccion = {...state.isWorkingAccion, actionName: true};
    emit(
      state.copyWith(
        isWorkingAccion: newWorkingAccion,
        accion: '',
        error: '',
        detalleError: '',
      ),
    );
    try {
      emit(state.copyWith(isWorking: true, accion: actionName, error: ''));
      await actionBody();
    } catch (error, stackTrace) {
      log('Error ($actionName): ${error.toString()}');
      await Sentry.captureException(error, stackTrace: stackTrace);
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

  Future<void> _onGeneracionCertificado(
    OnGeneracionCertificado event,
    Emitter<CertificadoTipoAState> emit,
  ) async {
    await _handleAction(blocOnGeneracionCertificado, emit, () async {
      await DataProvider.puedeGenerarCertificados(
        idUsuario: event.idColeccionAuth,
        utilsDataApiRest: utilsDataApiRest,
      );
      final respCertificado = await _generarCertificado({
        ...await _dataPDF(
          lstActividadesVinculadas: event.lstActividadesVinculadas,
        ),
        "documentosUsuario": {
          "origen": {
            "coleccion": Environment.coleccionCertificadoA,
            "idServer": '',
          },
        },
        'nombreCertificado': 'Certificado A',
      });
      String error = '';
      String detalleError = '';
      if (!respCertificado.containsKey(EnvironmentApiRest.dataOk)) {
        error =
            'Error al procesar el certificado tipo A: ${respCertificado[EnvironmentApiRest.error]}';
        if (respCertificado.containsKey(EnvironmentApiRest.data) &&
            respCertificado[EnvironmentApiRest.data].isNotEmpty) {
          final data = FlutterUtilsProvider.determinaValorCampo([
            EnvironmentApiRest.error,
            'message',
          ], respCertificado[EnvironmentApiRest.data].first);
          final dataDetalle = FlutterUtilsProvider.determinaValorCampo([
            EnvironmentApiRest.error,
            'errors',
          ], respCertificado[EnvironmentApiRest.data].first);
          if (data != null && data.isNotEmpty) {
            error = data;
          }
          if (dataDetalle != null && dataDetalle.isNotEmpty) {
            if (dataDetalle is List) {
              detalleError = dataDetalle.join(' ');
            } else {
              detalleError = '$dataDetalle';
            }
          }
        }
        emit(
          state.copyWith(
            error: error,
            detalleError: detalleError,
            accion: blocOnGeneracionCertificado,
          ),
        );
        return;
      }
      Map<String, dynamic> dataCertificado = {};
      if (respCertificado[EnvironmentApiRest.data].isNotEmpty) {
        final data = respCertificado[EnvironmentApiRest.data].first;
        final dataImagen =
            FlutterUtilsProvider.determinaValorCampo([
              'data',
              'urlAdjunto',
            ], data) ??
            '';
        if (dataImagen is String) {
          if (dataImagen.isNotEmpty) {
            dataCertificado = {...jsonDecode(dataImagen)};
          }
        }
        if (dataImagen is Map) {
          if (dataImagen.isNotEmpty) {
            dataCertificado = {...dataImagen};
          }
        }
        await apiRest.cloudDb.eliminaCacheInCacheShpProvider(
          Environment.coleccionProduccionPrimaria,
        );
        await apiRest.cloudDb.eliminaCacheInCacheShpProvider(
          Environment.coleccionDocumentosUsuario,
        );
      }
      emit(
        state.copyWith(
          error: '',
          dataCertificado: dataCertificado,
          accion: blocOnGeneracionCertificado,
        ),
      );
    });
  }
}
