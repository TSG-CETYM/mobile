import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/dynamic_crud/dynamic_crud_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/wizard/wizard_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:flutter_utils_providers/flutter_utils_providers.dart';
import 'package:view_ui_flutter/widgets/inwell_widget.dart';
import 'package:view_ui_flutter/widgets/loading/loading_widget.dart';
import 'package:view_ui_flutter/widgets/text/text_widget.dart';
import 'package:yerba_mate_app/bloc/bloc_listenner_dynamic_crud.dart';
import 'package:yerba_mate_app/bloc/liquidacion/liquidacion_bloc.dart';
import 'package:yerba_mate_app/global/theme.dart';
import 'package:yerba_mate_app/router/go_router.dart';
import 'package:yerba_mate_app/utils/utils_ui.dart';
import 'package:yerba_mate_app/view/vistas/liquidacion/liquidacion/filtro_admin_liquidacion.dart';
import 'package:yerba_mate_app/view/vistas/liquidacion/liquidacion/popup_revertir_liquidaciones.dart';
import 'package:yerba_mate_app/view/vistas/liquidacion/liquidacion/tabla_admin_liquidacion.dart';
import 'package:yerba_mate_app/view/vistas/liquidacion/liquidacion/widget/boton_seleccionar_item_tabla.dart';
import 'package:yerba_mate_app/widgets/lista_vacia_view.dart';
import 'package:yerba_mate_app/widgets/listas_elementos/lista_de_elementos_mobile.dart';
class _Constants {
  static const String loadingLiquidaciones = 'Cargando liquidaciones...';
  static const String loadingGeneral = 'Cargando aguarde un momento...';
  static const String noLiquidacionesFound =
      'No se encontraron liquidaciones...';
  static const String fechaLabel = 'Fecha: ';
  static const String productoLabel = 'Producto: ';
  static const String fechaKey = 'fecha';
  static const String vendedorKey = 'idVendedor';
  static const String productoKey = 'producto';
  static const String importeTotalKey = 'importeTotal';
  static const String cantidadKey = 'cantidad';
  static const String paymentsKey = 'pago';
  static const double loadingOpacity = 0.5;
}
class AdminLiquidacion extends StatefulWidget {
  const AdminLiquidacion({
    super.key,
    required this.coleccion,
    required this.idFuncionBackend,
    required this.paramsConsulta,
    required this.modoBuscador,
  });
  final String coleccion;
  final String idFuncionBackend;
  final Map<String, dynamic> paramsConsulta;
  final bool modoBuscador;
  @override
  State<AdminLiquidacion> createState() => _AdminLiquidacionState();
}
class _AdminLiquidacionState extends State<AdminLiquidacion>
    with SingleTickerProviderStateMixin {
  bool isMostrarFiltros = false;
  Map<String, dynamic> filtros = {};
  List<String> idsSeleccionados = [];
  bool isSeleccionItem = false;
  late final AnimationController _anim;
  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }
  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    _initializeCollection();
    context.read<DynamicCrudBloc>().add(
      OnSincrornizarDataDynamicCrud(
        consultaPersonalizada: {},
        operador: OperadorLogicoMongo.and,
      ),
    );
  }
  @override
  void didUpdateWidget(covariant AdminLiquidacion oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.coleccion != widget.coleccion) {
      _establishCollection();
    }
  }
  void _initializeCollection() {
    final bloc = context.read<DynamicCrudBloc>();
    if (widget.modoBuscador ||
        bloc.state.esquema.isEmpty ||
        widget.coleccion != bloc.state.coleccion) {
      _establishCollection();
    }
  }
  void _establishCollection() {
    context.read<DynamicCrudBloc>().add(
      OnEstablecerColeccionDynamicCrud(
        coleccion: widget.coleccion,
        idFuncionBackend: widget.idFuncionBackend,
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    return BlocListener<DynamicCrudBloc, DynamicCrudState>(
      listenWhen: (previous, current) => !current.isWorking,
      listener: (context, state) =>
          BlocListennerDynamicCrud.listennersBlocDynamic(
            rutaLista: Gorouter.adminLiquidacion,
            context: context,
            state: state,
            paramsConsulta: widget.paramsConsulta,
            rutaFicha: Gorouter.fichaLiquidacion,
          ),
      child: BlocBuilder<WizardBloc, WizardState>(
        builder: (context, stateWizard) =>
            BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
              builder: (context, state) {
                if (state.screenType == ScreenType.expanded ||
                    state.screenType == ScreenType.medium) {
                  return _VistaWeb(
                    anim: _anim,
                    isMostrarFiltros: isMostrarFiltros,
                    coleccion: widget.coleccion,
                    idFuncionBackend: widget.idFuncionBackend,
                    modoBuscador: widget.modoBuscador,
                    idsSeleccionados: idsSeleccionados,
                    onCambioFiltros: (filtros) {
                      setState(() {
                        this.filtros = filtros;
                      });
                    },
                    onSeleccionaId: (idSeleccionado) {
                      setState(() {
                        if (idsSeleccionados.contains(idSeleccionado)) {
                          idsSeleccionados.remove(idSeleccionado);
                        } else {
                          idsSeleccionados.add(idSeleccionado);
                        }
                      });
                    },
                    isSeleccionItem: isSeleccionItem,
                    onSeleccionaItem: (isSeleccionar) {
                      setState(() {
                        isSeleccionItem = isSeleccionar;
                      });
                    },
                    onFiltrar: (mostrar) {
                      setState(() {
                        isMostrarFiltros = mostrar;
                      });
                    },
                    filtros: filtros,
                  );
                }
                return _VistaMobile(
                  anim: _anim,
                  coleccion: widget.coleccion,
                  idFuncionBackend: widget.idFuncionBackend,
                  filtros: filtros,
                  onCambioFiltros: (filtros) {
                    setState(() {
                      this.filtros = filtros;
                    });
                  },
                  idsSeleccionados: idsSeleccionados,
                  onSeleccionaId: (idSeleccionado) {
                    setState(() {
                      if (idsSeleccionados.contains(idSeleccionado)) {
                        idsSeleccionados.remove(idSeleccionado);
                      } else {
                        idsSeleccionados.add(idSeleccionado);
                      }
                    });
                  },
                  isSeleccionItem: isSeleccionItem,
                  onSeleccionaItem: (isSeleccionar) {
                    setState(() {
                      isSeleccionItem = isSeleccionar;
                    });
                  },
                  isMostrarFiltros: isMostrarFiltros,
                  onFiltrar: (mostrar) {
                    setState(() {
                      isMostrarFiltros = mostrar;
                    });
                  },
                  wizardState: stateWizard,
                );
              },
            ),
      ),
    );
  }
}
class _VistaWeb extends StatefulWidget {
  const _VistaWeb({
    required this.coleccion,
    required this.idFuncionBackend,
    required this.modoBuscador,
    required this.filtros,
    this.onCambioFiltros,
    required this.idsSeleccionados,
    required this.onSeleccionaId,
    required this.isSeleccionItem,
    required this.onSeleccionaItem,
    required this.isMostrarFiltros,
    required this.onFiltrar,
    required this.anim,
  });
  final String coleccion;
  final String idFuncionBackend;
  final bool modoBuscador;
  final Map<String, dynamic> filtros;
  final Function(Map<String, dynamic>)? onCambioFiltros;
  final List<String> idsSeleccionados;
  final Function(String) onSeleccionaId;
  final bool isSeleccionItem;
  final Function(bool) onSeleccionaItem;
  final bool isMostrarFiltros;
  final Function(bool) onFiltrar;
  final AnimationController anim;
  @override
  State<_VistaWeb> createState() => _VistaWebState();
}
class _VistaWebState extends State<_VistaWeb> {
  @override
  void initState() {
    super.initState();
    _establishCollection();
  }
  void _establishCollection() {
    context.read<DynamicCrudBloc>().add(
      OnEstablecerColeccionDynamicCrud(
        coleccion: widget.coleccion,
        idFuncionBackend: widget.idFuncionBackend,
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        FiltroAdminLiquidacion(
          anim: widget.anim,
          onCambioFiltros: widget.onCambioFiltros,
          isMostrarFiltros: widget.isMostrarFiltros,
          onFiltrar: widget.onFiltrar,
        ),
        TablaAdminLiquidacion(
          coleccion: widget.coleccion,
          modoBuscador: widget.modoBuscador,
          filtros: widget.filtros,
          idsSeleccionados: widget.idsSeleccionados,
          onSeleccionaId: widget.onSeleccionaId,
          isSeleccionItem: widget.isSeleccionItem,
          onSeleccionaItem: widget.onSeleccionaItem,
        ),
      ],
    );
  }
}
class _VistaMobile extends StatefulWidget {
  const _VistaMobile({
    required this.coleccion,
    required this.wizardState,
    required this.idFuncionBackend,
    this.onCambioFiltros,
    required this.filtros,
    required this.idsSeleccionados,
    required this.onSeleccionaId,
    required this.isSeleccionItem,
    required this.onSeleccionaItem,
    required this.isMostrarFiltros,
    required this.onFiltrar,
    required this.anim,
  });
  final String coleccion;
  final String idFuncionBackend;
  final WizardState wizardState;
  final Map<String, dynamic> filtros;
  final Function(Map<String, dynamic>)? onCambioFiltros;
  final List<String> idsSeleccionados;
  final Function(String) onSeleccionaId;
  final bool isSeleccionItem;
  final Function(bool) onSeleccionaItem;
  final bool isMostrarFiltros;
  final Function(bool) onFiltrar;
  final AnimationController anim;
  @override
  State<_VistaMobile> createState() => _VistaMobileState();
}
class _VistaMobileState extends State<_VistaMobile> {
  @override
  void initState() {
    super.initState();
    _establishCollection();
  }
  void _establishCollection() {
    context.read<DynamicCrudBloc>().add(
      OnEstablecerColeccionDynamicCrud(
        coleccion: widget.coleccion,
        idFuncionBackend: widget.idFuncionBackend,
      ),
    );
  }
  List<Stack> _cargarItems(List<Map<String, dynamic>> lstData) {
    return lstData.map((partida) => _createCardFromData(partida)).toList();
  }
  Stack _createCardFromData(Map<String, dynamic> partida) {
    final data = partida[EnvironmentApiRest.data] as Map<String, dynamic>;
    final itemId = partida[EnvironmentApiRest.idServer];
    final cantidad = UtilsUi.obtenerCantidadyUnidad(
      double.tryParse(_getFieldValue(data, _Constants.cantidadKey)) ?? 0,
    );
    return Stack(
      alignment: Alignment.topRight,
      children: [
        CardListaElementos(
          color: kIsWeb ? ThemeCDM.colorBlanco : ThemeCDM.colorFondoMarron,
          titulo: _getFieldValue(data, _Constants.vendedorKey),
          ocultarFiltroFecha: true,
          contenido: _buildCardContent(
            data: data,
            isSeleccionado: widget.idsSeleccionados.contains(itemId),
            itemId: itemId,
          ),
          isPieTarjeta: true,
          onTapBotonPieTarjeta: () => _onCardTap(itemId),
        ),
        Container(
          padding: const EdgeInsets.all(10.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.only(
              topRight: Radius.circular(10.0),
              bottomLeft: Radius.circular(10.0),
            ),
            color: Theme.of(context).colorScheme.primary,
          ),
          child: TextWidget.textSmall(
            texto: '${cantidad.$1} ${cantidad.$2}',
            colorTextoDark: Colors.white,
            colorTextoLight: Colors.white,
          ),
        ),
      ],
    );
  }
  bool _hasPayments(Map<String, dynamic> dataLiquidacion) {
    if (!dataLiquidacion.containsKey(_Constants.paymentsKey)) return false;
    final pagos = dataLiquidacion[_Constants.paymentsKey] as List<dynamic>;
    return pagos.isNotEmpty;
  }
  List<Widget> _buildCardContent({
    required Map<String, dynamic> data,
    required bool isSeleccionado,
    required String itemId,
  }) {
    return [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildLabelValueRow(
            _Constants.fechaLabel,
            _getFieldValue(data, _Constants.fechaKey),
          ),
          if (widget.isSeleccionItem && !_hasPayments(data))
            InkWellWidget(
              onTap: () => widget.onSeleccionaId(itemId),
              child: Icon(
                isSeleccionado
                    ? Icons.check_box
                    : Icons.check_box_outline_blank,
                color: isSeleccionado
                    ? Theme.of(context).colorScheme.primary
                    : Colors.grey,
              ),
            ),
        ],
      ),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Flexible(
            child: _buildLabelValueRow(
              _Constants.productoLabel,
              _getFieldValue(data, _Constants.productoKey),
            ),
          ),
          TextWidget.titleSmall(
            texto: '\$ ${_getFieldValue(data, _Constants.importeTotalKey)}',
            tipoFuente: FontWeight.bold,
          ),
        ],
      ),
    ];
  }
  Widget _buildLabelValueRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              (label == _Constants.fechaLabel)
                  ? Icons.calendar_today_outlined
                  : Icons.person_outlined,
              color: Colors.grey,
            ),
            TextWidget.textMedium(
              texto: label,
              colorTextoDark: Colors.grey,
              colorTextoLight: Colors.grey,
            ),
          ],
        ),
        TextWidget.titleSmall(texto: value, tipoFuente: FontWeight.bold),
      ],
    );
  }
  void _onCardTap(String itemId) {
    context.read<DynamicCrudBloc>().add(
      OnModificarDataDynamicCrud(key: TipoId.idServer.name, value: itemId),
    );
  }
  String _getFieldValue(Map<String, dynamic> data, String key) {
    if (data.isEmpty || !data.containsKey(key)) return '';
    if (key == _Constants.fechaKey) {
      return FlutterUtilsProvider.convertFromISODate(data[key]) ?? '';
    }
    return UtilsUi.obtenerValorCampo(
      '${key}_dynamicValue',
      data,
      valorPorDefecto: data[key]?.toString() ?? '',
    );
  }
  SeleccionarItemsLista _buildBTNSeleccionar({
    required List<Map<String, dynamic>> liquidacionesSeleccionadas,
  }) => SeleccionarItemsLista(
    isSeleccionItem: widget.isSeleccionItem,
    onSeleccionar: widget.onSeleccionaItem,
    idsSeleccionados: widget.idsSeleccionados,
    onAnularLiquidacion: () => _mostrarDialogoAnulacion(
      liquidacionesSeleccionadas: liquidacionesSeleccionadas,
    ),
  );
  Future<void> _mostrarDialogoAnulacion({
    required List<Map<String, dynamic>> liquidacionesSeleccionadas,
  }) async {
    await showDialog(
      context: context,
      builder: (context) => PopUpRevertirLiquidaciones(
        idsSeleccionados: widget.idsSeleccionados,
        liquidacionesSeleccionadas: liquidacionesSeleccionadas,
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    return BlocListener<LiquidacionBloc, LiquidacionState>(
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
      child: BlocBuilder<DynamicCrudBloc, DynamicCrudState>(
        builder: (context, stateDynamicCrud) {
          return widget.wizardState.isWorking
              ? const LoadingWidget(
                  descripcion: _Constants.loadingLiquidaciones,
                )
              : Stack(
                  alignment: Alignment.center,
                  fit: StackFit.expand,
                  children: [
                    _buildMainContent(stateDynamicCrud),
                    if (stateDynamicCrud.isWorking) _buildLoadingOverlay(),
                  ],
                );
        },
      ),
    );
  }
  Widget _buildMainContent(DynamicCrudState state) {
    if (state.lstData.isEmpty) {
      return const ListaVaciaView(msj: _Constants.noLiquidacionesFound);
    }
    return ListaDeElementos(
      botonSiguiente: Container(),
      lstElementos: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Flexible(
              child: _buildBTNSeleccionar(
                liquidacionesSeleccionadas: state.lstData
                    .where(
                      (liquidacion) => widget.idsSeleccionados.contains(
                        liquidacion[EnvironmentApiRest.idServer],
                      ),
                    )
                    .toList(),
              ),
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
                color: Theme.of(context).primaryColor.withValues(alpha: 0.3),
              ),
            ),
          ],
        ),
        SizedBox(height: 20),
        FiltroAdminLiquidacion(
          anim: widget.anim,
          onCambioFiltros: widget.onCambioFiltros,
          isMostrarFiltros: widget.isMostrarFiltros,
          onFiltrar: widget.onFiltrar,
        ),
        SizedBox(height: 20),
        ..._cargarItems(state.lstData),
      ],
    );
  }
  Widget _buildLoadingOverlay() {
    return Container(
      color: Theme.of(
        context,
      ).scaffoldBackgroundColor.withValues(alpha: _Constants.loadingOpacity),
      child: const LoadingWidget(descripcion: _Constants.loadingGeneral),
    );
  }
}
