import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:flutter_data_cloud_provider/flutter_data_cloud_provider.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:flutter_utils_providers/flutter_utils_providers.dart'
    show FlutterUtilsProvider;
import 'package:intl/intl.dart';
import 'package:yerba_mate_app/data/data_provider.dart';
import 'package:yerba_mate_app/router/go_router.dart';
class UtilsUi {
  static void determinarTipoPantalla(BuildContext context,
      {required Function(ScreenType, Color) callback}) {
    final double width = MediaQuery.of(context).size.width;
    if (width > 840) {
      callback(
          ScreenType.expanded, Theme.of(context).colorScheme.primaryContainer);
    } else if (width >= 600) {
      callback(
          ScreenType.medium, Theme.of(context).colorScheme.primaryContainer);
    } else {
      callback(
          ScreenType.compact, Theme.of(context).colorScheme.primaryContainer);
    }
  }
  static bool rutaHabilitada(
      {required String ruta, required Map<String, dynamic> usuarioAuth}) {
    final perfilValidoEnRuta = Rutas.perfilValidoPorRuta(ruta);
    final perfilUsuarioLogueado =
        DataProvider.determinaPerfilUsuario(usuarioAuth);
    if (perfilValidoEnRuta.isNotEmpty &&
        !perfilValidoEnRuta
            .any((perfil) => perfilUsuarioLogueado.contains(perfil))) {
      return false;
    }
    return true;
  }
  static String obtenerUltimosDigitos(String? valor, int cantidadDigitos) {
    if (valor == null || valor.isEmpty) {
      return "";
    }
    if (valor.length <= cantidadDigitos) {
      return valor;
    }
    return valor.substring(valor.length - cantidadDigitos);
  }
  static Color determinaColorSegunEstado({required String estadoRegistro}) =>
      EstadoRegistro.values
          .firstWhere(
            (estado) => estado.valor == estadoRegistro,
            orElse: () => EstadoRegistro.ninguno,
          )
          .color;
  static bool isAndroid() => !kIsWeb && Platform.isAndroid;
  static bool isIOS() => !kIsWeb && Platform.isIOS;
  static bool isWeb() => kIsWeb;
  static String obtieneInicialesNombreApellido(
      String nombreApelliidoUsuarioLogueado) {
    if (nombreApelliidoUsuarioLogueado.trim().isEmpty) {
      return '';
    }
    final String texto = nombreApelliidoUsuarioLogueado.trim();
    if (texto.contains(',')) {
      final partes = texto.split(',');
      final apellido = partes[0].trim();
      final nombre = (partes.length > 1) ? partes[1].trim() : '';
      final primeraLetraApellido =
          apellido.isNotEmpty ? apellido[0].toUpperCase() : '';
      final primeraLetraNombre =
          nombre.isNotEmpty ? nombre[0].toUpperCase() : '';
      return '$primeraLetraNombre$primeraLetraApellido';
    }
    else {
      final partes = texto.split(RegExp(r'\s+'));
      if (partes.length == 1) {
        return partes[0].isNotEmpty ? partes[0][0].toUpperCase() : '';
      } else {
        final nombre = partes[0];
        final apellido = partes[partes.length - 1];
        final primeraLetraNombre =
            nombre.isNotEmpty ? nombre[0].toUpperCase() : '';
        final primeraLetraApellido =
            apellido.isNotEmpty ? apellido[0].toUpperCase() : '';
        return '$primeraLetraNombre$primeraLetraApellido';
      }
    }
  }
  static (String, String, int) obtenerCantidadyUnidad(double cantidadKG,
      [int decimales = 0]) {
    final unidad = (cantidadKG > 10000) ? 'TN' : 'Kg';
    final divisor = (cantidadKG > 10000) ? 1000 : 1;
    double cantidad = cantidadKG / divisor;
    if (decimales > 0) {
      cantidad = FlutterUtilsProvider.redondeo(cantidad.toString(), decimales);
    }
    return (cantidad.toString(), unidad, divisor);
  }
  static String obtenerValorCampo(String keyPath, Map<String, dynamic> dataMap,
      {required String valorPorDefecto}) {
    try {
      final value = FlutterUtilsProvider.determinaValorCampo(
        FlutterUtilsProvider.descomponerKey(keyPath),
        dataMap,
      );
      if (value != null && (value is List || value is Map) && value.isEmpty) {
        return valorPorDefecto;
      }
      return value?.toString().trim() ?? valorPorDefecto;
    } catch (e) {
      CloudDb.logDebug('Error al obtener valor para $keyPath: $e');
      return valorPorDefecto;
    }
  }
  static String formateaFechaCustom(String fecha) {
    try {
      final year = int.parse(fecha.substring(0, 4));
      final month = int.parse(fecha.substring(4, 6));
      final day = int.parse(fecha.substring(6, 8));
      final hour = int.parse(fecha.substring(8, 10));
      final minute = int.parse(fecha.substring(10, 12));
      final second = int.parse(fecha.substring(12, 14));
      final millisecond = int.parse(fecha.substring(14));
      final date =
          DateTime(year, month, day, hour, minute, second, millisecond);
      final format = DateFormat("MMMM 'de' yyyy", 'es_ES');
      return toBeginningOfSentenceCase(format.format(date)) ?? '';
    } catch (e) {
      return 'No disponible';
    }
  }
  static Color determinaColorCompactLayout(
          {required InfoUiAppState stateInfoUiApp,
          required Color colorPrimario,
          required Color colorSecundario}) =>
      (stateInfoUiApp.screenType == ScreenType.compact)
          ? colorPrimario
          : colorSecundario;
  static Map<String, dynamic> construirFiltrosFecha({
    String? desde,
    String? hasta,
  }) {
    final condiciones = <String, dynamic>{};
    if (desde != null && desde.isNotEmpty) {
      condiciones['fDesde'] = desde;
    }
    if (hasta != null && hasta.isNotEmpty) {
      condiciones['fHasta'] = hasta.replaceAll('T00:00:00.000Z',
          'T23:59:59.999Z');
    }
    return condiciones;
  }
}
