import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:api_rest_flutter_mobile/api_rest.dart';
import 'package:api_rest_flutter_mobile/util/utils_data_api_rest.dart';
import 'package:bloc/bloc.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_http_provider/flutter_http_provider.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:flutter_models_provider/model/campo_esquema_model.dart';
import 'package:flutter_utils_providers/flutter_utils_providers.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:view_ui_flutter/utils/reg_exp_utils.dart' as utils_ui;
import 'package:yerba_mate_app/global/environment.dart';
import 'package:yerba_mate_app/init_config.dart';
part 'registro_event.dart';
part 'registro_state.dart';
part 'registro_func.dart';
enum TipoConsulta { rentax, arca }
class RegistroBloc extends Bloc<RegistroEvent, RegistroState> {
  static const blocOnInitRegistro = 'OnInitRegistro';
  static const blocOnCargaPersonaJuridica = 'OnCargaPersonaJuridica';
  static const blocOnAdjuntaDocumentacion = 'OnAdjuntaDocumentacion';
  static const blocOnEliminarAdjunto = 'OnEliminarAdjunto';
  static const blocOnCargaFormaAcceso = 'OnCargaFormaAcceso';
  static const blocOnCargaActividadProductiva = 'OnCargaActividadProductiva';
  static const blocOnAgregaNuevoItemActividadProductiva =
      'OnAgregaNuevoItemActividadProductiva';
  static const blocOnEliminaItemActividadProductiva =
      'OnEliminaItemActividadProductiva';
  static const blocOnMarcarComoPrincipal = 'OnMarcarComoPrincipal';
  static const blocOnCargaDataAdicional = 'OnCargaDataAdicional';
  static const blocOnCargaUrlImagenes = 'OnCargaUrlImagenes';
  static const blocOnRegistrarme = 'OnRegistrarme';
  static const blocOnEstableceMetodoDeValidacion =
      'OnEstableceMetodoDeValidacion';
  RegistroBloc(
      {required this.apiRest,
      required this.configApp,
      required this.utilsDataApiRest})
      : super(RegistroState()) {
    on<OnInitRegistro>(_onInitRegistro);
    on<OnCargaDataPersonaJuridica>(_onCargaPersonaJuridica);
    on<OnAdjuntaDocumentacion>(_onAdjuntaDocumentacion);
    on<OnEliminarAdjunto>(_onEliminarAdjunto);
    on<OnCargaFormaAcceso>(_onCargaFormaAcceso);
    on<OnCargaActividadProductiva>(_onCargaActividadProductiva);
    on<OnAgregaNuevoItemActividadProductiva>(
        _onAgregaNuevoItemActividadProductiva);
    on<OnEliminarItemActividadProductiva>(_onEliminaItemActividadProductiva);
    on<OnMarcarComoActividadPrincipal>(_onMarcarComoPrincipal);
    on<OnCargaDataAdicional>(_onCargaDataAdicional);
    on<OnCargaUrlImagenes>(_onCargaUrlImagenes);
    on<OnRegistrarme>(_onRegistrarme);
    on<OnEstableceMetodoDeValidacion>(_onEstableceMetodoDeValidacion);
  }
  final ApiRest apiRest;
  final InitConfig configApp;
  final UtilsDataApiRest utilsDataApiRest;
  Future<void> _onInitRegistro(
      OnInitRegistro event, Emitter<RegistroState> emit) async {
    Map<String, bool> isWorkingAccion = {...state.isWorkingAccion};
    if (state.isWorkingAccion[blocOnInitRegistro] == true) {
      return;
    }
    isWorkingAccion[blocOnInitRegistro] = true;
    emit(state.copyWith(
        actividadesProductivasUsuario: <Map<String, dynamic>>[],
        actividadesProductivasUsuarioAGuardar: <Map<String, dynamic>>[],
        actividadesVinculadaARCA: <Map<String, dynamic>>[],
        actividadesVinculadaATM: <Map<String, dynamic>>[],
        dataATM: <String, dynamic>{},
        dataActividadATM: <String, dynamic>{},
        isConvenioMultilateral: false,
        dataPersona: <String, dynamic>{},
        isWorkingAccion: isWorkingAccion,
        accion: '',
        error: '',
        documentos: <String, Uint8List>{},
        password: '',
        msj: ''));
    try {
      emit(state.copyWith(
          isWorking: true, error: '', msj: '', accion: blocOnInitRegistro));
      Map<String, dynamic> dataPersona = <String, dynamic>{};
      Map<String, dynamic> dataActividadATM = <String, dynamic>{};
      final esquemaPersona =
          await apiRest.obtieneEsquema(valor: Environment.coleccionUsuario);
      if (esquemaPersona.isEmpty) {
        throw 'No se ha podido obtener el esquema de la coleccion';
      }
      dataPersona = {
        ...FlutterUtilsProvider.generaMapaConCampos(
          esquemaPersona,
          true,
          true,
          [
            event.tipoRegistro == TipoPersona.juridica
                ? 'personaJuridica'
                : 'personaFisica',
          ],
        )
      };
      final esquemaActividadVinculada = await apiRest.obtieneEsquema(
          valor: Environment.coleccionActividadVinculadaATM);
      if (esquemaActividadVinculada.isEmpty) {
        throw 'No se ha podido obtener el esquema de la colección';
      }
      final esquemaValidacionIdentidad = await apiRest.obtieneEsquema(
        valor: Environment.coleccionValidacionIdentidad,
      );
      dataActividadATM = {
        ...FlutterUtilsProvider.generaMapaConCampos(
            esquemaActividadVinculada, true)
      };
      dataPersona[EnvironmentApiRest.coleccion] = Environment.coleccionUsuario;
      dataActividadATM[EnvironmentApiRest.coleccion] =
          Environment.coleccionActividadVinculadaATM;
      emit(state.copyWith(
          esquema: esquemaPersona,
          esquemaActividadVinculadaATM: esquemaActividadVinculada,
          esquemaValidacionIdentidad: esquemaValidacionIdentidad,
          error: '',
          dataPersona: dataPersona,
          dataActividadATM: dataActividadATM,
          accion: blocOnInitRegistro,
          tipoPersona: event.tipoRegistro));
    } catch (error, stackTrace) {
      await Sentry.captureException(error, stackTrace: stackTrace);
      log('error (blocOnInitRegistro): ${error.toString()}');
      emit(state.copyWith(
          error: error.toString(), msj: '', accion: blocOnInitRegistro));
    } finally {
      isWorkingAccion = {...state.isWorkingAccion};
      isWorkingAccion[blocOnInitRegistro] = false;
      emit(state.copyWith(
          isWorking: false,
          isWorkingAccion: isWorkingAccion,
          accion: blocOnInitRegistro));
    }
  }
  Future<void> _onCargaPersonaJuridica(
      OnCargaDataPersonaJuridica event, Emitter<RegistroState> emit) async {
    Map<String, bool> isWorkingAccion = {...state.isWorkingAccion};
    if (state.isWorkingAccion[blocOnCargaPersonaJuridica] == true) {
      return;
    }
    isWorkingAccion[blocOnCargaPersonaJuridica] = true;
    emit(state.copyWith(
        isWorkingAccion: isWorkingAccion, accion: '', error: '', msj: ''));
    try {
      emit(state.copyWith(
          isWorking: true,
          existeEnArca: true,
          error: '',
          msj: '',
          accion: blocOnCargaPersonaJuridica));
      validaDataInicialPersonaJuridica(event);
      Map<String, dynamic> dataPersona = <String, dynamic>{
        ...state.dataPersona
      };
      Map<String, String> dataUrlImagenes = <String, String>{
        ...event.dataUrlImagenes
      };
      bool isConvenioMultilateral = false;
      bool usuarioEnAtm = true;
      Map<String, dynamic> dataActividadATM = <String, dynamic>{
        ...state.dataActividadATM
      };
      final respCuitARCA = await _validaCuit(event.cuit, TipoConsulta.arca);
      log('Respuesta cuit ARCA: $respCuitARCA');
      Map<String, dynamic> respCuitATM = <String, dynamic>{};
      if (respCuitARCA.isEmpty ||
          respCuitARCA[EnvironmentApiRest.status] == EnvironmentApiRest.error) {
        emit(state.copyWith(
            error: 'El Cuil ingresado no existe en ARCA',
            msj: '',
            existeEnArca: false,
            accion: blocOnCargaPersonaJuridica));
        return;
      }
      String tipoPersonaARCA =
          RegistroFunc.obtieneDataPorKey(respCuitARCA, 'tipoPersona');
      if (respCuitARCA.isEmpty) {
        dataPersona[EnvironmentApiRest.estado] =
            EstadoRegistro.enRevision.valor;
        if (state.tipoPersona == TipoPersona.juridica) {
          RegistroFunc.actualiDataPorKey(
              dataPersona, 'tipoPersona', TipoPersona.juridica.valor);
        } else {
          RegistroFunc.actualiDataPorKey(
              dataPersona, 'tipoPersona', TipoPersona.fisica.valor);
        }
        tipoPersonaARCA =
            RegistroFunc.obtieneDataPorKey(dataPersona, 'tipoPersona');
        RegistroFunc.actualiDataPorKey(dataPersona, 'usuarioEnARCA', 'N');
      } else {
        respCuitATM = await _validaCuit(event.cuit, TipoConsulta.rentax);
      }
      if (respCuitATM.isEmpty ||
          respCuitATM[EnvironmentApiRest.status] == EnvironmentApiRest.error) {
        RegistroFunc.actualiDataPorKey(dataPersona, 'usuarioEnATM', 'N');
        usuarioEnAtm = false;
      }
      switch (state.tipoPersona) {
        case TipoPersona.juridica:
          if (tipoPersonaARCA != TipoPersona.juridica.literalArca) {
            throw 'El Cuit ingresado no corresponde a una persona juridica';
          }
          await _cargarDatosATMyARCA(
              dataARCA: respCuitARCA,
              dataATM: respCuitATM,
              data: dataPersona,
              tipoPersona: TipoPersona.juridica);
          if (RegistroFunc.obtieneDataPorKey(respCuitARCA, 'idTipoDocumento') ==
              null) {
            RegistroFunc.actualiDataPorKey(dataPersona, 'idTipoDocumento',
                Environment.idTipoDocumentoCuit);
          }
          RegistroFunc.actualiDataPorKey(dataPersona, 'denominacion',
              RegistroFunc.obtieneDataPorKey(respCuitARCA, 'nombre'));
          isConvenioMultilateral =
              respCuitARCA['convenioMultilateral'] ?? false;
          break;
        case TipoPersona.fisica || TipoPersona.ninguno:
          if (tipoPersonaARCA != TipoPersona.fisica.literalArca) {
            throw 'El Cuil ingresado no corresponde a una persona fisica';
          }
          await _cargarDatosATMyARCA(
              responseValdiacionDocumento: event.responseValdiacionDocumento,
              dataARCA: respCuitARCA,
              dataATM: respCuitATM,
              data: dataPersona,
              tipoPersona: TipoPersona.fisica);
          if (RegistroFunc.obtieneDataPorKey(respCuitARCA, 'idTipoDocumento') ==
              null) {
            RegistroFunc.actualiDataPorKey(
                dataPersona, 'idTipoDocumento', Environment.idTipoDocumentoDni);
          }
          RegistroFunc.actualiDataPorKey(dataPersona, 'denominacion',
              RegistroFunc.obtieneDataPorKey(respCuitARCA, 'nombre'));
      }
      final actividadesVinculadaArca =
          _parseActividades(respCuitARCA['actividades']);
      final actividadesVinculadaAtm =
          _parseActividades(respCuitATM['actividades']);
      emit(state.copyWith(
          dataUrlImagenes: dataUrlImagenes,
          actividadesVinculadaARCA: actividadesVinculadaArca,
          actividadesVinculadaATM: actividadesVinculadaAtm,
          poseePerfilAtm: usuarioEnAtm,
          dataActividadATM: dataActividadATM,
          error: '',
          existeEnArca: true,
          isConvenioMultilateral: isConvenioMultilateral,
          accion: blocOnCargaPersonaJuridica,
          dataPersona: dataPersona));
    } catch (error, stackTrace) {
      await Sentry.captureException(error, stackTrace: stackTrace);
      log('error (juridica): ${error.toString()}');
      emit(state.copyWith(
          error: error.toString(),
          msj: '',
          accion: blocOnCargaPersonaJuridica));
    } finally {
      isWorkingAccion = {...state.isWorkingAccion};
      isWorkingAccion[blocOnCargaPersonaJuridica] = false;
      emit(state.copyWith(
          isWorking: false,
          isWorkingAccion: isWorkingAccion,
          accion: blocOnCargaPersonaJuridica));
    }
  }
  Future<void> _onAdjuntaDocumentacion(
      OnAdjuntaDocumentacion event, Emitter<RegistroState> emit) async {
    Map<String, bool> isWorkingAccion = {...state.isWorkingAccion};
    if (state.isWorkingAccion[blocOnAdjuntaDocumentacion] == true) {
      return;
    }
    isWorkingAccion[blocOnAdjuntaDocumentacion] = true;
    emit(state.copyWith(
        isWorkingAccion: isWorkingAccion, accion: '', error: '', msj: ''));
    try {
      emit(state.copyWith(
          isWorking: true,
          error: '',
          msj: '',
          accion: blocOnAdjuntaDocumentacion));
      Map<String, Uint8List> documentos = <String, Uint8List>{};
      UploadSession uploadSession;
      switch (state.tipoPersona) {
        case TipoPersona.juridica:
          final (fileName, fileBytes) = await _cargarContratoSocial();
          documentos[fileName] = fileBytes;
          uploadSession =
              apiRest.cloudDb.flutterHttpProvider.createUploadSession(
            file: fileBytes,
            token: apiRest.cloudDb.dataShpProvider.token,
            imagenNombre: fileName,
            urlStreaming:
                '${apiRest.cloudDb.endpointApi}${EnvironmentApiRest.rutaUploadFile}/streaming',
            urlPart:
                '${apiRest.cloudDb.endpointApi}${EnvironmentApiRest.rutaUploadFile}/',
          );
          break;
        case TipoPersona.fisica || TipoPersona.ninguno:
          throw 'Persona fisica no necesita adjuntar documentacion';
      }
      emit(state.copyWith(
        error: '',
        accion: blocOnAdjuntaDocumentacion,
        documentos: documentos,
        uploadSession: uploadSession,
      ));
    } catch (error, stackTrace) {
      await Sentry.captureException(error, stackTrace: stackTrace);
      log('error (blocOnAdjuntaDocumentacion): ${error.toString()}');
      emit(state.copyWith(
          error: error.toString(),
          msj: '',
          accion: blocOnAdjuntaDocumentacion));
    } finally {
      isWorkingAccion = {...state.isWorkingAccion};
      isWorkingAccion[blocOnAdjuntaDocumentacion] = false;
      emit(state.copyWith(
          isWorking: false,
          isWorkingAccion: isWorkingAccion,
          accion: blocOnAdjuntaDocumentacion));
    }
  }
  Future<void> _onEliminarAdjunto(
      OnEliminarAdjunto event, Emitter<RegistroState> emit) async {
    Map<String, bool> isWorkingAccion = {...state.isWorkingAccion};
    if (state.isWorkingAccion[blocOnEliminarAdjunto] == true) {
      return;
    }
    isWorkingAccion[blocOnEliminarAdjunto] = true;
    emit(state.copyWith(
        isWorkingAccion: isWorkingAccion, accion: '', error: '', msj: ''));
    try {
      emit(state.copyWith(
          isWorking: true, error: '', msj: '', accion: blocOnEliminarAdjunto));
      emit(state
          .copyWith(error: '', accion: blocOnEliminarAdjunto, documentos: {}));
    } catch (error, stackTrace) {
      await Sentry.captureException(error, stackTrace: stackTrace);
      log('error (blocOnEliminarAdjunto): ${error.toString()}');
      emit(state.copyWith(
          error: error.toString(), msj: '', accion: blocOnEliminarAdjunto));
    } finally {
      isWorkingAccion = {...state.isWorkingAccion};
      isWorkingAccion[blocOnEliminarAdjunto] = false;
      emit(state.copyWith(
          isWorking: false,
          isWorkingAccion: isWorkingAccion,
          accion: blocOnEliminarAdjunto));
    }
  }
  Future<void> _onCargaFormaAcceso(
      OnCargaFormaAcceso event, Emitter<RegistroState> emit) async {
    Map<String, bool> isWorkingAccion = {...state.isWorkingAccion};
    if (state.isWorkingAccion[blocOnCargaFormaAcceso] == true) {
      return;
    }
    isWorkingAccion[blocOnCargaFormaAcceso] = true;
    emit(state.copyWith(
        isWorkingAccion: isWorkingAccion, accion: '', error: '', msj: ''));
    try {
      emit(state.copyWith(
          isWorking: true, error: '', msj: '', accion: blocOnCargaFormaAcceso));
      Map<String, dynamic> data = <String, dynamic>{...state.dataPersona};
      await _validaDataAcceso(event);
      RegistroFunc.actualiDataPorKey(data, 'email', event.correo.toLowerCase());
      emit(state.copyWith(
        error: '',
        accion: blocOnCargaFormaAcceso,
        password: event.password1,
        keyLogin: event.correo,
      ));
    } catch (error, stackTrace) {
      await Sentry.captureException(error, stackTrace: stackTrace);
      log('error (blocOnCargaFormaAcceso): ${error.toString()}');
      emit(state.copyWith(
          error: error.toString(), msj: '', accion: blocOnCargaFormaAcceso));
    } finally {
      isWorkingAccion = {...state.isWorkingAccion};
      isWorkingAccion[blocOnCargaFormaAcceso] = false;
      emit(state.copyWith(
          isWorking: false,
          isWorkingAccion: isWorkingAccion,
          accion: blocOnCargaFormaAcceso));
    }
  }
  Future<void> _onCargaActividadProductiva(
      OnCargaActividadProductiva event, Emitter<RegistroState> emit) async {
    Map<String, bool> isWorkingAccion = {...state.isWorkingAccion};
    if (state.isWorkingAccion[blocOnCargaActividadProductiva] == true) {
      return;
    }
    isWorkingAccion[blocOnCargaActividadProductiva] = true;
    emit(state.copyWith(
        isWorkingAccion: isWorkingAccion, accion: '', error: '', msj: ''));
    try {
      emit(state.copyWith(
          isWorking: true,
          error: '',
          msj: '',
          accion: blocOnCargaActividadProductiva));
      Map<String, dynamic> dataActividadATM = <String, dynamic>{
        ...state.dataActividadATM
      };
      Map<String, dynamic> dataPersona = <String, dynamic>{
        ...state.dataPersona
      };
      _validaDataATM(event);
      List<Map<String, dynamic>> actividades = [];
      actividades = [
        ...await _nuevasActividadesVinculadas(
            state.actividadesVinculadaATM, PlataformaOrigen.atm),
        ...await _nuevasActividadesVinculadas(
            event.actividadesProductivas, PlataformaOrigen.cetym)
      ];
      List<String> activiades =
          RegistroFunc.lstActividadesProductivas(actividades);
      RegistroFunc.actualiDataPorKey(dataPersona, 'perfilUsuario',
          await _perfilUsuarioSegunActividadProductiva(activiades));
      emit(state.copyWith(
          error: '',
          dataPersona: dataPersona,
          actividadesProductivasUsuarioAGuardar: actividades,
          accion: blocOnCargaActividadProductiva,
          dataActividadATM: dataActividadATM));
    } catch (error, stackTrace) {
      await Sentry.captureException(error, stackTrace: stackTrace);
      log('error (blocOnCargaActividadProductiva): ${error.toString()}');
      emit(state.copyWith(
          error: error.toString(),
          msj: '',
          accion: blocOnCargaActividadProductiva));
    } finally {
      isWorkingAccion = {...state.isWorkingAccion};
      isWorkingAccion[blocOnCargaActividadProductiva] = false;
      emit(state.copyWith(
          isWorking: false,
          isWorkingAccion: isWorkingAccion,
          accion: blocOnCargaActividadProductiva));
    }
  }
  Future<void> _onAgregaNuevoItemActividadProductiva(
      OnAgregaNuevoItemActividadProductiva event,
      Emitter<RegistroState> emit) async {
    Map<String, bool> isWorkingAccion = {...state.isWorkingAccion};
    if (state.isWorkingAccion[blocOnAgregaNuevoItemActividadProductiva] ==
        true) {
      return;
    }
    isWorkingAccion[blocOnAgregaNuevoItemActividadProductiva] = true;
    emit(state.copyWith(
        isWorking: true,
        isWorkingAccion: isWorkingAccion,
        accion: '',
        error: '',
        msj: ''));
    try {
      List<Map<String, dynamic>> actividadesProductivasUsuario = [
        ...state.actividadesProductivasUsuario
      ];
      if (actividadesProductivasUsuario.any((element) =>
          element['idActividadAtm'] == event.idActividadProductiva)) {
        throw 'La actividad ya se encuentra agregada';
      }
      Map<String, dynamic> actividad =
          await _obtenerActividad(event.idActividadProductiva);
      actividadesProductivasUsuario.add({
        'idActividadAtm': actividad[EnvironmentApiRest.idServer],
        'descripcion': actividad[EnvironmentApiRest.data]
                ?['descripcionActividadAtm'] ??
            '',
        'origen': PlataformaOrigen.cetym.valor,
        'actividadPrincipal': state.actividadesVinculadaATM.isEmpty &&
            actividadesProductivasUsuario.isEmpty
      });
      emit(state.copyWith(
          error: '',
          accion: blocOnAgregaNuevoItemActividadProductiva,
          actividadesProductivasUsuario: actividadesProductivasUsuario));
    } catch (error, stackTrace) {
      await Sentry.captureException(error, stackTrace: stackTrace);
      log('error (blocOnAgregaNuevoItemActividadProductiva): ${error.toString()}');
      emit(state.copyWith(
          error: error.toString(),
          msj: '',
          accion: blocOnAgregaNuevoItemActividadProductiva));
    } finally {
      isWorkingAccion = {...state.isWorkingAccion};
      isWorkingAccion[blocOnAgregaNuevoItemActividadProductiva] = false;
      emit(state.copyWith(
          isWorking: false,
          isWorkingAccion: isWorkingAccion,
          accion: blocOnAgregaNuevoItemActividadProductiva));
    }
  }
  Future<void> _onEliminaItemActividadProductiva(
      OnEliminarItemActividadProductiva event,
      Emitter<RegistroState> emit) async {
    Map<String, bool> isWorkingAccion = {...state.isWorkingAccion};
    if (state.isWorkingAccion[blocOnEliminaItemActividadProductiva] == true) {
      return;
    }
    isWorkingAccion[blocOnEliminaItemActividadProductiva] = true;
    emit(state.copyWith(
        isWorking: true,
        isWorkingAccion: isWorkingAccion,
        accion: '',
        error: '',
        msj: ''));
    try {
      List<Map<String, dynamic>> actividadesProductivasUsuario = [
        ...state.actividadesProductivasUsuario
      ];
      if (actividadesProductivasUsuario.any((element) =>
          element['idActividadAtm'] == event.idActividadProductiva)) {
        final item = actividadesProductivasUsuario.firstWhere((element) =>
            element['idActividadAtm'] == event.idActividadProductiva);
        if (item['actividadPrincipal']) {
          throw 'No se puede eliminar la actividad principal';
        }
      }
      actividadesProductivasUsuario.removeWhere((element) =>
          element['idActividadAtm'] == event.idActividadProductiva);
      emit(state.copyWith(
          error: '',
          accion: blocOnEliminaItemActividadProductiva,
          actividadesProductivasUsuario: actividadesProductivasUsuario));
    } catch (error, stackTrace) {
      await Sentry.captureException(error, stackTrace: stackTrace);
      log('error (blocOnEliminaItemActividadProductiva): ${error.toString()}');
      emit(state.copyWith(
          error: error.toString(),
          msj: '',
          accion: blocOnEliminaItemActividadProductiva));
    } finally {
      isWorkingAccion = {...state.isWorkingAccion};
      isWorkingAccion[blocOnEliminaItemActividadProductiva] = false;
      emit(state.copyWith(
          isWorking: false,
          isWorkingAccion: isWorkingAccion,
          accion: blocOnEliminaItemActividadProductiva));
    }
  }
  Future<void> _onMarcarComoPrincipal(
      OnMarcarComoActividadPrincipal event, Emitter<RegistroState> emit) async {
    Map<String, bool> isWorkingAccion = {...state.isWorkingAccion};
    if (state.isWorkingAccion[blocOnMarcarComoPrincipal] == true) {
      return;
    }
    isWorkingAccion[blocOnMarcarComoPrincipal] = true;
    emit(state.copyWith(
        isWorking: true,
        isWorkingAccion: isWorkingAccion,
        accion: '',
        error: '',
        msj: ''));
    try {
      List<Map<String, dynamic>> actividadesProductivasUsuario = [
        ...state.actividadesProductivasUsuario
      ];
      for (var element in actividadesProductivasUsuario) {
        if (element['idActividadAtm'] == event.idActividadProductiva) {
          element['actividadPrincipal'] = true;
        } else {
          element['actividadPrincipal'] = false;
        }
      }
      emit(state.copyWith(
          error: '',
          accion: blocOnMarcarComoPrincipal,
          actividadesProductivasUsuario: actividadesProductivasUsuario));
    } catch (error, stackTrace) {
      await Sentry.captureException(error, stackTrace: stackTrace);
      log('error (blocOnMarcarComoPrincipal): ${error.toString()}');
      emit(state.copyWith(
          error: error.toString(), msj: '', accion: blocOnMarcarComoPrincipal));
    } finally {
      isWorkingAccion = {...state.isWorkingAccion};
      isWorkingAccion[blocOnMarcarComoPrincipal] = false;
      emit(state.copyWith(
          isWorking: false,
          isWorkingAccion: isWorkingAccion,
          accion: blocOnMarcarComoPrincipal));
    }
  }
  Future<void> _onCargaDataAdicional(
      OnCargaDataAdicional event, Emitter<RegistroState> emit) async {
    Map<String, bool> isWorkingAccion = {...state.isWorkingAccion};
    if (state.isWorkingAccion[blocOnCargaDataAdicional] == true) {
      return;
    }
    isWorkingAccion[blocOnCargaDataAdicional] = true;
    emit(state.copyWith(
        isWorking: true,
        isWorkingAccion: isWorkingAccion,
        accion: '',
        error: '',
        msj: ''));
    try {
      final keys = [...event.streamValue.keys];
      utilsDataApiRest.actualizarEstructuraDatos(
        keys,
        '',
        event.data[EnvironmentApiRest.data],
        state.esquema,
        event.streamValue,
        event.streamCampoValue,
      );
      final validacion = {
        ...await utilsDataApiRest.validaDataInMap(
          esquema: state.esquema,
          mapaActualizado: {...event.data[EnvironmentApiRest.data]},
        ),
      };
      String error = validacion.containsKey(EnvironmentApiRest.dataNOk)
          ? validacion[EnvironmentApiRest.error]
          : '';
      if (error.isNotEmpty) {
        throw error;
      }
      error =
          await _validaDireccionUsuario(event.data[EnvironmentApiRest.data]);
      if (error.isNotEmpty) {
        throw error;
      }
      emit(state.copyWith(error: '', dataPersona: event.data));
      emit(state.copyWith(
        error: '',
        accion: blocOnCargaDataAdicional,
      ));
    } catch (error, stackTrace) {
      await Sentry.captureException(error, stackTrace: stackTrace);
      log('error (blocOnCargaDataAdicional): ${error.toString()}');
      emit(state.copyWith(
          error: error.toString(), msj: '', accion: blocOnCargaDataAdicional));
    } finally {
      isWorkingAccion = {...state.isWorkingAccion};
      isWorkingAccion[blocOnCargaDataAdicional] = false;
      emit(state.copyWith(
          isWorking: false,
          isWorkingAccion: isWorkingAccion,
          accion: blocOnCargaDataAdicional));
    }
  }
  Future<void> _onRegistrarme(
      OnRegistrarme event, Emitter<RegistroState> emit) async {
    Map<String, bool> isWorkingAccion = {...state.isWorkingAccion};
    if (state.isWorkingAccion[blocOnRegistrarme] == true) {
      return;
    }
    isWorkingAccion[blocOnRegistrarme] = true;
    emit(state.copyWith(
        isWorkingAccion: isWorkingAccion, accion: '', error: '', msj: ''));
    try {
      emit(state.copyWith(
          isWorking: true, error: '', msj: '', accion: blocOnRegistrarme));
      Map<String, dynamic> dataPersona = <String, dynamic>{
        ...state.dataPersona
      };
      Map<String, String> dataImagenes = <String, String>{
        ...state.dataUrlImagenes
      };
      if (dataPersona.isEmpty) {
        throw 'No se ha inicializado el formulario';
      }
      Map<String, Uint8List> documentos = <String, Uint8List>{
        ...state.documentos
      };
      switch (state.tipoPersona) {
        case TipoPersona.juridica:
          if (documentos.isEmpty) {
            throw 'No se ha adjuntado el contrato social';
          }
          if (state.uploadSession == null) {
            throw 'No se ha iniciado la subida del archivo';
          }
          final idTransaccion =
              await state.uploadSession!.subirArchivo(runIsolate: true);
          final urlContratoSocial =
              await state.uploadSession!.finalizarTransaccion(idTransaccion);
          String dataContrato = jsonEncode({
            documentos.keys.first:
                '${apiRest.cloudDb.endpointApi}/$urlContratoSocial'
          });
          RegistroFunc.actualiDataPorKey(
              dataPersona, 'personaJuridica.contratoSocialPDF', dataContrato);
          dataImagenes['contratoSocial'] = dataContrato;
          break;
        case TipoPersona.fisica || TipoPersona.ninguno:
          break;
      }
      final validacion = {
        ...await utilsDataApiRest.validaDataInMap(
          esquema: state.esquema,
          mapaActualizado: {...dataPersona[EnvironmentApiRest.data]},
        ),
      };
      final error = validacion.containsKey(EnvironmentApiRest.dataNOk)
          ? validacion[EnvironmentApiRest.error]
          : '';
      if (error.isNotEmpty) {
        throw error;
      }
      Map<String, dynamic> validacionIdentidad = _dataImagenes(dataImagenes);
      await _guardarData(
          usuario: {...dataPersona[EnvironmentApiRest.data]},
          password: state.password,
          lstActividadesVinculadas: !state.isConvenioMultilateral
              ? state.actividadesProductivasUsuarioAGuardar
              : [],
          validacionIdentidad: {
            ...validacionIdentidad[EnvironmentApiRest.data],
            'metodoDeValidacion': state.metodoDeValidacion.valor
          });
      if (state.isConvenioMultilateral) {
      }
      emit(state.copyWith(error: '', accion: blocOnRegistrarme));
    } catch (error, stackTrace) {
      await Sentry.captureException(error, stackTrace: stackTrace);
      log('error (blocOnGuardarRegistro): ${error.toString()}');
      emit(state.copyWith(
          error: error.toString(), msj: '', accion: blocOnRegistrarme));
    } finally {
      isWorkingAccion = {...state.isWorkingAccion};
      isWorkingAccion[blocOnRegistrarme] = false;
      emit(state.copyWith(
          isWorking: false,
          isWorkingAccion: isWorkingAccion,
          accion: blocOnRegistrarme));
    }
  }
  Future<void> _onCargaUrlImagenes(
      OnCargaUrlImagenes event, Emitter<RegistroState> emit) async {
    Map<String, bool> isWorkingAccion = {...state.isWorkingAccion};
    if (state.isWorkingAccion[blocOnCargaUrlImagenes] == true) {
      return;
    }
    isWorkingAccion[blocOnCargaUrlImagenes] = true;
    emit(state.copyWith(
        isWorkingAccion: isWorkingAccion, accion: '', error: '', msj: ''));
    try {
      emit(state.copyWith(
          isWorking: true, error: '', msj: '', accion: blocOnCargaUrlImagenes));
      Map<String, String> dataUrlImagenes = <String, String>{
        ...event.dataUrlImagenes
      };
      emit(state.copyWith(
          error: '',
          dataUrlImagenes: dataUrlImagenes,
          accion: blocOnCargaUrlImagenes));
    } catch (error, stackTrace) {
      await Sentry.captureException(error, stackTrace: stackTrace);
      log('error (blocOnCargaUrlImagenes): ${error.toString()}');
      emit(state.copyWith(
          error: error.toString(), msj: '', accion: blocOnCargaUrlImagenes));
    } finally {
      isWorkingAccion = {...state.isWorkingAccion};
      isWorkingAccion[blocOnCargaUrlImagenes] = false;
      emit(state.copyWith(
          isWorking: false,
          isWorkingAccion: isWorkingAccion,
          accion: blocOnCargaUrlImagenes));
    }
  }
  Future<void> _onEstableceMetodoDeValidacion(
      OnEstableceMetodoDeValidacion event, Emitter<RegistroState> emit) async {
    Map<String, bool> isWorkingAccion = {...state.isWorkingAccion};
    if (state.isWorkingAccion[blocOnEstableceMetodoDeValidacion] == true) {
      return;
    }
    isWorkingAccion[blocOnEstableceMetodoDeValidacion] = true;
    emit(state.copyWith(
        isWorkingAccion: isWorkingAccion, accion: '', error: '', msj: ''));
    try {
      emit(state.copyWith(
          isWorking: true,
          error: '',
          msj: '',
          accion: blocOnEstableceMetodoDeValidacion,
          metodoDeValidacion: event.metodoDeValidacion));
    } catch (error, stackTrace) {
      await Sentry.captureException(error, stackTrace: stackTrace);
      log('error (blocOnEstableceMetodoDeValidacion): ${error.toString()}');
      emit(state.copyWith(
          error: error.toString(),
          msj: '',
          accion: blocOnEstableceMetodoDeValidacion));
    } finally {
      isWorkingAccion = {...state.isWorkingAccion};
      isWorkingAccion[blocOnEstableceMetodoDeValidacion] = false;
      emit(state.copyWith(
          isWorking: false,
          isWorkingAccion: isWorkingAccion,
          accion: blocOnEstableceMetodoDeValidacion));
    }
  }
}
