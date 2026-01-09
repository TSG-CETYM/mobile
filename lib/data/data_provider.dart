import 'dart:convert';
import 'package:api_rest_flutter_mobile/util/utils_data_api_rest.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_data_cloud_provider/flutter_data_cloud_provider.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:flutter_models_provider/model/objectbox/coleccion_objectbox_model.dart';
import 'package:flutter_utils_providers/flutter_utils_providers.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:yerba_mate_app/global/environment.dart';
import 'package:crypto/crypto.dart' as crypto;
part 'data_provider_func.dart';
class DataProvider {
  static Future<Map<String, dynamic>> leeUsuario({
    required String idUsuario,
    required UtilsDataApiRest utilsDataApiRest,
  }) async {
    final params = {
      EnvironmentApiRest.idServer: idUsuario,
    };
    final dataUsuario = await leerRegistro(
        utilsDataApiRest: utilsDataApiRest,
        coleccion: Environment.coleccionUsuario,
        params: params);
    _determinaEstadoAuditoria(
        data: dataUsuario,
        keyDenominacion: Environment.usuarioKeyDenominacion,
        coleccion: Environment.coleccionUsuario);
    return dataUsuario;
  }
  static Future<String> obtieneFirmaUsuario({
    required UtilsDataApiRest utilsDataApiRest,
    required String idUsuario,
  }) async {
    if (idUsuario.isEmpty) return '';
    final params = {
      'idUsuario': idUsuario,
    };
    try {
      final firma = await leerRegistro(
        utilsDataApiRest: utilsDataApiRest,
        coleccion: Environment.coleccionUsuario,
        params: params,
        analizaEstado: true,
        keyDescripcionMsjAuditoria: Environment.usuarioKeyDenominacion,
      );
      if (firma.isEmpty) return '';
      return firma[EnvironmentApiRest.data]?['hashFirma'] ?? '';
    } catch (error, stackTrace) {
      await Sentry.captureException(error, stackTrace: stackTrace);
      CloudDb.logDebug('Error al obtener la firma del usuario: $error');
      return '';
    }
  }
  static Future<Map<String, dynamic>> leerRegistro({
    required UtilsDataApiRest utilsDataApiRest,
    required String coleccion,
    required Map<String, dynamic> params,
    bool analizaEstado = false,
    String keyDescripcionMsjAuditoria = '',
  }) async {
    final consulta = DataProviderFunc.generarConsultaMongo(params: params);
    final argsLocalBD = DataProviderFunc.generarConsultaDb(params: params);
    final response = await utilsDataApiRest.obtenerData<ColeccionObjBox>(
      coleccion: coleccion,
      consulta: consulta,
      argsLocalBD: argsLocalBD,
      skip: '0',
    );
    if (response.containsKey(EnvironmentApiRest.dataNOk)) {
      throw response[EnvironmentApiRest.error];
    }
    if (response[EnvironmentApiRest.totalItems] == 0) {
      return <String, dynamic>{};
    }
    final data = response[EnvironmentApiRest.data].first;
    if (analizaEstado) {
      _determinaEstadoAuditoria(
          data: data,
          keyDenominacion: keyDescripcionMsjAuditoria,
          coleccion: coleccion);
    }
    return data;
  }
  static Future<List<Map<String, dynamic>>> otenerRegistros({
    required UtilsDataApiRest utilsDataApiRest,
    required String coleccion,
    required Map<String, dynamic> params,
    bool analizaEstado = false,
    String keyDescripcionMsjAuditoria = '',
  }) async {
    final consulta = DataProviderFunc.generarConsultaMongo(params: params);
    final argsLocalBD = DataProviderFunc.generarConsultaDb(params: params);
    final response = await utilsDataApiRest.obtenerData<ColeccionObjBox>(
      coleccion: coleccion,
      consulta: consulta,
      argsLocalBD: argsLocalBD,
      skip: '0',
    );
    if (response.containsKey(EnvironmentApiRest.dataNOk)) {
      throw response[EnvironmentApiRest.error];
    }
    if (response[EnvironmentApiRest.totalItems] == 0) {
      return <Map<String, dynamic>>[];
    }
    final lista = <Map<String, dynamic>>[];
    for (final data in response[EnvironmentApiRest.data]) {
      try {
        if (analizaEstado) {
          _determinaEstadoAuditoria(
              data: data,
              keyDenominacion: keyDescripcionMsjAuditoria,
              coleccion: coleccion);
        }
        lista.add(data);
      } catch (e, stackTrace) {
        await Sentry.captureException(e, stackTrace: stackTrace);
        CloudDb.logDebug('Error al analizar el estado del registro: $e');
      }
    }
    return lista;
  }
  static Future<(Map<String, dynamic>, List<String>)> obtieneDatosUsuario(
      {required UtilsDataApiRest utilsDataApiRest,
      required Map<String, dynamic> data,
      required String keyBuscado}) async {
    final keys = FlutterUtilsProvider.descomponerKey(keyBuscado);
    final idUsuario = FlutterUtilsProvider.determinaValorCampo(
            keys, data[EnvironmentApiRest.data]) ??
        '';
    if (idUsuario.isEmpty) return (<String, dynamic>{}, <String>[]);
    final usuario = await DataProvider.leeUsuario(
        idUsuario: idUsuario, utilsDataApiRest: utilsDataApiRest);
    final perfil = determinaPerfilUsuario(usuario);
    return (usuario, perfil);
  }
  static Future<bool> determinaSiActividadProductivaEstaOK(
      {required UtilsDataApiRest utilsDataApiRest,
      required Map<String, dynamic> plantaProcesamiento,
      required PerfilUsuario perfilUsuario}) async {
    try {
      List<String> actividadesProductivas = [];
      final actividadesData = FlutterUtilsProvider.determinaValorCampo(
        FlutterUtilsProvider.descomponerKey(
          Environment.plantaProcesamientoKeyIdActividadProductivaVinculada,
        ),
        plantaProcesamiento[EnvironmentApiRest.data],
      );
      if (actividadesData != null) {
        if (actividadesData is List) {
          actividadesProductivas = [...actividadesData];
        } else if ('$actividadesData'.trim().isNotEmpty) {
          actividadesProductivas.add('$actividadesData');
        }
      }
      bool plantaProduccionOk = false;
      for (final idActividad in actividadesProductivas) {
        final actividadProductiva = await DataProvider.leerRegistro(
          utilsDataApiRest: utilsDataApiRest,
          coleccion: Environment.coleccionActividadProductiva,
          params: {
            EnvironmentApiRest.idServer: idActividad,
            EnvironmentApiRest.estado: EstadoRegistro.activo.valor,
          },
        );
        final perfil = FlutterUtilsProvider.determinaValorCampo(
              FlutterUtilsProvider.descomponerKey(
                Environment.actividadProductivaKeyPerfilUsuario,
              ),
              actividadProductiva[EnvironmentApiRest.data],
            ) ??
            '';
        if (perfil == perfilUsuario.valor) {
          plantaProduccionOk = true;
          break;
        }
      }
      return plantaProduccionOk;
    } catch (e, stackTrace) {
      await Sentry.captureException(e, stackTrace: stackTrace);
      CloudDb.logDebug(
          'Error al determinaSiActividadProductivaEstaOK() plataProcesamiento: $plantaProcesamiento error: $e');
      return false;
    }
  }
  static String _determinaEstadoAuditoria({
    required Map<String, dynamic> data,
    required String keyDenominacion,
    required String coleccion,
  }) {
    final denominacion = FlutterUtilsProvider.determinaValorCampo(
            FlutterUtilsProvider.descomponerKey(
              keyDenominacion,
            ),
            data[EnvironmentApiRest.data] ?? <String, dynamic>{}) ??
        keyDenominacion;
    final estadoRegistro =
        EstadoRegistro.fromString(data[EnvironmentApiRest.estado] ?? '');
    switch (estadoRegistro) {
      case EstadoRegistro.activo || EstadoRegistro.preAprobado:
        return '';
      case EstadoRegistro.bloqueado:
        throw '(ERRX01) $coleccion => $denominacion Estado actual: BLOQUEADO Por favor, No puede continuar debido a que su información está bloqueada por el administrador. Comuníquese con el administrador para regularizar su situación.';
      case EstadoRegistro.waiting:
        throw '(ERRX01) $coleccion => $denominacion Estado actual: EN ESPERA Su información va a ser auditada por el administrador. Mientras dure este proceso, no podrá realizar la operación solicitada';
      case EstadoRegistro.suspendido:
        throw '(ERRX01) $coleccion => $denominacion Estado actual: SUSPENDIDO Por favor, verifique el historial de auditoría para más información. Realice los cambios necesarios y vuelva a enviar su información para su revisión.';
      case EstadoRegistro.enRevision:
        throw '(ERRX01) $coleccion => $denominacion Estado actual: EN REVISIÓN Su información está siendo revisada por el administrador. Mientras dure este proceso, no podrá realizar la operación solicitada.';
      case EstadoRegistro.aRevision:
        throw '(ERRX01) $coleccion => $denominacion Estado actual: A REVISIÓN Su información se envio para ser auditada por el administrador. Mientras dure este proceso, no podrá realizar la operación solicitada.';
      case EstadoRegistro.ninguno:
        throw '(ERRX01) $denominacion no tiene un estado definido';
      case EstadoRegistro.procesandoFinalizado:
        throw UnimplementedError();
    }
  }
  static List<String> determinaPerfilUsuario(Map<String, dynamic> usuario) {
    if (usuario.containsKey(EnvironmentApiRest.sha)) {
      final sha = crypto.sha256
          .convert(utf8.encode(jsonEncode(usuario[EnvironmentApiRest.data])))
          .toString();
      if (sha != usuario[EnvironmentApiRest.sha]) {
        throw Exception(
            'Error en la integridad de los datos del usuario Logueado');
      }
    }
    return <String>[
      ...FlutterUtilsProvider.determinaValorCampo(
            FlutterUtilsProvider.descomponerKey(
              Environment.usuarioKeyPerfilUsuario,
            ),
            usuario[EnvironmentApiRest.data],
          ) ??
          [],
    ];
  }
  static Future<bool> puedeGenerarCertificados({
    required String idUsuario,
    required UtilsDataApiRest utilsDataApiRest,
  }) async {
    final consulta = {
      "coleccion": Environment.coleccionUsuario,
      "consulta": jsonEncode({
        EnvironmentApiRest.idColeccion: idUsuario,
      }),
      "project": {"estado": "\$estado"}
    };
    final resp = await utilsDataApiRest.apiRest.cloudDb.rutaGenerica(
      timeout: 45,
      accion: 'POST',
      headers: {
        'Content-Type': 'application/json',
      },
      endPoint:
          '${utilsDataApiRest.apiRest.cloudDb.endpointApi}/api/coleccion/getKey',
      body: jsonEncode(consulta),
      runIsolate: !kIsWeb,
      hashQuery: '',
      coleccion: '',
    );
    if (resp.containsKey(EnvironmentApiRest.dataNOk)) {
      throw resp[EnvironmentApiRest.error];
    }
    if (resp[EnvironmentApiRest.data].isEmpty) {
      throw 'No se encontro el usuario logeado';
    }
    final data = resp[EnvironmentApiRest.data].first;
    final estado =
        EstadoRegistro.fromString(data[EnvironmentApiRest.estado] ?? '');
    switch (estado) {
      case EstadoRegistro.activo:
        return true;
      case EstadoRegistro.bloqueado:
        throw 'Su perfil se encuentra bloqueado por el administrador, no puede generar certificados';
      default:
        throw 'Para confeccionar el certificado de produccion primaria, su perfil debe estar activo';
    }
  }
  static Future<bool> determinaSiPPrimarioTineDDJJOk(
      {required String idUsuario,
      required UtilsDataApiRest utilsDataApiRest}) async {
    return true;
  }
}
