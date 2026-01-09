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
part 'envasado_event.dart';
part 'envasado_state.dart';
class EnvasadoBloc extends Bloc<EnvasadoEvent, EnvasadoState> {
  static const String blocOnInitEnvasado = 'OnInitEnvasado';
  static const String blocOnNuevoEnvasado = 'OnNuevoEnvasado';
  static const String blocOnObtenerEnvasado = 'OnObtenerEnvasado';
  static const String blocOnEstableceIdsOrigenNuevaTransaccionEnvasado =
      'OnEstableceIdsOrigenNuevaTransaccionEnvasado';
  static const String blocOnValidaEnvasado = 'OnValidaEnvasado';
  static const String blocOnGuardarEnvasado = 'OnGuardarEnvasado';
  static const String blocOnFinalizaIsWorkingContinuoEnvasado =
      'OnFinalizaIsWorkingContinuoEnvasado';
  final ApiRest apiRest;
  final UtilsDataApiRest utilsDataApiRest;
  EnvasadoBloc({required this.apiRest, required this.utilsDataApiRest})
    : super(EnvasadoState()) {
    on<OnInitEnvasado>(_onInitEnvasado);
    on<OnNuevoEnvasado>(_onNuevoEnvasado);
    on<OnObtenerEnvasado>(_onObtenerEnvasado);
    on<OnEstableceIdsOrigenNuevaTransaccionEnvasado>(
      _onEstableceIdsOrigenNuevaTransaccionEnvasado,
    );
    on<OnValidaEnvasado>(_onValidaEnvasado);
    on<OnGuardarEnvasado>(_onGuardarEnvasado);
    on<OnFinalizaIsWorkingContinuoEnvasado>(
      _onFinalizaIsWorkingContinuEnvasado,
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
    Emitter<EnvasadoState> emit,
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
  Future<void> _onInitEnvasado(
    OnInitEnvasado event,
    Emitter<EnvasadoState> emit,
  ) async {
    await _handleAction(blocOnInitEnvasado, emit, () async {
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
  Future<void> _onNuevoEnvasado(
    OnNuevoEnvasado event,
    Emitter<EnvasadoState> emit,
  ) async {
    if (!_checkColeccionIsSet(blocOnNuevoEnvasado)) return;
    await _handleAction(blocOnNuevoEnvasado, emit, () async {
      final perfilUsuarioLogueado = DataProvider.determinaPerfilUsuario(
        event.usuarioAuth,
      );
      if (!perfilUsuarioLogueado.contains(PerfilUsuario.fraccionador.valor)) {
        throw Exception(
          'El Usuario Logueado no tiene un perfil válido para Inciar la Envasado (no es un fraccionador).',
        );
      }
      final Map<String, dynamic> data = {
        ...FlutterUtilsProvider.generaMapaConCampos(state.esquema, true, true, [
          Environment.transaccionKeyEnvasado,
        ]),
      };
      FlutterUtilsProvider.actualizarValorInData(
        FlutterUtilsProvider.descomponerKey(Environment.transaccionKeyProducto),
        data[EnvironmentApiRest.data],
        TipoProducto.yerbaMateFraccionada.valor,
      );
      FlutterUtilsProvider.actualizarValorInData(
        FlutterUtilsProvider.descomponerKey(
          Environment.transaccionKeyEstadoProcesamiento,
        ),
        data[EnvironmentApiRest.data],
        ProcesosIndustriales.envasado.clave,
      );
      await utilsDataApiRest.obtenerDataAdicionalRegistro(
        state.esquema,
        data[EnvironmentApiRest.data],
      );
      data[EnvironmentApiRest.coleccion] = state.coleccion;
      emit(
        state.copyWith(
          data: data,
          listaIdCantidadParaEnvasado: [],
          idPropietario: '',
          cantidadTotal: 0,
          lstOrigen: [],
        ),
      );
    });
  }
  Future<void> _onObtenerEnvasado(
    OnObtenerEnvasado event,
    Emitter<EnvasadoState> emit,
  ) async {
    if (!_checkColeccionIsSet(blocOnObtenerEnvasado)) {
      return;
    }
    await _handleAction(blocOnObtenerEnvasado, emit, () async {
      final Map<String, dynamic> paramsPrestablecidos = {};
      paramsPrestablecidos[Environment.transaccionKeyIdAdministrador] =
          apiRest.cloudDb.dataShpProvider.idColeccionAuth;
      paramsPrestablecidos[Environment.transaccionKeyProducto] =
          TipoProducto.yerbaMateMolida.valor;
      paramsPrestablecidos[EnvironmentApiRest.estado] =
          EstadoRegistro.activo.valor;
      paramsPrestablecidos[Environment.transaccionKeyEstadoProcesamiento] =
          ProcesosIndustriales.molienda.clave;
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
      final List<Map<String, dynamic>> lstDataFinal =
          event.avanPage == AvanPage.initial
          ? lstDataActualizada
          : [...state.lstData, ...lstDataActualizada];
      emit(state.copyWith(lstData: lstDataFinal, paginado: updatedPaginado));
    });
  }
  Future<void> _onEstableceIdsOrigenNuevaTransaccionEnvasado(
    OnEstableceIdsOrigenNuevaTransaccionEnvasado event,
    Emitter<EnvasadoState> emit,
  ) async {
    if (!_checkColeccionIsSet(
      blocOnEstableceIdsOrigenNuevaTransaccionEnvasado,
    )) {
      return;
    }
    await _handleAction(
      blocOnEstableceIdsOrigenNuevaTransaccionEnvasado,
      emit,
      () async {
        final idsOrigen = <String>[];
        String idPropietario = '';
        double cantidadTotal = 0;
        String fechaMasNueva = '', fechaElaboracion = '';
        for (final item in event.listaIdCantidadParaEnvasar) {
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
        await DataProviderFunc.establecePlantaProcesamientoPredeterminada(
          data: data,
          utilsDataApiRest: utilsDataApiRest,
          keyPlantaProcesamiento:
              Environment.transaccionKeyEnvasadoIdPlantaEnvasado,
          keyDeposito: Environment.transaccionKeyEnvasadoIdDeposito,
          perfilUsuario: PerfilUsuario.molino,
          idUsuarioVinculado: apiRest.cloudDb.dataShpProvider.idColeccionAuth,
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
            listaIdCantidadParaEnvasado: event.listaIdCantidadParaEnvasar,
            cantidadTotal: cantidadTotal,
            isWorkingContinuo: true,
          ),
        );
      },
    );
  }
  Future<void> _onValidaEnvasado(
    OnValidaEnvasado event,
    Emitter<EnvasadoState> emit,
  ) async {
    if (!_checkColeccionIsSet(blocOnValidaEnvasado)) return;
    await _handleAction(blocOnValidaEnvasado, emit, () async {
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
      if (!perfilUsuarioLogueado.contains(PerfilUsuario.molino.valor)) {
        throw Exception(
          'La persona logueada no tiene un perfil válido (Molino) para realizar la Envasado',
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
      if (tipoProducto != TipoProducto.yerbaMateFraccionada) {
        throw Exception(
          'El Producto establecido no es ${TipoProducto.yerbaMateFraccionada.descripcion}',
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
          'El Propietario establecido del Lote de Yerba enviada a Envasado no es el mismo que el Propietario de las Transacciones Seleccionadas',
        );
      }
      FlutterUtilsProvider.actualizarValorInData(
        FlutterUtilsProvider.descomponerKey(
          Environment.transaccionKeyFirmaAutorizada,
        ),
        event.data[EnvironmentApiRest.data],
        firma,
      );
      final idPlantaEnvasado =
          FlutterUtilsProvider.determinaValorCampo(
            FlutterUtilsProvider.descomponerKey(
              Environment.transaccionKeyEnvasadoIdPlantaEnvasado,
            ),
            event.data[EnvironmentApiRest.data],
          ) ??
          '';
      final plantaEnvasado = await DataProvider.leerRegistro(
        utilsDataApiRest: utilsDataApiRest,
        coleccion: Environment.coleccionPlantaProcesamiento,
        params: {
          EnvironmentApiRest.idServer: idPlantaEnvasado,
          Environment.plantaProcesamientoKeyIdUsuario: idAdministrador,
        },
        analizaEstado: true,
        keyDescripcionMsjAuditoria:
            Environment.plantaProcesamientoKeyDescripcion,
      );
      final plantaProduccionOk =
          await DataProvider.determinaSiActividadProductivaEstaOK(
            utilsDataApiRest: utilsDataApiRest,
            plantaProcesamiento: plantaEnvasado,
            perfilUsuario: PerfilUsuario.molino,
          );
      if (!plantaProduccionOk) {
        throw Exception(
          'El Establecimiento establecido Para Envasado no está habilitado para la actividad de Envasado de Yerba Mate Estacionada',
        );
      }
      final idDepostio =
          FlutterUtilsProvider.determinaValorCampo(
            FlutterUtilsProvider.descomponerKey(
              Environment.transaccionKeyEnvasadoIdDeposito,
            ),
            event.data[EnvironmentApiRest.data],
          ) ??
          '';
      final deposito = await DataProvider.leerRegistro(
        utilsDataApiRest: utilsDataApiRest,
        coleccion: Environment.coleccionDeposito,
        params: {
          EnvironmentApiRest.idServer: idDepostio,
          Environment.depositoKeyIdPlantaProcesamiento: idPlantaEnvasado,
          Environment.depositoKeyIdUsuario: idAdministrador,
        },
        analizaEstado: true,
        keyDescripcionMsjAuditoria:
            Environment.plantaProcesamientoKeyDescripcion,
      );
      if (deposito[EnvironmentApiRest.idServer] != idDepostio) {
        throw Exception(
          'El depósito seleccionado para la Envasado no está habilitado o es Incorrecto',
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
            'Se intenta generar una transacción de YMM con Orígenes inválidos (id: $id).',
          );
        }
      }
      DataProviderFunc.validaCantidadPrecio(
        data: event.data,
        validarPrecio: false,
      );
      final valorCantidad =
          FlutterUtilsProvider.determinaValorCampo(
            FlutterUtilsProvider.descomponerKey(
              Environment.transaccionKeyCantidad,
            ),
            event.data[EnvironmentApiRest.data],
          ) ??
          '';
      final cantidad = double.tryParse('$valorCantidad') ?? 0;
      if (cantidad != state.cantidadTotal) {
        throw Exception(
          'La Cantidad de Kg. Envasada no coincide con la Cantidad Total de Kg. Seleccionado',
        );
      }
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
          'Se intenta generar una Transacción con fecha Anterior a las transacciones de Origen',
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
      log('Error ($blocOnValidaEnvasado): $error');
      if (error.isNotEmpty) {
        emit(state.copyWith(error: error, data: null));
      } else {
        emit(state.copyWith(error: '', data: event.data, lstOrigen: lstOrigen));
      }
    });
  }
  Future<void> _onGuardarEnvasado(
    OnGuardarEnvasado event,
    Emitter<EnvasadoState> emit,
  ) async {
    if (!_checkColeccionIsSet(blocOnGuardarEnvasado)) return;
    await _handleAction(blocOnGuardarEnvasado, emit, () async {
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
          Environment.transaccionesOrigen: state.listaIdCantidadParaEnvasado,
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
  Future<void> _onFinalizaIsWorkingContinuEnvasado(
    OnFinalizaIsWorkingContinuoEnvasado event,
    Emitter<EnvasadoState> emit,
  ) async {
    await _handleAction(
      blocOnFinalizaIsWorkingContinuoEnvasado,
      emit,
      () async {
        emit(state.copyWith(isWorkingContinuo: false));
      },
    );
  }
  Future<void> _onFiltrarPorFecha(
    OnFiltrarPorFecha event,
    Emitter<EnvasadoState> emit,
  ) async {
    await _handleAction('OnFiltrarPorFecha', emit, () async {
      final Map<String, dynamic> paramsPrestablecidos = {};
      paramsPrestablecidos[Environment.transaccionKeyIdAdministrador] =
          apiRest.cloudDb.dataShpProvider.idColeccionAuth;
      paramsPrestablecidos[Environment.transaccionKeyProducto] =
          TipoProducto.yerbaMateMolida.valor;
      paramsPrestablecidos[EnvironmentApiRest.estado] =
          EstadoRegistro.activo.valor;
      paramsPrestablecidos[Environment.transaccionKeyEstadoProcesamiento] =
          ProcesosIndustriales.molienda.clave;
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
