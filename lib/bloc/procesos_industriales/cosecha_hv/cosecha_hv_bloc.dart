import 'dart:convert';
import 'dart:developer';
import 'package:api_rest_flutter_mobile/api_rest.dart';
import 'package:api_rest_flutter_mobile/util/utils_data_api_rest.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_data_cloud_provider/flutter_data_cloud_provider.dart';
import 'package:flutter_models_provider/model/campo_esquema_model.dart';
import 'package:flutter_models_provider/model/paginado_model.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:flutter_models_provider/model/objectbox/coleccion_objectbox_model.dart';
import 'package:flutter_utils_providers/flutter_utils_providers.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:yerba_mate_app/data/data_provider.dart';
import 'package:yerba_mate_app/global/environment.dart';
part 'cosecha_hv_event.dart';
part 'cosecha_hv_state.dart';
class CosechaHvBloc extends Bloc<CosechaHvEvent, CosechaHvState> {
  static const String blocOnInitCosechaHv = 'OnInitCosechaHv';
  static const String blocOnObtenerMisTransaccionesHv =
      'OnObtenerMisTransaccionesHv';
  static const String blocOnNuevaCosechaHvPP = 'OnNuevaCosechaHvPP';
  static const String blocOnNuevaCosechaHvPS = 'OnNuevaCosechaHvPS';
  static const String blocOnNuevaCosechaHvSE = 'OnNuevaCosechaHvSE';
  static const String blocOnValidaCosechaHv = 'OnValidaCosechaHv';
  static const String blocOnGuardarCosechaHv = 'OnGuardarCosechaHv';
  static const String blocOnFiltrarPorFecha = 'OnFiltrarPorFecha';
  final ApiRest apiRest;
  final UtilsDataApiRest utilsDataApiRest;
  CosechaHvBloc({
    required this.apiRest,
    required this.utilsDataApiRest,
  }) : super(CosechaHvState()) {
    on<OnInitCosechaHv>(_onInitCosechaHv);
    on<OnObtenerMisTransaccionesHv>(_onObtenerMisTransaccionesHv);
    on<OnNuevaCosechaHvPP>(_onNuevaCosechaHvPP);
    on<OnNuevaCosechaHvPS>(_onNuevaCosechaHvPS);
    on<OnNuevaCosechaHvSE>(_onNuevaCosechaHvSE);
    on<OnValidaCosechaHv>(_onValidaCosechaHv);
    on<OnGuardarCosechaHv>(_onGuardarCosechaHv);
    on<OnFiltrarPorFecha>(_onFiltrarPorFecha);
  }
  bool _checkColeccionIsSet() {
    if (state.coleccion.isEmpty) {
      CloudDb.logDebug('No se ha establecido la colección en CosechaHv');
      return false;
    }
    return true;
  }
  Future<void> _handleAction(
    String actionName,
    Emitter<CosechaHvState> emit,
    Future<void> Function() actionBody,
  ) async {
    if (state.isWorkingAccion[actionName] == true) return;
    final newWorkingAccion = {...state.isWorkingAccion, actionName: true};
    try {
      emit(state.copyWith(
        isWorking: newWorkingAccion.values.any((isWorking) => isWorking),
        isWorkingAccion: newWorkingAccion,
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
        isWorking: doneWorkingAccion.values.any((isWorking) => isWorking),
        isWorkingAccion: doneWorkingAccion,
        accion: actionName,
      ));
    }
  }
  Future<void> _onInitCosechaHv(
      OnInitCosechaHv event, Emitter<CosechaHvState> emit) async {
    try {
      emit(state.copyWith(
        isWorking: true,
        error: '',
        msj: '',
        accion: blocOnInitCosechaHv,
      ));
      final esquema = await apiRest.obtieneEsquema(
        valor: Environment.coleccionTransaccion,
      );
      final perfilUsuarioLogueado =
          DataProvider.determinaPerfilUsuario(event.usuarioAuth);
      final List<Map<String, dynamic>> lstOpcionesCosecha = [];
      for (final element in state.lstOpcionesCosecha) {
        final newItem = {
          ...element,
        };
        newItem['estado'] =
            perfilUsuarioLogueado.contains(newItem['perfilUsuario']);
        lstOpcionesCosecha.add(newItem);
      }
      emit(state.copyWith(
        isWorking: false,
        coleccion: Environment.coleccionTransaccion,
        idFuncionBackend: Environment.idFuncionBackendProcesoAtomicoYerba,
        esquema: esquema,
        lstOpcionesCosecha: lstOpcionesCosecha,
        data: <String, dynamic>{},
        usuarioAuth: event.usuarioAuth,
        lstData: [],
        error: '',
        msj: '',
        accion: blocOnInitCosechaHv,
      ));
    } catch (error, stackTrace) {
      await Sentry.captureException(error, stackTrace: stackTrace);
      emit(state.copyWith(
        isWorking: false,
        error: error.toString(),
        msj: '',
        accion: blocOnInitCosechaHv,
      ));
    }
  }
  Future<void> _onObtenerMisTransaccionesHv(
    OnObtenerMisTransaccionesHv event,
    Emitter<CosechaHvState> emit,
  ) async {
    if (!_checkColeccionIsSet()) return;
    await _handleAction(blocOnObtenerMisTransaccionesHv, emit, () async {
      final Map<String, dynamic> paramsPrestablecidos = {};
      paramsPrestablecidos[EnvironmentApiRest.idAuth] =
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
      final (:params, :limit, :paginacionModel, :skipActual, :argsLocalBD) =
          await utilsDataApiRest.establecerParametrosConsulta(
        operador: OperadorLogicoMongo.and,
        esquema: state.esquema,
        paramsConsulta: query,
        avanPage: event.avanPage,
        paginado: state.paginado,
        soloColeccionesOrigen: true,
        origenColeccion: Environment.origenColeccion,
      );
      final (:rtaConsultaApi, :lstData) =
          await utilsDataApiRest.obtenerDataBloc(
        esquema: state.esquema,
        params: params,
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
      emit(state.copyWith(
        lstData: lstDataActualizada,
        paginado: updatedPaginado,
      ));
    });
  }
  Future<void> _onFiltrarPorFecha(
    OnFiltrarPorFecha event,
    Emitter<CosechaHvState> emit,
  ) async {
    if (!_checkColeccionIsSet()) return;
    await _handleAction(blocOnFiltrarPorFecha, emit, () async {
      final Map<String, dynamic> paramsPrestablecidos = {};
      paramsPrestablecidos[EnvironmentApiRest.idAuth] =
          apiRest.cloudDb.dataShpProvider.idColeccionAuth;
      paramsPrestablecidos[Environment.transaccionKeyProducto] =
          TipoProducto.hojaVerde.valor;
      paramsPrestablecidos[EnvironmentApiRest.estado] =
          EstadoRegistro.activo.valor;
      paramsPrestablecidos[Environment.transaccionKeyEstadoProcesamiento] =
          ProcesosIndustriales.cosecha.clave;
      final Map<String, dynamic> query = {
        ...state.paginado.params,
        ...paramsPrestablecidos,
      };
      final (:params, :limit, :paginacionModel, :skipActual, :argsLocalBD) =
          await utilsDataApiRest.establecerParametrosConsulta(
        operador: OperadorLogicoMongo.and,
        esquema: state.esquema,
        paramsConsulta: query,
        avanPage: AvanPage.initial,
        paginado: state.paginado,
        soloColeccionesOrigen: true,
        origenColeccion: Environment.origenColeccion,
      );
      final (:rtaConsultaApi, :lstData) =
          await utilsDataApiRest.obtenerDataBloc(
        esquema: state.esquema,
        params: Environment.consultaFecha(
            fDesde: event.fdesde, fHasta: event.fhasta, paramsConsulta: params),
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
      emit(state.copyWith(
        lstData: lstDataActualizada,
        paginado: updatedPaginado,
        fDesde: event.fdesde,
        fHasta: event.fhasta,
      ));
    });
  }
  Future<void> _onNuevaCosechaHvPP(
      OnNuevaCosechaHvPP event, Emitter<CosechaHvState> emit) async {
    if (!_checkColeccionIsSet()) return;
    await _handleAction(blocOnNuevaCosechaHvPP, emit, () async {
      final perfilUsuarioLogueado =
          DataProvider.determinaPerfilUsuario(state.usuarioAuth);
      final esProductorPrimario =
          perfilUsuarioLogueado.contains(PerfilUsuario.productorPrimario.valor);
      if (!esProductorPrimario) {
        throw Exception(
          'El Usuario Logueado no tiene un perfil válido para la Carga de Cosecha de Hoja Verde (Productor Primario no corresponde).',
        );
      }
      final Map<String, dynamic> data = {
        ...FlutterUtilsProvider.generaMapaConCampos(
          state.esquema,
          true,
          true,
          [Environment.transaccionKeyCosecha],
        ),
      };
      FlutterUtilsProvider.actualizarValorInData(
        FlutterUtilsProvider.descomponerKey(
          Environment.transaccionKeyIdPropietario,
        ),
        data[EnvironmentApiRest.data],
        apiRest.cloudDb.dataShpProvider.idColeccionAuth,
      );
      await DataProviderFunc.estableceLoteOrigen(
        data: data,
        utilsDataApiRest: utilsDataApiRest,
        keyLoteOrigen: Environment.transaccionKeyIdLoteOrigen,
        idUsuarioLogueado: apiRest.cloudDb.dataShpProvider.idColeccionAuth,
      );
      FlutterUtilsProvider.actualizarValorInData(
        FlutterUtilsProvider.descomponerKey(Environment.transaccionKeyProducto),
        data[EnvironmentApiRest.data],
        TipoProducto.hojaVerde.valor,
      );
      FlutterUtilsProvider.actualizarValorInData(
        FlutterUtilsProvider.descomponerKey(
            Environment.transaccionKeyEstadoProcesamiento),
        data[EnvironmentApiRest.data],
        ProcesosIndustriales.cosecha.clave,
      );
      await utilsDataApiRest.obtenerDataAdicionalRegistro(
        state.esquema,
        data[EnvironmentApiRest.data],
      );
      data[EnvironmentApiRest.coleccion] = state.coleccion;
      final ddjjOk = await DataProvider.determinaSiPPrimarioTineDDJJOk(
          idUsuario: apiRest.cloudDb.dataShpProvider.idColeccionAuth,
          utilsDataApiRest: utilsDataApiRest);
      if (!ddjjOk) {
        throw Exception(
          'El Productor Primario no realizó la estimación de producción anual',
        );
      }
      emit(state.copyWith(
          data: data, error: '', accion: blocOnNuevaCosechaHvPP));
    });
  }
  Future<void> _onNuevaCosechaHvPS(
      OnNuevaCosechaHvPS event, Emitter<CosechaHvState> emit) async {
    if (!_checkColeccionIsSet()) return;
    await _handleAction(blocOnNuevaCosechaHvPS, emit, () async {
      final perfilUsuarioLogueado =
          DataProvider.determinaPerfilUsuario(state.usuarioAuth);
      final esPrestadorServicio =
          perfilUsuarioLogueado.contains(PerfilUsuario.prestadorServicio.valor);
      if (!esPrestadorServicio) {
        throw Exception(
          'El Usuario Logueado no tiene un perfil válido para la Carga de Cosecha de Hoja Verde (Prestador de Servicios no corresponde).',
        );
      }
      final Map<String, dynamic> data = {
        ...FlutterUtilsProvider.generaMapaConCampos(
          state.esquema,
          true,
          true,
          [Environment.transaccionKeyCosecha],
        ),
      };
      FlutterUtilsProvider.actualizarValorInData(
        FlutterUtilsProvider.descomponerKey(
          Environment.transaccionKeyIdPrestadorServicio,
        ),
        data[EnvironmentApiRest.data],
        apiRest.cloudDb.dataShpProvider.idColeccionAuth,
      );
      FlutterUtilsProvider.actualizarValorInData(
        FlutterUtilsProvider.descomponerKey(Environment.transaccionKeyProducto),
        data[EnvironmentApiRest.data],
        TipoProducto.hojaVerde.valor,
      );
      FlutterUtilsProvider.actualizarValorInData(
        FlutterUtilsProvider.descomponerKey(
            Environment.transaccionKeyEstadoProcesamiento),
        data[EnvironmentApiRest.data],
        ProcesosIndustriales.cosecha.clave,
      );
      await utilsDataApiRest.obtenerDataAdicionalRegistro(
        state.esquema,
        data[EnvironmentApiRest.data],
      );
      data[EnvironmentApiRest.coleccion] = state.coleccion;
      emit(state.copyWith(
          data: data, error: '', accion: blocOnNuevaCosechaHvPS));
    });
  }
  Future<void> _onNuevaCosechaHvSE(
      OnNuevaCosechaHvSE event, Emitter<CosechaHvState> emit) async {
    if (!_checkColeccionIsSet()) return;
    await _handleAction(blocOnNuevaCosechaHvSE, emit, () async {
      final perfilUsuarioLogueado =
          DataProvider.determinaPerfilUsuario(state.usuarioAuth);
      final esSecadero =
          perfilUsuarioLogueado.contains(PerfilUsuario.secadero.valor);
      if (!esSecadero) {
        throw Exception(
          'El Usuario Logueado no tiene un perfil válido para la Carga de Cosecha de Hoja Verde (Secadero no corresponde).',
        );
      }
      final Map<String, dynamic> data = {
        ...FlutterUtilsProvider.generaMapaConCampos(
          state.esquema,
          true,
          true,
          [Environment.transaccionKeyCosecha],
        ),
      };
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
        TipoProducto.hojaVerde.valor,
      );
      FlutterUtilsProvider.actualizarValorInData(
        FlutterUtilsProvider.descomponerKey(
            Environment.transaccionKeyEstadoProcesamiento),
        data[EnvironmentApiRest.data],
        ProcesosIndustriales.cosecha.clave,
      );
      await utilsDataApiRest.obtenerDataAdicionalRegistro(
        state.esquema,
        data[EnvironmentApiRest.data],
      );
      data[EnvironmentApiRest.coleccion] = state.coleccion;
      emit(state.copyWith(
          data: data, error: '', accion: blocOnNuevaCosechaHvSE));
    });
  }
  Future<void> _onValidaCosechaHv(
      OnValidaCosechaHv event, Emitter<CosechaHvState> emit) async {
    if (!_checkColeccionIsSet()) return;
    await _handleAction(blocOnValidaCosechaHv, emit, () async {
      if (event.data.isEmpty) {
        throw '(ERRW01) No se a ingresado Informacion de la Cosecha de Hoja Verde, No hay informacion para guardar';
      }
      utilsDataApiRest.actualizarEstructuraDatos(
        [...event.streamValue.keys],
        '',
        event.data[EnvironmentApiRest.data],
        state.esquema,
        event.streamValue,
        event.streamCampoValue,
      );
      final perfilUsuarioLogueado =
          DataProvider.determinaPerfilUsuario(state.usuarioAuth);
      final perfilValido = perfilUsuarioLogueado.any((p) => [
            PerfilUsuario.productorPrimario.valor,
            PerfilUsuario.prestadorServicio.valor,
            PerfilUsuario.secadero.valor,
          ].contains(p));
      if (!perfilValido) {
        throw '(ERRW02) Usted No tiene el Pefil habilitado para Cargar Cosecha de Hoja Verde';
      }
      final (propietario, perfilPropietario) =
          await DataProvider.obtieneDatosUsuario(
        utilsDataApiRest: utilsDataApiRest,
        data: event.data,
        keyBuscado: Environment.transaccionKeyIdPropietario,
      );
      if (propietario.isEmpty || perfilPropietario.isEmpty) {
        throw '(ERRW03) Falta especificar el Productor Primario (Dueño chacra)';
      }
      final (administrador, perfilAdministrador) =
          await DataProvider.obtieneDatosUsuario(
        utilsDataApiRest: utilsDataApiRest,
        data: event.data,
        keyBuscado: Environment.transaccionKeyIdAdministrador,
      );
      final (prestadorServicio, perfilPrestadorServicio) =
          await DataProvider.obtieneDatosUsuario(
        utilsDataApiRest: utilsDataApiRest,
        data: event.data,
        keyBuscado: Environment.transaccionKeyIdPrestadorServicio,
      );
      if (perfilAdministrador.isNotEmpty &&
          !perfilAdministrador.contains(PerfilUsuario.secadero.valor)) {
        throw '(ERRW04) El Secadero que se Cargo No es válido';
      }
      if (perfilPrestadorServicio.isNotEmpty &&
          !perfilPrestadorServicio
              .contains(PerfilUsuario.prestadorServicio.valor)) {
        throw '(ERRW05) El Encargado de la Cosecha y Flete que se Cargo No es válido';
      }
      final producto = FlutterUtilsProvider.determinaValorCampo(
            FlutterUtilsProvider.descomponerKey(
              Environment.transaccionKeyProducto,
            ),
            event.data[EnvironmentApiRest.data],
          ) ??
          '';
      final tipoProducto = TipoProducto.fromString(producto);
      if (tipoProducto != TipoProducto.hojaVerde) {
        throw '(ERRW06) No se Puede Cargar un Producto distinto a ${TipoProducto.hojaVerde.descripcion}';
      }
      DataProviderFunc.validaCantidadPrecio(
          data: event.data, validarPrecio: false);
      final firma = await DataProvider.obtieneFirmaUsuario(
        utilsDataApiRest: utilsDataApiRest,
        idUsuario: propietario[EnvironmentApiRest.idServer],
      );
      FlutterUtilsProvider.actualizarValorInData(
        FlutterUtilsProvider.descomponerKey(
          Environment.transaccionKeyFirmaAutorizada,
        ),
        event.data[EnvironmentApiRest.data],
        firma,
      );
      final idLoteOrigen = FlutterUtilsProvider.determinaValorCampo(
            FlutterUtilsProvider.descomponerKey(
              Environment.transaccionKeyIdLoteOrigen,
            ),
            event.data[EnvironmentApiRest.data],
          ) ??
          '';
      final loteOrigen = await DataProvider.leerRegistro(
        utilsDataApiRest: utilsDataApiRest,
        coleccion: Environment.coleccionPartidaInmobiliaria,
        params: {
          EnvironmentApiRest.idServer: idLoteOrigen,
          Environment.partidaInmobiliariaKeyidUsuario:
              propietario[EnvironmentApiRest.idServer],
        },
        analizaEstado: true,
        keyDescripcionMsjAuditoria:
            Environment.partidaInmobiliariaKeyDescripcion,
      );
      if (idLoteOrigen.isEmpty) {
        throw '(ERRW07) No se ha especificado el Lote Origen (Chacra) de la Nueva Carga de Hoja Verde';
      }
      if (loteOrigen[EnvironmentApiRest.idServer] != idLoteOrigen) {
        throw '(ERRW08) EL Lote que se Tomo como Origen de la Nueva Carga es Incorrecto, los motivos pueden ser que se haya procesado por otra persona o que no exista';
      }
      final fecha = FlutterUtilsProvider.determinaValorCampo(
            FlutterUtilsProvider.descomponerKey(
              Environment.transaccionKeyFecha,
            ),
            event.data[EnvironmentApiRest.data],
          ) ??
          '';
      FlutterUtilsProvider.actualizarValorInData(
        FlutterUtilsProvider.descomponerKey(
          Environment.transaccionKeyFechaElaboracion,
        ),
        event.data[EnvironmentApiRest.data],
        fecha,
      );
      final ddjjOk = await DataProvider.determinaSiPPrimarioTineDDJJOk(
          idUsuario: propietario[EnvironmentApiRest.idServer],
          utilsDataApiRest: utilsDataApiRest);
      if (!ddjjOk) {
        throw '(ERRW08) Para poder Carga el lote de Hoja Verde se debe Cargar la Estimacion de Produccion Anual, para ello debe ir a la seccion de Accesos de Producción Primaria y cargar la misma';
      }
      final validacion = {
        ...await utilsDataApiRest.validaDataInMap(
          esquema: state.esquema,
          mapaActualizado: {
            ...event.data[EnvironmentApiRest.data],
          },
        ),
      };
      final error = validacion.containsKey(EnvironmentApiRest.dataNOk)
          ? validacion[EnvironmentApiRest.error]
          : '';
      if (error is String && error.isNotEmpty) {
        log('Error ($blocOnValidaCosechaHv): $error');
        emit(state.copyWith(
            error: error, msj: '', accion: blocOnValidaCosechaHv));
      } else {
        emit(state.copyWith(
          error: '',
          msj: '',
          data: event.data,
          accion: blocOnValidaCosechaHv,
        ));
      }
    });
  }
  Future<void> _onGuardarCosechaHv(
      OnGuardarCosechaHv event, Emitter<CosechaHvState> emit) async {
    if (!_checkColeccionIsSet()) return;
    await _handleAction(blocOnGuardarCosechaHv, emit, () async {
      if (state.data.isEmpty) {
        throw '(ERRW01) No se a ingresado Informacion de la Cosecha de Hoja Verde, No hay informacion para guardar';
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
        throw '(ERRW08) El Registro que se quiere Cargar ya existe, por favor verifique la información ingresada';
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
        accion: blocOnGuardarCosechaHv,
        msj: dataAtomica
            ? 'La actualización se encuentra en proceso ...Aguarde...'
            : 'Registro guardado correctamente',
      ));
    });
  }
}
