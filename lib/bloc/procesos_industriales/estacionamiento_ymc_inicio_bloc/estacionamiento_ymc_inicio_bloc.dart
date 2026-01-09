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
import 'package:yerba_mate_app/global/environment.dart';
part 'estacionamiento_ymc_inicio_event.dart';
part 'estacionamiento_ymc_inicio_state.dart';
class EstacionamientoYmcInicioBloc
    extends Bloc<EstacionamientoYmcInicioEvent, EstacionamientoYmcInicioState> {
  static const String blocOnInitEstacionamientoYmcInicio =
      'OnInitEstacionamientoYmcInicio';
  static const String blocOnNuevoEstacionamientoYmcInicio =
      'OnNuevoEstacionamientoYmcInicio';
  static const String blocOnObtenerEstacionamientoYmcInicio =
      'OnObtenerEstacionamientoYmcInicio';
  static const String
  blocOnEstableceIdsOrigenNuevaTransaccionEstacionamientoYmcInicio =
      'OnEstableceIdsOrigenNuevaTransaccionEstacionamientoYmcInicio';
  static const String blocOnValidaEstacionamientoYmcInicio =
      'OnValidaEstacionamientoYmcInicio';
  static const String blocOnGuardarEstacionamientoYmcInicio =
      'OnGuardarEstacionamientoYmcInicio';
  static const String blocOnFinalizaIsWorkingContinuoYmcInicio =
      'OnFinalizaIsWorkingContinuoYmcInicio';
  final ApiRest apiRest;
  final UtilsDataApiRest utilsDataApiRest;
  EstacionamientoYmcInicioBloc({
    required this.apiRest,
    required this.utilsDataApiRest,
  }) : super(EstacionamientoYmcInicioState()) {
    on<OnInitEstacionamientoYmcInicio>(_onInitEstacionamientoYmcInicio);
    on<OnNuevoEstacionamientoYmcInicio>(_onNuevoEstacionamientoYmcInicio);
    on<OnObtenerEstacionamientoYmcInicio>(_onObtenerEstacionamientoYmcInicio);
    on<OnEstableceIdsOrigenNuevaTransaccionEstacionamientoYmcInicio>(
      _onEstableceIdsOrigenNuevaTransaccionEstacionamientoYmcInicio,
    );
    on<OnValidaEstacionamientoYmcInicio>(_onValidaEstacionamientoYmcInicio);
    on<OnGuardarEstacionamientoYmcInicio>(_onGuardarEstacionamientoYmcInicio);
    on<OnFinalizaIsWorkingContinuoYmcInicio>(
      _onFinalizaIsWorkingContinuoYmcInicio,
    );
    on<OnFiltrarPorFecha>(_onFiltrarPorFecha);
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
    Emitter<EstacionamientoYmcInicioState> emit,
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
  Future<void> _onInitEstacionamientoYmcInicio(
    OnInitEstacionamientoYmcInicio event,
    Emitter<EstacionamientoYmcInicioState> emit,
  ) async {
    await _handleAction(blocOnInitEstacionamientoYmcInicio, emit, () async {
      final esquema = await apiRest.obtieneEsquema(
        valor: Environment.coleccionTransaccion,
      );
      await apiRest.cloudDb.eliminaCacheInCacheShpProvider(
        Environment.coleccionTransaccion,
      );
      emit(
        state.copyWith(
          coleccion: Environment.coleccionTransaccion,
          idFuncionBackend: Environment.idFuncionBackendProcesoAtomicoYerba,
          esquema: esquema,
          data: <String, dynamic>{},
          lstData: [],
          error: '',
          msj: '',
          fDesde: '',
          fHasta: '',
        ),
      );
    });
  }
  Future<void> _onNuevoEstacionamientoYmcInicio(
    OnNuevoEstacionamientoYmcInicio event,
    Emitter<EstacionamientoYmcInicioState> emit,
  ) async {
    if (!_checkColeccionIsSet(blocOnNuevoEstacionamientoYmcInicio)) return;
    await _handleAction(blocOnNuevoEstacionamientoYmcInicio, emit, () async {
      final perfilUsuarioLogueado = DataProvider.determinaPerfilUsuario(
        event.usuarioAuth,
      );
      if (!perfilUsuarioLogueado.contains(PerfilUsuario.estacionador.valor)) {
        throw Exception(
          'El Usuario Logueado no tiene un perfil válido para Inciar el Estacionamiento (no es Estacionador).',
        );
      }
      final Map<String, dynamic> data = {
        ...FlutterUtilsProvider.generaMapaConCampos(state.esquema, true, true, [
          Environment.transaccionKeyEstacionamientoInicio,
        ]),
      };
      FlutterUtilsProvider.actualizarValorInData(
        FlutterUtilsProvider.descomponerKey(Environment.transaccionKeyProducto),
        data[EnvironmentApiRest.data],
        TipoProducto.yerbaMateCanchada.valor,
      );
      FlutterUtilsProvider.actualizarValorInData(
        FlutterUtilsProvider.descomponerKey(
          Environment.transaccionKeyEstadoProcesamiento,
        ),
        data[EnvironmentApiRest.data],
        ProcesosIndustriales.estacionamientoInicio.clave,
      );
      await DataProviderFunc.establecePlantaProcesamientoPredeterminada(
        data: data,
        utilsDataApiRest: utilsDataApiRest,
        keyPlantaProcesamiento:
            Environment.transaccionKeyEstacionamientoInicioIdPlantaEstacionado,
        keyDeposito: Environment.transaccionKeyEstacionamientoInicioIdDeposito,
        perfilUsuario: PerfilUsuario.estacionador,
        idUsuarioVinculado: apiRest.cloudDb.dataShpProvider.idColeccionAuth,
      );
      await utilsDataApiRest.obtenerDataAdicionalRegistro(
        state.esquema,
        data[EnvironmentApiRest.data],
      );
      data[EnvironmentApiRest.coleccion] = state.coleccion;
      emit(
        state.copyWith(
          data: data,
          listaIdCantidadParaEstacionado: [],
          idPropietario: '',
          lstOrigen: [],
        ),
      );
    });
  }
  Future<void> _onObtenerEstacionamientoYmcInicio(
    OnObtenerEstacionamientoYmcInicio event,
    Emitter<EstacionamientoYmcInicioState> emit,
  ) async {
    if (!_checkColeccionIsSet(blocOnObtenerEstacionamientoYmcInicio)) {
      return;
    }
    await _handleAction(blocOnObtenerEstacionamientoYmcInicio, emit, () async {
      final Map<String, dynamic> paramsPrestablecidos = {};
      paramsPrestablecidos[Environment.transaccionKeyIdAdministrador] =
          apiRest.cloudDb.dataShpProvider.idColeccionAuth;
      paramsPrestablecidos[Environment.transaccionKeyEstadoProcesamiento] =
          ProcesosIndustriales.sapecadoSecadoCanchado.clave;
      paramsPrestablecidos[Environment.transaccionKeyProducto] =
          TipoProducto.yerbaMateCanchada.valor;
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
      log(lstDataActualizada.toString());
      for (final element in lstDataActualizada) {
        CloudDb.logDebug(
          'La data de elemento es: ${element[EnvironmentApiRest.data]}',
        );
      }
      final List<Map<String, dynamic>> lstDataFinal =
          event.avanPage == AvanPage.initial
          ? lstDataActualizada
          : [...state.lstData, ...lstDataActualizada];
      emit(state.copyWith(lstData: lstDataFinal, paginado: updatedPaginado));
    });
  }
  Future<void> _onEstableceIdsOrigenNuevaTransaccionEstacionamientoYmcInicio(
    OnEstableceIdsOrigenNuevaTransaccionEstacionamientoYmcInicio event,
    Emitter<EstacionamientoYmcInicioState> emit,
  ) async {
    if (!_checkColeccionIsSet(
      blocOnEstableceIdsOrigenNuevaTransaccionEstacionamientoYmcInicio,
    )) {
      return;
    }
    await _handleAction(
      blocOnEstableceIdsOrigenNuevaTransaccionEstacionamientoYmcInicio,
      emit,
      () async {
        final idsOrigen = <String>[];
        String idPropietario = '';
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
          final cantidadDisponible =
              FlutterUtilsProvider.determinaValorCampo(
                FlutterUtilsProvider.descomponerKey(
                  Environment.transaccionKeyCantidad,
                ),
                transaccion[EnvironmentApiRest.data],
              ) ??
              0.0;
          final idPropietarioTransaccion =
              FlutterUtilsProvider.determinaValorCampo(
                FlutterUtilsProvider.descomponerKey(
                  Environment.transaccionKeyIdPropietario,
                ),
                transaccion[EnvironmentApiRest.data],
              ) ??
              '';
          if (cantidadDisponible < cantidad) {
            throw Exception(
              'La cantidad seleccionada para la transacción con id: $id es mayor a la cantidad disponible.',
            );
          }
          cantidadTotal += cantidad;
          if (idPropietario.isNotEmpty &&
              idPropietarioTransaccion != idPropietario) {
            throw Exception(
              'No se pueden seleccionar transacciones de diferentes propietarios para el estacionamiento de YMC',
            );
          }
          idPropietario = idPropietarioTransaccion;
          idsOrigen.add(id);
        }
        final data = state.data;
        FlutterUtilsProvider.actualizarValorInData(
          FlutterUtilsProvider.descomponerKey(
            Environment.transaccionKeyIdPropietario,
          ),
          data[EnvironmentApiRest.data],
          idPropietario,
        );
        FlutterUtilsProvider.actualizarValorInData(
          FlutterUtilsProvider.descomponerKey(
            Environment.transaccionKeyIdAdministrador,
          ),
          data[EnvironmentApiRest.data],
          apiRest.cloudDb.dataShpProvider.idColeccionAuth,
        );
        FlutterUtilsProvider.actualizarValorInData(
          FlutterUtilsProvider.descomponerKey(
            Environment.transaccionKeyCantidad,
          ),
          data[EnvironmentApiRest.data],
          cantidadTotal,
        );
        FlutterUtilsProvider.actualizarValorInData(
          FlutterUtilsProvider.descomponerKey(
            Environment.transaccionKeyIdOrigen,
          ),
          data[EnvironmentApiRest.data],
          idsOrigen,
        );
        FlutterUtilsProvider.actualizarValorInData(
          FlutterUtilsProvider.descomponerKey(
            Environment.transaccionKeyFechaElaboracion,
          ),
          data[EnvironmentApiRest.data],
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
            fechaMenosAntigua: fechaMasNueva,
            listaIdCantidadParaEstacionado:
                event.listaIdCantidadParaEstacionado,
            isWorkingContinuo: true,
          ),
        );
      },
    );
  }
  Future<void> _onValidaEstacionamientoYmcInicio(
    OnValidaEstacionamientoYmcInicio event,
    Emitter<EstacionamientoYmcInicioState> emit,
  ) async {
    if (!_checkColeccionIsSet(blocOnValidaEstacionamientoYmcInicio)) return;
    await _handleAction(blocOnValidaEstacionamientoYmcInicio, emit, () async {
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
      if (!perfilUsuarioLogueado.contains(PerfilUsuario.estacionador.valor)) {
        throw Exception(
          'La persona logueada no tiene un perfil válido (Estacionador) para realizar el Inicio de Estacionamiento.',
        );
      }
      final idAdministrador =
          FlutterUtilsProvider.determinaValorCampo(
            FlutterUtilsProvider.descomponerKey(
              Environment.transaccionKeyIdAdministrador,
            ),
            event.data[EnvironmentApiRest.data],
          ) ??
          '';
      if (idAdministrador != apiRest.cloudDb.dataShpProvider.idColeccionAuth) {
        throw Exception(
          'El administrador establecido no es el mismo que el usuario logueado.',
        );
      }
      final producto =
          FlutterUtilsProvider.determinaValorCampo(
            FlutterUtilsProvider.descomponerKey(
              Environment.transaccionKeyProducto,
            ),
            event.data[EnvironmentApiRest.data],
          ) ??
          '';
      final tipoProducto = TipoProducto.fromString(producto);
      if (tipoProducto != TipoProducto.yerbaMateCanchada) {
        throw Exception(
          'El Producto establecido no es ${TipoProducto.yerbaMateCanchada.descripcion}',
        );
      }
      final idPropietario =
          FlutterUtilsProvider.determinaValorCampo(
            FlutterUtilsProvider.descomponerKey(
              Environment.transaccionKeyIdPropietario,
            ),
            event.data[EnvironmentApiRest.data],
          ) ??
          '';
      final firma = await DataProvider.obtieneFirmaUsuario(
        utilsDataApiRest: utilsDataApiRest,
        idUsuario: idPropietario,
      );
      if (idPropietario != state.idPropietario) {
        throw Exception(
          'El Propietario establecido del Lote de Yerba enviada a Estacionar no es el mismo que el Propietario de las Transacciones Seleccionadas',
        );
      }
      FlutterUtilsProvider.actualizarValorInData(
        FlutterUtilsProvider.descomponerKey(
          Environment.transaccionKeyFirmaAutorizada,
        ),
        event.data[EnvironmentApiRest.data],
        firma,
      );
      final idPlantaEstacionamientoInicio =
          FlutterUtilsProvider.determinaValorCampo(
            FlutterUtilsProvider.descomponerKey(
              Environment
                  .transaccionKeyEstacionamientoInicioIdPlantaEstacionado,
            ),
            event.data[EnvironmentApiRest.data],
          ) ??
          '';
      final plantaEstacionamiento = await DataProvider.leerRegistro(
        utilsDataApiRest: utilsDataApiRest,
        coleccion: Environment.coleccionPlantaProcesamiento,
        params: {
          EnvironmentApiRest.idServer: idPlantaEstacionamientoInicio,
          Environment.plantaProcesamientoKeyIdUsuario: idAdministrador,
        },
        analizaEstado: true,
        keyDescripcionMsjAuditoria:
            Environment.plantaProcesamientoKeyDescripcion,
      );
      final plantaProduccionOk =
          await DataProvider.determinaSiActividadProductivaEstaOK(
            utilsDataApiRest: utilsDataApiRest,
            plantaProcesamiento: plantaEstacionamiento,
            perfilUsuario: PerfilUsuario.estacionador,
          );
      if (!plantaProduccionOk) {
        throw Exception(
          'El Establecimiento establecido Para estacionar la YMC no está habilitado para la actividad de Estacionamiento de Yerba Mate Canchada',
        );
      }
      final idDepostio =
          FlutterUtilsProvider.determinaValorCampo(
            FlutterUtilsProvider.descomponerKey(
              Environment.transaccionKeyEstacionamientoInicioIdDeposito,
            ),
            event.data[EnvironmentApiRest.data],
          ) ??
          '';
      final deposito = await DataProvider.leerRegistro(
        utilsDataApiRest: utilsDataApiRest,
        coleccion: Environment.coleccionDeposito,
        params: {
          EnvironmentApiRest.idServer: idDepostio,
          Environment.depositoKeyIdPlantaProcesamiento:
              idPlantaEstacionamientoInicio,
          Environment.depositoKeyIdUsuario: idAdministrador,
        },
        analizaEstado: true,
        keyDescripcionMsjAuditoria:
            Environment.plantaProcesamientoKeyDescripcion,
      );
      if (deposito[EnvironmentApiRest.idServer] != idDepostio) {
        throw Exception(
          'El depósito seleccionado para el Inicio del Estacionamiento de YMC no está habilitado o es Incorrecto',
        );
      }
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
          throw Exception(
            'Se intenta generar una transacción de YMC con Orígenes inválidos (id: $id).',
          );
        }
      }
      DataProviderFunc.validaCantidadPrecio(
        data: event.data,
        validarPrecio: false,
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
        throw Exception(
          'Se intenta generar una Transaccion con fecha Anterior a las transacciones de Origen',
        );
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
      log('Error ($blocOnValidaEstacionamientoYmcInicio): $error');
      if (error.isNotEmpty) {
        emit(state.copyWith(error: error, data: null));
      } else {
        emit(state.copyWith(error: '', data: event.data, lstOrigen: lstOrigen));
      }
    });
  }
  Future<void> _onGuardarEstacionamientoYmcInicio(
    OnGuardarEstacionamientoYmcInicio event,
    Emitter<EstacionamientoYmcInicioState> emit,
  ) async {
    if (!_checkColeccionIsSet(blocOnGuardarEstacionamientoYmcInicio)) return;
    await _handleAction(blocOnGuardarEstacionamientoYmcInicio, emit, () async {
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
          Environment.transaccionesOrigen: state.listaIdCantidadParaEstacionado,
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
  Future<void> _onFinalizaIsWorkingContinuoYmcInicio(
    OnFinalizaIsWorkingContinuoYmcInicio event,
    Emitter<EstacionamientoYmcInicioState> emit,
  ) async {
    await _handleAction(
      blocOnFinalizaIsWorkingContinuoYmcInicio,
      emit,
      () async {
        emit(state.copyWith(isWorkingContinuo: false));
      },
    );
  }
  Future<void> _onFiltrarPorFecha(
    OnFiltrarPorFecha event,
    Emitter<EstacionamientoYmcInicioState> emit,
  ) async {
    await _handleAction('OnFiltrarPorFecha', emit, () async {
      final Map<String, dynamic> paramsPrestablecidos = {};
      paramsPrestablecidos[Environment.transaccionKeyIdAdministrador] =
          apiRest.cloudDb.dataShpProvider.idColeccionAuth;
      paramsPrestablecidos[Environment.transaccionKeyEstadoProcesamiento] =
          ProcesosIndustriales.sapecadoSecadoCanchado.clave;
      paramsPrestablecidos[Environment.transaccionKeyProducto] =
          TipoProducto.yerbaMateCanchada.valor;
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
      log(lstDataActualizada.toString());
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
}
