import 'dart:convert';
import 'dart:developer';
import 'package:api_rest_flutter_mobile/api_rest.dart';
import 'package:api_rest_flutter_mobile/util/utils_data_api_rest.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_data_cloud_provider/flutter_data_cloud_provider.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:flutter_models_provider/model/campo_esquema_model.dart';
import 'package:flutter_models_provider/model/objectbox/coleccion_objectbox_model.dart';
import 'package:flutter_models_provider/model/paginado_model.dart';
import 'package:flutter_utils_providers/flutter_utils_providers.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:yerba_mate_app/data/data_provider.dart';
import 'package:yerba_mate_app/data/utils.dart';
import 'package:yerba_mate_app/global/environment.dart';
import 'package:yerba_mate_app/init_config.dart';
part 'transferencia_administrador_propietario_event.dart';
part 'transferencia_administrador_propietario_state.dart';
part 'transferencia_administrador_propietario_func.dart';
enum TipoTransferencia { administrador, propietario }
class TransferenciaAdministradorBloc
    extends
        Bloc<
          TransferenciaAdministradadorEvent,
          TransferenciaAdministradorState
        > {
  static const String blocOnInitTransferenciaAdministrador =
      'OnInitTransferenciaAdministrador';
  static const String blocOnNuevaTransaccionTransferencia =
      'OnNuevaTransaccionTransferencia';
  static const String blocOnObtenerTransaccionesDestino =
      'OnObtenerTransaccionesDestino';
  static const String blocOnEstableceIdsOrigenNuevoAdministrador =
      'OnEstableceIdsOrigenNuevoAdministrador';
  static const String blocOnValidaTransferenciaAdministradorDestino =
      'OnValidaTransferenciaAdministradorDestino';
  static const String blocOnGuardaTransferenciaAdministrador =
      'OnGuardaTransferenciaAdministrador';
  static const String blocOnFiltrarPorFecha = 'OnFiltrarPorFecha';
  static const String blocOnActualizarFiltros = 'OnActualizarFiltros';
  final ApiRest apiRest;
  final UtilsDataApiRest utilsDataApiRest;
  TransferenciaAdministradorBloc({
    required this.apiRest,
    required this.utilsDataApiRest,
  }) : super(TransferenciaAdministradorState()) {
    on<OnInitTransferenciaAdministrador>(_onInitTransferenciaAdministrador);
    on<OnNuevaTransaccionTransferencia>(_onNuevaTransaccionTransferencia);
    on<OnObtenerTransaccionesDestino>(_onObtenerTransaccionesDestino);
    on<OnEstableceIdsOrigenNuevoAdministrador>(
      _onEstableceIdsOrigenNuevoAdministrador,
    );
    on<OnValidaTransferenciaAdministradorDestino>(
      _onValidaTransferenciaAdministradorDestino,
    );
    on<OnGuardaTransferenciaAdministrador>(_onGuardaTransferenciaAdministrador);
    on<OnFiltrarPorFecha>(_onFiltrarPorFecha);
    on<OnActualizarFiltros>(_onActualizarFiltros);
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
    Emitter<TransferenciaAdministradorState> emit,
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
      emit(state.copyWith(isWorking: true, accion: actionName));
      await actionBody();
    } catch (e, stackTrace) {
      await Sentry.captureException(e, stackTrace: stackTrace);
      log('Error ($actionName): ${e.toString()}');
      emit(state.copyWith(error: e.toString(), msj: '', accion: actionName));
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
  Future<void> _onInitTransferenciaAdministrador(
    OnInitTransferenciaAdministrador event,
    Emitter<TransferenciaAdministradorState> emit,
  ) async {
    await _handleAction(blocOnInitTransferenciaAdministrador, emit, () async {
      final esquema = await apiRest.obtieneEsquema(
        valor: Environment.coleccionTransaccion,
      );
      emit(
        state.copyWith(
          coleccion: Environment.coleccionTransaccion,
          idFuncionBackend: Environment.idFuncionBackendProcesoAtomicoYerba,
          esquema: esquema,
          tipoTransferencia: event.tipoTransferencia,
          fDesde: '',
          fHasta: '',
          idAdministrador: '',
          idPropietario: '',
          cantidadTotal: 0,
          data: <String, dynamic>{},
          lstData: [],
          error: '',
          msj: '',
          lstOrigen: [],
          listaIdCantidadParaTransferencia: [],
          filtroProcesoSeleccionado: '',
          filtroProductoSeleccionado: '',
          filtrosActivos: {},
        ),
      );
    });
  }
  Future<void> _onNuevaTransaccionTransferencia(
    OnNuevaTransaccionTransferencia event,
    Emitter<TransferenciaAdministradorState> emit,
  ) async {
    if (!_checkColeccionIsSet(blocOnNuevaTransaccionTransferencia)) return;
    await _handleAction(blocOnNuevaTransaccionTransferencia, emit, () async {
      final Map<String, dynamic> data = {
        ...FlutterUtilsProvider.generaMapaConCampos(state.esquema, true, true),
      };
      await utilsDataApiRest.obtenerDataAdicionalRegistro(
        state.esquema,
        data[EnvironmentApiRest.data],
      );
      data[EnvironmentApiRest.coleccion] = state.coleccion;
      emit(
        state.copyWith(
          data: data,
          listaIdCantidadParaTransferencia: [],
          lstOrigen: [],
          idPropietario: '',
          idAdministrador: '',
        ),
      );
    });
  }
  Future<void> _onObtenerTransaccionesDestino(
    OnObtenerTransaccionesDestino event,
    Emitter<TransferenciaAdministradorState> emit,
  ) async {
    if (!_checkColeccionIsSet(blocOnObtenerTransaccionesDestino)) {
      return;
    }
    await _handleAction(blocOnObtenerTransaccionesDestino, emit, () async {
      final Map<String, dynamic> paramsPrestablecidos = {};
      final key = (state.tipoTransferencia == TipoTransferencia.administrador)
          ? Environment.transaccionKeyIdAdministrador
          : Environment.transaccionKeyIdPropietario;
      paramsPrestablecidos[key] =
          apiRest.cloudDb.dataShpProvider.idColeccionAuth;
      paramsPrestablecidos[EnvironmentApiRest.estado] =
          EstadoRegistro.activo.valor;
      final Map<String, dynamic> query = {
        ...paramsPrestablecidos,
        ...event.params,
      };
      final (
        :params,
        :limit,
        :paginacionModel,
        :skipActual,
        :argsLocalBD,
      ) = await utilsDataApiRest.establecerParametrosConsulta(
        operador: OperadorLogicoMongo.and,
        esquema: state.esquema,
        paramsConsulta: query,
        avanPage: event.avanPage,
        paginado: state.paginado,
        soloColeccionesOrigen: true,
        origenColeccion: Environment.origenColeccion,
      );
      final (:rtaConsultaApi, :lstData) = await utilsDataApiRest
          .obtenerDataBloc(
            esquema: state.esquema,
            params: Environment.consultaFecha(
              fDesde: state.fDesde,
              fHasta: state.fHasta,
              paramsConsulta: params,
            ),
            limit: limit,
            skipActual: skipActual,
            argsLocalBD: argsLocalBD,
            coleccion: state.coleccion,
          );
      final updatedPaginado = paginacionModel.copyWith(
        params: query,
        limit: limit,
        totalItems: rtaConsultaApi[EnvironmentApiRest.totalItems],
        subTotal: (limit * skipActual) + lstData.length,
        skip: (rtaConsultaApi[EnvironmentApiRest.data].isNotEmpty)
            ? skipActual
            : null,
      );
      final lstDataActualizada = utilsDataApiRest.formateaRespuesta(
        lstData,
        state.esquema,
      );
      final List<Map<String, dynamic>> lstDataFinal =
          event.avanPage == AvanPage.initial
          ? lstDataActualizada
          : [...state.lstData, ...lstDataActualizada];
      emit(state.copyWith(lstData: lstDataFinal, paginado: updatedPaginado));
    });
  }
  Future<void> _onFiltrarPorFecha(
    OnFiltrarPorFecha event,
    Emitter<TransferenciaAdministradorState> emit,
  ) async {
    await _handleAction(blocOnFiltrarPorFecha, emit, () async {
      final Map<String, dynamic> paramsPrestablecidos = {};
      final key = (state.tipoTransferencia == TipoTransferencia.administrador)
          ? Environment.transaccionKeyIdAdministrador
          : Environment.transaccionKeyIdPropietario;
      paramsPrestablecidos[key] =
          apiRest.cloudDb.dataShpProvider.idColeccionAuth;
      paramsPrestablecidos[EnvironmentApiRest.estado] =
          EstadoRegistro.activo.valor;
      final Map<String, dynamic> query = {
        ...paramsPrestablecidos,
        ...state.paginado.params,
      };
      final (
        :params,
        :limit,
        :paginacionModel,
        :skipActual,
        :argsLocalBD,
      ) = await utilsDataApiRest.establecerParametrosConsulta(
        operador: OperadorLogicoMongo.and,
        esquema: state.esquema,
        paramsConsulta: query,
        avanPage: AvanPage.initial,
        paginado: state.paginado,
        soloColeccionesOrigen: true,
        origenColeccion: Environment.origenColeccion,
      );
      final (:rtaConsultaApi, :lstData) = await utilsDataApiRest
          .obtenerDataBloc(
            esquema: state.esquema,
            params: Environment.consultaFecha(
              fDesde: event.fdesde,
              fHasta: event.fhasta,
              paramsConsulta: params,
            ),
            limit: limit,
            skipActual: skipActual,
            argsLocalBD: argsLocalBD,
            coleccion: state.coleccion,
          );
      final updatedPaginado = paginacionModel.copyWith(
        params: query,
        limit: limit,
        totalItems: rtaConsultaApi[EnvironmentApiRest.totalItems],
        subTotal: (limit * skipActual) + lstData.length,
        skip: (rtaConsultaApi[EnvironmentApiRest.data].isNotEmpty)
            ? skipActual
            : null,
      );
      final lstDataActualizada = utilsDataApiRest.formateaRespuesta(
        lstData,
        state.esquema,
      );
      emit(
        state.copyWith(
          lstData: lstDataActualizada,
          paginado: updatedPaginado,
          fDesde: event.fdesde,
          fHasta: event.fhasta,
        ),
      );
    });
  }
  Future<void> _onEstableceIdsOrigenNuevoAdministrador(
    OnEstableceIdsOrigenNuevoAdministrador event,
    Emitter<TransferenciaAdministradorState> emit,
  ) async {
    if (!_checkColeccionIsSet(blocOnEstableceIdsOrigenNuevoAdministrador)) {
      return;
    }
    await _handleAction(blocOnEstableceIdsOrigenNuevoAdministrador, emit, () async {
      final idsOrigen = <String>[];
      String idPropietario = '',
          producto = '',
          idAdministrador = '',
          estadoProcesamiento = '';
      double cantidadTotal = 0;
      String fechaMasNueva = '', fechaElaboracion = '';
      for (final item in event.listaIdCantidadParaEstacionado) {
        final id = item[Environment.transferenciaIdTransaccion];
        final cantidad = double.tryParse(
          '${item[Environment.transaccionKeyCantidad]}',
        );
        if (cantidad == null) {
          throw Exception(
            'No se pudo determinar la cantidad para la transacción con id: $id',
          );
        }
        final transaccion = state.lstData.firstWhere(
          (element) => element[EnvironmentApiRest.idServer] == id,
          orElse: () => <String, dynamic>{},
        );
        if (transaccion.isEmpty) {
          throw Exception('No se encontró la transacción con id: $id');
        }
        final String fecha =
            FlutterUtilsProvider.determinaValorCampo(
              FlutterUtilsProvider.descomponerKey(
                Environment.transaccionKeyFecha,
              ),
              transaccion[EnvironmentApiRest.data],
            ) ??
            '';
        if (fechaMasNueva.isEmpty || fecha.compareTo(fechaMasNueva) > 0) {
          fechaMasNueva = fecha;
        }
        final String fechaElaboracionTransaccion =
            FlutterUtilsProvider.determinaValorCampo(
              FlutterUtilsProvider.descomponerKey(
                Environment.transaccionKeyFechaElaboracion,
              ),
              transaccion[EnvironmentApiRest.data],
            ) ??
            '';
        if (fechaElaboracion.isEmpty ||
            fechaElaboracionTransaccion.compareTo(fechaElaboracion) < 0) {
          fechaElaboracion = fechaElaboracionTransaccion;
        }
        final cantidadDisponible = _obtieneDataPorKey(
          transaccion,
          Environment.transaccionKeyCantidad,
        );
        final idPropietarioTransaccion = _obtieneDataPorKey(
          transaccion,
          Environment.transaccionKeyIdPropietario,
        );
        final idAdministradorTransaccion = _obtieneDataPorKey(
          transaccion,
          Environment.transaccionKeyIdAdministrador,
        );
        final productoTransaccion = _obtieneDataPorKey(
          transaccion,
          Environment.transaccionKeyProducto,
        );
        final estadoPrcesamientoTransaccion = _obtieneDataPorKey(
          transaccion,
          Environment.transaccionKeyEstadoProcesamiento,
        );
        if (cantidadDisponible < cantidad) {
          throw Exception(
            'La cantidad seleccionada para la transacción con id: $id es mayor a la cantidad disponible.',
          );
        }
        cantidadTotal += cantidad;
        if (producto.isNotEmpty && productoTransaccion != producto) {
          throw Exception(
            'No se pueden seleccionar transacciones de diferentes productos para la Transferencia',
          );
        }
        if (estadoProcesamiento.isNotEmpty &&
            estadoPrcesamientoTransaccion != estadoProcesamiento) {
          throw Exception(
            'No se pueden seleccionar transacciones de diferentes estadoProcesamiento para la Transferencia',
          );
        }
        switch (state.tipoTransferencia) {
          case TipoTransferencia.administrador:
            if (idPropietario.isNotEmpty &&
                idPropietarioTransaccion != idPropietario) {
              throw Exception(
                'No se pueden seleccionar transacciones de diferentes propietarios para la Transferencia',
              );
            }
            idPropietario = idPropietarioTransaccion;
            break;
          case TipoTransferencia.propietario:
            if (idAdministrador.isNotEmpty &&
                idAdministradorTransaccion != idAdministrador) {
              throw Exception(
                'No se pueden seleccionar transacciones de diferentes Administradores (Secadero/Molino) para la Transferencia',
              );
            }
            idAdministrador = idAdministradorTransaccion;
            break;
        }
        producto = productoTransaccion;
        estadoProcesamiento = estadoPrcesamientoTransaccion;
        idsOrigen.add(id);
      }
      final data = state.data;
      switch (state.tipoTransferencia) {
        case TipoTransferencia.administrador:
          _actualiDataPorKey(
            data,
            Environment.transaccionKeyIdPropietario,
            idPropietario,
          );
          break;
        case TipoTransferencia.propietario:
          _actualiDataPorKey(
            data,
            Environment.transaccionKeyIdAdministrador,
            idAdministrador,
          );
          break;
      }
      _actualiDataPorKey(data, Environment.transaccionKeyProducto, producto);
      _actualiDataPorKey(
        data,
        Environment.transaccionKeyCantidad,
        cantidadTotal,
      );
      _actualiDataPorKey(data, Environment.transaccionKeyIdOrigen, idsOrigen);
      _actualiDataPorKey(
        data,
        Environment.transaccionKeyEstadoProcesamiento,
        estadoProcesamiento,
      );
      _actualiDataPorKey(
        data,
        Environment.transaccionKeyFechaElaboracion,
        fechaElaboracion,
      );
      await utilsDataApiRest.obtenerDataAdicionalRegistro(
        state.esquema,
        data[EnvironmentApiRest.data],
      );
      emit(
        state.copyWith(
          data: data,
          idPropietario: idPropietario,
          idAdministrador: idAdministrador,
          producto: producto,
          estadoPrcesamiento: estadoProcesamiento,
          cantidadTotal: cantidadTotal,
          fechaMenosAntigua: fechaMasNueva,
          listaIdCantidadParaTransferencia:
              event.listaIdCantidadParaEstacionado,
        ),
      );
    });
  }
  Future<void> _onValidaTransferenciaAdministradorDestino(
    OnValidaTransferenciaAdministradorDestino event,
    Emitter<TransferenciaAdministradorState> emit,
  ) async {
    if (!_checkColeccionIsSet(blocOnValidaTransferenciaAdministradorDestino)) {
      return;
    }
    await _handleAction(blocOnValidaTransferenciaAdministradorDestino, emit, () async {
      if (event.data.isEmpty) {
        throw '(ERRT01) No se ha establecido el valor de data';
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
      final idPropietario =
          FlutterUtilsProvider.determinaValorCampo(
            FlutterUtilsProvider.descomponerKey(
              Environment.transaccionKeyIdPropietario,
            ),
            event.data[EnvironmentApiRest.data],
          ) ??
          '';
      if (idPropietario.isEmpty) {
        throw 'No se ha establecido el nuevo Propietario del lote';
      }
      final firma = await DataProvider.obtieneFirmaUsuario(
        utilsDataApiRest: utilsDataApiRest,
        idUsuario: idPropietario,
      );
      if (state.tipoTransferencia == TipoTransferencia.propietario) {
        _actualiDataPorKey(
          event.data,
          Environment.transaccionKeyIdAdministrador,
          idPropietario,
        );
      }
      final producto = _obtieneDataPorKey(
        event.data,
        Environment.transaccionKeyProducto,
      );
      final tipoProducto = TipoProducto.fromString(producto);
      if (producto != state.producto) {
        throw '(ERRT02) El Producto establecido en el Nuevo Lote de Yerba NO es el mismo que el Producto de las Transacciones Seleccionadas como Origen';
      }
      final estadoProcesamiento = _obtieneDataPorKey(
        event.data,
        Environment.transaccionKeyEstadoProcesamiento,
      );
      if (estadoProcesamiento != state.estadoPrcesamiento) {
        throw '(ERRT03) El Estado de Procesamiento establecido en el Nuevo Lote de Yerba NO es el mismo que el Estado de Procesamiento de las Transacciones Seleccionadas como Origen';
      }
      final idAdministrador = _obtieneDataPorKey(
        event.data,
        Environment.transaccionKeyIdAdministrador,
      );
      if (idAdministrador.isEmpty) {
        throw '(ERRT04) No se ha establecido el nuevo Administrador del lote';
      }
      final administrador = await DataProvider.leeUsuario(
        utilsDataApiRest: utilsDataApiRest,
        idUsuario: idAdministrador,
      );
      final perfilAdministrador = <String>[
        ...FlutterUtilsProvider.determinaValorCampo(
              FlutterUtilsProvider.descomponerKey(
                Environment.usuarioKeyPerfilUsuario,
              ),
              administrador[EnvironmentApiRest.data],
            ) ??
            [],
      ];
      bool perfilOk = false;
      for (final perfil in perfilAdministrador) {
        final perfilUsuario = PerfilUsuario.fromString(perfil);
        if (PerfilUsuario.validaPerfil(perfilUsuario, tipoProducto)) {
          perfilOk = true;
          break;
        }
      }
      if (!perfilOk) {
        throw '(ERRT05) El ${state.tipoTransferencia.name} establecido no tiene un perfil válido para trabajar con ${tipoProducto.descripcion}';
      }
      bool procesoOk = false;
      for (final perfil in perfilAdministrador) {
        final perfilUsuario = PerfilUsuario.fromString(perfil);
        if (PerfilUsuario.validaProceso(perfilUsuario, estadoProcesamiento)) {
          procesoOk = true;
          break;
        }
      }
      if (!procesoOk) {
        final procesoDescripcion = ProcesosIndustriales.fromString(
          estadoProcesamiento,
        ).descripcion;
        final literalAdministrador =
            state.tipoTransferencia == TipoTransferencia.administrador
            ? 'Administrador'
            : 'Propietario';
        throw '(ERRT06) El perfil del Nuevo $literalAdministrador NO tiene permisos para realizar el proceso Industrial: $procesoDescripcion';
      }
      if (state.tipoTransferencia == TipoTransferencia.administrador &&
          idPropietario != state.idPropietario) {
        throw '(ERRT07) El Propietario establecido en el Nuevo Lote de Yerba NO es el mismo que el Propietario de las Transacciones Seleccionadas como Origen';
      }
      final valorCantidad = _obtieneDataPorKey(
        event.data,
        Environment.transaccionKeyCantidad,
      );
      final cantidad = double.tryParse('$valorCantidad') ?? 0;
      final initConfig = InitConfig();
      List<double> porcentajes = initConfig
          .porcentajesToleranciaPorProcesoIndustrial(
            ProcesosIndustriales.transferencia,
          );
      final validacionPorcentaje = Utils.validaPorcejate(
        state.cantidadTotal,
        cantidad,
        porcentajes.first,
        porcentajes.last,
      );
      if (!validacionPorcentaje.$1) {
        final tolerancia = (porcentajes.first != porcentajes.last)
            ? '${porcentajes.first}% - ${porcentajes.last}%'
            : '${porcentajes.first}%';
        throw '(ERRT08) La cantidad de Kg. establecida supera el Margen de tolerancias establecido entre el ingreso y el pesaje Tolerancia => $tolerancia actual=> ${validacionPorcentaje.$2}%';
      }
      _actualiDataPorKey(
        event.data,
        Environment.transaccionKeyFirmaAutorizada,
        firma,
      );
      final lstOrigen = <String>[
        ...FlutterUtilsProvider.determinaValorCampo(
              FlutterUtilsProvider.descomponerKey(
                Environment.transaccionKeyIdOrigen,
              ),
              event.data[EnvironmentApiRest.data],
            ) ??
            [],
      ];
      for (final id in lstOrigen) {
        final transaccion = state.lstData.firstWhere(
          (element) => element[EnvironmentApiRest.idServer] == id,
          orElse: () => <String, dynamic>{},
        );
        if (transaccion.isEmpty) {
          throw '(ERRT09) Se intenta generar una transacción Con Orígenes inválidos (id: $id).';
        }
      }
      DataProviderFunc.validaCantidadPrecio(
        data: event.data,
        validarPrecio: state.tipoTransferencia == TipoTransferencia.propietario,
      );
      final String fecha =
          FlutterUtilsProvider.determinaValorCampo(
            FlutterUtilsProvider.descomponerKey(
              Environment.transaccionKeyFecha,
            ),
            event.data[EnvironmentApiRest.data],
          ) ??
          '';
      CloudDb.logDebug(
        '$fecha ... ${state.fechaMenosAntigua} Mayor:==> ${(fecha.compareTo(state.fechaMenosAntigua) < 0)}',
      );
      if (fecha.compareTo(state.fechaMenosAntigua) < 0) {
        throw '(ERRT10) Se intenta generar una Transacción con fecha Anterior a las transacciones de Origen';
      }
      final validacion = {
        ...await utilsDataApiRest.validaDataInMap(
          esquema: state.esquema,
          mapaActualizado: {...event.data[EnvironmentApiRest.data]},
        ),
      };
      final error = validacion.containsKey(EnvironmentApiRest.dataNOk)
          ? validacion[EnvironmentApiRest.error]
          : '';
      log('Error ($blocOnValidaTransferenciaAdministradorDestino): $error');
      if (error.isNotEmpty) {
        emit(state.copyWith(error: error, data: null));
      } else {
        emit(state.copyWith(error: '', data: event.data, lstOrigen: lstOrigen));
      }
    });
  }
  Future<void> _onActualizarFiltros(
    OnActualizarFiltros event,
    Emitter<TransferenciaAdministradorState> emit,
  ) async {
    emit(
      state.copyWith(
        filtroProcesoSeleccionado: event.procesoSeleccionado,
        filtroProductoSeleccionado: event.productoSeleccionado,
        filtrosActivos: event.filtrosActivos,
        accion: blocOnActualizarFiltros,
      ),
    );
  }
  Future<void> _onGuardaTransferenciaAdministrador(
    OnGuardaTransferenciaAdministrador event,
    Emitter<TransferenciaAdministradorState> emit,
  ) async {
    if (!_checkColeccionIsSet(blocOnGuardaTransferenciaAdministrador)) return;
    await _handleAction(blocOnGuardaTransferenciaAdministrador, emit, () async {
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
          'No se puede guardar un registro que ya ha sido guardado',
        );
      }
      final response = await apiRest.guardar(
        data: dataToObjBox,
        versionData: '1',
        idFuncionBackend: state.idFuncionBackend,
        dataAdicionalBody: {
          Environment.transaccionesOrigen:
              state.listaIdCantidadParaTransferencia,
        },
      );
      if (!response.containsKey(EnvironmentApiRest.dataOk)) {
        throw Exception(response[EnvironmentApiRest.error]);
      }
      final bool dataAtomica =
          response[EnvironmentApiRest.dataAtomica] ?? false;
      final lstData = state.lstData.where((item) {
        final id = item[EnvironmentApiRest.idServer] ?? '';
        return id.isNotEmpty && !state.lstOrigen.contains(id);
      }).toList();
      emit(
        state.copyWith(
          data: data,
          dataAtomica: dataAtomica
              ? response[EnvironmentApiRest.data]
              : ColeccionObjBox(),
          lstData: lstData,
          lstOrigen: [],
          msj: dataAtomica
              ? 'La Actualización se encuentra en proceso ...Aguarde...'
              : 'Registro guardado correctamente',
        ),
      );
    });
  }
}
