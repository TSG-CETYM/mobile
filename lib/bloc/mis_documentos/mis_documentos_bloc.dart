import 'dart:convert';
import 'dart:developer';
import 'package:flutter_data_cloud_provider/flutter_data_cloud_provider.dart';
import 'package:flutter_models_provider/model/paginado_model.dart';
import 'package:flutter_utils_providers/flutter_utils_providers.dart';
import 'package:http/http.dart' as http;
import 'package:api_rest_flutter_mobile/api_rest.dart';
import 'package:api_rest_flutter_mobile/util/utils_data_api_rest.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:yerba_mate_app/global/environment.dart';
import 'package:yerba_mate_app/init_config.dart';
part 'mis_documentos_event.dart';
part 'mis_documentos_state.dart';
part 'mis_documentos_func.dart';

enum TipoArchivo { pdf, imagen }

class ArchivoModel {
  String idServer;
  String nombreArchivo;
  String urlArchivo;
  Uint8List archivo;
  TipoArchivo tipoArchivo;
  bool isLoading;
  bool errorCarga;
  String fecha;
  ArchivoModel({
    required this.idServer,
    required this.archivo,
    this.nombreArchivo = '',
    this.urlArchivo = '',
    this.tipoArchivo = TipoArchivo.pdf,
    this.isLoading = true,
    this.errorCarga = false,
    this.fecha = '',
  });
}

class MisDocumentosBloc extends Bloc<MisDocumentosEvent, MisDocumentosState> {
  static const String blocOnInitMisDocumentos = 'OnInitMisDocumentos';
  static const String blocOnObtieneMisDocumentos = 'OnObtieneMisDocumentos';
  static const String blocOnActualizarInformacionRegistro =
      'OnActualizarInformacionRegistro';
  static const String blocOnObtieneArchivosRegistro =
      'OnObtieneArchivosRegistro';
  final ApiRest apiRest;
  final UtilsDataApiRest utilsDataApiRest;
  final config = InitConfig();
  MisDocumentosBloc({required this.apiRest, required this.utilsDataApiRest})
    : super(MisDocumentosState()) {
    on<OnInitMisDocumentos>((event, emit) async {
      await apiRest.cloudDb.eliminaCacheInCacheShpProvider(
        Environment.coleccionDocumentosVigentes,
      );
      emit(
        state.copyWith(
          isWorking: false,
          error: '',
          msj: '',
          lstArchivos: [],
          idArchivoActualizado: '',
          esquemaDocumentos: {},
          dataArchivoRegistro: {},
          esquemaArchivosRegistro: {},
          paginado: PaginadoModel(coleccion: ''),
          accion: blocOnInitMisDocumentos,
        ),
      );
    });
    on<OnObtienerMisDocumentos>(_onObtenerMisDocumentos);
    on<OnObtenerArchivosRegistro>(_onObtenerArchivosRegistro);
    on<OnActualizaInformacionArchivoModel>(_onActualizaInformacionArchivoModel);
  }
  Future<void> _onObtenerMisDocumentos(
    OnObtienerMisDocumentos event,
    Emitter<MisDocumentosState> emit,
  ) async {
    await _handleAction(blocOnObtieneMisDocumentos, emit, () async {
      Map<String, dynamic> params;
      int limit;
      PaginadoModel paginacionModel;
      int skipActual;
      List<List<String>> argsLocalBD;
      Map<String, dynamic> esquema = {...state.esquemaDocumentos};
      if (esquema.isEmpty) {
        esquema = await apiRest.obtieneEsquema(
          valor: Environment.coleccionDocumentosVigentes,
        );
      }
      event.params['${EnvironmentApiRest.data}.${Environment.misDocumentosKeyIdUsuario}'] =
          config.idColeccionAuth;
      event.params[EnvironmentApiRest.limit] = 10;
      (
        :params,
        :limit,
        :paginacionModel,
        :skipActual,
        :argsLocalBD,
      ) = await utilsDataApiRest.establecerParametrosConsulta(
        esquema: esquema,
        paramsConsulta: event.params,
        avanPage: event.avanPage,
        paginado: state.paginado,
        soloColeccionesOrigen: false,
        origenColeccion: Environment.origenColeccion,
        operador: event.operador,
      );
      params = consultaPersonalizada(params, event.consultaPersonalizada);
      final (:rtaConsultaApi, :lstData) = await utilsDataApiRest
          .obtenerDataBloc(
            ordenar: jsonEncode({EnvironmentApiRest.creadoEl: -1}),
            esquema: esquema,
            params: params,
            limit: limit,
            skipActual: skipActual,
            argsLocalBD: argsLocalBD,
            coleccion: Environment.coleccionDocumentosVigentes,
          );
      paginacionModel = paginacionModel.copyWith(
        params: event.params,
        limit: limit,
        totalItems: rtaConsultaApi[EnvironmentApiRest.totalItems],
        subTotal: (limit * skipActual) + lstData.length,
        skip: (rtaConsultaApi[EnvironmentApiRest.data].isNotEmpty)
            ? skipActual
            : null,
      );
      final lstDataActualizada = utilsDataApiRest.formateaRespuesta(
        lstData,
        esquema,
      );
      List<ArchivoModel> lstArchivos = [...state.lstArchivos];
      for (final registro in lstDataActualizada) {
        Map<String, dynamic>? urlArchivo =
            FlutterUtilsProvider.determinaValorCampo([
              EnvironmentApiRest.data,
              'url',
            ], registro);
        if (urlArchivo != null && urlArchivo.isNotEmpty) {
          if (lstArchivos.any(
            (element) =>
                element.idServer == registro[EnvironmentApiRest.idServer],
          )) {
            continue;
          }
          lstArchivos.add(
            ArchivoModel(
              idServer: registro[EnvironmentApiRest.idServer],
              archivo: Uint8List(0),
              fecha: registro[EnvironmentApiRest.creadoEl],
              urlArchivo: urlArchivo.values.first,
              nombreArchivo: urlArchivo.keys.first,
            ),
          );
        }
      }
      _descargarArchivos(lstDataActualizada);
      emit(
        state.copyWith(
          lstArchivos: lstArchivos,
          esquemaDocumentos: esquema,
          paginado: paginacionModel,
          error: '',
          accion: blocOnObtieneMisDocumentos,
        ),
      );
    });
  }

