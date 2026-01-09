import 'dart:convert';
import 'dart:developer';
import 'package:api_rest_flutter_mobile/api_rest.dart';
import 'package:api_rest_flutter_mobile/util/utils_data_api_rest.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:flutter_models_provider/model/campo_esquema_model.dart';
import 'package:flutter_models_provider/model/objectbox/coleccion_objectbox_model.dart';
import 'package:flutter_models_provider/model/paginado_model.dart';
import 'package:flutter_utils_providers/flutter_utils_providers.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:yerba_mate_app/data/data_provider.dart';
import 'package:yerba_mate_app/global/environment.dart';
import 'package:yerba_mate_app/router/go_router.dart';
part 'inventario_inicial_event.dart';
part 'inventario_inicial_state.dart';
class InventarioInicialBloc
    extends Bloc<InventarioInicialEvent, InventarioInicialState> {
  static const String blocOnInitInventarioInicial = 'OnInitInventarioInicial';
  static const String blocOnNuevaTransaccionInvetarioInicial =
      'OnNuevaTransaccionInvetarioInicial';
  static const String blocOnValidaInvetarioInicial = 'OnValidaInvetarioInicial';
  static const String blocOnGuardarInvetarioInicial =
      'OnGuardarInvetarioInicial';
  final ApiRest apiRest;
  final UtilsDataApiRest utilsDataApiRest;
  InventarioInicialBloc({
    required this.apiRest,
    required this.utilsDataApiRest,
  }) : super(InventarioInicialState()) {
    on<OnInitInventarioInicial>(_onInitInventarioInicial);
    on<OnNuevaTransaccionInvetarioInicial>(_onNuevaTransaccionInvetarioInicial);
    on<OnValidaInvetarioInicial>(_onValidaInvetarioInicial);
    on<OnGuardarInvetarioInicial>(_onGuardarInvetarioInicial);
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
    Emitter<InventarioInicialState> emit,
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
      emit(state.copyWith(isWorking: true, accion: actionName));
      await actionBody();
    } catch (e, stackTrace) {
      await Sentry.captureException(e, stackTrace: stackTrace);
      log('Error ($actionName): ${e.toString()}');
      emit(state.copyWith(error: e.toString(), msj: '', accion: actionName));
    } finally {
      final doneWorkingAccion = {...state.isWorkingAccion, actionName: false};
      emit(state.copyWith(
        isWorking: false,
        isWorkingAccion: doneWorkingAccion,
        accion: actionName,
      ));
    }
  }
  Future<void> _onInitInventarioInicial(
    OnInitInventarioInicial event,
    Emitter<InventarioInicialState> emit,
  ) async {
    await _handleAction(blocOnInitInventarioInicial, emit, () async {
      final esquema = await apiRest.obtieneEsquema(
        valor: Environment.coleccionTransaccion,
      );
      final perfilUsuarioLogueado =
          DataProvider.determinaPerfilUsuario(event.usuarioAuth);
      final lstOpcionesHabilitadas = List<Map<String, dynamic>>.from([
        ...state.lstOpcionesHabilitadas.map((e) => <String, dynamic>{...e})
      ]);
      for (final opcion in lstOpcionesHabilitadas) {
        final producto = opcion['producto'] as TipoProducto;
        opcion['estado'] = perfilUsuarioLogueado.any((perfil) {
          final perfilUsuario = PerfilUsuario.fromString(perfil);
          return perfilUsuario.productos.contains(producto);
        });
      }
      emit(state.copyWith(
        coleccion: Environment.coleccionTransaccion,
        idFuncionBackend: Environment.idFuncionBackendProcesoAtomicoYerba,
        esquema: esquema,
        usuarioAuth: event.usuarioAuth,
        lstOpcionesHabilitadas: lstOpcionesHabilitadas,
        idOpcionSeleccionada: '',
        data: <String, dynamic>{},
        error: '',
        msj: '',
      ));
    });
  }
  Future<void> _onNuevaTransaccionInvetarioInicial(
      OnNuevaTransaccionInvetarioInicial event,
      Emitter<InventarioInicialState> emit) async {
    if (!_checkColeccionIsSet(blocOnNuevaTransaccionInvetarioInicial)) return;
    await _handleAction(blocOnNuevaTransaccionInvetarioInicial, emit, () async {
      final opcionSeleccionada = state.lstOpcionesHabilitadas.firstWhere(
        (element) => element['_id'] == event.id,
        orElse: () => <String, dynamic>{},
      );
      if (opcionSeleccionada.isEmpty) {
        throw Exception(
            'Opción no encontrada para iniciar el Inventario Inicial');
      }
      final tipoProducto = opcionSeleccionada['producto'] as TipoProducto;
      final estadoProcesamiento =
          opcionSeleccionada['estadoProcesamiento'] as ProcesosIndustriales;
      if (event.cantidad <= 0) {
        throw Exception('La cantidad debe ser mayor a 0');
      }
      final perfilUsuarioLogueado =
          DataProvider.determinaPerfilUsuario(state.usuarioAuth);
      final perfilOk = perfilUsuarioLogueado.any((perfil) {
        final perfilUsuario = PerfilUsuario.fromString(perfil);
        return perfilUsuario.productos.contains(tipoProducto);
      });
      if (!perfilOk) {
        throw Exception(
          'El Usuario Logueado no tiene un perfil válido para la Carga inventario del producto ${tipoProducto.descripcion}',
        );
      }
      final Map<String, dynamic> data = {
        ...FlutterUtilsProvider.generaMapaConCampos(
          state.esquema,
          true,
          true,
          [opcionSeleccionada['keyProceso']],
        ),
      };
      switch (opcionSeleccionada['keyProceso']) {
        case Environment.transaccionKeySapecadoSecadoCanchado:
          await DataProviderFunc.establecePlantaProcesamientoPredeterminada(
              data: data,
              utilsDataApiRest: utilsDataApiRest,
              keyPlantaProcesamiento:
                  Environment.transaccionKeySapecoIdSecadero,
              keyDeposito: Environment.transaccionKeySapecoIdDeposito,
              perfilUsuario: PerfilUsuario.secadero,
              idUsuarioVinculado:
                  apiRest.cloudDb.dataShpProvider.idColeccionAuth);
          break;
        case Environment.transaccionKeyEstacionamientoInicio:
          await DataProviderFunc.establecePlantaProcesamientoPredeterminada(
              data: data,
              utilsDataApiRest: utilsDataApiRest,
              keyPlantaProcesamiento: Environment
                  .transaccionKeyEstacionamientoInicioIdPlantaEstacionado,
              keyDeposito:
                  Environment.transaccionKeyEstacionamientoInicioIdDeposito,
              perfilUsuario: PerfilUsuario.estacionador,
              idUsuarioVinculado:
                  apiRest.cloudDb.dataShpProvider.idColeccionAuth);
          break;
        case Environment.transaccionKeyEstacionamientoFin:
          await DataProviderFunc.establecePlantaProcesamientoPredeterminada(
              data: data,
              utilsDataApiRest: utilsDataApiRest,
              keyPlantaProcesamiento: Environment
                  .transaccionKeyEstacionamientoFinIdPlantaEstacionado,
              keyDeposito:
                  Environment.transaccionKeyEstacionamientoFinIdDeposito,
              perfilUsuario: PerfilUsuario.estacionador,
              idUsuarioVinculado:
                  apiRest.cloudDb.dataShpProvider.idColeccionAuth);
          break;
        case Environment.transaccionKeyMolienda:
          await DataProviderFunc.establecePlantaProcesamientoPredeterminada(
              data: data,
              utilsDataApiRest: utilsDataApiRest,
              keyPlantaProcesamiento:
                  Environment.transaccionKeyMoliendaIdPlantaMolienda,
              keyDeposito: Environment.transaccionKeyMoliendaIdDeposito,
              perfilUsuario: PerfilUsuario.molino,
              idUsuarioVinculado:
                  apiRest.cloudDb.dataShpProvider.idColeccionAuth);
          break;
        case Environment.transaccionKeyEnvasado:
          await DataProviderFunc.establecePlantaProcesamientoPredeterminada(
              data: data,
              utilsDataApiRest: utilsDataApiRest,
              keyPlantaProcesamiento:
                  Environment.transaccionKeyEnvasadoIdPlantaEnvasado,
              keyDeposito: Environment.transaccionKeyEnvasadoIdDeposito,
              perfilUsuario: PerfilUsuario.molino,
              idUsuarioVinculado:
                  apiRest.cloudDb.dataShpProvider.idColeccionAuth);
          break;
        default:
          break;
      }
      FlutterUtilsProvider.actualizarValorInData(
        FlutterUtilsProvider.descomponerKey(
          Environment.transaccionKeyIdPropietario,
        ),
        data[EnvironmentApiRest.data],
        apiRest.cloudDb.dataShpProvider.idColeccionAuth,
      );
      FlutterUtilsProvider.actualizarValorInData(
        FlutterUtilsProvider.descomponerKey(
          Environment.transaccionKeyIdAdministrador,
        ),
        data[EnvironmentApiRest.data],
        apiRest.cloudDb.dataShpProvider.idColeccionAuth,
      );
      FlutterUtilsProvider.actualizarValorInData(
        FlutterUtilsProvider.descomponerKey(Environment.transaccionKeyProducto),
        data[EnvironmentApiRest.data],
        tipoProducto.valor,
      );
      FlutterUtilsProvider.actualizarValorInData(
        FlutterUtilsProvider.descomponerKey(
            Environment.transaccionKeyEstadoProcesamiento),
        data[EnvironmentApiRest.data],
        estadoProcesamiento.clave,
      );
      FlutterUtilsProvider.actualizarValorInData(
        FlutterUtilsProvider.descomponerKey(Environment.transaccionKeyCantidad),
        data[EnvironmentApiRest.data],
        event.cantidad,
      );
      await utilsDataApiRest.obtenerDataAdicionalRegistro(
        state.esquema,
        data[EnvironmentApiRest.data],
      );
      data[EnvironmentApiRest.coleccion] = state.coleccion;
      emit(state.copyWith(
          data: data,
          idOpcionSeleccionada: event.id,
          error: '',
          accion: blocOnNuevaTransaccionInvetarioInicial));
    });
  }
  Future<void> _onValidaInvetarioInicial(
    OnValidaInvetarioInicial event,
    Emitter<InventarioInicialState> emit,
  ) async {
    if (!_checkColeccionIsSet(blocOnValidaInvetarioInicial)) return;
    await _handleAction(blocOnValidaInvetarioInicial, emit, () async {
      if (event.data.isEmpty) {
        throw Exception('No se ha establecido el valor de data');
      }
      final keys = [...event.streamValue.keys];
      utilsDataApiRest.actualizarEstructuraDatos(
        keys,
        '',
        event.data[EnvironmentApiRest.data],
        state.esquema,
        event.streamValue,
        event.streamCampoValue,
      );
      final idPropietario = FlutterUtilsProvider.determinaValorCampo(
            FlutterUtilsProvider.descomponerKey(
                Environment.transaccionKeyIdPropietario),
            event.data[EnvironmentApiRest.data],
          ) ??
          '';
      final firma = await DataProvider.obtieneFirmaUsuario(
        utilsDataApiRest: utilsDataApiRest,
        idUsuario: idPropietario,
      );
      FlutterUtilsProvider.actualizarValorInData(
        FlutterUtilsProvider.descomponerKey(
            Environment.transaccionKeyFirmaAutorizada),
        event.data[EnvironmentApiRest.data],
        firma,
      );
      final validacion = {
        ...await utilsDataApiRest.validaDataInMap(
          esquema: state.esquema,
          mapaActualizado: {...event.data[EnvironmentApiRest.data]},
        ),
      };
      final error = validacion.containsKey(EnvironmentApiRest.dataNOk)
          ? validacion[EnvironmentApiRest.error]
          : '';
      log('Error ($blocOnValidaInvetarioInicial): $error');
      if (error.isNotEmpty) {
        emit(state.copyWith(error: error, data: null));
      } else {
        emit(state.copyWith(error: '', data: event.data));
      }
    });
  }
  Future<void> _onGuardarInvetarioInicial(
    OnGuardarInvetarioInicial event,
    Emitter<InventarioInicialState> emit,
  ) async {
    if (!_checkColeccionIsSet(blocOnGuardarInvetarioInicial)) return;
    await _handleAction(blocOnGuardarInvetarioInicial, emit, () async {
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
      if (dataToObjBox.idServer.isNotEmpty) {
        throw Exception(
            'No se puede guardar un registro que ya ha sido guardado');
      }
      final response =
          await apiRest.guardar(data: dataToObjBox, versionData: '1');
      if (!response.containsKey(EnvironmentApiRest.dataOk)) {
        throw Exception(response[EnvironmentApiRest.error]);
      }
      final bool dataAtomica =
          response[EnvironmentApiRest.dataAtomica] ?? false;
      emit(state.copyWith(
        data: data,
        dataAtomica:
            dataAtomica ? response[EnvironmentApiRest.data] : ColeccionObjBox(),
        msj: dataAtomica
            ? 'La Actualización se encuentra en proceso ...Aguarde...'
            : 'Registro guardado correctamente',
      ));
    });
  }
}
