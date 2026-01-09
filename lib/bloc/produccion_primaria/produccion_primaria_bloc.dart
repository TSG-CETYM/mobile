import 'dart:convert';
import 'dart:developer';
import 'package:flutter_data_cloud_provider/flutter_data_cloud_provider.dart';
import 'package:api_rest_flutter_mobile/api_rest.dart';
import 'package:api_rest_flutter_mobile/util/utils_data_api_rest.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:flutter_models_provider/model/objectbox/coleccion_objectbox_model.dart';
import 'package:flutter_models_provider/model/paginado_model.dart';
import 'package:flutter_utils_providers/flutter_utils_providers.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:yerba_mate_app/data/data_provider.dart';
import 'package:yerba_mate_app/global/environment.dart';
part 'produccion_primaria_event.dart';
part 'produccion_primaria_state.dart';
part 'produccion_primaria_func.dart';
class ProduccionPrimariaBloc
    extends Bloc<ProduccionPrimariaEvent, ProduccionPrimariaState> {
  static const String blocOnInitCertificadoProduccionPrimaria =
      'OnInitCertificadoProduccionPrimaria';
  static const String blocOnGeneracionCertificado = 'OnGeneracionCertificado';
  static const String blocOnLeeCertificadoProduccionPrimaria =
      'OnLeeCertificadoProduccionPrimaria';
  static const String blocOnObtenerLstProduccionPrimaria =
      'OnObtenerLstProduccionPrimaria';
  final ApiRest apiRest;
  final UtilsDataApiRest utilsDataApiRest;
  ProduccionPrimariaBloc({
    required this.apiRest,
    required this.utilsDataApiRest,
  }) : super(ProduccionPrimariaState()) {
    on<OnInitCertificadoProduccionPrimaria>(
        _onInitCertificadoProduccionPrimaria);
    on<OnObtenerLstProduccionPrimaria>(_onObtenerLstProduccionPrimaria);
    on<OnGeneracionCertificado>(_onGeneracionCertificado);
    on<OnLeeCertificadoProduccionPrimaria>(_onLeeCertificadoProduccionPrimaria);
    on<OnSincrornizarData>(_onSincronizarData);
  }
  Future<void> _onInitCertificadoProduccionPrimaria(
      OnInitCertificadoProduccionPrimaria event,
      Emitter<ProduccionPrimariaState> emit) async {
    try {
      emit(state.copyWith(
        isWorking: true,
        error: '',
        msj: '',
        accion: blocOnInitCertificadoProduccionPrimaria,
      ));
      final esquemaProduccionPrimaria = await apiRest.obtieneEsquema(
          valor: Environment.coleccionProduccionPrimaria);
      final esquemaDocumentoUsuario = await apiRest.obtieneEsquema(
          valor: Environment.coleccionDocumentosUsuario);
      final esquemaDocumentoVigentes = await apiRest.obtieneEsquema(
          valor: Environment.coleccionDocumentosVigentes);
      emit(state.copyWith(
        isWorking: false,
        esquemaProduccionPrimaria: esquemaProduccionPrimaria,
        esquemaDocumentoUsuario: esquemaDocumentoUsuario,
        esquemaDocumentosVigentes: esquemaDocumentoVigentes,
        error: '',
        msj: '',
        accion: blocOnInitCertificadoProduccionPrimaria,
      ));
    } catch (error, stackTrace) {
      await Sentry.captureException(error, stackTrace: stackTrace);
      emit(state.copyWith(
        isWorking: false,
        error: error.toString(),
        msj: '',
        accion: blocOnInitCertificadoProduccionPrimaria,
      ));
    }
  }
  Future<void> _handleAction(
    String actionName,
    Emitter<ProduccionPrimariaState> emit,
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
  Future<void> _onObtenerLstProduccionPrimaria(
      OnObtenerLstProduccionPrimaria event,
      Emitter<ProduccionPrimariaState> emit) async {
    await _handleAction(blocOnObtenerLstProduccionPrimaria, emit, () async {
      await apiRest.cloudDb.eliminaCacheInCacheShpProvider(
        Environment.coleccionProduccionPrimaria,
      );
      final lstPartidasInmobiliarias =
          await _obtenerListaProduccionesPrimarias();
      final Map<String, dynamic> query = {
        'consulta': jsonEncode({
          '\$and': [
            {'data.idUsuario': apiRest.cloudDb.dataShpProvider.idColeccionAuth},
            if (lstPartidasInmobiliarias.isNotEmpty)
              {
                '_id': {
                  '\$in': [...lstPartidasInmobiliarias],
                }
              }
          ]
        })
      };
      final (:rtaConsultaApi, :lstData) =
          await utilsDataApiRest.obtenerDataBloc(
        esquema: state.esquemaProduccionPrimaria,
        params: query,
        limit: 999,
        skipActual: 0,
        argsLocalBD: [[], [], []],
        coleccion: Environment.coleccionProduccionPrimaria,
      );
      final lstDataActualizada = utilsDataApiRest.formateaRespuesta(
        lstData,
        state.esquemaProduccionPrimaria,
      );
      emit(state.copyWith(
        error: '',
        lstData: lstDataActualizada,
        msj: 'Se obtuvo la lista de producciones primarias',
        accion: blocOnObtenerLstProduccionPrimaria,
      ));
    });
  }
  Future<void> _onSincronizarData(
      OnSincrornizarData event, Emitter<ProduccionPrimariaState> emit) async {
    await _handleAction(blocOnObtenerLstProduccionPrimaria, emit, () async {
      await apiRest.cloudDb.eliminaCacheInCacheShpProvider(
        Environment.coleccionProduccionPrimaria,
      );
      emit(state.copyWith(
        error: '',
        msj: 'Se sincronizo la produccion primaria',
        accion: blocOnObtenerLstProduccionPrimaria,
      ));
      add(OnObtenerLstProduccionPrimaria());
    });
  }
  Future<void> _onGeneracionCertificado(OnGeneracionCertificado event,
      Emitter<ProduccionPrimariaState> emit) async {
    await _handleAction(blocOnGeneracionCertificado, emit, () async {
      await DataProvider.puedeGenerarCertificados(
          idUsuario: event.idColeccionAuth, utilsDataApiRest: utilsDataApiRest);
      final datProduccionPrimaria = await _leeById(
        coleccion: Environment.coleccionProduccionPrimaria,
        id: event.idProduccionPrimaria,
      );
      final dataPartida = await _leeById(
        coleccion: Environment.coleccionPartidaInmobiliaria,
        id: datProduccionPrimaria['idPartidaInmobiliaria'],
        verificaEstado: true,
      );
      final nombreCertificado = dataPartida['descripcion'] != null
          ? '${dataPartida['descripcion']} certificado de produccion primaria'
          : 'Certificado de Produccion Primaria';
      final respCertificado = await _generarCertificado({
        "pdf": await _dataPDF(
            datProduccionPrimaria: datProduccionPrimaria,
            dataPartida: dataPartida),
        "documentosUsuario": {
          "origen": {
            "coleccion": Environment.coleccionProduccionPrimaria,
            "idServer": event.idProduccionPrimaria,
          }
        },
        'idPartidaInmobiliaria': datProduccionPrimaria['idPartidaInmobiliaria'],
        'nombreCertificado': nombreCertificado,
      });
      String nombreCertificadoFirmada = '';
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
            nombreCertificadoFirmada = dataImg.keys.first;
          }
        }
        if (dataImagen is Map) {
          if (dataImagen.isNotEmpty) {
            urlCertificadoFirmada = dataImagen.values.first;
            nombreCertificadoFirmada = dataImagen.keys.first;
          }
        }
        await apiRest.cloudDb.eliminaCacheInCacheShpProvider(
            Environment.coleccionProduccionPrimaria);
        await apiRest.cloudDb.eliminaCacheInCacheShpProvider(
            Environment.coleccionDocumentosUsuario);
        await apiRest.cloudDb.eliminaCacheInCacheShpProvider(
            Environment.coleccionDocumentosVigentes);
      }
      emit(state.copyWith(
        error: '',
        urlCertificadoFirmada: urlCertificadoFirmada,
        nombreCertificadoFirmada: nombreCertificadoFirmada,
        dataCertificado: respCertificado,
        accion: blocOnGeneracionCertificado,
      ));
    });
    add(OnObtenerLstProduccionPrimaria());
  }
  Future<void> _onLeeCertificadoProduccionPrimaria(
      OnLeeCertificadoProduccionPrimaria event,
      Emitter<ProduccionPrimariaState> emit) async {
    await _handleAction(blocOnLeeCertificadoProduccionPrimaria, emit, () async {
      await apiRest.cloudDb.eliminaCacheInCacheShpProvider(
          Environment.coleccionProduccionPrimaria);
      await apiRest.cloudDb.eliminaCacheInCacheShpProvider(
          Environment.coleccionDocumentosUsuario);
      await apiRest.cloudDb.eliminaCacheInCacheShpProvider(
          Environment.coleccionDocumentosVigentes);
      final produccionPrimaria = {
        ...await utilsDataApiRest.leerRegistroData(
          value: event.idProduccionPrimaria,
          key: TipoId.idServer.name,
          coleccion: Environment.coleccionProduccionPrimaria,
        )
      };
      final resp = await _verificaSiPoseeArchivo(
          produccionPrimaria[EnvironmentApiRest.idServer]);
      emit(state.copyWith(
        error: '',
        poseeCertificadoFirmada: resp.$1.isNotEmpty,
        urlCertificadoFirmada: resp.$1,
        nombreCertificadoFirmada: resp.$2,
        data: produccionPrimaria,
        msj:
            'Se termino el proceso de lectura del certificado de produccion primaria',
        accion: blocOnLeeCertificadoProduccionPrimaria,
      ));
    });
  }
}
