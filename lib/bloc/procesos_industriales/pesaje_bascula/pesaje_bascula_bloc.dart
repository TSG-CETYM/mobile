import 'dart:convert';
import 'dart:developer';
import 'package:api_rest_flutter_mobile/api_rest.dart';
import 'package:api_rest_flutter_mobile/util/utils_data_api_rest.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_data_cloud_provider/flutter_data_cloud_provider.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:flutter_models_provider/model/campo_esquema_model.dart';
import 'package:flutter_models_provider/model/objectbox/coleccion_objectbox_model.dart';
import 'package:flutter_models_provider/model/paginado_model.dart';
import 'package:flutter_utils_providers/flutter_utils_providers.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:yerba_mate_app/bloc/navegacion/navegacion_bloc.dart';
import 'package:yerba_mate_app/data/data_provider.dart';
import 'package:yerba_mate_app/global/environment.dart';
import 'package:yerba_mate_app/utils/download/download.dart';
part 'pesaje_bascula_event.dart';
part 'pesaje_bascula_state.dart';
part 'pesaje_bascula_func.dart';
class PesajeBasculaBloc extends Bloc<PesajeBasculaEvent, PesajeBasculaState> {
  static const String blocOnInitPesajeBascula = 'OnInitPesajeBascula';
  static const String blocOnNuevoPesajeBascula = 'OnNuevoPesajeBascula';
  static const String blocOnObtenerPesajeBascula = 'OnObtenerPesajeBascula';
  static const String blocOnEstableceTaraPesajeBascula =
      'OnEstableceTaraPesajeBascula';
  static const String blocOnValidaPesajeBascula = 'OnValidaPesajeBascula';
  static const String blocOnGuardarPesajeBascula = 'OnGuardarPesajeBascula';
  static const String blocOnSincronizarData = 'OnSincronizarData';
  static const String blocOnObtenerHistorialPesajeBascula =
      'OnObtenerHistorialPesajeBascula';
  static const String blocOnExportarHistorialCSV = 'OnExportarHistorialCSV';
  static const String blocOnLimpiarFiltroRegistroHistorial =
      'OnLimpiarFiltroRegistroHistorial';
  static const String blocOnBloquearRegistroPesajeBascula =
      'OnBloquearRegistroPesajeBascula';
  final ApiRest apiRest;
  final UtilsDataApiRest utilsDataApiRest;
  PesajeBasculaBloc({
    required this.apiRest,
    required this.utilsDataApiRest,
  }) : super(PesajeBasculaState()) {
    on<OnInitPesajeBascula>(_onInitPesajeBascula);
    on<OnNuevoPesajeBascula>(_onNuevoPesajeBascula);
    on<OnObtenerPesajeBascula>(_onObtenerPesajeBascula);
    on<OnEstableceTaraPesajeBascula>(_onEstableceTaraPesajeBascula);
    on<OnValidaPesajeBascula>(_onValidaPesajeBascula);
    on<OnGuardarPesajeBascula>(_onGuardarPesajeBascula);
    on<OnSincronizarData>(_onSincronizarData);
    on<OnObtenerHistorialPesajeBascula>(_onObtenerHistorialPesajeBascula);
    on<OnExportarHistorialCSV>(_onExportarHistorialCSV);
    on<OnLimpiarFiltroRegistroHistorial>(_onLimpiarFiltroRegistroHistorial);
    on<OnBloquearRegistroPesajeBascula>(_onBloquearRegistroPesajeBascula);
  }
  bool _checkColeccionIsSet(String actionName) {
    if (state.coleccion.isEmpty) {
      log('No se ha establecido la colección. Acción: $actionName');
      return false;
    }
    return true;
  }
  Future<void> _handleAction(
    String actionName,
    Emitter<PesajeBasculaState> emit,
    Future<void> Function() actionBody,
  ) async {
    if (state.isWorkingAccion[actionName] == true) return;
    final newWorkingAccion = {...state.isWorkingAccion, actionName: true};
    emit(state.copyWith(
      isWorkingAccion: newWorkingAccion,
      accion: '',
      error: '',
    ));
    try {
      emit(state.copyWith(
        isWorking: true,
        accion: actionName,
        error: '',
      ));
      await actionBody();
    } catch (error, stackTrace) {
      log('Error ($actionName): ${error.toString()}');
      await Sentry.captureException(error, stackTrace: stackTrace);
      emit(state.copyWith(
        error: error.toString(),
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
  Future<void> _onInitPesajeBascula(
    OnInitPesajeBascula event,
    Emitter<PesajeBasculaState> emit,
  ) async {
    await _handleAction(blocOnInitPesajeBascula, emit, () async {
      final esquema = await apiRest.obtieneEsquema(
        valor: Environment.coleccionRegistroPesaje,
      );
      final idRegistroPesaje = event.idRegistroPesaje;
      final isObtieneHistorialRegistroPesaje =
          event.isObtieneHistorialRegistroPesaje;
      await apiRest.cloudDb
          .eliminaCacheInCacheShpProvider(Environment.coleccionRegistroPesaje);
      emit(state.copyWith(
        coleccion: Environment.coleccionRegistroPesaje,
        idRegistroPesaje: idRegistroPesaje,
        isObtieneHistorial: isObtieneHistorialRegistroPesaje,
        idFuncionBackend: '',
        esquema: {...esquema},
        esquemaOriginal: {...esquema},
        data: <String, dynamic>{},
        lstData: [],
        error: '',
        msj: '',
        establecePesajeHV: false,
      ));
    });
  }
  Future<void> _onNuevoPesajeBascula(
    OnNuevoPesajeBascula event,
    Emitter<PesajeBasculaState> emit,
  ) async {
    if (!_checkColeccionIsSet(blocOnNuevoPesajeBascula)) return;
    await _handleAction(blocOnNuevoPesajeBascula, emit, () async {
      final perfilUsuarioLogueado =
          DataProvider.determinaPerfilUsuario(event.usuarioAuth);
      if (!perfilUsuarioLogueado.contains(PerfilUsuario.secadero.valor)) {
        throw Exception(
          'El Usuario Logueado no tiene un perfil válido para Pesar Hoja Verde (no es Secadero).',
        );
      }
      final Map<String, dynamic> data = {
        ...FlutterUtilsProvider.generaMapaConCampos(
          state.esquemaOriginal,
          true,
          true,
          [],
          apiRest.cloudDb.dataShpProvider,
        ),
      };
      FlutterUtilsProvider.actualizarValorInData(
        FlutterUtilsProvider.descomponerKey(
            Environment.registroPesajeIdAdministrador),
        data[EnvironmentApiRest.data],
        apiRest.cloudDb.dataShpProvider.idColeccionAuth,
      );
      await DataProviderFunc.establecePlantaProcesamientoPredeterminada(
          data: data,
          utilsDataApiRest: utilsDataApiRest,
          keyPlantaProcesamiento: Environment.registroPesajeIdSecadero,
          keyDeposito: Environment.registroPesajeIdDeposito,
          perfilUsuario: PerfilUsuario.secadero,
          idUsuarioVinculado: apiRest.cloudDb.dataShpProvider.idColeccionAuth);
      await utilsDataApiRest.obtenerDataAdicionalRegistro(
        state.esquemaOriginal,
        data[EnvironmentApiRest.data],
      );
      data[EnvironmentApiRest.coleccion] = state.coleccion;
      final esquemaFormulario = await obtenerEsquemaFormularioDinamico(
          VistasApp.pesajeBascula.idFormulario);
      final esquemaCombinado = conbinaEsquemas(
        esquema: _creeaCopiaEsquema(state.esquemaOriginal),
        esquemaFormularioDinamico: esquemaFormulario,
      );
      emit(state.copyWith(
        esquema: esquemaCombinado,
        data: data,
        establecePesajeHV: false,
      ));
    });
  }
  Future<void> _onObtenerPesajeBascula(
    OnObtenerPesajeBascula event,
    Emitter<PesajeBasculaState> emit,
  ) async {
    await _handleAction(blocOnObtenerPesajeBascula, emit, () async {
      Map<String, dynamic> params = {};
      PaginadoModel paginado = state.paginado;
      final idRegistroPesaje = state.idRegistroPesaje;
      final filtrosAplicar = <String, dynamic>{
        'fDesde':
            DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
        'fHasta': DateTime.now().add(const Duration(days: 1)).toIso8601String(),
      };
      int skipActual = FlutterUtilsProvider.determinaSkipActual(
          avanPage: event.avanPage,
          skipActual: paginado.skip,
          limit: paginado.limit,
          totalItems: paginado.totalItems);
      params['consulta'] = json.encode({
        EnvironmentApiRest.estado: EstadoRegistro.activo.valor,
      });
      final respuesta = await obtenerRegistrosPesajes(
        esquema: state.esquemaOriginal,
        paginado: paginado,
        skipActual: skipActual,
        filtro: filtrosAplicar,
        estadoRegistro: EstadoRegistro.activo.valor,
      );
      List<Map<String, dynamic>> lstData =
          respuesta[EnvironmentApiRest.data] ?? [];
      if (idRegistroPesaje.isNotEmpty) {
        lstData.removeWhere((registro) =>
            registro[EnvironmentApiRest.idServer] == idRegistroPesaje);
      }
      int totalItems = respuesta[EnvironmentApiRest.totalItems] ?? 0;
      final updatedPaginado = paginado.copyWith(
        params: params,
        totalItems: totalItems,
        subTotal: (skipActual * paginado.limit) + lstData.length,
        skip: (lstData.isNotEmpty) ? skipActual : null,
      );
      emit(state.copyWith(
        lstData: lstData,
        paginado: updatedPaginado,
      ));
    });
  }
  Future<void> _onEstableceTaraPesajeBascula(
    OnEstableceTaraPesajeBascula event,
    Emitter<PesajeBasculaState> emit,
  ) async {
    await _handleAction(blocOnEstableceTaraPesajeBascula, emit, () async {
      final registroPesaje = await leeByIdRegistroPesaje(
        id: event.id,
      );
      if (registroPesaje.isEmpty) {
        throw 'No se encontró el registro de pesaje';
      }
      final dataPesaje = registroPesaje[EnvironmentApiRest.data];
      if (dataPesaje.isNotEmpty) {
        dataPesaje['fechaHoraPesaje'] =
            FlutterUtilsProvider.convertFromISODateTime(
                dataPesaje['fechaHoraPesaje']);
      }
      await utilsDataApiRest.obtenerDataAdicionalRegistro(
        state.esquemaOriginal,
        registroPesaje[EnvironmentApiRest.data],
      );
      final esquemaFormulario = await obtenerEsquemaFormularioDinamico(
          VistasApp.estableceTara.idFormulario);
      final esquemaCombinado = conbinaEsquemas(
        esquema: _creeaCopiaEsquema(state.esquemaOriginal),
        esquemaFormularioDinamico: esquemaFormulario,
      );
      emit(state.copyWith(
        esquema: esquemaCombinado,
        data: registroPesaje,
      ));
    });
  }
  Future<void> _onValidaPesajeBascula(
    OnValidaPesajeBascula event,
    Emitter<PesajeBasculaState> emit,
  ) async {
    if (!_checkColeccionIsSet(blocOnValidaPesajeBascula)) return;
    await _handleAction(blocOnValidaPesajeBascula, emit, () async {
      if (event.data.isEmpty) {
        throw Exception('No se ha establecido el valor de data');
      }
      final keys = [...event.streamValue.keys];
      utilsDataApiRest.actualizarEstructuraDatos(
        keys,
        '',
        event.data[EnvironmentApiRest.data],
        state.esquemaOriginal,
        event.streamValue,
        event.streamCampoValue,
      );
      final usuarioLogueado = await DataProvider.leeUsuario(
        utilsDataApiRest: utilsDataApiRest,
        idUsuario: apiRest.cloudDb.dataShpProvider.idColeccionAuth,
      );
      final perfilUsuarioLogueado = <String>[
        ...FlutterUtilsProvider.determinaValorCampo(
              FlutterUtilsProvider.descomponerKey(
                Environment.usuarioKeyPerfilUsuario,
              ),
              usuarioLogueado[EnvironmentApiRest.data],
            ) ??
            [],
      ];
      if (!perfilUsuarioLogueado.contains(PerfilUsuario.secadero.valor)) {
        throw Exception(
          'La persona logueada no tiene un perfil válido (Secadero) para realizar el Pesaje.',
        );
      }
      final idAdministrador = FlutterUtilsProvider.determinaValorCampo(
            FlutterUtilsProvider.descomponerKey(
                Environment.transaccionKeyIdAdministrador),
            event.data[EnvironmentApiRest.data],
          ) ??
          '';
      if (idAdministrador != apiRest.cloudDb.dataShpProvider.idColeccionAuth) {
        throw Exception('El Administrador establecido es incorrecto');
      }
      final validacion = {
        ...await utilsDataApiRest.validaDataInMap(
          esquema: state.esquemaOriginal,
          mapaActualizado: {...event.data[EnvironmentApiRest.data]},
        ),
      };
      final error = validacion.containsKey(EnvironmentApiRest.dataNOk)
          ? validacion[EnvironmentApiRest.error]
          : '';
      log('Error ($blocOnValidaPesajeBascula): $error');
      if (error.isNotEmpty) {
        emit(state.copyWith(error: error, data: null));
      } else {
        emit(state.copyWith(error: '', data: event.data));
      }
    });
  }
  Future<void> _onGuardarPesajeBascula(
    OnGuardarPesajeBascula event,
    Emitter<PesajeBasculaState> emit,
  ) async {
    if (!_checkColeccionIsSet(blocOnGuardarPesajeBascula)) return;
    await _handleAction(blocOnGuardarPesajeBascula, emit, () async {
      if (state.data.isEmpty) {
        throw Exception('No se ha establecido el valor de data');
      }
      final data = {...state.data};
      final dataToObjBox = ColeccionObjBox(
        coleccion: state.coleccion,
        idServer: data[EnvironmentApiRest.idServer],
        idMobile: data[EnvironmentApiRest.idMobile],
        data: jsonEncode(data[EnvironmentApiRest.data]),
        dataOriginal: data[EnvironmentApiRest.dataOriginal],
        estado: data[EnvironmentApiRest.estado],
        creadoEl: data[EnvironmentApiRest.creadoEl],
        idAuth: data[EnvironmentApiRest.idAuth],
        coleccionAuth: Environment.origenColeccion,
        eTransfer: data[EnvironmentApiRest.eTransfer],
      );
      Map<String, dynamic> response = {};
      final establecePesajeHv = (dataToObjBox.idServer.isNotEmpty);
      if (dataToObjBox.idServer.isEmpty) {
        response = await apiRest.guardar(
          data: dataToObjBox,
          versionData: '1',
          idFuncionBackend: '',
        );
      } else {
        response = await apiRest.actualizar(
          data: dataToObjBox,
          versionData: '1',
          idFuncionBackend: '',
        );
      }
      if (!response.containsKey(EnvironmentApiRest.dataOk)) {
        throw Exception(response[EnvironmentApiRest.error]);
      }
      emit(state.copyWith(
        data: data,
        establecePesajeHV: establecePesajeHv,
        msj: 'Registro guardado correctamente',
      ));
    });
  }
  Future<void> _onSincronizarData(
      OnSincronizarData event, Emitter<PesajeBasculaState> emit) async {
    await _handleAction(blocOnObtenerPesajeBascula, emit, () async {
      await apiRest.cloudDb.eliminaCacheInCacheShpProvider(
        Environment.coleccionRegistroPesaje,
      );
      emit(state.copyWith(
        error: '',
        filtros: {},
        msj: 'Sincronización realizada con éxito',
        accion: blocOnObtenerPesajeBascula,
      ));
      add(OnObtenerPesajeBascula(
        avanPage: AvanPage.initial,
        params: {},
      ));
    });
  }
  Future<void> _onObtenerHistorialPesajeBascula(
    OnObtenerHistorialPesajeBascula event,
    Emitter<PesajeBasculaState> emit,
  ) async {
    await _handleAction(blocOnObtenerHistorialPesajeBascula, emit, () async {
      Map<String, dynamic> params = {};
      PaginadoModel paginado = state.paginado;
      Map<String, dynamic> filtrosAplicar = {};
      if (event.preservarFiltrosExistentes) {
        state.filtros.forEach((key, value) {
          filtrosAplicar[key] = value;
        });
        filtrosAplicar.addAll(event.filtros);
      } else {
        filtrosAplicar = Map.from(event.filtros);
      }
      if (!_validarRangoFechas(filtrosAplicar[Environment.fechaDesde] ?? '',
          filtrosAplicar[Environment.fechaHasta] ?? '')) {
        throw 'Rango de fechas inválido: la fecha desde debe ser anterior a la fecha hasta';
      }
      int skipActual = FlutterUtilsProvider.determinaSkipActual(
          avanPage: event.avanPage,
          skipActual: paginado.skip,
          limit: paginado.limit,
          totalItems: paginado.totalItems);
      params['consulta'] = json.encode({
        EnvironmentApiRest.estado: EstadoRegistro.procesandoFinalizado.valor,
      });
      final respuesta = await obtenerRegistrosPesajes(
        esquema: state.esquemaOriginal,
        paginado: paginado,
        skipActual: skipActual,
        filtro: filtrosAplicar,
        estadoRegistro: EstadoRegistro.procesandoFinalizado.valor,
      );
      List<Map<String, dynamic>> lstData =
          respuesta[EnvironmentApiRest.data] ?? [];
      int totalItems = respuesta[EnvironmentApiRest.totalItems] ?? 0;
      final updatedPaginado = paginado.copyWith(
        params: params,
        totalItems: totalItems,
        subTotal: (skipActual * paginado.limit) + lstData.length,
        skip: (lstData.isNotEmpty) ? skipActual : null,
      );
      final filtrosEstado = <String, String>{};
      filtrosAplicar.forEach((key, value) {
        filtrosEstado[key] = value.toString();
      });
      emit(state.copyWith(
        historialData: lstData,
        paginado: updatedPaginado,
      ));
    });
  }
  Future<void> _onExportarHistorialCSV(
    OnExportarHistorialCSV event,
    Emitter<PesajeBasculaState> emit,
  ) async {
    await _handleAction(blocOnExportarHistorialCSV, emit, () async {
      Uint8List respuesta = Uint8List(0);
      final fDesde = event.filtros?[Environment.fechaDesde] ?? '';
      final fHasta = event.filtros?[Environment.fechaHasta] ?? '';
      respuesta = await generaReporteUsuariosConCertificado(
        fDesde: fDesde,
        fHasta: fHasta,
      );
      await downloadBytes(
        _nombreArchivoCSV(fDesde, fHasta),
        respuesta,
        mimeType: 'text/csv;charset=utf-8',
      );
      emit(state.copyWith(
        reporteCsvHistorial: respuesta,
        accion: blocOnExportarHistorialCSV,
      ));
    });
  }
  Future<void> _onLimpiarFiltroRegistroHistorial(
    OnLimpiarFiltroRegistroHistorial event,
    Emitter<PesajeBasculaState> emit,
  ) async {
    await _handleAction(blocOnLimpiarFiltroRegistroHistorial, emit, () async {
      await apiRest.cloudDb
          .eliminaCacheInCacheShpProvider(Environment.coleccionRegistroPesaje);
      emit(state.copyWith(
        historialData: [],
        filtros: const <String, String>{},
        paginado: const PaginadoModel(
          coleccion: Environment.coleccionRegistroPesaje,
        ),
        accion: blocOnLimpiarFiltroRegistroHistorial,
      ));
    });
  }
  Future<void> _onBloquearRegistroPesajeBascula(
    OnBloquearRegistroPesajeBascula event,
    Emitter<PesajeBasculaState> emit,
  ) async {
    if (!_checkColeccionIsSet(blocOnBloquearRegistroPesajeBascula)) return;
    await _handleAction(blocOnBloquearRegistroPesajeBascula, emit, () async {
      final idRegistroPesaje = event.idRegistro;
      if (idRegistroPesaje.isEmpty) {
        throw 'No se encontró el registro de pesaje';
      }
      final lstData = state.lstData;
      final dataPesajeConNuevoEstado = await apiRest.cloudDb.cambiaEstado(
          idServer: idRegistroPesaje,
          coleccion: Environment.coleccionRegistroPesaje,
          estado: EstadoRegistro.bloqueado.valor,
          runIsolate: false);
      final lstDataActualizada = lstData.map((registro) {
        if (registro[EnvironmentApiRest.idServer] == idRegistroPesaje) {
          return dataPesajeConNuevoEstado;
        }
        return registro;
      }).toList();
      emit(state.copyWith(
        lstData: lstDataActualizada,
        msj: 'Registro anulado con éxito',
      ));
    });
    add(OnObtenerPesajeBascula(
      avanPage: AvanPage.initial,
      params: {},
    ));
  }
}