  Future<void> _onObtenerArchivosRegistro(
    OnObtenerArchivosRegistro event,
    Emitter<MisDocumentosState> emit,
  ) async {
    await _handleAction(blocOnObtieneArchivosRegistro, emit, () async {
      Map<String, dynamic> params;
      int limit;
      int skipActual;
      PaginadoModel paginacionModel;
      List<List<String>> argsLocalBD;
      Map<String, dynamic> esquema = {...state.esquemaArchivosRegistro};
      if (esquema.isEmpty) {
        esquema = await apiRest.obtieneEsquema(
          valor: Environment.coleccionValidacionIdentidad,
        );
      }
      event.params['${EnvironmentApiRest.data}.${Environment.misDocumentosKeyIdUsuario}'] =
          config.idColeccionAuth;
      (
        :params,
        :limit,
        :paginacionModel,
        :skipActual,
        :argsLocalBD,
      ) = await utilsDataApiRest.establecerParametrosConsulta(
        esquema: esquema,
        paramsConsulta: event.params,
        avanPage: event.avanPage,
        paginado: state.paginado,
        soloColeccionesOrigen: false,
        origenColeccion: Environment.origenColeccion,
        operador: event.operador,
      );
      debugPrint('limit antes de setear params: $limit $skipActual');

      params = consultaPersonalizada(params, event.consultaPersonalizada);
      final (:rtaConsultaApi, :lstData) = await utilsDataApiRest
          .obtenerDataBloc(
            esquema: esquema,
            params: params,
            limit: 1,
            skipActual: 0,
            ordenar: jsonEncode({EnvironmentApiRest.creadoEl: -1}),
            argsLocalBD: argsLocalBD,
            coleccion: Environment.coleccionValidacionIdentidad,
          );
      final lstDataActualizada = utilsDataApiRest.formateaRespuesta(
        lstData,
        esquema,
      );
      Map<String, dynamic> dataArchivoRegistro = {};
      if (lstDataActualizada.isNotEmpty) {
        dataArchivoRegistro = lstDataActualizada[0];
      } else {
        dataArchivoRegistro = {
          ...FlutterUtilsProvider.generaMapaConCampos(esquema, false),
        };
      }
      emit(
        state.copyWith(
          esquemaImagenesRegistro: esquema,
          dataArchivoRegistro: dataArchivoRegistro,
          paginado: paginacionModel,
          error: '',
          accion: blocOnObtieneArchivosRegistro,
        ),
      );
    });
  }

  Future<void> _handleAction(
    String actionName,
    Emitter<MisDocumentosState> emit,
    Future<void> Function() actionBody,
  ) async {
    if (state.isWorkingAccion[actionName] == true) return;
    final newWorkingAccion = {...state.isWorkingAccion, actionName: true};
    emit(
      state.copyWith(
        isWorkingAccion: newWorkingAccion,
        accion: '',
        error: '',
        msj: '',
      ),
    );
    try {
      emit(
        state.copyWith(isWorking: true, accion: actionName, error: '', msj: ''),
      );
      await actionBody();
    } catch (error, stackTrace) {
      await Sentry.captureException(error, stackTrace: stackTrace);
      log('Error ($actionName): ${error.toString()}');
      emit(
        state.copyWith(error: error.toString(), msj: '', accion: actionName),
      );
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

  Future<void> _onActualizaInformacionArchivoModel(
    OnActualizaInformacionArchivoModel event,
    Emitter<MisDocumentosState> emit,
  ) async {
    List<ArchivoModel> lstArchivos = [...state.lstArchivos];
    final index = lstArchivos.indexWhere(
      (element) => element.idServer == event.archivo.idServer,
    );
    if (index != -1) {
      await _handleAction(blocOnActualizarInformacionRegistro, emit, () async {
        ArchivoModel archivo = lstArchivos[index];
        archivo.archivo = event.archivo.archivo;
        archivo.isLoading = false;
        archivo.errorCarga = event.archivo.errorCarga;
        lstArchivos[index] = archivo;
        emit(
          state.copyWith(
            idArchivoActualizado: event.archivo.idServer,
            lstArchivos: lstArchivos,
            error: '',
            msj: 'Se copió el link',
            accion: blocOnActualizarInformacionRegistro,
          ),
        );
      });
    }
  }
}
