import 'dart:convert';
import 'dart:developer';
import 'package:api_rest_flutter_mobile/api_rest.dart';
import 'package:api_rest_flutter_mobile/util/utils_data_api_rest.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/init_config.dart';
import 'package:flutter_data_cloud_provider/flutter_data_cloud_provider.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:flutter_models_provider/model/paginado_model.dart';
import 'package:flutter_utils_providers/flutter_utils_providers.dart';
import 'package:intl/intl.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:yerba_mate_app/global/environment.dart';
import 'package:yerba_mate_app/global/environment_mis_transacciones.dart';
import 'package:yerba_mate_app/view/mis_lotes/models/model.dart';
part 'mis_transacciones_event.dart';
part 'mis_transacciones_state.dart';
part 'mis_transacciones_func.dart';
class MisTransaccionesBloc
    extends Bloc<MisTransaccionesEvent, MisTransaccionesState> {
  static const String blocOnInitMisTransacciones = 'OnInitMisTransacciones';
  static const String blocOnObtenerMisTransacciones =
      'OnObtenerMisTransacciones';
  static const String blocOnObtenerMisLiquidaciones =
      'OnObtenerMisLiquidaciones';
  static const String blocOnEliminarTransaccion = 'OnEliminarTransaccion';
  static const String blocOnFiltrarTransacciones = 'OnFiltrarTransacciones';
  static const String blocOnFiltrarPorFecha = 'OnFiltrarPorFecha';
  static const String blocOnCambiarPagina = 'OnCambiarPagina';
  final ApiRest apiRest;
  final UtilsDataApiRest utilsDataApiRest;
  MisTransaccionesBloc({required this.apiRest, required this.utilsDataApiRest})
    : super(MisTransaccionesState()) {
    on<OnInitMisTransacciones>(_onInitMisTransacciones);
    on<OnObtenerMisTransacciones>(_onObtenerMisTransacciones);
    on<OnObtenerMisLiquidaciones>(_onObtenerMisLiquidaciones);
    on<OnEliminarTransaccion>(_onEliminarTransaccion);
    on<OnFiltrarTransacciones>(_onFiltrarTransacciones);
    on<OnFiltrarPorFecha>(_onFiltrarPorFecha);
    on<OnCambiaPagina>(_onCambiarPagina);
  }
  bool _checkColeccionIsSet() {
    if (state.coleccion.isEmpty) {
      CloudDb.logDebug('No se ha establecido la colección en MisTransacciones');
      return false;
    }
    return true;
  }
  Future<void> _handleAction(
    String actionName,
    Emitter<MisTransaccionesState> emit,
    Future<void> Function() actionBody,
  ) async {
    if (state.isWorkingAccion[actionName] == true) return;
    final newWorkingAccion = {...state.isWorkingAccion, actionName: true};
    try {
      emit(
        state.copyWith(
          isWorking: newWorkingAccion.values.any((isWorking) => isWorking),
          isWorkingAccion: newWorkingAccion,
          accion: actionName,
          error: '',
          msj: '',
        ),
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
          isWorking: doneWorkingAccion.values.any((isWorking) => isWorking),
          isWorkingAccion: doneWorkingAccion,
          accion: actionName,
        ),
      );
    }
  }
  Future<void> _onInitMisTransacciones(
    OnInitMisTransacciones event,
    Emitter<MisTransaccionesState> emit,
  ) async {
    try {
      emit(
        state.copyWith(
          isWorking: true,
          error: '',
          msj: '',
          accion: blocOnInitMisTransacciones,
        ),
      );
      final esquema = await apiRest.obtieneEsquema(
        valor: Environment.coleccionTransaccion,
      );
      final esquemaLiquidacion = await apiRest.obtieneEsquema(
        valor: Environment.coleccionLiquidacion,
      );
      emit(
        state.copyWith(
          isWorking: false,
          coleccion: Environment.coleccionTransaccion,
          coleccionLiquidacion: Environment.coleccionLiquidacion,
          esquema: esquema,
          esquemaLiquidacion: esquemaLiquidacion,
          usuarioAuth: event.usuarioAuth,
          lstData: [],
          liquidaciones: [],
          error: '',
          msj: '',
          accion: blocOnInitMisTransacciones,
        ),
      );
    } catch (error, stackTrace) {
      await Sentry.captureException(error, stackTrace: stackTrace);
      emit(
        state.copyWith(
          isWorking: false,
          error: error.toString(),
          msj: '',
          accion: blocOnInitMisTransacciones,
        ),
      );
    }
  }
  Future<void> _onObtenerMisTransacciones(
    OnObtenerMisTransacciones event,
    Emitter<MisTransaccionesState> emit,
  ) async {
    if (!_checkColeccionIsSet()) return;
    await _handleAction(blocOnObtenerMisTransacciones, emit, () async {
      final Map<String, dynamic> paramsPrestablecidos = {};
      final Map<String, dynamic> query = {
        ...event.params,
        ...paramsPrestablecidos,
      };
      final (:rtaConsultaApi, :lstData) = await utilsDataApiRest
          .obtenerDataBloc(
            esquema: state.esquema,
            params: {
              'consulta': jsonEncode({...query}),
            },
            limit: 999,
            skipActual: 0,
            argsLocalBD: [[], [], []],
            coleccion: Environment.coleccionTransaccion,
          );
      final lstDataActualizada = utilsDataApiRest.formateaRespuesta(
        lstData,
        state.esquema,
      );
      log(lstDataActualizada.toString());
      final updatedPaginado = state.paginado.copyWith(
        params: event.params,
      );
      emit(
        state.copyWith(lstData: lstDataActualizada, paginado: updatedPaginado),
      );
    });
  }
  Future<void> _onEliminarTransaccion(
    OnEliminarTransaccion event,
    Emitter<MisTransaccionesState> emit,
  ) async {
    if (!_checkColeccionIsSet()) return;
    await _handleAction(blocOnEliminarTransaccion, emit, () async {
      final resp = await apiRest.cloudDb.rutaGenerica(
        accion: 'POST',
        endPoint:
            '${apiRest.cloudDb.endpointApi}/api/revierteTransaccionYerba/',
        body: jsonEncode({'idTransaccion': event.id}),
        runIsolate: !kIsWeb,
        hashQuery: '',
        coleccion: '',
      );
      if (!resp.containsKey(EnvironmentApiRest.dataOk)) {
        throw 'Error al querer Eliminar la Transaccion: ${resp[EnvironmentApiRest.error]}';
      }
      if (resp[EnvironmentApiRest.inStatus] == '400') {
        throw 'Error al querer Eliminar la Transaccion: ${resp[EnvironmentApiRest.msgStatus]}';
      }
      await apiRest.cloudDb.eliminaCacheInCacheShpProvider(
        Environment.coleccionTransaccion,
      );
      add(
        OnObtenerMisTransacciones(
          avanPage: AvanPage.initial,
          criterio: CriterioPeticion.like,
          params: state.paginado.params,
        ),
      );
    });
  }
  Future<void> _onObtenerMisLiquidaciones(
    OnObtenerMisLiquidaciones event,
    Emitter<MisTransaccionesState> emit,
  ) async {
    if (!_checkColeccionIsSet()) return;
    await _handleAction(blocOnObtenerMisLiquidaciones, emit, () async {
      final Map<String, dynamic> paramsPrestablecidos = {};
      paramsPrestablecidos[Environment.liquidacionIdVendedor] =
          apiRest.cloudDb.dataShpProvider.idColeccionAuth;
      paramsPrestablecidos[EnvironmentApiRest.estado] =
          EstadoRegistro.activo.valor;
      final Map<String, dynamic> query = {
        ...event.params,
        ...paramsPrestablecidos,
      };
      final (
        :params,
        :limit,
        :paginacionModel,
        :skipActual,
        :argsLocalBD,
      ) = await utilsDataApiRest.establecerParametrosConsulta(
        operador: OperadorLogicoMongo.and,
        esquema: state.esquemaLiquidacion,
        paramsConsulta: query,
        avanPage: event.avanPage,
        paginado: state.paginadoLiquidacion,
        soloColeccionesOrigen: true,
        origenColeccion: Environment.origenColeccion,
      );
      final (:rtaConsultaApi, :lstData) = await utilsDataApiRest
          .obtenerDataBloc(
            esquema: state.esquemaLiquidacion,
            params: Environment.consultaFecha(
              claveCampo: Environment.transaccionKeyDataFecha,
              fDesde: event.fechaDesde ?? '',
              fHasta: event.fechaHasta ?? '',
              paramsConsulta: params,
            ),
            limit: limit,
            skipActual: skipActual,
            argsLocalBD: argsLocalBD,
            coleccion: state.coleccionLiquidacion,
          );
      final updatedPaginado = paginacionModel.copyWith(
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
        state.esquemaLiquidacion,
      );
      log(lstDataActualizada.toString());
      emit(
        state.copyWith(
          fDesde: event.fechaDesde ?? state.fDesde,
          fHasta: event.fechaHasta ?? state.fHasta,
          liquidaciones: lstDataActualizada,
          paginadoLiquidacion: updatedPaginado,
        ),
      );
    });
  }
  Future<void> _onFiltrarTransacciones(
    OnFiltrarTransacciones event,
    Emitter<MisTransaccionesState> emit,
  ) async {
    if (!_checkColeccionIsSet()) return;
    await _handleAction(blocOnFiltrarTransacciones, emit, () async {
      List<Map<String, dynamic>> lstDataGeneral = [];
      Map<String, dynamic> filtros = {...state.filtrosActivos};
      Map<String, dynamic> lstDepositos = {...state.lstDepositos};
      List<GroupSlice> legend = [];
      filtros[event.clave] = event.valor;
      _limpiaFiltros(filtros, event.pasoActual);
      filtros.removeWhere((key, value) => value == null || value == '');
      PasoActual pasoActual = _determinaPasoActual(filtros, event.pasoActual);
      final resp = await _obtenerMisTransacciones(
        filtros,
        pasoActual,
        event.temporalidadSeleccionada ?? state.temporalidadSeleccionada,
      );
      lstDataGeneral = [...resp.$1];
      if (lstDataGeneral.any((e) => e['idDepositoOLoteOrigen'] != null)) {
        lstDepositos = _obtenerDataDepositos(lstDataGeneral);
        pasoActual = PasoActual.deposito;
      }
      legend = _obtenerLegend(
        lstDataGeneral,
        pasoActual,
        event.temporalidadSeleccionada ?? state.temporalidadSeleccionada,
      );
      final updatedPaginado = state.paginado.copyWith(skip: 1);
      emit(
        state.copyWith(
          totalRegistros: resp.$2,
          lstData: [],
          pasoActual: pasoActual,
          filtrosActivos: filtros,
          paginado: updatedPaginado,
          temporalidadSeleccionada: event.temporalidadSeleccionada,
          lstDepositos: lstDepositos,
          legend: legend,
          lstDataGeneral: lstDataGeneral,
        ),
      );
    });
  }
  Future<void> _onFiltrarPorFecha(
    OnFiltrarPorFecha event,
    Emitter<MisTransaccionesState> emit,
  ) async {
    if (!_checkColeccionIsSet()) return;
    await _handleAction(blocOnFiltrarPorFecha, emit, () async {
      List<Map<String, dynamic>> lstDataGeneral = [];
      Map<String, dynamic> filtros = {...state.filtrosActivos};
      Map<String, dynamic> lstDepositos = {...state.lstDepositos};
      List<GroupSlice> legend = [];
      filtros[EnvironmentMisTransacciones.misTransaccionesClaveSkip] = '';
      filtros.removeWhere((key, value) => value == null || value == '');
      filtros[EnvironmentMisTransacciones.misTransaccionesClaveFechaDesde] =
          toIsoByTemporalidad(event.fdesde, state.temporalidadSeleccionada);
      filtros[EnvironmentMisTransacciones.misTransaccionesClaveFechaHasta] =
          toIsoByTemporalidad(
            event.fhasta,
            state.temporalidadSeleccionada,
            extremo: Extremo.fin,
          );
      PasoActual pasoActual = state.pasoActual;
      final resp = await _obtenerMisTransacciones(
        filtros,
        pasoActual,
        state.temporalidadSeleccionada,
      );
      lstDataGeneral = [...resp.$1];
      if (lstDataGeneral.any((e) => e['idDepositoOLoteOrigen'] != null)) {
        lstDepositos = _obtenerDataDepositos(lstDataGeneral);
        pasoActual = PasoActual.deposito;
      }
      legend = _obtenerLegend(
        lstDataGeneral,
        pasoActual,
        state.temporalidadSeleccionada,
      );
      PaginadoModel updatedPaginado = state.paginado;
      if (resp.$1.isNotEmpty) {
        updatedPaginado = updatedPaginado.copyWith(
          skip: updatedPaginado.skip + 1,
        );
      }
      emit(
        state.copyWith(
          lstData: [],
          totalRegistros: resp.$2,
          pasoActual: pasoActual,
          filtrosActivos: filtros,
          lstDepositos: lstDepositos,
          legend: legend,
          lstDataGeneral: lstDataGeneral,
          paginado: updatedPaginado,
        ),
      );
    });
  }
  Future<void> _onCambiarPagina(
    OnCambiaPagina event,
    Emitter<MisTransaccionesState> emit,
  ) async {
    if (!_checkColeccionIsSet()) return;
    await _handleAction(blocOnCambiarPagina, emit, () async {
      List<Map<String, dynamic>> lstDataGeneral = [];
      Map<String, dynamic> filtros = {...state.filtrosActivos};
      Map<String, dynamic> lstDepositos = {...state.lstDepositos};
      List<GroupSlice> legend = [];
      filtros.removeWhere((key, value) => value == null || value == '');
      filtros[EnvironmentMisTransacciones.misTransaccionesClaveSkip] =
          event.pagina;
      PasoActual pasoActual = state.pasoActual;
      final resp = await _obtenerMisTransacciones(
        filtros,
        pasoActual,
        state.temporalidadSeleccionada,
      );
      lstDataGeneral = [...resp.$1];
      if (lstDataGeneral.any((e) => e['idDepositoOLoteOrigen'] != null)) {
        lstDepositos = _obtenerDataDepositos(lstDataGeneral);
        pasoActual = PasoActual.deposito;
      }
      legend = _obtenerLegend(
        lstDataGeneral,
        pasoActual,
        state.temporalidadSeleccionada,
      );
      final updatedPaginado = state.paginado.copyWith(skip: event.pagina);
      emit(
        state.copyWith(
          paginado: updatedPaginado,
          lstData: [],
          totalRegistros: resp.$2,
          pasoActual: pasoActual,
          filtrosActivos: filtros,
          lstDepositos: lstDepositos,
          legend: legend,
          lstDataGeneral: lstDataGeneral,
        ),
      );
    });
  }
}
