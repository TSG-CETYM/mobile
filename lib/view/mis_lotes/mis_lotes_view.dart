import 'package:flutter/material.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:view_ui_flutter/widgets/widgets.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/mis_transacciones/mis_transacciones_bloc.dart';
import 'package:yerba_mate_app/global/environment.dart';
import 'package:yerba_mate_app/utils/utils_ui.dart';
import 'package:yerba_mate_app/view/mis_lotes/dashboard_mobile.dart';
import 'package:yerba_mate_app/view/mis_lotes/dashboard_web.dart';
import 'package:yerba_mate_app/global/environment_mis_transacciones.dart';
import 'package:yerba_mate_app/view/mis_lotes/models/model.dart';
import 'package:yerba_mate_app/widgets/custom_text_widget.dart';
class DashboardLote extends StatelessWidget {
  const DashboardLote({
    super.key,
    required this.data,
    required this.pasoActual,
  });
  final List<Map<String, dynamic>> data;
  final PasoActual pasoActual;
  @override
  Widget build(BuildContext context) {
    final resumenes = List<GroupSummary>.generate(data.length, (i) {
      final m = data[i];
      final List<GroupSlice> slices = [...m['slices'] ?? []];
      return GroupSummary(
        clave: m['clave'] ?? '',
        valor: m['valor'] ?? '',
        tituloGrupo: m['descripcion'] ?? 'Sin depósito',
        totalKg: double.tryParse('${m['totalCantidad'] ?? '0.0'}') ?? 0.0,
        totalTransacciones:
            int.tryParse('${m['totalTransacciones'] ?? '0.0'}') ?? 0,
        slices: slices,
      );
    });
    final pesoTotal = resumenes.fold<double>(0, (t, s) => t + s.totalKg);
    final transTotal =
        resumenes.fold<int>(0, (t, s) => t + s.totalTransacciones);
    return BlocBuilder<MisTransaccionesBloc, MisTransaccionesState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: Theme.of(context).colorScheme.onPrimary,
          body: DashboardView(
            resumenes: resumenes,
            summaryCard: PanelTotales(
              transTotal: transTotal,
              pesoTotal: pesoTotal,
              showPeso: state.pasoActual != PasoActual.general,
            ),
            filtrosActivos: state.filtrosActivos,
            pasoActual: pasoActual,
            legend: state.legend,
          ),
        );
      },
    );
  }
}
class DashboardView extends StatelessWidget {
  const DashboardView({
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
  final List<GroupSlice> legend;
  final PasoActual pasoActual;
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
      builder: (context, state) {
        return LayoutBuilder(
          builder: (ctx, constraints) {
            final isMobile = state.screenType == ScreenType.compact;
            return isMobile
                ? DashboardMobile(
                    resumenes: resumenes,
                    summaryCard: summaryCard,
                    filtrosActivos: filtrosActivos,
                    pasoActual: pasoActual,
                    legend: legend,
                  )
                : DashboardWeb(
                    resumenes: resumenes,
                    summaryCard: summaryCard,
                    filtrosActivos: filtrosActivos,
                    legend: legend,
                    pasoActual: pasoActual,
                  );
          },
        );
      },
    );
  }
}
class PanelTotales extends StatelessWidget {
  const PanelTotales({
    super.key,
    required this.transTotal,
    required this.pesoTotal,
    this.showPeso = true,
  });
  final int transTotal;
  final double pesoTotal;
  final bool showPeso;
  @override
  Widget build(BuildContext context) {
    final children = <Widget>[
      if (showPeso) TotalBox(label: 'Peso total', value: _kg(pesoTotal)),
      TotalBox(label: 'Transacciones', value: transTotal.toString()),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(height: 5),
        for (int i = 0; i < children.length; i++) ...[
          children[i],
          if (i < children.length - 1) const SizedBox(height: 16),
        ],
      ],
    );
  }
  String _kg(double v) {
    final cantidadUnidad = UtilsUi.obtenerCantidadyUnidad(v, 2);
    return '${cantidadUnidad.$1} ${cantidadUnidad.$2}';
  }
}
class TotalBox extends StatelessWidget {
  const TotalBox({super.key, required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return LayoutBuilder(builder: (context, constraints) {
      return Container(
        width: constraints.maxWidth,
        height: 100,
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 2,
              spreadRadius: 2 * 0.2,
              offset: Offset(0, 2 / 2),
            ),
          ],
          borderRadius: BorderRadius.circular(8),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 5, 10, 5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Align(
                  alignment: Alignment.centerLeft,
                  child: TextWidget.textLarge(
                    texto: label,
                  )),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.fill,
                  child: Text(value,
                      style: t.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      )),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
class FiltrosAplicados extends StatelessWidget {
  const FiltrosAplicados({super.key, required this.filtros});
  final Map<String, dynamic> filtros;
  @override
  Widget build(BuildContext context) =>
      BlocBuilder<MisTransaccionesBloc, MisTransaccionesState>(
        builder: (context, state) {
          return Wrap(
            spacing: 6,
            runSpacing: 6,
            children: filtros.entries
                .where((e) => '${e.value}'.isNotEmpty)
                .map((f) => InkWellWidget(
                      onTap: () {
                        if (f.key ==
                            EnvironmentMisTransacciones
                                .misTransaccionesClaveProducto) {
                          context.read<MisTransaccionesBloc>().add(
                                OnFiltrarTransacciones(
                                    pasoActual: PasoActual.general,
                                    clave: '',
                                    valor: ''),
                              );
                        } else if (f.key ==
                                EnvironmentMisTransacciones
                                    .misTransaccionesClaveDeposito ||
                            f.key ==
                                EnvironmentMisTransacciones
                                    .misTransaccionesClaveProcesoIndustrial) {
                          String procesoIndustrial = filtros[
                                  EnvironmentMisTransacciones
                                      .misTransaccionesClaveProcesoIndustrial] ??
                              '';
                          context.read<MisTransaccionesBloc>().add(
                                OnFiltrarTransacciones(
                                  pasoActual: PasoActual.productoProceso,
                                  clave: EnvironmentMisTransacciones
                                      .misTransaccionesClaveProcesoIndustrial,
                                  valor: procesoIndustrial,
                                ),
                              );
                        }
                      },
                      child: Container(
                        padding:
                            EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Theme.of(context)
                              .colorScheme
                              .primary
                              .withValues(alpha: 0.1),
                          border: Border.all(
                            color: Theme.of(context).colorScheme.primary,
                            width: 0.7,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.check, size: 16),
                            SizedBox(width: 3),
                            Text(
                                EnvironmentMisTransacciones.descripcionFiltro(
                                    f.key,
                                    filtros,
                                    state.lstDepositos,
                                    state.temporalidadSeleccionada),
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .primary)),
                          ],
                        ),
                      ),
                    ))
                .toList(),
          );
        },
      );
}
class GroupCard extends StatefulWidget {
  const GroupCard({super.key, required this.summary, required this.pasoActual});
  final GroupSummary summary;
  final PasoActual pasoActual;
  @override
  State<GroupCard> createState() => _GroupCardState();
}
class _GroupCardState extends State<GroupCard> {
  bool isHovering = false;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        return BlocBuilder<MisTransaccionesBloc, MisTransaccionesState>(
          builder: (context, state) {
            return InkWellWidget(
              onTap: () {
                final filtroProcesoIndustrial = state.filtrosActivos[
                        EnvironmentMisTransacciones
                            .misTransaccionesClaveProcesoIndustrial] ??
                    '';
                final filtroDeposito = state.filtrosActivos[
                        EnvironmentMisTransacciones
                            .misTransaccionesClaveDeposito] ??
                    '';
                if (filtroProcesoIndustrial.isEmpty) {
                  context.read<MisTransaccionesBloc>().add(
                        OnFiltrarTransacciones(
                          pasoActual: PasoActual.productoProceso,
                          clave: widget.summary.clave,
                          valor: widget.summary.valor,
                          temporalidadSeleccionada:
                              state.temporalidadSeleccionada,
                        ),
                      );
                } else if (filtroDeposito.isEmpty &&
                    widget.summary.valor.isNotEmpty) {
                  context.read<MisTransaccionesBloc>().add(
                        OnFiltrarTransacciones(
                          pasoActual: PasoActual.deposito,
                          clave: widget.summary.clave,
                          valor: widget.summary.valor,
                          temporalidadSeleccionada:
                              state.temporalidadSeleccionada,
                        ),
                      );
                } else {
                  context.read<MisTransaccionesBloc>().add(
                        OnObtenerMisTransacciones(
                            criterio: CriterioPeticion.equals,
                            avanPage: AvanPage.initial,
                            params: {
                              ...MisTransaccionesFunc.filtrosToCriterio(
                                state.filtrosActivos,
                              )
                            }),
                      );
                }
              },
              child: Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black
                          .withValues(alpha: 0.2),
                      blurRadius: 2,
                      spreadRadius: 2 * 0.2,
                      offset: Offset(0, 2 / 2),
                    ),
                  ],
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.only(
                    top: 12, right: 12, left: 12, bottom: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                              child: CustomTextWidget(
                            widget.summary.tituloGrupo,
                            minFontSize: 18,
                            maxFontSize: 18,
                            maxLines: 4,
                            bold: true,
                            color: Colors.black,
                          )
                              ),
                          const SizedBox(width: 8),
                          SizedBox(
                            width: 72,
                            height: 72,
                            child: MouseRegion(
                              onEnter: (_) => setState(() => isHovering = true),
                              onExit: (_) => setState(() => isHovering = false),
                              child: SfCircularChart(
                                margin: EdgeInsets.zero,
                                tooltipBehavior: TooltipBehavior(
                                  enable: isHovering,
                                  activationMode: ActivationMode.singleTap,
                                  builder: (data, point, series, pointIndex,
                                      seriesIndex) {
                                    return Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 4, vertical: 4),
                                      child: Text(
                                        point.x,
                                        maxLines: 4,
                                        style: t.bodySmall
                                            ?.copyWith(color: Colors.white),
                                      ),
                                    );
                                  },
                                ),
                                series: [
                                  DoughnutSeries<GroupSlice, String>(
                                    animationDuration: 100,
                                    dataSource: widget.summary.slices,
                                    xValueMapper: (s, _) => s.label,
                                    yValueMapper: (s, _) => s.value,
                                    pointColorMapper: (s, _) => s.color,
                                    innerRadius: '60%',
                                    radius: '100%',
                                    strokeWidth: 0,
                                    dataLabelSettings: const DataLabelSettings(
                                        isVisible: false),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Opacity(
                          opacity: (widget.summary.totalKg <= 0) ? 0 : 1,
                          child: Container(
                            decoration: _decoration(context),
                            padding: const EdgeInsets.symmetric(
                                vertical: 2, horizontal: 4),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.scale,
                                    size: 16,
                                    color:
                                        Theme.of(context).colorScheme.primary),
                                const SizedBox(width: 4),
                                Text(
                                  _kg(widget.summary.totalKg),
                                  style: t.bodyMedium?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .primary),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Spacer(),
                        Container(
                          decoration: _decoration(context),
                          padding: const EdgeInsets.symmetric(
                              vertical: 2, horizontal: 4),
                          child: Row(
                            children: [
                              Icon(Icons.receipt_long,
                                  size: 16,
                                  color: Theme.of(context).colorScheme.primary),
                              const SizedBox(width: 4),
                              Text(
                                widget.summary.totalTransacciones.toString(),
                                style: t.bodyMedium?.copyWith(
                                    color:
                                        Theme.of(context).colorScheme.primary),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
  BoxDecoration _decoration(BuildContext context) => BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.02),
        border: Border.all(
          color: Theme.of(context).colorScheme.primary,
          width: 0.3,
        ),
        borderRadius: BorderRadius.circular(8),
      );
  String _kg(double v) {
    final cantidadUnidad = UtilsUi.obtenerCantidadyUnidad(v, 2);
    return '${cantidadUnidad.$1} ${cantidadUnidad.$2}';
  }
}
