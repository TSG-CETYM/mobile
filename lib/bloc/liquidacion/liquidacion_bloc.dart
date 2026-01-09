import 'dart:convert';
import 'dart:developer';
import 'package:api_rest_flutter_mobile/api_rest.dart';
import 'package:api_rest_flutter_mobile/util/utils_data_api_rest.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_data_cloud_provider/flutter_data_cloud_provider.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:flutter_models_provider/model/paginado_model.dart';
import 'package:flutter_utils_providers/flutter_utils_providers.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:yerba_mate_app/global/environment.dart';
import '../../utils/download/download.dart';
part 'liquidacion_event.dart';
part 'liquidacion_state.dart';
part 'liquidacion_func.dart';
class LiquidacionBloc extends Bloc<LiquidacionEvent, LiquidacionState> {
  static const String blocOnInitLiquidacion = 'blocOnInitLiquidacion';
  static const String blocOnObtenerTransaccionesVentaSinLiquidar =
      'blocOnObtenerTransaccionesVentaSinLiquidar';
  static const String blocOnGenerarLiquidacion = 'blocOnGenerarLiquidacion';
  static const String blocOnSeleccionarVendedor = 'blocOnSeleccionarVendedor';
  static const String blocOnLimpiaCacheTransaccionVenta =
      'blocOnLimpiaCacheTransaccionVenta';
  static const String blocOnRevertirLiquidacion = 'blocOnRevertirLiquidacion';
  static const String blocOnExportarLiquidacionesCSV =
      'OnExportarLiquidacionesCSV';
  static const String blocOnLimpiarFiltroRegistroHistorial =
      'OnLimpiarFiltroRegistroHistorial';
  final ApiRest apiRest;
  final UtilsDataApiRest utilsDataApiRest;
  LiquidacionBloc({required this.apiRest, required this.utilsDataApiRest})
    : super(LiquidacionState()) {
    on<OnInitLiquidacion>(_onInitLiquidacion);
    on<OnObtenerTransaccionesVentaSinLiquidar>(
      _onObtenerTransaccionesVentaSinLiquidar,
    );
    on<OnGenerarLiquidacion>(_onGenerarLiquidacion);
    on<OnSeleccionarVendedor>(_onSeleccionarVendedor);
    on<OnLimpiaCacheTransaccionVenta>(_onLimpiaCacheTransaccionVenta);
    on<OnRevertirLiquidacion>(_onRevertirLiquidacion);
    on<OnExportarLiquidacionesCSV>(_onExportarLiquidacionesCSV);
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
    Emitter<LiquidacionState> emit,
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
        ),
      );
      await actionBody();
    } catch (e, stackTrace) {
      await Sentry.captureException(e, stackTrace: stackTrace);
      log('Error ($actionName): ${e.toString()}');
      emit(state.copyWith(error: e.toString(), msj: '', accion: actionName));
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
  Future<void> _onInitLiquidacion(
    OnInitLiquidacion event,
    Emitter<LiquidacionState> emit,
  ) async {
    await _handleAction(blocOnInitLiquidacion, emit, () async {
      final esquema = await apiRest.obtieneEsquema(
        valor: Environment.coleccionTransaccionVenta,
      );
      await apiRest.cloudDb.eliminaCacheInCacheShpProvider(state.coleccion);
      emit(
        state.copyWith(
          coleccion: Environment.coleccionTransaccionVenta,
          idFuncionBackend: Environment.idFuncionBackendProcesoAtomicoYerba,
          esquema: esquema,
          usuarioAuth: event.usuarioAuth,
          lstTransaccionVenta: [],
          paginado: PaginadoModel(
            coleccion: Environment.coleccionTransaccionVenta,
            params: {},
            totalItems: 0,
            subTotal: 0,
          ),
          error: '',
          msj: '',
        ),
      );
    });
  }
  Future<void> _onObtenerTransaccionesVentaSinLiquidar(
    OnObtenerTransaccionesVentaSinLiquidar event,
    Emitter<LiquidacionState> emit,
  ) async {
    if (!_checkColeccionIsSet(blocOnObtenerTransaccionesVentaSinLiquidar)) {
      return;
    }
    await _handleAction(
      blocOnObtenerTransaccionesVentaSinLiquidar,
      emit,
      () async {
        await apiRest.cloudDb.eliminaCacheInCacheShpProvider(state.coleccion);
        PaginadoModel paginado = state.paginado;
        int skipActual = FlutterUtilsProvider.determinaSkipActual(
          avanPage: event.avanPage,
          skipActual: paginado.skip,
          limit: paginado.limit,
          totalItems: paginado.totalItems,
        );
        Map<String, dynamic> paramsPrestablecidos = {
          'data.${Environment.transaccionVentaIdComprador}':
              apiRest.cloudDb.dataShpProvider.idColeccionAuth,
          EnvironmentApiRest.estado: EstadoRegistro.activo.valor,
        };
        Map<String, dynamic> paramsTabla = {...event.params};
        Map<String, dynamic> params = {};
        params['consulta'] = jsonEncode({
          ...paramsPrestablecidos,
          ...paramsTabla,
        });
        final (lstData, totalItems) = await buscarTransaccionVentaSinLiquidar(
          params: Environment.consultaFecha(
            claveCampo: 'data.fecha',
            fDesde: event.fechaDesde,
            fHasta: event.fechaHasta,
            paramsConsulta: params,
          ),
          paginado: paginado,
        );
        final updatedPaginado = paginado.copyWith(
          params: paramsTabla,
          totalItems: totalItems,
          subTotal: (paginado.limit * skipActual) + lstData.length,
          skip: (lstData.isNotEmpty) ? skipActual : null,
        );
        emit(
          state.copyWith(
            lstTransaccionVenta: lstData,
            lstIdVendedor: [],
            paginado: updatedPaginado,
            fDesde: event.fechaDesde,
            fHasta: event.fechaHasta,
          ),
        );
      },
    );
  }
  Future<void> _onGenerarLiquidacion(
    OnGenerarLiquidacion event,
    Emitter<LiquidacionState> emit,
  ) async {
    if (!_checkColeccionIsSet(blocOnGenerarLiquidacion)) return;
    await _handleAction(blocOnGenerarLiquidacion, emit, () async {
      final fDesde =
          FlutterUtilsProvider.convertToSaveDateTime(event.fechaDesde) ?? '';
      final fHasta =
          FlutterUtilsProvider.convertToSaveDateTime(event.fechaHasta) ?? '';
      if (fDesde.isEmpty || fHasta.isEmpty) {
        throw 'La vigencia desde y hasta no pueden estar vacias';
      }
      if (DateTime.parse(fDesde).isAfter(DateTime.parse(fHasta))) {
        throw 'La vigencia desde no puede ser mayor a la vigencia hasta';
      }
      final resp = await apiRest.cloudDb.rutaGenerica(
        accion: 'POST',
        endPoint: '${apiRest.cloudDb.endpointApi}/api/liquidacion/',
        body: jsonEncode({
          'fechaDesde': fDesde,
          'fechaHasta': fHasta.replaceAll(
            'T00:00:00.000Z',
            'T23:59:59.999Z',
          ),
          'idsVendedor': state.lstIdVendedor,
        }),
        runIsolate: !kIsWeb,
        hashQuery: '',
        coleccion: '',
      );
      if (!resp.containsKey(EnvironmentApiRest.dataOk)) {
        throw 'Error al procesar la Liquidación: ${resp[EnvironmentApiRest.error]}';
      }
      await apiRest.cloudDb.eliminaCacheInCacheShpProvider(state.coleccion);
      emit(
        state.copyWith(
          accion: blocOnObtenerTransaccionesVentaSinLiquidar,
          lstIdVendedor: [],
          lstTransaccionVenta: [],
          msj: 'La Liquidación se encuentra en proceso ...Aguarde...',
        ),
      );
    });
  }
  Future<void> _onSeleccionarVendedor(
    OnSeleccionarVendedor event,
    Emitter<LiquidacionState> emit,
  ) async {
    if (!_checkColeccionIsSet(blocOnSeleccionarVendedor)) return;
    await _handleAction(blocOnSeleccionarVendedor, emit, () async {
      List<String> lstVendedores = [];
      lstVendedores = [...state.lstIdVendedor];
      if (lstVendedores.contains(event.idVendedor)) {
        lstVendedores.remove(event.idVendedor);
      } else {
        lstVendedores.add(event.idVendedor);
      }
      emit(state.copyWith(lstIdVendedor: lstVendedores));
    });
  }
  Future<void> _onLimpiaCacheTransaccionVenta(
    OnLimpiaCacheTransaccionVenta event,
    Emitter<LiquidacionState> emit,
  ) async {
    if (!_checkColeccionIsSet(blocOnLimpiaCacheTransaccionVenta)) return;
    await _handleAction(blocOnLimpiaCacheTransaccionVenta, emit, () async {
      await apiRest.cloudDb.eliminaCacheInCacheShpProvider(state.coleccion);
      emit(
        state.copyWith(
          lstTransaccionVenta: [],
          lstIdVendedor: [],
          paginado: state.paginado.copyWith(
            params: {},
            totalItems: 0,
            subTotal: 0,
            skip: null,
          ),
        ),
      );
    });
  }
  Future<void> _onRevertirLiquidacion(
    OnRevertirLiquidacion event,
    Emitter<LiquidacionState> emit,
  ) async {
    await _handleAction(blocOnRevertirLiquidacion, emit, () async {
      if (event.idsLiquidaciones.isEmpty) {
        throw 'No se han seleccionado liquidaciones para revertir';
      }
      await revertirLiquidaciones(idsLiquidaciones: event.idsLiquidaciones);
    });
  }
  Future<void> _onExportarLiquidacionesCSV(
    OnExportarLiquidacionesCSV event,
    Emitter<LiquidacionState> emit,
  ) async {
    await _handleAction(blocOnExportarLiquidacionesCSV, emit, () async {
      Uint8List respuesta = Uint8List(0);
      final fDesde = event.filtros?[Environment.fechaDesde] ?? '';
      final fHasta = event.filtros?[Environment.fechaHasta] ?? '';
      String idVendedor =
          event.filtros?[Environment.liquidacionIdVendedor] ?? '';
      List<String> idsVendedor = idVendedor.isNotEmpty ? [idVendedor] : [];
      respuesta = await generaReporteLiquidaciones(
        fDesde: fDesde,
        fHasta: fHasta,
        idsVendedor: idsVendedor,
      );
      await downloadBytes(
        _nombreArchivoCSV(fDesde, fHasta),
        respuesta,
        mimeType: 'text/csv;charset=utf-8',
      );
      emit(state.copyWith(accion: blocOnExportarLiquidacionesCSV));
    });
  }
}
