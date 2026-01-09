import 'dart:convert';
import 'dart:developer';
import 'package:api_rest_flutter_mobile/api_rest.dart';
import 'package:api_rest_flutter_mobile/util/utils_data_api_rest.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/provider/eval_provider.dart';
import 'package:flutter_data_cloud_provider/flutter_data_cloud_provider.dart';
import 'package:flutter_http_provider/flutter_http_provider.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:flutter_models_provider/model/campo_esquema_model.dart';
import 'package:flutter_models_provider/model/objectbox/coleccion_objectbox_model.dart';
import 'package:flutter_utils_providers/flutter_utils_providers.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:yerba_mate_app/data/data_provider.dart';
import 'package:yerba_mate_app/global/environment.dart';
import 'package:yerba_mate_app/init_config.dart';
part 'perfil_operador_event.dart';
part 'perfil_operador_state.dart';
part 'perfil_operador_func.dart';
class PerfilOperadorBloc
    extends Bloc<PerfilOperadorEvent, PerfilOperadorState> {
  static const String blocOnEstablecePerfil = 'OnEstablecePerfil';
  static const String blocOnActualizaEstadoPerfil = 'OnActualizaEstadoPerfil';
  static const String blocOnValidaPerfil = 'OnValidaPerfil';
  static const String blocOnGuardaPerfil = 'OnGuardaPerfil';
  static const String blocOnModificaEmailPerfil = 'OnModificaEmailPerfil';
  static const String blocOnValidaEmailPerfil = 'OnValidaEmailPerfil';
  static const String blocOnCambiaPasswordPerfil = 'OnCambiaPasswordPerfil';
  static const String blocOnObtenerActividadesVinculadas =
      'OnObtenerActividadesVinculadas';
  static const String blocOnAgregaNuevoItemActividadProductiva =
      'OnAgregaNuevoItemActividadProductiva';
  static const String blocOnEliminaItemActividadProductiva =
      'OnEliminaItemActividadProductiva';
  static const String blocOnMarcarComoPrinicpal = 'OnMarcarComoPrinicpal';
  static const String blocOnGuardaActividadesVinculadas =
      'OnGuardaActividadesVinculadas';
  static const String blocOnInitCargaImagenValidacion =
      'OnInitCargaImagenValidacion';
  static const String blocOnCargarImagenValidacion = 'OnCargarImagenValidacion';
  static const String blocOnGuardarImagenValidacion =
      'OnGuardarImagenValidacion';
  static const String blocOnEliminarCuentaUsuario = 'OnEliminarCuentaUsuario';
  static const String fichaPerfilDatosBasicos = '67e53b9370683f0d4e600137';
  static const String fichaPerfilDomicilio = '67e5522070683f0d4e600147';
  static const String fichaPerfilPersonaJuridica = '67e55b7970683f0d4e60015b';
  static const String fichaPerfilPersonaFisica = '67e55c1e70683f0d4e60015d';
  final ApiRest apiRest;
  final UtilsDataApiRest utilsDataApiRest;
  final EvalProvider evalProvider;
  final config = InitConfig();
  PerfilOperadorBloc({
    required this.apiRest,
    required this.utilsDataApiRest,
    required this.evalProvider,
  }) : super(PerfilOperadorState()) {
    on<OnEstablecePerfil>(_onEstablecePerfil);
    on<OnActualizaEstadoPerfil>(_onActualizaEstadoPerfil);
    on<OnValidaPerfilOperador>(_onValidaPerfilOperador);
    on<OnGuardaPerfil>(_onGuardaPerfil);
    on<OnModificaEmailPerfil>(_onModificaEmailPerfil);
    on<OnValidaEmailPerfil>(_onValidaEmailPerfil);
    on<OnCambiaPasswordPerfil>(_onCambiaPasswordPerfil);
    on<OnObtieneActividadesVinculadas>(_onObtenerActividadesVinculadas);
    on<OnAgregaNuevoItemActividadProductiva>(
        _onAgregaNuevoItemActividadProductiva);
    on<OnEliminarItemActividadProductiva>(_onEliminaItemActividadProductiva);
    on<OnMarcarComoActividadPrincipal>(_onMarcarComoPrincipal);
    on<OnGuardaActividadesVinculadas>(_onGuardaActividadesVinculadas);
    on<OnInitCargaImagenValidacion>(_onInitCargaImagenValidacion);
    on<OnCargarImagenValidacion>(_onCargarImagenValidacion);
    on<OnGuardarImagenValidacion>(_onGuardarImagenValidacion);
    on<OnEliminarCuentaUsuario>(_onEliminarCuentaUsuario);
  }
  Future<void> _onEstablecePerfil(
      OnEstablecePerfil event, Emitter<PerfilOperadorState> emit) async {
    try {
      emit(state.copyWith(
        isWorking: true,
        error: '',
        msj: '',
        accion: blocOnEstablecePerfil,
      ));
      final esquemaPersona =
          await apiRest.obtieneEsquema(valor: Environment.coleccionUsuario);
      if (esquemaPersona.isEmpty) {
        throw 'No se ha podido obtener el esquema de la coleccion';
      }
      final usuarioLogueado = await DataProvider.leerRegistro(
          utilsDataApiRest: utilsDataApiRest,
          coleccion: apiRest.cloudDb.dataShpProvider.coleccionAuth,
          params: {
            EnvironmentApiRest.idServer:
                apiRest.cloudDb.dataShpProvider.idColeccionAuth
          });
      final List<String> perfilUsuarioLogueado = [
        ...FlutterUtilsProvider.determinaValorCampo(
                FlutterUtilsProvider.descomponerKey(
                    Environment.usuarioKeyPerfilUsuario),
                usuarioLogueado[EnvironmentApiRest.data]) ??
            []
      ];
      final List<Map<String, dynamic>> perfiles = [];
      TipoPersona tipoPersona = state.tipoPersona;
      for (final perfil in PerfilUsuario.values) {
        final perfilOn = perfilUsuarioLogueado.contains(perfil.valor);
        final item = {
          'descripcionPerfil': perfil.descripcion,
          'tipoPerfil': perfil.valor,
          EnvironmentApiRest.estado: perfilOn,
          'productoPerfil': List<TipoProducto>.from(perfil.productos),
        };
        perfiles.add(item);
      }
      final tipoPersonaData = PerfilOperadorFunc.obtieneDataPorKey(
          usuarioLogueado, 'data.tipoPersona');
      tipoPersona = TipoPersona.fromString(tipoPersonaData ?? '');
      emit(state.copyWith(
        isWorking: false,
        esquemaUsuario: esquemaPersona,
        data: usuarioLogueado,
        perfiles: perfiles,
        tipoPersona: tipoPersona,
        coleccion: Environment.coleccionUsuario,
        error: '',
        msj: '',
        accion: blocOnEstablecePerfil,
      ));
    } catch (error, stackTrace) {
      await Sentry.captureException(error, stackTrace: stackTrace);
      emit(state.copyWith(
        isWorking: false,
        error: error.toString(),
        msj: '',
        accion: blocOnEstablecePerfil,
      ));
    }
  }
  bool _checkColeccion(String actionName) {
    if (state.coleccion.isEmpty) {
      log('[$actionName] No se ha establecido la colección. Primero ejecutar OnEstablecePerfil.');
      return false;
    }
    return true;
  }
  Future<void> _handleAction(
    String actionName,
    Emitter<PerfilOperadorState> emit,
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
      emit(state.copyWith(
        isWorking: true,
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
        isWorking: false,
        isWorkingAccion: doneWorkingAccion,
        accion: actionName,
      ));
    }
  }
  Future<void> _onActualizaEstadoPerfil(
      OnActualizaEstadoPerfil event, Emitter<PerfilOperadorState> emit) async {
    await _handleAction(blocOnActualizaEstadoPerfil, emit, () async {
      final perfiles = state.perfiles;
      for (final item in perfiles) {
        if (item['tipoPerfil'] == event.tipoPerfil) {
          item[EnvironmentApiRest.estado] =
              !(item[EnvironmentApiRest.estado] ?? true);
        }
      }
      emit(state.copyWith(
          perfiles: perfiles, error: '', accion: blocOnActualizaEstadoPerfil));
    });
  }
  Future<void> _onValidaPerfilOperador(
    OnValidaPerfilOperador event,
    Emitter<PerfilOperadorState> emit,
  ) async {
    if (!_checkColeccion(blocOnValidaPerfil)) return;
    await _handleAction(blocOnValidaPerfil, emit, () async {
      if (event.data.isEmpty) {
        throw Exception('No se ha establecido el valor de data');
      }
      final keys = [...event.streamValue.keys];
      utilsDataApiRest.actualizarEstructuraDatos(
        keys,
        '',
        event.data[EnvironmentApiRest.data],
        state.esquemaActividadesVinculadas,
        event.streamValue,
        event.streamCampoValue,
      );
      final errorEval = await evalProvider.ejecutaEval(
        argsEval: [
          state.data,
          event.streamValue,
          state.esquemaActividadesVinculadas
        ],
        idEvalCodigo: state.esquemaActividadesVinculadas['validacionEval'] ??
            EvalProvider.instance!.idValidacionDefecto,
      );
      if (errorEval.isNotEmpty) throw Exception(errorEval);
      emit(state.copyWith(error: '', msj: '', data: event.data));
    });
  }
  Future<void> _onGuardaPerfil(
      OnGuardaPerfil event, Emitter<PerfilOperadorState> emit) async {
    await _handleAction(blocOnGuardaPerfil, emit, () async {
      final perfilUsuario = <String>[];
      for (final item in state.perfiles) {
        if (item[EnvironmentApiRest.estado] == true) {
          perfilUsuario.add(item['tipoPerfil']);
        }
      }
      final data = {...state.data};
      FlutterUtilsProvider.actualizarValorInData(
          FlutterUtilsProvider.descomponerKey(
              Environment.usuarioKeyPerfilUsuario),
          data[EnvironmentApiRest.data],
          perfilUsuario);
      final dataToObjBox = ColeccionObjBox(
        coleccion: Environment.coleccionUsuario,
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
      if (dataToObjBox.idServer.isEmpty) {
        throw Exception(
          'No se puede actualizar el Perfil. No posee id',
        );
      }
      final response = await apiRest.actualizar(
        data: dataToObjBox,
        versionData: '1',
      );
      if (!response.containsKey(EnvironmentApiRest.dataOk)) {
        throw Exception(response[EnvironmentApiRest.error]);
      }
      emit(state.copyWith(
        data: data,
        accion: blocOnGuardaPerfil,
        msj: 'La actualización del Perfil se realizó correctamente',
      ));
    });
  }
  Future<void> _onModificaEmailPerfil(
      OnModificaEmailPerfil event, Emitter<PerfilOperadorState> emit) async {
    await _handleAction(blocOnModificaEmailPerfil, emit, () async {
      if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(event.email)) {
        throw 'El correo electrónico ingresado no es válido';
      }
      final params = {
        'consulta': jsonEncode({'data.email': event.email}),
      };
      final (:rtaConsultaApi, :lstData) =
          await utilsDataApiRest.obtenerDataBloc(
        esquema: state.esquemaActividadesVinculadas,
        params: params,
        limit: 999,
        skipActual: 0,
        argsLocalBD: [[], [], []],
        coleccion: Environment.coleccionUsuario,
      );
      if (lstData.isNotEmpty) {
        throw 'Ya existe un usuario con el correo ${event.email}';
      }
      final data = {...state.data};
      FlutterUtilsProvider.actualizarValorInData(
          FlutterUtilsProvider.descomponerKey(Environment.registroKeyEmail),
          data[EnvironmentApiRest.data],
          event.email);
      final dataToObjBox = ColeccionObjBox(
        coleccion: Environment.coleccionUsuario,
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
      if (dataToObjBox.idServer.isEmpty) {
        throw Exception(
          'No se puede actualizar el Perfil. No posee id',
        );
      }
      final response = await apiRest.actualizar(
        data: dataToObjBox,
        versionData: '1',
      );
      if (!response.containsKey(EnvironmentApiRest.dataOk)) {
        throw Exception(response[EnvironmentApiRest.error]);
      }
      final newData = await utilsDataApiRest
          .obtieneData<ColeccionObjBox>(response[EnvironmentApiRest.data]);
      emit(state.copyWith(
        data: newData,
        accion: blocOnModificaEmailPerfil,
        msj: 'La actualización del correo electrónico se realizó correctamente',
      ));
    });
  }
  Future<void> _onValidaEmailPerfil(
      OnValidaEmailPerfil event, Emitter<PerfilOperadorState> emit) async {
    await _handleAction(blocOnValidaEmailPerfil, emit, () async {
      final timeStampInicio = state.timeStampEnvio;
      final timieStamp = DateTime.now().millisecondsSinceEpoch;
      int cantidadEnvios = state.contidadEnviosMail + 1;
      if (cantidadEnvios > 2) {
        if ((timieStamp - timeStampInicio) < 600000) {
          throw 'Se ha superado la cantidad de envios de correo en 10 minuto';
        }
        cantidadEnvios = 1;
      }
      final response = await apiRest.cloudDb.enviaMailValidacion();
      if (!response.containsKey(EnvironmentApiRest.dataOk)) {
        throw Exception(response[EnvironmentApiRest.error]);
      }
      final data = {...state.data};
      final emial = FlutterUtilsProvider.determinaValorCampo(
              [Environment.registroKeyEmail], data) ??
          '';
      emit(state.copyWith(
        contidadEnviosMail: cantidadEnvios,
        timeStampEnvio: (cantidadEnvios == 1) ? timieStamp : null,
        accion: blocOnValidaEmailPerfil,
        msj: 'Se envió el correo de validación a $emial',
      ));
    });
  }
  Future<void> _onCambiaPasswordPerfil(
      OnCambiaPasswordPerfil event, Emitter<PerfilOperadorState> emit) async {
    await _handleAction(blocOnCambiaPasswordPerfil, emit, () async {
      if (event.currentPassword == event.newPassword) {
        throw 'La nueva contraseña no puede ser igual a la actual';
      }
      if (!FlutterUtilsProvider.validaPassword(
          NivelSeguridadPassword.medio, event.newPassword)) {
        throw 'La contraseña no es segura';
      }
      final response = await apiRest.cloudDb.password(
          currentPassword: event.currentPassword,
          newPassword: event.newPassword);
      if (!response.containsKey(EnvironmentApiRest.dataOk)) {
        throw Exception(response[EnvironmentApiRest.error]);
      }
      emit(state.copyWith(
        accion: blocOnCambiaPasswordPerfil,
        msj: 'Se actualizó la contraseña de forma correcta',
      ));
    });
  }
  Future<void> _onObtenerActividadesVinculadas(
      OnObtieneActividadesVinculadas event,
      Emitter<PerfilOperadorState> emit) async {
    await _handleAction(blocOnObtenerActividadesVinculadas, emit, () async {
      List<Map<String, dynamic>> actividadesVinculadasATM = [];
      List<Map<String, dynamic>> actividadesVinculadasCETYM = [];
      final actividadesVinculadas = await _obtenerActividades();
      actividadesVinculadasATM = _obtenerActividadesPorOrigen(
          lstData: actividadesVinculadas, plataforma: PlataformaOrigen.atm);
      actividadesVinculadasCETYM = _obtenerActividadesPorOrigen(
          lstData: actividadesVinculadas, plataforma: PlataformaOrigen.cetym);
      final esquemaActividadesVinculadas = await apiRest.obtieneEsquema(
        valor: Environment.coleccionActividadVinculadaATM,
      );
      emit(state.copyWith(
        esquemaActividadesVinculadas: esquemaActividadesVinculadas,
        actividadesVinculadaCETYM: actividadesVinculadasCETYM,
        dataActividadVinculadasATM: actividadesVinculadasATM,
        permiteCambiarActividadPrincipal: actividadesVinculadasATM.isEmpty &&
            actividadesVinculadasCETYM.isEmpty,
        accion: blocOnObtenerActividadesVinculadas,
      ));
    });
  }
  Future<void> _onAgregaNuevoItemActividadProductiva(
      OnAgregaNuevoItemActividadProductiva event,
      Emitter<PerfilOperadorState> emit) async {
    await _handleAction(blocOnAgregaNuevoItemActividadProductiva, emit,
        () async {
      List<Map<String, dynamic>> actividadesVinculadasATM = [
        ...state.dataActividadVinculadasATM
      ];
      List<Map<String, dynamic>> actividadesVinculadasCETYM = [
        ...state.actividadesVinculadaCETYM
      ];
      if (event.idActividadATM.isEmpty) {
        throw 'No se ha establecido el id de la actividad';
      }
      if (actividadesVinculadasCETYM
          .any((e) => e['idActividadAtm'] == event.idActividadATM)) {
        throw 'Ya existe una actividad vinculada a CETYM';
      }
      if (actividadesVinculadasATM
          .any((e) => e['idActividadAtm'] == event.idActividadATM)) {
        throw 'Ya existe una actividad vinculada a ATM';
      }
      final actividadAtm = {
        ...await utilsDataApiRest.leerRegistroData(
          value: event.idActividadATM,
          key: TipoId.idServer.name,
          coleccion: Environment.coleccionActividadATM,
        )
      };
      Map<String, dynamic> dataRegistro =
          _armarDataNuevaActividad(actividadAtm);
      dataRegistro['actividadPrincipal'] = actividadesVinculadasCETYM.isEmpty &&
          actividadesVinculadasATM.isEmpty;
      dataRegistro['plataformaOrigen'] = PlataformaOrigen.cetym.valor;
      actividadesVinculadasCETYM.add(dataRegistro);
      emit(state.copyWith(
        dataActividadVinculadasATM: actividadesVinculadasATM,
        actividadesVinculadaCETYM: actividadesVinculadasCETYM,
        accion: blocOnAgregaNuevoItemActividadProductiva,
      ));
    });
  }
  Future<void> _onEliminaItemActividadProductiva(
      OnEliminarItemActividadProductiva event,
      Emitter<PerfilOperadorState> emit) async {
    await _handleAction(blocOnEliminaItemActividadProductiva, emit, () async {
      List<Map<String, dynamic>> actividadesVinculadasATM = [
        ...state.dataActividadVinculadasATM
      ];
      List<Map<String, dynamic>> actividadesVinculadasCETYM = [
        ...state.actividadesVinculadaCETYM
      ];
      if (event.idActividadProductiva.isEmpty) {
        throw 'No se ha establecido el id de la actividad';
      }
      actividadesVinculadasCETYM.removeWhere((e) =>
          e['idActividadAtm'] == event.idActividadProductiva &&
          e['estado'] == null);
      actividadesVinculadasATM.removeWhere((e) =>
          e['idActividadAtm'] == event.idActividadProductiva &&
          e['estado'] == null);
      emit(state.copyWith(
        dataActividadVinculadasATM: actividadesVinculadasATM,
        actividadesVinculadaCETYM: actividadesVinculadasCETYM,
        accion: blocOnEliminaItemActividadProductiva,
      ));
    });
  }
  Future<void> _onMarcarComoPrincipal(OnMarcarComoActividadPrincipal event,
      Emitter<PerfilOperadorState> emit) async {
    await _handleAction(blocOnMarcarComoPrinicpal, emit, () async {
      if (event.idActividadProductiva.isEmpty) {
        throw 'No se ha establecido el id de la actividad';
      }
      if (!state.permiteCambiarActividadPrincipal) {
        throw 'No se puede cambiar la actividad principal';
      }
      List<Map<String, dynamic>> actividadesVinculadasATM = [
        ...state.dataActividadVinculadasATM
      ];
      List<Map<String, dynamic>> actividadesVinculadasCETYM = [
        ...state.actividadesVinculadaCETYM
      ];
      for (final e in actividadesVinculadasCETYM) {
        if (e['idActividadAtm'] == event.idActividadProductiva) {
          e['actividadPrincipal'] = true;
        } else {
          e['actividadPrincipal'] = false;
        }
      }
      for (final e in actividadesVinculadasATM) {
        if (e['idActividadAtm'] == event.idActividadProductiva) {
          e['actividadPrincipal'] = true;
        } else {
          e['actividadPrincipal'] = false;
        }
      }
      emit(state.copyWith(
        dataActividadVinculadasATM: actividadesVinculadasATM,
        actividadesVinculadaCETYM: actividadesVinculadasCETYM,
        accion: blocOnMarcarComoPrinicpal,
      ));
    });
  }
  Future<void> _onGuardaActividadesVinculadas(
      OnGuardaActividadesVinculadas event,
      Emitter<PerfilOperadorState> emit) async {
    await _handleAction(blocOnGuardaActividadesVinculadas, emit, () async {
      List<Map<String, dynamic>> actividadesGuardar = [
        ..._preparaRegistrosGuardar()
      ];
      if (actividadesGuardar.isEmpty) {
        throw 'No se han encontrado actividades para guardar';
      }
      actividadesGuardar = [
        ...actividadesGuardar.map((item) {
          item = _preparaParaGuardar(
              coleccion: Environment.coleccionActividadVinculadaATM,
              data: item,
              esquema: state.esquemaActividadesVinculadas);
          return item;
        })
      ];
      List<String> nuevosPerfilesUsuario =
          _preparaNuevasPerfilesUsuario({...state.data});
      await _guardarActividadesVinculadas(
          lstRegistros: actividadesGuardar,
          nuevosPerfiles: nuevosPerfilesUsuario);
      await apiRest.cloudDb.eliminaCacheInCacheShpProvider(
          Environment.coleccionActividadVinculadaATM);
      await apiRest.cloudDb
          .eliminaCacheInCacheShpProvider(Environment.coleccionUsuario);
      emit(state.copyWith(
        accion: blocOnGuardaActividadesVinculadas,
      ));
    });
  }
  Future<void> _onInitCargaImagenValidacion(OnInitCargaImagenValidacion event,
      Emitter<PerfilOperadorState> emit) async {
    await _handleAction(blocOnInitCargaImagenValidacion, emit, () async {
      final esquemaValidacion = await apiRest.obtieneEsquema(
          valor: Environment.coleccionValidacionIdentidad);
      if (esquemaValidacion.isEmpty) {
        throw 'No se ha podido obtener el esquema de la coleccion';
      }
      final (:rtaConsultaApi, :lstData) =
          await utilsDataApiRest.obtenerDataBloc(
        esquema: esquemaValidacion,
        params: {
          'consulta': jsonEncode({
            '${EnvironmentApiRest.data}.${Environment.misDocumentosKeyIdUsuario}':
                config.idColeccionAuth
          })
        },
        limit: 1,
        skipActual: 0,
        ordenar: jsonEncode({EnvironmentApiRest.creadoEl: -1}),
        argsLocalBD: [[], [], []],
        coleccion: Environment.coleccionValidacionIdentidad,
      );
      final lstDataActualizada =
          utilsDataApiRest.formateaRespuesta(lstData, esquemaValidacion);
      Map<String, dynamic> dataArchivoRegistro = {};
      if (lstDataActualizada.isNotEmpty) {
        dataArchivoRegistro = lstDataActualizada[0];
      } else {
        dataArchivoRegistro = {
          ...FlutterUtilsProvider.generaMapaConCampos(
            esquemaValidacion,
            false,
          )
        };
        actualiDataPorKey(
            dataArchivoRegistro,
            Environment.misDocumentosKeyIdUsuario,
            apiRest.cloudDb.dataShpProvider.idColeccionAuth);
        actualiDataPorKey(dataArchivoRegistro, 'metodoDeValidacion', 'M');
      }
      emit(state.copyWith(
        esquemaDocumentos: esquemaValidacion,
        dataDocumentos: dataArchivoRegistro,
        accion: blocOnInitCargaImagenValidacion,
      ));
    });
  }
  Future<void> _onCargarImagenValidacion(
      OnCargarImagenValidacion event, Emitter<PerfilOperadorState> emit) async {
    emit(state.copyWith(tipoImagen: event.tipo));
    await _handleAction(blocOnCargarImagenValidacion, emit, () async {
      if (event.tipo == TipoImagen.unknown) {
        throw 'No se ha establecido el tipo de imagen';
      }
      Map<String, dynamic> data = state.dataDocumentos;
      XFile? file;
      if (data.isEmpty) {
        throw 'Falto establecer la data para la carga de imagenes';
      }
      if (kIsWeb) {
        file = await ImagePicker().pickImage(source: ImageSource.gallery);
      } else {
        file = await ImagePicker().pickImage(source: ImageSource.camera);
      }
      if (file == null) {
        throw 'No se selecciono ningun archivo';
      }
      final urlImagen = await _subeImagen(
          nombre: event.tipo.clave, archivo: await file.readAsBytes());
      actualiDataPorKey(data, event.tipo.clave,
          {event.tipo.clave: '${apiRest.cloudDb.endpointApi}/$urlImagen'});
      emit(state.copyWith(
        dataDocumentos: data,
        accion: blocOnCargarImagenValidacion,
      ));
    });
  }
  Future<void> _onGuardarImagenValidacion(OnGuardarImagenValidacion event,
      Emitter<PerfilOperadorState> emit) async {
    await _handleAction(blocOnGuardarImagenValidacion, emit, () async {
      Map<String, dynamic> data = state.dataDocumentos;
      validaDataImagenes(data);
      final validacion = {
        ...await utilsDataApiRest.validaDataInMap(
          esquema: state.esquemaDocumentos,
          mapaActualizado: {...data},
        ),
      };
      final error = validacion.containsKey(EnvironmentApiRest.dataNOk)
          ? validacion[EnvironmentApiRest.error]
          : '';
      if (error.isNotEmpty) {
        throw error;
      }
      await _guardarColeccion(
          data: data, coleccion: Environment.coleccionValidacionIdentidad);
      emit(state.copyWith(
        accion: blocOnGuardarImagenValidacion,
        msj: 'Se guardaron las imagenes de validación correctamente',
      ));
    });
  }
  Future<void> _onEliminarCuentaUsuario(
      OnEliminarCuentaUsuario event, Emitter<PerfilOperadorState> emit) async {
    await _handleAction(blocOnEliminarCuentaUsuario, emit, () async {
      await getEliminaCuentaUsuario();
      await apiRest.cloudDb
          .eliminaCacheInCacheShpProvider(Environment.coleccionUsuario);
      await apiRest.cloudDb
          .eliminaCacheInCacheShpProvider(Environment.coleccionActividadATM);
      await apiRest.cloudDb.eliminaCacheInCacheShpProvider(
          Environment.coleccionActividadVinculadaATM);
      emit(state.copyWith(
        accion: blocOnEliminarCuentaUsuario,
      ));
    });
  }
}
