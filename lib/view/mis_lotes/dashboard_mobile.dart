import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:view_ui_flutter/models/item_model.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/mis_transacciones/mis_transacciones_bloc.dart';
import 'package:yerba_mate_app/global/environment.dart';
import 'package:yerba_mate_app/view/mis_lotes/dashboard_web.dart';
import 'package:yerba_mate_app/global/environment_mis_transacciones.dart';
import 'package:yerba_mate_app/view/mis_lotes/mis_lotes_view.dart';
import 'package:yerba_mate_app/view/mis_lotes/models/model.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/custom_button.dart';
import 'package:yerba_mate_app/widgets/custom_text_widget.dart';
class DashboardMobile extends StatefulWidget {
  const DashboardMobile({
    super.key,
    required this.resumenes,
    required this.summaryCard,
    required this.filtrosActivos,
    required this.pasoActual,
    required this.legend,
  });
  final List<GroupSummary> resumenes;
  final PanelTotales summaryCard;
  final Map<String, dynamic> filtrosActivos;
  final PasoActual pasoActual;
  final List<GroupSlice> legend;
  @override
  State<DashboardMobile> createState() => _DashboardMobileState();
}
class _DashboardMobileState extends State<DashboardMobile> {
  static const _kThreshold = 120.0;
  final _scroll = ScrollController();
  bool _showPinnedBack = false;
  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      final flag = _scroll.offset > _kThreshold;
      if (flag != _showPinnedBack) setState(() => _showPinnedBack = flag);
    });
  }
  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MisTransaccionesBloc, MisTransaccionesState>(
      builder: (context, state) {
        bool islstTransacciones =
            state.accion == MisTransaccionesBloc.blocOnObtenerMisTransacciones;
        List lstData;
        if (islstTransacciones) {
          lstData = state.lstData;
        } else {
          lstData = widget.resumenes;
        }
        return CustomScrollView(
          controller: _scroll,
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    widget.summaryCard,
                    if (widget.legend.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text('Grupos',
                          style: Theme.of(context).textTheme.labelSmall),
                      const SizedBox(height: 8),
                      ...widget.legend.map((s) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Row(
                              children: [
                                Container(
                                  width: 12,
                                  height: 12,
                                  decoration: BoxDecoration(
                                      color: s.color, shape: BoxShape.circle),
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    s.label,
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                ),
                              ],
                            ),
                          )),
                    ],
                  ],
                ),
              ),
            ),
            SliverAppBar(
              pinned: true,
              elevation: 1,
              backgroundColor: Theme.of(context).colorScheme.onPrimary,
              bottom: PreferredSize(
                preferredSize: Size.fromHeight(40),
                child: Container(
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (widget.filtrosActivos.isNotEmpty)
                        IconButton(
                          icon: const Icon(Icons.filter_alt_outlined),
                          onPressed: () {
                            showModalBottomSheet(
                                isScrollControlled: true,
                                backgroundColor: Colors.transparent,
                                context: context,
                                builder: (_) {
                                  return FiltrosMobile();
                                });
                          },
                        ),
                      Row(
                        children: [
                          Expanded(
                              child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: widget.filtrosActivos.isEmpty
                                ? SizedBox.shrink()
                                : Column(
                                    children: [
                                      FiltrosAplicados(
                                          filtros: widget.filtrosActivos),
                                    ],
                                  ),
                          )),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SliverList.builder(
              itemCount: lstData.length,
              itemBuilder: (_, i) => islstTransacciones
                  ? Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 0),
                      child: ItemLista(item: lstData[i]))
                  : Container(
                      height: 190,
                      margin: EdgeInsets.only(top: 0),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      child: GroupCard(
                        summary: lstData[i],
                        pasoActual: widget.pasoActual,
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }
}
class FiltrosMobile extends StatefulWidget {
  const FiltrosMobile({
    super.key,
  });
  @override
  State<FiltrosMobile> createState() => _FiltrosMobileState();
}
class _FiltrosMobileState extends State<FiltrosMobile> {
  ItemModel? itempTipoProducto;
  ItemModel? itempProcesoIndustrial;
  ItemModel? deposito;
  ItemModel? lote;
  GlobalKey keyTipoProceso = GlobalKey();
  @override
  void initState() {
    final state = context.read<MisTransaccionesBloc>().state;
    itempTipoProducto = EnvironmentMisTransacciones.obtenerItem(
        EnvironmentMisTransacciones.misTransaccionesClaveProducto,
        state.filtrosActivos);
    itempProcesoIndustrial = EnvironmentMisTransacciones.obtenerItem(
        EnvironmentMisTransacciones.misTransaccionesClaveProcesoIndustrial,
        state.filtrosActivos);
    deposito = EnvironmentMisTransacciones.obtenerItem(
        EnvironmentMisTransacciones.misTransaccionesClaveDeposito,
        state.filtrosActivos,
        state.lstDepositos);
    lote = EnvironmentMisTransacciones.obtenerItem(
        EnvironmentMisTransacciones.misTransaccionesClaveLote,
        state.filtrosActivos);
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: LayoutBuilder(builder: (context, constraints) {
        return BlocConsumer<MisTransaccionesBloc, MisTransaccionesState>(
          listenWhen: (_, current) => !current.isWorking,
          listener: (context, state) {
            if (state.accion ==
                MisTransaccionesBloc.blocOnFiltrarTransacciones) {
              setState(() {
                itempTipoProducto = EnvironmentMisTransacciones.obtenerItem(
                    EnvironmentMisTransacciones.misTransaccionesClaveProducto,
                    state.filtrosActivos);
                itempProcesoIndustrial =
                    EnvironmentMisTransacciones.obtenerItem(
                        EnvironmentMisTransacciones
                            .misTransaccionesClaveProcesoIndustrial,
                        state.filtrosActivos);
                if (itempProcesoIndustrial?.idItem.isEmpty ?? true) {
                  keyTipoProceso = GlobalKey();
                }
                deposito = EnvironmentMisTransacciones.obtenerItem(
                    EnvironmentMisTransacciones.misTransaccionesClaveDeposito,
                    state.filtrosActivos,
                    state.lstDepositos);
                lote = EnvironmentMisTransacciones.obtenerItem(
                    EnvironmentMisTransacciones.misTransaccionesClaveLote,
                    state.filtrosActivos);
              });
            }
          },
          builder: (context, state) {
            return Material(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
              child: SingleChildScrollView(
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 15),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CustomTextWidget(
                        'Filtros',
                        baseFontSize: 20,
                        bold: true,
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: constraints.maxWidth,
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Combo(
                                'Tipo de Producto',
                                value: itempTipoProducto,
                                onChanged: (p0) {
                                  context.read<MisTransaccionesBloc>().add(
                                        OnFiltrarTransacciones(
                                          pasoActual: p0.idItem.isEmpty
                                              ? PasoActual.general
                                              : PasoActual.productoProceso,
                                          clave: EnvironmentMisTransacciones
                                              .misTransaccionesClaveProducto,
                                          valor: p0.idItem,
                                        ),
                                      );
                                },
                                lstOpciones: [
                                  ...TipoProducto.values.map(
                                    (e) => ItemModel(
                                      idItem: e.valor,
                                      descripcionItem: e.descripcion,
                                    ),
                                  )
                                ],
                              ),
                              const SizedBox(height: 12),
                              Combo(
                                key: keyTipoProceso,
                                'Proceso Industrial',
                                value: itempProcesoIndustrial,
                                onChanged: (p0) {
                                  setState(() {
                                    itempProcesoIndustrial = p0;
                                  });
                                  if (p0.idItem.isEmpty) {
                                    return;
                                  }
                                  context.read<MisTransaccionesBloc>().add(
                                        OnFiltrarTransacciones(
                                          pasoActual:
                                              PasoActual.productoProceso,
                                          clave: EnvironmentMisTransacciones
                                              .misTransaccionesClaveProcesoIndustrial,
                                          valor: p0.idItem,
                                        ),
                                      );
                                },
                                lstOpciones: [
                                  ...ProcesosIndustriales
                                          .procesosIndustrialesPorTipoProducto(
                                              itempTipoProducto?.idItem ?? '')
                                      .map(
                                    (e) => ItemModel(
                                      idItem: e.clave,
                                      descripcionItem: e.descripcion,
                                    ),
                                  )
                                ],
                              ),
                              if (itempProcesoIndustrial?.idItem.isNotEmpty ??
                                  false) ...{
                                const SizedBox(height: 12),
                                Combo(
                                  'Deposito/Lote',
                                  value: deposito,
                                  onChanged: (p0) {
                                    setState(() {
                                      deposito = p0;
                                    });
                                    if (p0.idItem.isEmpty) {
                                      return;
                                    }
                                    context.read<MisTransaccionesBloc>().add(
                                          OnFiltrarTransacciones(
                                              pasoActual: PasoActual.deposito,
                                              clave: EnvironmentMisTransacciones
                                                  .misTransaccionesClaveDeposito,
                                              valor: p0.idItem,
                                              temporalidadSeleccionada: state
                                                  .temporalidadSeleccionada),
                                        );
                                  },
                                  lstOpciones: [
                                    ...state.lstDepositos.entries.map(
                                      (e) => ItemModel(
                                        idItem: e.key,
                                        descripcionItem: e.value,
                                      ),
                                    )
                                  ],
                                )
                              },
                              if ((deposito?.idItem.isNotEmpty ?? false) ||
                                  (itempProcesoIndustrial?.idItem.isNotEmpty ??
                                      false)) ...{TemporalidadWidget()},
                              const SizedBox(height: 24),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 40),
                      CustomButton(
                        anchoBoton: constraints.maxWidth * .8,
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        textoBoton: 'Cerrar',
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }
}
