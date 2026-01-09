import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/dynamic_crud/dynamic_crud_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/wizard/wizard_bloc.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:flutter_utils_providers/flutter_utils_providers.dart';
import 'package:view_ui_flutter/widgets/tabla_2/models/column_tabla.dart';
import 'package:view_ui_flutter/widgets/tabla_2/models/row_tabla.dart';
import 'package:view_ui_flutter/widgets/tabla_2/tabla.dart';
import 'package:view_ui_flutter/widgets/widgets.dart';
import 'package:yerba_mate_app/bloc/liquidacion/liquidacion_bloc.dart';
import 'package:yerba_mate_app/utils/utils_ui.dart';
import 'package:yerba_mate_app/view/vistas/liquidacion/liquidacion/popup_revertir_liquidaciones.dart';
import 'package:yerba_mate_app/view/vistas/liquidacion/liquidacion/widget/boton_seleccionar_item_tabla.dart';
class _Constants {
  static const String loadingMessage = 'Cargando aguarde un momento...';
  static const String selectionColumn = 'seleccion';
  static const String dateColumn = 'fecha';
  static const String vendorColumn = 'idVendedor';
  static const String productColumn = 'producto';
  static const String quantityColumn = 'cantidad';
  static const String totalAmountColumn = 'importeTotal';
  static const String invoiceGeneratedColumn = 'facturaGenerada';
  static const String liquidationAccountColumn = 'liquidacionEnCtaCte';
  static const String priceColumn = 'precioUnitarioEstablecido';
  static const String paymentsKey = 'pago';
  static const String espacioIzquierda = 'espacioIzquierda';
  static const double selectionColumnWidth = 40.0;
  static const double cardMargin = 15.0;
  static const double cardPadding = 10.0;
  static const double loadingOpacity = 0.5;
  static const double hoverOpacity = 0.6;
}
class TablaAdminLiquidacion extends StatefulWidget {
  const TablaAdminLiquidacion({
    super.key,
    required this.coleccion,
    required this.modoBuscador, 
    required this.filtros, 
    required this.idsSeleccionados,
    required this.onSeleccionaId, 
    required this.isSeleccionItem, 
    required this.onSeleccionaItem,
  });
  final String coleccion;
  final bool modoBuscador;
  final Map<String, dynamic> filtros;
  final List<String> idsSeleccionados;
  final Function(String) onSeleccionaId;
  final bool isSeleccionItem;
  final Function(bool) onSeleccionaItem;
  @override
  State<TablaAdminLiquidacion> createState() => _TablaAdminLiquidacionState();
}
class _TablaAdminLiquidacionState extends State<TablaAdminLiquidacion> {
  @override
  void initState() {
    super.initState();
    context.read<DynamicCrudBloc>().add(
          OnSincrornizarDataDynamicCrud(
            consultaPersonalizada: {},
            operador: OperadorLogicoMongo.and,
          ),
        );
  }
  @override
  Widget build(BuildContext context) {
    return Flexible(
      child: BlocBuilder<WizardBloc, WizardState>(
        builder: (context, wizardState) {
          return BlocConsumer<LiquidacionBloc, LiquidacionState>(
            listenWhen: (previous, current) => !current.isWorking,
            listener: (context, stateLiquidacion) {
              if (stateLiquidacion.accion ==
                  LiquidacionBloc.blocOnRevertirLiquidacion) {
                context.read<DynamicCrudBloc>().add(
                      OnSincrornizarDataDynamicCrud(
                        consultaPersonalizada: {},
                        operador: OperadorLogicoMongo.and,
                      ),
                    );
              }
            },
            builder: (context, stateLiquidacion) {
              return BlocBuilder<DynamicCrudBloc, DynamicCrudState>(
                builder: (context, state) {
                  return Stack(
                    alignment: Alignment.center,
                    fit: StackFit.expand,
                    children: [
                      Card(
                        color: Colors.white,
                        margin: const EdgeInsets.all(_Constants.cardMargin),
                        child: Padding(
                          padding: const EdgeInsets.all(_Constants.cardPadding),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  _buildBTNSeleccionar(
                                    liquidacionesSeleccionadas: state.lstData
                                        .where((liquidacion) =>
                                            widget.idsSeleccionados.contains(liquidacion[
                                                EnvironmentApiRest.idServer]))
                                        .toList(),
                                  ),
                                  InkWell(
                                      onTap: () {
                                        context.read<DynamicCrudBloc>().add(
                                              OnSincrornizarDataDynamicCrud(
                                                consultaPersonalizada: {},
                                                operador: OperadorLogicoMongo.and,
                                              ),
                                            );
                                      },
                                      child: Icon(
                                        Icons.sync,
                                        color: Theme.of(context)
                                            .primaryColor
                                            .withValues(alpha: 0.3),
                                      )),
                                ],
                              ),
                              _buildTableView(state),
                            ],
                          ),
                        ),
                      ),
                      if (state.isWorking ||
                          wizardState.isWorking ||
                          stateLiquidacion.isWorking)
                        _buildLoadingView(context)
                    ],
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
  SeleccionarItemsLista _buildBTNSeleccionar(
          {required List<Map<String, dynamic>> liquidacionesSeleccionadas}) =>
      SeleccionarItemsLista(
          isSeleccionItem: widget.isSeleccionItem,
          onSeleccionar: widget.onSeleccionaItem,         
          idsSeleccionados: widget.idsSeleccionados,
          onAnularLiquidacion: () => _mostrarDialogoAnulacion(
              liquidacionesSeleccionadas: liquidacionesSeleccionadas));
  Future<void> _mostrarDialogoAnulacion(
      {required List<Map<String, dynamic>> liquidacionesSeleccionadas}) async {
    await showDialog(
      context: context,
      builder: (context) => PopUpRevertirLiquidaciones(
        idsSeleccionados: widget.idsSeleccionados,
        liquidacionesSeleccionadas: liquidacionesSeleccionadas,
      ),
    );
  }
  Flexible _buildTableView(DynamicCrudState state) => Flexible(
          child: TablaLiquidaciones(
            onSeleccionar: widget.onSeleccionaId,            
            filtros: widget.filtros,
            idsSeleccionados: widget.idsSeleccionados,
            state: state,
            isSeleccionItem: widget.isSeleccionItem,
          ),
      );
  Container _buildLoadingView(BuildContext context) => Container(
        color: Theme.of(context).scaffoldBackgroundColor.withValues(alpha: _Constants.loadingOpacity),
        child: const LoadingWidget(
          descripcion: _Constants.loadingMessage,
        ),
      );
}
class TablaLiquidaciones extends StatefulWidget {
  final DynamicCrudState state;
  final bool isSeleccionItem;
  final Function(String) onSeleccionar;
  final List<String> idsSeleccionados;
  final Map<String, dynamic> filtros;
  const TablaLiquidaciones({
    super.key,
    required this.state,
    required this.isSeleccionItem,
    required this.onSeleccionar,
    required this.idsSeleccionados,
    required this.filtros,
  });
  @override
  State<TablaLiquidaciones> createState() => _TablaLiquidacionesState();
}
class _TablaLiquidacionesState extends State<TablaLiquidaciones> {
  List<List<RowTabla>> lstRows = [];
  List<ColumnTabla> lstColumnas = [];
  List<ColumnTabla>? _cachedColumns;
  @override
  void initState() {
    super.initState();
    _initializeColumns();
  }
  void _initializeColumns() {
    _cachedColumns = _createColumns();
    lstColumnas = _cachedColumns!;
  }
  @override
  void didUpdateWidget(TablaLiquidaciones oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isSeleccionItem != widget.isSeleccionItem) {
      _initializeColumns();
    }
  }
  List<ColumnTabla> _createColumns() {
    return [
      ColumnTabla(
        clave: EnvironmentApiRest.idServer,
        titulo: EnvironmentApiRest.idServer,
        ancho: 0,
        anchoMode: ColumnAnchoMode.fijo,
      ),
      if (widget.isSeleccionItem)
        ColumnTabla(
          clave: _Constants.selectionColumn,
          titulo: '',
          isFiltrar: false,
          ancho: _Constants.selectionColumnWidth,
          alineacion: Alignment.bottomLeft,
          anchoMode: ColumnAnchoMode.fijo,
          agregaPrefijoData: false,
        ),
      ..._createDataColumns(),
    ];
  }
  List<ColumnTabla> _createDataColumns() {
    return [
      _createColumn(_Constants.dateColumn, 'Fecha'),
      _createColumn(_Constants.vendorColumn, 'Vendedor'),
      _createColumn(_Constants.productColumn, 'Producto', agregaPrefijoData: true),
      _createColumn(_Constants.invoiceGeneratedColumn, 'Factura Generada', agregaPrefijoData: true),
      _createColumn(_Constants.liquidationAccountColumn, 'Liquidación en Cta. Cte.', agregaPrefijoData: true),
      _createColumn(_Constants.quantityColumn, 'Cantidad', agregaPrefijoData: true),
      _createColumn(_Constants.totalAmountColumn, 'Importe Total', agregaPrefijoData: true),
      _createColumn(_Constants.espacioIzquierda, ' ', agregaPrefijoData: false,),
    ];
  }
  ColumnTabla _createColumn(String clave, String titulo, {bool agregaPrefijoData = false}) {
    return ColumnTabla(
      clave: clave,
      titulo: titulo,
      isFiltrar: false,
      anchoMode: clave == _Constants.espacioIzquierda ? ColumnAnchoMode.fijo :ColumnAnchoMode.expandir,
      ancho: clave == _Constants.espacioIzquierda ? 10.0 : 0,
      agregaPrefijoData: agregaPrefijoData,
      alineacion: _getCellAlignment(clave)
    );
  }
  List<List<RowTabla>> cargarTabla(DynamicCrudState state) {
    final lstDataLiquidaciones = state.lstData;
    if (lstDataLiquidaciones.isEmpty) return [];
    return lstDataLiquidaciones.map((item) => _createRowForItem(item)).toList();
  }
  List<RowTabla> _createRowForItem(Map<String, dynamic> item) {
    return lstColumnas.map((column) => _createRowTabla(column, item)).toList();
  }
  RowTabla _createRowTabla(ColumnTabla column, Map<String, dynamic> item) {
    if (column.clave == _Constants.selectionColumn && widget.isSeleccionItem) {
      return _createSelectionRow(column, item);
    }
    return _createDataRow(column, item);
  }
  RowTabla _createSelectionRow(ColumnTabla column, Map<String, dynamic> item) {
    final dataLiquidacion = item[EnvironmentApiRest.data] as Map<String, dynamic>;
    final itemId = item[EnvironmentApiRest.idServer] as String;
    final isSelected = widget.idsSeleccionados.contains(itemId);
    final hasPayments = _hasPayments(dataLiquidacion);
    return RowTabla(
      id: itemId,
      tipoId: TipoId.idServer,
      claveColumna: column.clave,
      valor: '',
      contenido: GestureDetector(
        onTap: hasPayments ? null : () => widget.onSeleccionar(itemId),
        child: Icon(
          isSelected ? Icons.check_box : Icons.check_box_outline_blank,
          color: hasPayments
              ? Colors.transparent
              : isSelected
                  ? Theme.of(context).primaryColor
                  : Colors.grey,
        ),
      ),
    );
  }
  bool _hasPayments(Map<String, dynamic> dataLiquidacion) {
    if (!dataLiquidacion.containsKey(_Constants.paymentsKey)) return false;
    final pagos = dataLiquidacion[_Constants.paymentsKey] as List<dynamic>;
    return pagos.isNotEmpty;
  }
  RowTabla _createDataRow(ColumnTabla column, Map<String, dynamic> item) {
    final cellData = _getCellData(column.clave, item);
    return RowTabla(
      id: item[EnvironmentApiRest.idServer],
      tipoId: TipoId.idServer,
      alignment: _getCellAlignment(column.clave),
      claveColumna: column.clave,
      valor: cellData.toString(),
    );
  }
  Alignment _getCellAlignment(String columnKey) {
    return [_Constants.priceColumn, _Constants.quantityColumn,_Constants.totalAmountColumn].contains(columnKey)
        ? Alignment.centerRight
        : Alignment.centerLeft;
  }
  dynamic _getCellData(String columnKey, Map<String, dynamic> item) {
    switch (columnKey) {
      case _Constants.priceColumn:
        return '\$ ${cargarValorCelda(clave: columnKey, item: item)}   ';
      case _Constants.quantityColumn:
        return _formatQuantity(item);
      case _Constants.totalAmountColumn:
        String importe = cargarValorCelda(clave: columnKey, item: item).toString();      
        return FlutterUtilsProvider.formateaImporteMoneda(importe: importe);
      case _Constants.invoiceGeneratedColumn:
        final valor = FlutterUtilsProvider.determinaValorCampo(
          ['data', 'factura', columnKey,], 
          item, 
        );
        return (valor != 0) ? valor : '';
      case _Constants.dateColumn:
        return FlutterUtilsProvider.convertFromISODateTime(
          cargarValorCelda(clave: columnKey, item: item),
        );
      case EnvironmentApiRest.idServer:
        return item[columnKey] ?? '';
      default:
        return cargarValorCelda(clave: columnKey, item: item);
    }
  }
  String _formatQuantity(Map<String, dynamic> item) {
    final valor = FlutterUtilsProvider.determinaValorCampo(['data', _Constants.quantityColumn], item);
    final cantidad = double.tryParse(valor.toString()) ?? 0.0;
    final cantidadUnidad = UtilsUi.obtenerCantidadyUnidad(cantidad);
    return '${cantidadUnidad.$1} ${cantidadUnidad.$2}   ';
  }
  dynamic cargarValorCelda(
      {required String clave, required Map<String, dynamic> item}) {
    dynamic data = '';
    if (item[EnvironmentApiRest.data].containsKey(clave)) {
      data = UtilsUi.obtenerValorCampo(
        '${clave}_dynamicValue',
        item[EnvironmentApiRest.data],
        valorPorDefecto: '',
      );
      if (data.isEmpty) {
        return item[EnvironmentApiRest.data][clave];
      }
    }
    return data;
  }
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
      builder: (context, stateUi) {
        return BlocBuilder<DynamicCrudBloc, DynamicCrudState>(
          builder: (context, state) {
            final rows = cargarTabla(state);
            return Tabla(
              lstColumns: lstColumnas,
              lstRows: rows,
              hoverColor: Theme.of(context).primaryColor.withValues(alpha: _Constants.hoverOpacity),
              isVisiblePaginacion: true,
              agregaPiePagina: true,
              subtotalLista: state.paginado.subTotal,
              totalLista: state.paginado.totalItems,
              onTapRow: (p0) {
                context.read<DynamicCrudBloc>().add(
                      OnModificarDataDynamicCrud(
                        key: TipoId.idServer.name,
                        value: p0.id,
                      ),
                    );
              },
              onInicio: () =>
                  _onAccionPaginado(context, state, AvanPage.initial),
              onAnterior: () =>
                  _onAccionPaginado(context, state, AvanPage.down),
              onPosterior: () => _onAccionPaginado(context, state, AvanPage.up),
              onFin: () => _onAccionPaginado(context, state, AvanPage.end),
            );
          },
        );
      },
    );
  }
  void _onAccionPaginado(BuildContext context, DynamicCrudState state, AvanPage avanPage) {
    log('Filtros aplicados: ${widget.filtros}');
    context.read<DynamicCrudBloc>().add(
      OnObtenerDataDynamicCrud(
        consultaPersonalizada: widget.filtros,
        params: state.paginado.params,
        avanPage: avanPage,
        operador: OperadorLogicoMongo.and,
      ),
    );
  }
}
