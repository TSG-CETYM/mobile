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
import 'package:yerba_mate_app/data/qr_provdier.dart';
import 'package:yerba_mate_app/data/utils.dart';
import 'package:yerba_mate_app/global/environment.dart';
import 'package:yerba_mate_app/init_config.dart';
part 'pesaje_hv_event.dart';
part 'pesaje_hv_state.dart';
part 'pesaje_hv_func.dart';
class PesajeHvBloc extends Bloc<PesajeHvEvent, PesajeHvState> {
  static const String blocOnInitPesajeHv = 'OnInitPesajeHv';
  static const String blocOnNuevoPesajeHv = 'OnNuevoPesajeHv';
  static const String blocOnObtenerPesajeHv = 'OnObtenerPesajeHv';
  static const String blocOnEstableceIdsOrigenNuevoPesajeHv =
      'OnEstableceIdsOrigenNuevoPesajeHv';
  static const String blocOnValidaPesajeHv = 'OnValidaPesajeHv';
  static const String blocOnGuardarPesajeHv = 'OnGuardarPesajeHv';
  static const String blocOnFiltrarPorFecha = 'OnFiltrarPorFecha';
  static const String blocOnAgregaLoteQR = 'OnAgregaLoteQR';
  final ApiRest apiRest;
  final UtilsDataApiRest utilsDataApiRest;
  PesajeHvBloc({required this.apiRest, required this.utilsDataApiRest})
    : super(PesajeHvState()) {
    on<OnInitPesajeHv>(_onInitPesajeHv);
    on<OnNuevoPesajeHv>(_onNuevoPesajeHv);
    on<OnObtenerPesajeHv>(_onObtenerPesajeHv);
    on<OnEstableceIdsOrigenNuevoPesajeHv>(_onEstableceIdsOrigenNuevoPesajeHv);
    on<OnValidaPesajeHv>(_onValidaPesajeHv);
    on<OnGuardarPesajeHv>(_onGuardarPesajeHv);
    on<OnFiltrarPorFecha>(_onFiltrarPorFecha);
    on<OnAgregaLoteQR>(_onAgregaLoteQR);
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
    Emitter<PesajeHvState> emit,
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
  Future<void> _onInitPesajeHv(
    OnInitPesajeHv event,
    Emitter<PesajeHvState> emit,
  ) async {
    await _handleAction(blocOnInitPesajeHv, emit, () async {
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
          listaIdCantidadParaPesajeHv: [],
          listaIdQR: [],
          listaQRLeidos: [],
          error: '',
          msj: '',
          fDesde: '',
          fHasta: '',
        ),
      );
    });
  }
  Future<void> _onNuevoPesajeHv(
    OnNuevoPesajeHv event,
    Emitter<PesajeHvState> emit,
  ) async {
    if (!_checkColeccionIsSet(blocOnNuevoPesajeHv)) return;
    await _handleAction(blocOnNuevoPesajeHv, emit, () async {
      final perfilUsuarioLogueado = DataProvider.determinaPerfilUsuario(
        event.usuarioAuth,
      );
      if (!perfilUsuarioLogueado.contains(PerfilUsuario.secadero.valor)) {
        throw Exception(
          'El Usuario Logueado no tiene un perfil válido para Pesar Hoja Verde (no es Secadero).',
        );
      }
      final Map<String, dynamic> data = {
        ...FlutterUtilsProvider.generaMapaConCampos(state.esquema, true, true, [
          Environment.transaccionKeyPesaje,
        ], apiRest.cloudDb.dataShpProvider),
      };
      FlutterUtilsProvider.actualizarValorInData(
        FlutterUtilsProvider.descomponerKey(
          Environment.transaccionKeyIdAdministrador,
        ),
        data[EnvironmentApiRest.data],
        apiRest.cloudDb.dataShpProvider.idColeccionAuth,
      );
      FlutterUtilsProvider.actualizarValorInData(
        FlutterUtilsProvider.descomponerKey(
          Environment.transaccionKeyIdPropietario,
        ),
        data[EnvironmentApiRest.data],
        apiRest.cloudDb.dataShpProvider.idColeccionAuth,
      );
      await DataProviderFunc.establecePlantaProcesamientoPredeterminada(
        data: data,
        utilsDataApiRest: utilsDataApiRest,
        keyPlantaProcesamiento: Environment.transaccionKeyPesajeIdSecadero,
        keyDeposito: Environment.transaccionKeyPesajeIdDeposito,
        perfilUsuario: PerfilUsuario.secadero,
        idUsuarioVinculado: apiRest.cloudDb.dataShpProvider.idColeccionAuth,
      );
      FlutterUtilsProvider.actualizarValorInData(
        FlutterUtilsProvider.descomponerKey(Environment.transaccionKeyProducto),
        data[EnvironmentApiRest.data],
        TipoProducto.hojaVerde.valor,
      );
      FlutterUtilsProvider.actualizarValorInData(
        FlutterUtilsProvider.descomponerKey(
          Environment.transaccionKeyEstadoProcesamiento,
        ),
        data[EnvironmentApiRest.data],
        ProcesosIndustriales.pesaje.clave,
      );
      if (event.idRegistroPesaje != null) {
        if (event.idRegistroPesaje!.isNotEmpty) {
          final registroPesaje = await DataProvider.leerRegistro(
            utilsDataApiRest: utilsDataApiRest,
            coleccion: Environment.coleccionRegistroPesaje,
            params: {EnvironmentApiRest.idServer: event.idRegistroPesaje},
          );
          if (registroPesaje.isEmpty) {
            throw Exception(
              'No se encontró el Registro de Pesaje con id: ${event.idRegistroPesaje}',
            );
          }
          final pesoB =
              FlutterUtilsProvider.determinaValorCampo(
                FlutterUtilsProvider.descomponerKey(
                  Environment.registroPesajePesoBruto,
                ),
                registroPesaje[EnvironmentApiRest.data],
              ) ??
              '';
          final pesoBruto = double.tryParse('$pesoB') ?? 0.0;
          final pesoT =
              FlutterUtilsProvider.determinaValorCampo(
                FlutterUtilsProvider.descomponerKey(
                  Environment.registroPesajePesoTara,
                ),
                registroPesaje[EnvironmentApiRest.data],
              ) ??
              '';
          final pesoTara = double.tryParse('$pesoT') ?? 0.0;
          if (pesoBruto > pesoTara) {
            final pesoNeto = pesoBruto - pesoTara;
            FlutterUtilsProvider.actualizarValorInData(
              FlutterUtilsProvider.descomponerKey(
                Environment.transaccionKeyCantidad,
              ),
              data[EnvironmentApiRest.data],
              FlutterUtilsProvider.redondeo('$pesoNeto', 2),
            );
          }
          FlutterUtilsProvider.actualizarValorInData(
            FlutterUtilsProvider.descomponerKey(
              Environment.transaccionKeyPesajeIdRegistroPesaje,
            ),
            data[EnvironmentApiRest.data],
            event.idRegistroPesaje,
          );
          final idSecadero =
              FlutterUtilsProvider.determinaValorCampo(
                FlutterUtilsProvider.descomponerKey(
                  Environment.registroPesajeIdSecadero,
                ),
                registroPesaje[EnvironmentApiRest.data],
              ) ??
              '';
          final idDeposito =
              FlutterUtilsProvider.determinaValorCampo(
                FlutterUtilsProvider.descomponerKey(
                  Environment.registroPesajeIdDeposito,
                ),
                registroPesaje[EnvironmentApiRest.data],
              ) ??
              '';
          FlutterUtilsProvider.actualizarValorInData(
            FlutterUtilsProvider.descomponerKey(
              Environment.transaccionKeyPesajeIdSecadero,
            ),
            data[EnvironmentApiRest.data],
            idSecadero,
          );
          FlutterUtilsProvider.actualizarValorInData(
            FlutterUtilsProvider.descomponerKey(
              Environment.transaccionKeyPesajeIdDeposito,
            ),
            data[EnvironmentApiRest.data],
            idDeposito,
          );
        }
      }
      await utilsDataApiRest.obtenerDataAdicionalRegistro(
        state.esquema,
        data[EnvironmentApiRest.data],
      );
      data[EnvironmentApiRest.coleccion] = state.coleccion;
      emit(
        state.copyWith(
          data: data,
          listaIdCantidadParaPesajeHv: [],
          cantidadTotal: 0,
        ),
      );
    });
  }
  Future<void> _onObtenerPesajeHv(
    OnObtenerPesajeHv event,
    Emitter<PesajeHvState> emit,
  ) async {
    if (!_checkColeccionIsSet(blocOnObtenerPesajeHv)) return;
    await _handleAction(blocOnObtenerPesajeHv, emit, () async {
      final Map<String, dynamic> paramsPrestablecidos = {};
      Environment.cargaPerfilUsuario(
        params: paramsPrestablecidos,
        perfil: event.perfilUsuario,
        idUsuario: event.idUsuario,
      );
      paramsPrestablecidos[Environment.transaccionKeyIdAdministrador] =
          apiRest.cloudDb.dataShpProvider.idColeccionAuth;
      paramsPrestablecidos[Environment.transaccionKeyProducto] =
          TipoProducto.hojaVerde.valor;
      paramsPrestablecidos[EnvironmentApiRest.estado] =
          EstadoRegistro.activo.valor;
      paramsPrestablecidos[Environment.transaccionKeyEstadoProcesamiento] =
          ProcesosIndustriales.cosecha.clave;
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
        state.esquema,
      );
      log(lstDataActualizada.toString());
      emit(
        state.copyWith(
          lstData: lstDataActualizada,
          paginado: updatedPaginado,
          perfilUsuario: event.perfilUsuario,
          idUsuario: event.idUsuario,
        ),
      );
    });
  }
  Future<void> _onFiltrarPorFecha(
    OnFiltrarPorFecha event,
    Emitter<PesajeHvState> emit,
  ) async {
    if (!_checkColeccionIsSet(blocOnFiltrarPorFecha)) return;
    await _handleAction(blocOnFiltrarPorFecha, emit, () async {
      final Map<String, dynamic> paramsPrestablecidos = {};
      Environment.cargaPerfilUsuario(
        params: paramsPrestablecidos,
        perfil: state.perfilUsuario,
        idUsuario: state.idUsuario,
      );
      paramsPrestablecidos[Environment.transaccionKeyIdAdministrador] =
          apiRest.cloudDb.dataShpProvider.idColeccionAuth;
      paramsPrestablecidos[Environment.transaccionKeyProducto] =
          TipoProducto.hojaVerde.valor;
      paramsPrestablecidos[EnvironmentApiRest.estado] =
          EstadoRegistro.activo.valor;
      paramsPrestablecidos[Environment.transaccionKeyEstadoProcesamiento] =
          ProcesosIndustriales.cosecha.clave;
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
  Future<void> _onEstableceIdsOrigenNuevoPesajeHv(
    OnEstableceIdsOrigenNuevoPesajeHv event,
    Emitter<PesajeHvState> emit,
  ) async {
    if (!_checkColeccionIsSet(blocOnEstableceIdsOrigenNuevoPesajeHv)) return;
    await _handleAction(blocOnEstableceIdsOrigenNuevoPesajeHv, emit, () async {
      final idsOrigen = <String>[];
      double cantidadTotal = 0.0;
      String fechaMasNueva = '', fechaElaboracion = '';
      for (final item in event.listaIdCantidadParaPesajeHv) {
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
            'La cantidad seleccionada para la transacción con id: $id es mayor a la cantidad disponible.',
          );
        }
        cantidadTotal += cantidad;
        idsOrigen.add(id);
      }
      final data = state.data;
      FlutterUtilsProvider.actualizarValorInData(
        FlutterUtilsProvider.descomponerKey(Environment.transaccionKeyIdOrigen),
        data[EnvironmentApiRest.data],
        idsOrigen,
      );
      final cantidadTransaccion =
          FlutterUtilsProvider.determinaValorCampo(
            FlutterUtilsProvider.descomponerKey(
              Environment.transaccionKeyCantidad,
            ),
            data[EnvironmentApiRest.data],
          ) ??
          '0.0';
      final cantidad = double.tryParse('$cantidadTransaccion') ?? 0.0;
      if (cantidad == 0) {
        FlutterUtilsProvider.actualizarValorInData(
          FlutterUtilsProvider.descomponerKey(
            Environment.transaccionKeyCantidad,
          ),
          data[EnvironmentApiRest.data],
          cantidadTotal,
        );
      }
      FlutterUtilsProvider.actualizarValorInData(
        FlutterUtilsProvider.descomponerKey(
          Environment.transaccionKeyFechaElaboracion,
        ),
        data[EnvironmentApiRest.data],
        fechaElaboracion,
      );
      emit(
        state.copyWith(
          data: data,
          listaIdCantidadParaPesajeHv: event.listaIdCantidadParaPesajeHv,
          fechaMenosAntigua: fechaMasNueva,
          cantidadTotal: cantidadTotal,
        ),
      );
    });
  }
  Future<void> _onValidaPesajeHv(
    OnValidaPesajeHv event,
    Emitter<PesajeHvState> emit,
  ) async {
    if (!_checkColeccionIsSet(blocOnValidaPesajeHv)) return;
    await _handleAction(blocOnValidaPesajeHv, emit, () async {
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
          'La persona logueada no tiene un perfil válido (Secadero) para realizar el Pesaje.',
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
      if (tipoProducto != TipoProducto.hojaVerde) {
        throw Exception(
          'El Producto establecido no es ${TipoProducto.hojaVerde.descripcion}',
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
            'Se intenta generar una transacción de Pesaje con Orígenes inválidos (id: $id).',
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
              fechaFinal: fecha,
            );
        if (diferenciaHs > initConfig.horasExpiracionHV) {
          throw Exception(
            'La fecha de elaboración de la transacción de origen es mayor a ${initConfig.horasExpiracionHV}hs de la fecha del pesaje.',
          );
        }
      }
      DataProviderFunc.validaCantidadPrecio(
        data: event.data,
        validarPrecio: true,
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
            ProcesosIndustriales.pesaje,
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
      final validacion = {
        ...await utilsDataApiRest.validaDataInMap(
          esquema: state.esquema,
          mapaActualizado: {...event.data[EnvironmentApiRest.data]},
        ),
      };
      final error = validacion.containsKey(EnvironmentApiRest.dataNOk)
          ? validacion[EnvironmentApiRest.error]
          : '';
      log('Error ($blocOnValidaPesajeHv): $error');
      if (error.isNotEmpty) {
        emit(state.copyWith(error: error, data: null));
      } else {
        emit(state.copyWith(error: '', data: event.data));
      }
    });
  }
  Future<void> _onGuardarPesajeHv(
    OnGuardarPesajeHv event,
    Emitter<PesajeHvState> emit,
  ) async {
    if (!_checkColeccionIsSet(blocOnGuardarPesajeHv)) return;
    await _handleAction(blocOnGuardarPesajeHv, emit, () async {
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
          Environment.transaccionesOrigen: state.listaIdCantidadParaPesajeHv,
        },
      );
      if (!response.containsKey(EnvironmentApiRest.dataOk)) {
        throw Exception(response[EnvironmentApiRest.error]);
      }
      final bool dataAtomica =
          response[EnvironmentApiRest.dataAtomica] ?? false;
      emit(
        state.copyWith(
          data: data,
          dataAtomica: dataAtomica
              ? response[EnvironmentApiRest.data]
              : ColeccionObjBox(),
          msj: dataAtomica
              ? 'La Actualización se encuentra en proceso ...Aguarde...'
              : 'Registro guardado correctamente',
        ),
      );
    });
  }
  Future<void> _onAgregaLoteQR(
    OnAgregaLoteQR event,
    Emitter<PesajeHvState> emit,
  ) async {
    if (!_checkColeccionIsSet(blocOnAgregaLoteQR)) return;
    await _handleAction(blocOnAgregaLoteQR, emit, () async {
      final listaQRLeidos = state.listaQRLeidos;
      if (listaQRLeidos.contains(event.qrCode)) {
        emit(state.copyWith(error: '', msj: ''));
        return;
      }
      listaQRLeidos.add(event.qrCode);
      final idQR = QrProvider().desencriptaQR(qr: event.qrCode);
      if (idQR.isEmpty) {
        throw Exception('El QR no contiene información válida');
      }
      final lote = await DataProvider.leerRegistro(
        utilsDataApiRest: utilsDataApiRest,
        coleccion: Environment.coleccionTransaccion,
        params: {
          EnvironmentApiRest.idServer: idQR,
          EnvironmentApiRest.estado: EstadoRegistro.activo.valor,
        },
        analizaEstado: false,
      );
      if (lote.isEmpty) {
        throw Exception(
          '(ERRQ01) La Información del Lote vinculado al QR No se puede Obtener, motivos:\n 1- El Lote no existe\n 2- El Lote no se encuentra Activo \n 3- El Lote Fue asignado a otro Secadero',
        );
      }
      final producto =
          FlutterUtilsProvider.determinaValorCampo(
            FlutterUtilsProvider.descomponerKey(
              Environment.transaccionKeyProducto,
            ),
            lote[EnvironmentApiRest.data],
          ) ??
          '';
      final tipoProducto = TipoProducto.fromString(producto);
      if (tipoProducto != TipoProducto.hojaVerde) {
        throw '(ERRQ02) No se Puede Cargar un Producto distinto a ${TipoProducto.hojaVerde.descripcion}';
      }
      final estadoProcesamiento =
          FlutterUtilsProvider.determinaValorCampo(
            FlutterUtilsProvider.descomponerKey(
              Environment.transaccionKeyEstadoProcesamiento,
            ),
            lote[EnvironmentApiRest.data],
          ) ??
          '';
      if (estadoProcesamiento != ProcesosIndustriales.cosecha.clave) {
        throw '(ERRQ03) El Lote no se encuentra en estado de Cosecha';
      }
      final idAdministrador =
          FlutterUtilsProvider.determinaValorCampo(
            FlutterUtilsProvider.descomponerKey(
              Environment.transaccionKeyIdAdministrador,
            ),
            lote[EnvironmentApiRest.data],
          ) ??
          '';
      if (idAdministrador != apiRest.cloudDb.dataShpProvider.idColeccionAuth) {
        final secadero = await DataProvider.leeUsuario(
          utilsDataApiRest: utilsDataApiRest,
          idUsuario: idAdministrador,
        );
        final denominacionSecadero =
            FlutterUtilsProvider.determinaValorCampo(
              FlutterUtilsProvider.descomponerKey(
                Environment.usuarioKeyDenominacion,
              ),
              secadero[EnvironmentApiRest.data],
            ) ??
            '';
        throw Exception(
          'La Transaccion fue Asignada a otro Secadero ($denominacionSecadero)',
        );
      }
      final lstData = state.lstData;
      final listaIdQR = state.listaIdQR;
      final agrego = agregarLote(
        lstData: lstData,
        listaIdQR: listaIdQR,
        lote: lote,
      );
      emit(
        state.copyWith(
          lstData: lstData,
          listaQRLeidos: listaQRLeidos,
          listaIdQR: listaIdQR,
          msj: agrego ? Environment.loteQRAgregadoOK : '',
        ),
      );
    });
  }
}
