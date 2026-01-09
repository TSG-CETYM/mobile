import 'package:flutter/material.dart' show Colors;
import 'package:flutter_utils_providers/flutter_utils_providers.dart';
import 'package:view_ui_flutter/models/item_model.dart';
import 'package:yerba_mate_app/global/environment.dart';
import 'package:yerba_mate_app/view/mis_lotes/temporalidad_widget.dart';
class EnvironmentMisTransacciones {
  static const defaultColorsChart = [
    Colors.blue,
    Colors.orange,
    Colors.green,
    Colors.red,
    Colors.purple,
    Colors.yellow,
    Colors.brown,
    Colors.teal,
    Colors.indigo,
    Colors.pink,
    Colors.cyan,
    Colors.lime,
    Colors.amber,
    Colors.deepOrange,
    Colors.lightGreen,
    Colors.lightBlue,
    Colors.deepPurple,
    Colors.grey,
    Colors.blueGrey,
  ];
  static const misTransaccionesClaveProducto = 'TP';
  static const misTransaccionesClaveProcesoIndustrial = 'TPI';
  static const misTransaccionesClaveDeposito = 'TD';
  static const misTransaccionesClaveLote = 'TL';
  static const misTransaccionesClaveFecha = 'TF';
  static const misTransaccionesClaveFechaDesde = 'fechaDesde';
  static const misTransaccionesClaveFechaHasta = 'fechaHasta';
  static const misTransaccionesClaveSkip = 'skip';
  static const int paginado = 50;
  static String descripcionFiltro(
      String clave,
      Map<String, dynamic> filtros,
      Map<String, dynamic> lstDepositos,
      Temporalidad temporalidadSeleccionada) {
    String descripcion = '';
    switch (clave) {
      case EnvironmentMisTransacciones.misTransaccionesClaveProducto:
        final tipo = TipoProducto.fromString(filtros[
                EnvironmentMisTransacciones.misTransaccionesClaveProducto] ??
            '');
        if (tipo == TipoProducto.ninguno) {
          descripcion = '';
        } else {
          descripcion = tipo.descripcion;
        }
        return descripcion;
      case EnvironmentMisTransacciones.misTransaccionesClaveProcesoIndustrial:
        final proceso = ProcesosIndustriales.fromString(filtros[
                EnvironmentMisTransacciones
                    .misTransaccionesClaveProcesoIndustrial] ??
            '');
        if (proceso == ProcesosIndustriales.ninguno) {
          return '';
        }
        return proceso.descripcion;
      case EnvironmentMisTransacciones.misTransaccionesClaveDeposito:
        String idDeposito = filtros[clave];
        final descripcion = FlutterUtilsProvider.determinaValorCampo(
                [idDeposito], lstDepositos) ??
            '';
        return descripcion;
      case EnvironmentMisTransacciones.misTransaccionesClaveFechaDesde:
        String fechaDesde = filtros[clave] ?? '';
        if (fechaDesde.isEmpty) {
          return '';
        }
        fechaDesde = FlutterUtilsProvider.convertFromISODate(fechaDesde) ?? '';
        return 'Desde: ${TemporalDatePickerState.displayString(TemporalDatePickerState.parse(fechaDesde), temporalidadSeleccionada)}';
      case EnvironmentMisTransacciones.misTransaccionesClaveFechaHasta:
        String fechaHasta = filtros[clave] ?? '';
        if (fechaHasta.isEmpty) {
          return '';
        }
        fechaHasta = FlutterUtilsProvider.convertFromISODate(fechaHasta) ?? '';
        return 'Hasta: ${TemporalDatePickerState.displayString(TemporalDatePickerState.parse(fechaHasta), temporalidadSeleccionada)}';
      default:
        return '';
    }
  }
  static ItemModel? obtenerItem(String clave, Map<String, dynamic> filtros,
      [Map<String, dynamic>? depositos]) {
    ItemModel? item;
    if (filtros.containsKey(clave) &&
        clave == EnvironmentMisTransacciones.misTransaccionesClaveProducto) {
      final tipo = TipoProducto.fromString(filtros[clave]);
      if (tipo == TipoProducto.ninguno) {
        item = null;
      } else {
        item = ItemModel(
          idItem: tipo.valor,
          descripcionItem: tipo.descripcion,
        );
      }
    }
    if (filtros.containsKey(clave) &&
        clave ==
            EnvironmentMisTransacciones
                .misTransaccionesClaveProcesoIndustrial) {
      final proceso = ProcesosIndustriales.fromString(filtros[clave]);
      if (proceso == ProcesosIndustriales.ninguno) {
        item = null;
      } else {
        item = ItemModel(
          idItem: proceso.clave,
          descripcionItem: proceso.descripcion,
        );
      }
    }
    if (filtros.containsKey(clave) &&
        clave == EnvironmentMisTransacciones.misTransaccionesClaveDeposito) {
      String idDeposito = filtros[clave];
      final descripcion =
          FlutterUtilsProvider.determinaValorCampo([idDeposito], depositos) ??
              '';
      item = ItemModel(idItem: idDeposito, descripcionItem: descripcion);
    }
    return item;
  }
}
