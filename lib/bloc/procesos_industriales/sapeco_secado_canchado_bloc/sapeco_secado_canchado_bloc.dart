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
part 'sapeco_secado_canchado_event.dart';
part 'sapeco_secado_canchado_state.dart';
class SapecoSecadoCanchadoBloc
    extends Bloc<SapecoSecadoCanchadoEvent, SapecoSecadoCanchadoState> {
  static const String blocOnInitSapecoSecadoCanchado = 'OnSapecoSecadoCanchado';
  static const String blocOnNuevaTransaccionYMCSapecoSecadoCanchado =
      'OnNuevaTransaccionYMCSapecoSecadoCanchado';
  static const String blocOnEstableceSecaderoSapecoSecadoCanchado =
      'OnEstableceSecaderoSapecoSecadoCanchado';
  static const String blocOnObtenerSecaderoSapecoSecadoCanchado =
      'OnObtenerSecaderoSapecoSecadoCanchado';
  static const String
  blocOnEstableceIdsOrigenNuevaTransaccionYMCSapecoSecadoCanchado =
      'OnEstableceIdsOrigenNuevaTransaccionYMCSapecoSecadoCanchado';
  static const String blocOnValidaSapecoSecadoCanchado =
      'OnValidaSapecoSecadoCanchado';
  static const String blocOnGuardarSapecoSecadoCanchado =
      'OnGuardarSapecoSecadoCanchado';
  static const String blocOnFinalizaIsWorkingContinuoSecadoCanchado =
      'OnFinalizaIsWorkingContinuoSecadoCanchado';
  static const String blocOnFiltrarPorFecha = 'OnFiltrarPorFecha';
  final ApiRest apiRest;
  final UtilsDataApiRest utilsDataApiRest;
  SapecoSecadoCanchadoBloc({
    required this.apiRest,
    required this.utilsDataApiRest,
  }) : super(SapecoSecadoCanchadoState()) {
    on<OnInitSapecoSecadoCanchado>(_onInitSapecoSecadoCanchado);
    on<OnNuevaTransaccionYMCSapecoSecadoCanchado>(
      _onNuevaTransaccionYMCSapecoSecadoCanchado,
    );
    on<OnEstableceSecaderoSapecoSecadoCanchado>(
      _onEstableceSecaderoSapecoSecadoCanchado,
    );
    on<OnObtenerSecaderoSapecoSecadoCanchado>(
      _onObtenerSecaderoSapecoSecadoCanchado,
    );
    on<OnEstableceIdsOrigenNuevaTransaccionYMCSapecoSecadoCanchado>(
      _onEstableceIdsOrigenNuevaTransaccionYMCSapecoSecadoCanchado,
    );
    on<OnValidaSapecoSecadoCanchado>(_onValidaSapecoSecadoCanchado);
    on<OnGuardarSapecoSecadoCanchado>(_onGuardarSapecoSecadoCanchado);
    on<OnFinalizaIsWorkingContinuoSecadoCanchado>(
      _onFinalizaIsWorkingContinuoSecadoCanchado,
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
    Emitter<SapecoSecadoCanchadoState> emit,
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
  Future<void> _onInitSapecoSecadoCanchado(
    OnInitSapecoSecadoCanchado event,
    Emitter<SapecoSecadoCanchadoState> emit,
  ) async {
    await _handleAction(blocOnInitSapecoSecadoCanchado, emit, () async {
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
  Future<void> _onNuevaTransaccionYMCSapecoSecadoCanchado(
    OnNuevaTransaccionYMCSapecoSecadoCanchado event,
    Emitter<SapecoSecadoCanchadoState> emit,
  ) async {
    if (!_checkColeccionIsSet(blocOnNuevaTransaccionYMCSapecoSecadoCanchado)) {
      return;
    }
    await _handleAction(
      blocOnNuevaTransaccionYMCSapecoSecadoCanchado,
      emit,
      () async {
        final perfilUsuarioLogueado = DataProvider.determinaPerfilUsuario(
          event.usuarioAuth,
        );
        if (!perfilUsuarioLogueado.contains(PerfilUsuario.secadero.valor)) {
          throw Exception(
            'El Usuario Logueado no tiene un perfil válido para Generar YMC (no es Secadero).',
          );
        }
        final Map<String, dynamic> data = {
          ...FlutterUtilsProvider.generaMapaConCampos(
            state.esquema,
            true,
            true,
            [Environment.transaccionKeySapecadoSecadoCanchado],
          ),
        };
        FlutterUtilsProvider.actualizarValorInData(
          FlutterUtilsProvider.descomponerKey(
            Environment.transaccionKeyIdAdministrador,
          ),
          data[EnvironmentApiRest.data],
          apiRest.cloudDb.dataShpProvider.idColeccionAuth,
        );
        await DataProviderFunc.establecePlantaProcesamientoPredeterminada(
          data: data,
          utilsDataApiRest: utilsDataApiRest,
          keyPlantaProcesamiento: Environment.transaccionKeySapecoIdSecadero,
          keyDeposito: Environment.transaccionKeySapecoIdDeposito,
          perfilUsuario: PerfilUsuario.secadero,
          idUsuarioVinculado: apiRest.cloudDb.dataShpProvider.idColeccionAuth,
        );
        FlutterUtilsProvider.actualizarValorInData(
          FlutterUtilsProvider.descomponerKey(
            Environment.transaccionKeyProducto,
          ),
          data[EnvironmentApiRest.data],
          TipoProducto.yerbaMateCanchada.valor,
        );
        FlutterUtilsProvider.actualizarValorInData(
          FlutterUtilsProvider.descomponerKey(
            Environment.transaccionKeyEstadoProcesamiento,
          ),
          data[EnvironmentApiRest.data],
          ProcesosIndustriales.sapecadoSecadoCanchado.clave,
        );
        await utilsDataApiRest.obtenerDataAdicionalRegistro(
          state.esquema,
          data[EnvironmentApiRest.data],
        );
        data[EnvironmentApiRest.coleccion] = state.coleccion;
        emit(
          state.copyWith(
            data: data,
            listaIdCantidadParaPesajeYMC: [],
            cantidadTotal: 0,
            lstOrigen: [],
          ),
        );
      },
    );
  }
  Future<void> _onEstableceSecaderoSapecoSecadoCanchado(
    OnEstableceSecaderoSapecoSecadoCanchado event,
    Emitter<SapecoSecadoCanchadoState> emit,
  ) async {
    await _handleAction(
      blocOnEstableceSecaderoSapecoSecadoCanchado,
      emit,
      () async {
        final secadero = await DataProvider.leerRegistro(
          utilsDataApiRest: utilsDataApiRest,
          coleccion: Environment.coleccionPlantaProcesamiento,
          params: {
            EnvironmentApiRest.idServer: event.idSecadero,
            Environment.plantaProcesamientoKeyIdUsuario:
                apiRest.cloudDb.dataShpProvider.idColeccionAuth,
          },
          analizaEstado: true,
          keyDescripcionMsjAuditoria:
              Environment.plantaProcesamientoKeyDescripcion,
        );
        final plantaProduccionOk =
            await DataProvider.determinaSiActividadProductivaEstaOK(
              utilsDataApiRest: utilsDataApiRest,
              plantaProcesamiento: secadero,
              perfilUsuario: PerfilUsuario.secadero,
            );
        if (!plantaProduccionOk) {
          throw Exception(
            'El Establecimiento establecido no está habilitado para la actividad de Secado de Hoja Verde.',
          );
        }
        final deposito = await DataProvider.leerRegistro(
          utilsDataApiRest: utilsDataApiRest,
          coleccion: Environment.coleccionDeposito,
          params: {
            EnvironmentApiRest.idServer: event.idDeposito,
            Environment.depositoKeyIdUsuario:
                apiRest.cloudDb.dataShpProvider.idColeccionAuth,
            Environment.depositoKeyIdPlantaProcesamiento: event.idSecadero,
          },
          analizaEstado: true,
          keyDescripcionMsjAuditoria: Environment.depositoKeyDescripcion,
        );
        if (deposito[EnvironmentApiRest.idServer] != event.idDeposito) {
          throw Exception(
            'El depósito seleccionado no está habilitado para la actividad de Secado de Hoja Verde.',
          );
        }
        final data = state.data;
        FlutterUtilsProvider.actualizarValorInData(
          FlutterUtilsProvider.descomponerKey(
            Environment.transaccionKeySapecoIdSecadero,
          ),
          data[EnvironmentApiRest.data],
          event.idSecadero,
        );
        FlutterUtilsProvider.actualizarValorInData(
          FlutterUtilsProvider.descomponerKey(
            Environment.transaccionKeySapecoIdDeposito,
          ),
          data[EnvironmentApiRest.data],
          event.idDeposito,
        );
        await utilsDataApiRest.obtenerDataAdicionalRegistro(
          state.esquema,
          data[EnvironmentApiRest.data],
        );
        emit(state.copyWith(data: data, lstData: []));
      },
    );
  }
  Future<void> _onObtenerSecaderoSapecoSecadoCanchado(
    OnObtenerSecaderoSapecoSecadoCanchado event,
    Emitter<SapecoSecadoCanchadoState> emit,
  ) async {
    if (!_checkColeccionIsSet(blocOnObtenerSecaderoSapecoSecadoCanchado)) {
      return;
    }
    await _handleAction(
      blocOnObtenerSecaderoSapecoSecadoCanchado,
      emit,
      () async {
        final Map<String, dynamic> paramsPrestablecidos = {};
        paramsPrestablecidos[Environment.transaccionKeyIdAdministrador] =
            apiRest.cloudDb.dataShpProvider.idColeccionAuth;
        paramsPrestablecidos[Environment.transaccionKeyProducto] =
            TipoProducto.hojaVerde.valor;
        paramsPrestablecidos[EnvironmentApiRest.estado] =
            EstadoRegistro.activo.valor;
        paramsPrestablecidos[Environment.transaccionKeyEstadoProcesamiento] =
            ProcesosIndustriales.pesaje.clave;
        final idSecadero =
            FlutterUtilsProvider.determinaValorCampo(
              FlutterUtilsProvider.descomponerKey(
                Environment.transaccionKeySapecoIdSecadero,
              ),
              state.data[EnvironmentApiRest.data],
            ) ??
            '';
        paramsPrestablecidos[Environment.transaccionKeyPesajeIdSecadero] =
            idSecadero;
        final idDeposito =
            FlutterUtilsProvider.determinaValorCampo(
              FlutterUtilsProvider.descomponerKey(
                Environment.transaccionKeySapecoIdDeposito,
              ),
              state.data[EnvironmentApiRest.data],
            ) ??
            '';
        paramsPrestablecidos[Environment.transaccionKeyPesajeIdDeposito] =
            idDeposito;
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
      },
    );
  }
  Future<void> _onFiltrarPorFecha(
    OnFiltrarPorFecha event,
    Emitter<SapecoSecadoCanchadoState> emit,
  ) async {
    if (!_checkColeccionIsSet(blocOnFiltrarPorFecha)) return;
    await _handleAction(blocOnFiltrarPorFecha, emit, () async {
      final Map<String, dynamic> paramsPrestablecidos = {};
      paramsPrestablecidos[Environment.transaccionKeyIdAdministrador] =
          apiRest.cloudDb.dataShpProvider.idColeccionAuth;
      paramsPrestablecidos[Environment.transaccionKeyProducto] =
          TipoProducto.hojaVerde.valor;
      paramsPrestablecidos[EnvironmentApiRest.estado] =
          EstadoRegistro.activo.valor;
      paramsPrestablecidos[Environment.transaccionKeyEstadoProcesamiento] =
          ProcesosIndustriales.pesaje.clave;
      final idSecadero =
          FlutterUtilsProvider.determinaValorCampo(
            FlutterUtilsProvider.descomponerKey(
              Environment.transaccionKeySapecoIdSecadero,
            ),
            state.data[EnvironmentApiRest.data],
          ) ??
          '';
      paramsPrestablecidos[Environment.transaccionKeyPesajeIdSecadero] =
          idSecadero;
      final idDeposito =
          FlutterUtilsProvider.determinaValorCampo(
            FlutterUtilsProvider.descomponerKey(
              Environment.transaccionKeySapecoIdDeposito,
            ),
            state.data[EnvironmentApiRest.data],
          ) ??
          '';
      paramsPrestablecidos[Environment.transaccionKeyPesajeIdDeposito] =
          idDeposito;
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
  Future<void> _onEstableceIdsOrigenNuevaTransaccionYMCSapecoSecadoCanchado(
    OnEstableceIdsOrigenNuevaTransaccionYMCSapecoSecadoCanchado event,
    Emitter<SapecoSecadoCanchadoState> emit,
  ) async {
    if (!_checkColeccionIsSet(
      blocOnEstableceIdsOrigenNuevaTransaccionYMCSapecoSecadoCanchado,
    )) {
      return;
    }
    await _handleAction(
      blocOnEstableceIdsOrigenNuevaTransaccionYMCSapecoSecadoCanchado,
      emit,
      () async {
        final idsOrigen = <String>[];
        String idPropietario = '',
            descripcionPropietario = '',
            idSecadero = '',
            idDeposito = '';
        double cantidadTotal = 0.0;
        String fechaMenosAntigua = '';
        for (final item in event.listaIdCantidadParaPesajeYMC) {
          final id = item[Environment.transferenciaIdTransaccion];
          final double cantidad =
              double.tryParse('${item[Environment.transaccionKeyCantidad]}') ??
              0.0;
          final transaccion = state.lstData.firstWhere(
            (element) => element[EnvironmentApiRest.idServer] == id,
            orElse: () => <String, dynamic>{},
          );
          if (transaccion.isEmpty) {
            throw Exception('No se encontró la transacción con id: $id');
          }
          final idPropietarioActual =
              FlutterUtilsProvider.determinaValorCampo(
                FlutterUtilsProvider.descomponerKey(
                  Environment.transaccionKeyIdPropietario,
                ),
                transaccion[EnvironmentApiRest.data],
              ) ??
              '';
          if (idPropietarioActual != idPropietario) {
            if (idPropietario.isEmpty) {
              idPropietario = idPropietarioActual;
              descripcionPropietario =
                  FlutterUtilsProvider.determinaValorCampo(
                    FlutterUtilsProvider.descomponerKey(
                      '${Environment.transaccionKeyIdPropietario}${EnvironmentApiRest.dynamicValue}',
                    ),
                    transaccion[EnvironmentApiRest.data],
                  ) ??
                  '';
            } else {
              throw Exception(
                'Los lotes seleccionados NO pertenecen al mismo propietario',
              );
            }
          }
          final idSecaderoActual =
              FlutterUtilsProvider.determinaValorCampo(
                FlutterUtilsProvider.descomponerKey(
                  Environment.transaccionKeyPesajeIdSecadero,
                ),
                transaccion[EnvironmentApiRest.data],
              ) ??
              '';
          if (idSecaderoActual != idSecadero) {
            if (idSecadero.isEmpty) {
              idSecadero = idSecaderoActual;
            } else {
              throw Exception(
                'Los lotes seleccionados NO pertenecen al mismo Secadero',
              );
            }
          }
          final idDepositoActual =
              FlutterUtilsProvider.determinaValorCampo(
                FlutterUtilsProvider.descomponerKey(
                  Environment.transaccionKeyPesajeIdDeposito,
                ),
                transaccion[EnvironmentApiRest.data],
              ) ??
              '';
          if (idDepositoActual != idDeposito) {
            if (idDeposito.isEmpty) {
              idDeposito = idDepositoActual;
            } else {
              throw Exception(
                'Los lotes seleccionados NO pertenecen al mismo Depósito',
              );
            }
          }
          final String fecha =
              FlutterUtilsProvider.determinaValorCampo(
                FlutterUtilsProvider.descomponerKey(
                  Environment.transaccionKeyFecha,
                ),
                transaccion[EnvironmentApiRest.data],
              ) ??
              '';
          if (fechaMenosAntigua.isEmpty ||
              fecha.compareTo(fechaMenosAntigua) > 0) {
            fechaMenosAntigua = fecha;
          }
          final valorCantidadDisponible =
              FlutterUtilsProvider.determinaValorCampo(
                FlutterUtilsProvider.descomponerKey(
                  Environment.transaccionKeyCantidad,
                ),
                transaccion[EnvironmentApiRest.data],
              ) ??
              '0.0';
          final double cantidadDisponible =
              double.tryParse('$valorCantidadDisponible') ?? 0.0;
          if (cantidadDisponible != cantidad) {
            throw Exception(
              'La cantidad seleccionada en la transaccion origen con id: $id es distinta a la cantidad disponible.',
            );
          }
          cantidadTotal += cantidad;
          idsOrigen.add(id);
        }
        final data = state.data;
        FlutterUtilsProvider.actualizarValorInData(
          FlutterUtilsProvider.descomponerKey(
            Environment.transaccionKeyIdOrigen,
          ),
          data[EnvironmentApiRest.data],
          idsOrigen,
        );
        FlutterUtilsProvider.actualizarValorInData(
          FlutterUtilsProvider.descomponerKey(
            Environment.transaccionKeyIdPropietario,
          ),
          data[EnvironmentApiRest.data],
          idPropietario,
        );
        FlutterUtilsProvider.actualizarValorInData(
          FlutterUtilsProvider.descomponerKey(
            '${Environment.transaccionKeyIdPropietario}${EnvironmentApiRest.dynamicValue}',
          ),
          data[EnvironmentApiRest.data],
          descripcionPropietario,
        );
        FlutterUtilsProvider.actualizarValorInData(
          FlutterUtilsProvider.descomponerKey(
            Environment.transaccionKeySapecoIdSecadero,
          ),
          data[EnvironmentApiRest.data],
          idSecadero,
        );
        FlutterUtilsProvider.actualizarValorInData(
          FlutterUtilsProvider.descomponerKey(
            Environment.transaccionKeySapecoIdDeposito,
          ),
          data[EnvironmentApiRest.data],
          idDeposito,
        );
        FlutterUtilsProvider.actualizarValorInData(
          FlutterUtilsProvider.descomponerKey(
            Environment.transaccionKeyCantidad,
          ),
          data[EnvironmentApiRest.data],
          cantidadTotal,
        );
        await utilsDataApiRest.obtenerDataAdicionalRegistro(
          state.esquema,
          data[EnvironmentApiRest.data],
        );
        emit(
          state.copyWith(
            data: data,
            listaIdCantidadParaPesajeYMC: event.listaIdCantidadParaPesajeYMC,
            cantidadTotal: cantidadTotal,
            fechaMenosAntigua: fechaMenosAntigua,
            isWorkingContinuo: true,
          ),
        );
      },
    );
  }
  Future<void> _onValidaSapecoSecadoCanchado(
    OnValidaSapecoSecadoCanchado event,
    Emitter<SapecoSecadoCanchadoState> emit,
  ) async {
    if (!_checkColeccionIsSet(blocOnValidaSapecoSecadoCanchado)) return;
    await _handleAction(blocOnValidaSapecoSecadoCanchado, emit, () async {
      if (event.data.isEmpty) {
        throw Exception('No se ha establecido el valor de data');
      }
      final initConfig = InitConfig();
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
      if (!perfilUsuarioLogueado.contains(PerfilUsuario.secadero.valor)) {
        throw Exception(
          'La persona logueada no tiene un perfil válido (Secadero) para realizar el SapecoSecadoCanchado',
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
        throw Exception('El Administrador establecido es incorrecto');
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
      FlutterUtilsProvider.actualizarValorInData(
        FlutterUtilsProvider.descomponerKey(
          Environment.transaccionKeyFirmaAutorizada,
        ),
        event.data[EnvironmentApiRest.data],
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
      final String fechaElaboracion =
          FlutterUtilsProvider.determinaValorCampo(
            FlutterUtilsProvider.descomponerKey(
              Environment.transaccionKeyFechaElaboracion,
            ),
            event.data[EnvironmentApiRest.data],
          ) ??
          '';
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
        final String fechaElaboracionOrigen =
            FlutterUtilsProvider.determinaValorCampo(
              FlutterUtilsProvider.descomponerKey(
                Environment.transaccionKeyFechaElaboracion,
              ),
              transaccion[EnvironmentApiRest.data],
            ) ??
            '';
        final diferenciaHs =
            FlutterUtilsProvider.estableceDiferenciaEntreFechasEnHs(
              fechaInicial: fechaElaboracionOrigen,
              fechaFinal: fechaElaboracion,
            );
        if (diferenciaHs > initConfig.horasExpiracionHV) {
          throw Exception(
            'La fecha de elaboración de la transacción de origen es mayor a ${initConfig.horasExpiracionHV}hs de la fecha del Canchado.',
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
      List<double> porcentajes = initConfig
          .porcentajesToleranciaPorProcesoIndustrial(
            ProcesosIndustriales.sapecadoSecadoCanchado,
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
        throw Exception(
          'La cantidad de Kg. establecida supera el Margen de tolerancias establecido entre el ingreso y el pesaje Tolerancia => $tolerancia actual=> ${validacionPorcentaje.$2}%',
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
          'Se intenta generar una Transaccion con fecha Anterior a las transacciones de Origen',
        );
      }
      FlutterUtilsProvider.actualizarValorInData(
        FlutterUtilsProvider.descomponerKey(
          Environment.transaccionKeyFechaElaboracion,
        ),
        event.data[EnvironmentApiRest.data],
        fecha,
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
      final updatedLstData = state.lstData.where((item) {
        return !lstOrigen.contains(item[EnvironmentApiRest.idServer]);
      }).toList();
      log('Error ($blocOnValidaSapecoSecadoCanchado): $error');
      if (error.isNotEmpty) {
        emit(state.copyWith(error: error, data: null));
      } else {
        emit(
          state.copyWith(
            error: '',
            data: event.data,
            lstData: updatedLstData,
            lstOrigen: lstOrigen,
          ),
        );
      }
    });
  }
  Future<void> _onGuardarSapecoSecadoCanchado(
    OnGuardarSapecoSecadoCanchado event,
    Emitter<SapecoSecadoCanchadoState> emit,
  ) async {
    if (!_checkColeccionIsSet(blocOnGuardarSapecoSecadoCanchado)) return;
    await _handleAction(blocOnGuardarSapecoSecadoCanchado, emit, () async {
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
          Environment.transaccionesOrigen: state.listaIdCantidadParaPesajeYMC,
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
  Future<void> _onFinalizaIsWorkingContinuoSecadoCanchado(
    OnFinalizaIsWorkingContinuoSecadoCanchado event,
    Emitter<SapecoSecadoCanchadoState> emit,
  ) async {
    await _handleAction(
      blocOnFinalizaIsWorkingContinuoSecadoCanchado,
      emit,
      () async {
        emit(state.copyWith(isWorkingContinuo: false));
      },
    );
  }
}
