import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/custom_text_widget.dart';
import 'package:flutter_data_cloud_provider/flutter_data_cloud_provider.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:flutter_utils_providers/flutter_utils_providers.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:view_ui_flutter/widgets/widgets.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/trazabiliad/trazabilidad_bloc.dart';
import 'package:yerba_mate_app/data/qr_provdier.dart';
import 'package:yerba_mate_app/global/environment.dart';
import 'package:yerba_mate_app/utils/utils_ui.dart';
import 'package:yerba_mate_app/widgets/contenedor_lote/linea_descripcion_widget.dart';
import 'package:yerba_mate_app/widgets/contenedor_lote/menu_expandible.dart';
class CabeceraContenedorWidget extends StatefulWidget {
  const CabeceraContenedorWidget(
      {super.key,
      required this.data,
      required this.isEdit,
      required this.onConfirmar,
      required this.idServer,
      required this.onTap,
      required this.onElimina,
      required this.seleccionado,
      required this.idAuth,
      required this.permiteFraccionar,
      required this.isTarjetaMisLiquidaciones,
      required this.lstIds,
      required this.onAnulaLoteInServer,
      required this.isMostrarQr});
  final Map<String, dynamic> data;
  final String idServer;
  final String idAuth;
  final bool isEdit;
  final bool permiteFraccionar;
  final bool seleccionado;
  final Function(Map<String, dynamic>) onConfirmar;
  final Function(String)? onAnulaLoteInServer;
  final Function(Map<String, dynamic>) onTap;
  final Function(String) onElimina;
  final bool isTarjetaMisLiquidaciones;
  final bool isMostrarQr;
  final List<Map<String, dynamic>> lstIds;
  @override
  State<CabeceraContenedorWidget> createState() =>
      _CabeceraContenedorWidgetState();
}
class _CabeceraContenedorWidgetState extends State<CabeceraContenedorWidget> {
  bool _isEditingCantidad = false;
  String fElaboracion = '';
  late String fechaLiquidacion;
  String producto = '';
  late TextEditingController _cantidadController;
  late bool soyElPropietario;
  late String idPropietario;
  late double cantidadDisponibleKg;
  late String unidad;
  late int divisor;
  late double cantidadDisponible;
  late double cantidad;
  late String idRegistroVisualizacion;
  @override
  void initState() {
    super.initState();
    _cantidadController = TextEditingController();
    _estableceDataDefecto();
    _inicializarCamposCantidad(widget.data);
  }
  void _estableceDataDefecto() {
    cantidadDisponibleKg = 0.0;
    unidad = 'Kg';
    divisor = 1;
    cantidadDisponible = 0.0;
    cantidad = 0.0;
    idRegistroVisualizacion = '';
    fechaLiquidacion = 'No disponible';
  }
  void _inicializarCamposCantidad(Map<String, dynamic> dataMap) {
    if (widget.idServer.isNotEmpty) {
      idRegistroVisualizacion = widget.idServer.substring(0, 9);
    }
    idPropietario = UtilsUi.obtenerValorCampo(
        'data.${Environment.transaccionKeyIdPropietario}', dataMap,
        valorPorDefecto: 'No disponible');
    soyElPropietario = (idPropietario == widget.idAuth);
    final cantidadEnTransaccion = UtilsUi.obtenerValorCampo(
        'data.${Environment.transaccionKeyCantidad}', dataMap,
        valorPorDefecto: '0');
    final cantidadEnSeleccion =
        determinaCantidadAVisualizar(widget.idServer, dataMap);
    fElaboracion = UtilsUi.obtenerValorCampo(
        'data.${Environment.transaccionKeyFechaElaboracion}', widget.data,
        valorPorDefecto: '');
    fElaboracion = FlutterUtilsProvider.convertFromISODateTime(fElaboracion) ??
        'Fecha no disponible';
    final fechaDesdeLiquidacion = UtilsUi.obtenerValorCampo(
        'data.${Environment.liquidacionFecha}', widget.data,
        valorPorDefecto: 'Fecha no disponible');
    fechaLiquidacion =
        FlutterUtilsProvider.convertFromISODateTime(fechaDesdeLiquidacion) ??
            'Fecha no disponible';
    producto = UtilsUi.obtenerValorCampo(
        'data.producto_dynamicValue', widget.data,
        valorPorDefecto: '');
    cantidadDisponibleKg = double.tryParse(cantidadEnTransaccion) ?? 0.0;
    (String, String, int) cantidadUnidad;
    if (cantidadEnSeleccion > 0.0) {
      cantidadUnidad = UtilsUi.obtenerCantidadyUnidad(cantidadEnSeleccion);
    } else {
      cantidadUnidad = UtilsUi.obtenerCantidadyUnidad(cantidadDisponibleKg);
    }
    _cantidadController.text = cantidadUnidad.$1;
    unidad = cantidadUnidad.$2;
    divisor = cantidadUnidad.$3;
  }
  double determinaCantidadAVisualizar(
      String idServer, Map<String, dynamic> dataMap) {
    final item = widget.lstIds.firstWhere(
        (element) =>
            element[Environment.transferenciaIdTransaccion] == idServer,
        orElse: () => {});
    if (item.isNotEmpty) {
      return double.tryParse('${item['cantidad']}') ?? 0.0;
    }
    return 0.0;
  }
  void _seleccionarItem(bool aplicaDivisor) {
    if (widget.idServer.isEmpty) return;
    try {
      final cantidadController = double.tryParse(_cantidadController.text) ?? 0;
      final cantidadEnKg =
          aplicaDivisor ? (cantidadController * divisor) : cantidadController;
      if (cantidadEnKg > cantidadDisponibleKg) {
        _mostrarError('La cantidad seleccionada excede el disponible');
        return;
      }
      Map<String, dynamic> dat = {
        Environment.transferenciaIdTransaccion: widget.idServer,
        Environment.transaccionKeyCantidad: '$cantidadEnKg'
      };
      _isEditingCantidad = false;
      widget.onTap(dat);
    } catch (e, stackTrace) {
      Sentry.captureException(e, stackTrace: stackTrace);
      CloudDb.logDebug('Error al seleccionar item: $e');
    }
  }
  void _mostrarError(String mensaje) async {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(mensaje),
      backgroundColor: Colors.red,
      duration: const Duration(seconds: 3),
    ));
  }
  @override
  void dispose() {
    _cantidadController.dispose();
    super.dispose();
  }
  void _toggleEditCantidad() {
    if (!widget.seleccionado || !widget.permiteFraccionar) {
      return;
    }
    setState(() {
      if (_isEditingCantidad) {
        _seleccionarItem(false);
        if (!_isEditingCantidad) {
          final nuevoValor = double.tryParse(_cantidadController.text) ?? 0.0;
          final cantidadUnidad = UtilsUi.obtenerCantidadyUnidad(nuevoValor);
          _cantidadController.text = cantidadUnidad.$1;
          unidad = cantidadUnidad.$2;
          divisor = cantidadUnidad.$3;
        }
      } else {
        _cantidadController.text = '$cantidadDisponibleKg';
        _isEditingCantidad = true;
      }
    });
  }
  @override
  Widget build(BuildContext context) {
    final tagDecoration = BoxDecoration(
      color: const Color(0xFF1FA449),
      borderRadius: const BorderRadius.only(
        topRight: Radius.circular(8),
        bottomLeft: Radius.circular(8),
      ),
    );
    final tagTextStyle = const TextStyle(
      color: Colors.white,
      fontWeight: FontWeight.bold,
      fontSize: 16,
    );
    return BlocBuilder<TrazabilidadBloc, TrazabilidadState>(
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(bordeRedondeadoTarjeta),
                  topRight: Radius.circular(bordeRedondeadoTarjeta)),
              child: Container(
                decoration: BoxDecoration(
                  color: colorFondoClaro,
                  border: Border(
                    left: BorderSide(
                        color: (soyElPropietario)
                            ? Colors.green.shade700
                            : Colors.grey,
                        width: 4),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      child: Icon(Icons.eco_outlined,
                          color: (soyElPropietario)
                              ? Colors.green.shade700
                              : Colors.grey,
                          size: 45),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          InkWellWidget(
                            onTap: _obtenerTrazabilidad,
                            child: Text(
                              'Lote $idRegistroVisualizacion',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            producto,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.green.shade800,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Visibility(
                      visible: state.isWorking &&
                          state.idTranzaccion == widget.idServer,
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: SizedBox.square(
                          dimension: 25,
                          child: CircularProgressIndicator(),
                        ),
                      ),
                    ),
                    Container(
                      decoration: tagDecoration,
                      padding: widget.isEdit && _isEditingCantidad
                          ? EdgeInsets.only(left: 5)
                          : EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      child: widget.isEdit && _isEditingCantidad
                          ? _modoEdicion()
                          : _modoVisualizacion(tagTextStyle),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 10),
            _ProcesoTransaccion(
              onAnulaLoteInServer: widget.onAnulaLoteInServer,
              data: widget.data,
              seleccionado: widget.seleccionado,
              onElimina: widget.onElimina,
              edicionActivada: widget.isEdit,
              onAgrega: () => _seleccionarItem(true),
            ),
            Divider(
              color:
                  widget.seleccionado ? Theme.of(context).primaryColor : null,
              thickness: widget.seleccionado ? 1.5 : null,
            ),
            Padding(
              padding: const EdgeInsets.only(left: 10, right: 10),
              child: widget.isTarjetaMisLiquidaciones
                  ? LineaDescripcionWidget(
                      icono: Icons.schedule_outlined,
                      titulo: 'Fecha',
                      descripcion: fechaLiquidacion)
                  : Stack(
                      alignment: Alignment.centerRight,
                      children: [
                        LineaDescripcionWidget(
                            icono: Icons.schedule_outlined,
                            titulo: 'F. Elaboración',
                            descripcion: fElaboracion),
                        if (widget.isMostrarQr)
                          GestureDetector(
                            onTap: () async {
                              final qr = QrProvider()
                                  .generaQR(idTransaccion: widget.idServer);
                              await showDialog(
                                  context: context,
                                  builder: (context) => PopUpMostrarQrPesaje(
                                        idServer: widget.idServer,
                                        qrCode: qr,
                                      ));
                            },
                            child: Icon(
                              Icons.qr_code_2_outlined,
                              size: 45,
                            ),
                          ),
                      ],
                    ),
            )
          ],
        );
      },
    );
  }
  void _obtenerTrazabilidad() {
    context
        .read<TrazabilidadBloc>()
        .add(OnObtenerTrazabilidad(widget.idServer));
  }
  Row _modoEdicion() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 85,
          height: 38,
          child: TextField(
            controller: _cantidadController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d*([.,])?\d{0,2}')),
            ],
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(horizontal: 3),
            ),
            textAlign: TextAlign.right,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
        ),
        IconButton(
          tooltip: 'Confirmar',
          icon: Icon(Icons.save, color: Colors.white, size: 28),
          onPressed: _toggleEditCantidad,
        ),
      ],
    );
  }
  InkWellWidget _modoVisualizacion(TextStyle tagTextStyle) {
    String textoVisualizacion = _cantidadController.text;
    if (textoVisualizacion.length > 6) {
      textoVisualizacion = '${textoVisualizacion.substring(0, 6)}...';
    }
    return InkWellWidget(
      onTap: _toggleEditCantidad,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$textoVisualizacion $unidad',
            style: tagTextStyle,
            overflow: TextOverflow.ellipsis,
          ),
          if (widget.isEdit &&
              !_isEditingCantidad &&
              widget.seleccionado &&
              widget.permiteFraccionar) ...[
            const SizedBox(width: 6),
            const Icon(Icons.edit, size: 16, color: Colors.white)
          ],
        ],
      ),
    );
  }
}
class PopUpMostrarQrPesaje extends StatelessWidget {
  final String idServer;
  final String qrCode;
  const PopUpMostrarQrPesaje({
    super.key,
    required this.qrCode,
    required this.idServer,
  });
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
      builder: (context, stateUi) {
        return AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextWidget.titleSmall(
                texto: 'Lote N°${idServer.substring(0, 9)}',
                colorTextoDark: Theme.of(context).primaryColor,
                colorTextoLight: Theme.of(context).primaryColor,
              ),
              Divider(),
              SizedBox(
                width: stateUi.screenType == ScreenType.compact
                  ? 400
                  : 300,
                height: 300,
                child: QrImageView(
                  data: qrCode,
                  version: QrVersions.auto,
                  size: 200.0,
                ),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: TextWidget.titleSmall(texto: 'Cerrar'),
              ),
            ],
          ),
        );
      },
    );
  }
}
class _ProcesoTransaccion extends StatelessWidget {
  const _ProcesoTransaccion(
      {this.data,
      required this.onElimina,
      required this.onAgrega,
      required this.seleccionado,
      required this.onAnulaLoteInServer,
      required this.edicionActivada});
  final Map<String, dynamic>? data;
  final Function(String) onElimina;
  final Function() onAgrega;
  final bool seleccionado;
  final bool edicionActivada;
  final Function(String)? onAnulaLoteInServer;
  Future<void> _confirmarEliminacion(
      BuildContext context, String idServer) async {
    final bool? ok = await showDialog<bool>(
      context: context,
      useRootNavigator: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Eliminar lote'),
        content: const Text('¿Seguro que desea eliminar esta transacción? '
            'Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (ok ?? false) {
      onAnulaLoteInServer!(idServer);
    }
  }
  @override
  Widget build(BuildContext context) {
    final proceso = FlutterUtilsProvider.determinaValorCampo(
          [EnvironmentApiRest.data, 'estadoProcesamiento_dynamicValue'],
          data,
        ) ??
        '';
    final idServer = FlutterUtilsProvider.determinaValorCampo(
          [EnvironmentApiRest.idServer],
          data,
        ) ??
        '';
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 5, vertical: 5),
      child: Row(
        children: [
          if (onAnulaLoteInServer != null)
            Tooltip(
              message: 'Eliminar lote',
              child: Container(
                padding: EdgeInsets.all(3),
                decoration: BoxDecoration(
                    border: Border.all(color: Colors.red),
                    borderRadius: BorderRadius.circular(5)),
                child: InkWellWidget(
                  child: const Icon(
                    Icons.block,
                    color: Colors.redAccent,
                    size: 18,
                  ),
                  onTap: () => _confirmarEliminacion(context, idServer),
                ),
              ),
            ),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Flexible(
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                    decoration: BoxDecoration(
                      color: colorFondoClaro,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Padding(
                            padding: EdgeInsets.only(top: 2, right: 3),
                            child: Icon(Icons.inventory_2_outlined,
                                size: 15,
                                color: Theme.of(context).primaryColor)),
                        Flexible(
                          child: CustomTextWidget(
                            proceso,
                            color: Theme.of(context).primaryColor,
                            bold: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (edicionActivada)
            Checkbox(
                value: seleccionado,
                onChanged: (val) {
                  if (val == null) return;
                  if (val) {
                    onAgrega();
                  } else {
                    if (idServer.isEmpty) return;
                    onElimina(idServer);
                  }
                })
        ],
      ),
    );
  }
}
