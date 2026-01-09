import 'package:auth_api_rest_mobile/bloc/auth/auth_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:flutter_utils_providers/flutter_utils_providers.dart';
import 'package:view_ui_flutter/models/item_model.dart';
import 'package:view_ui_flutter/widgets/widgets.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/mis_transacciones/mis_transacciones_bloc.dart';
import 'package:yerba_mate_app/global/environment.dart';
import 'package:yerba_mate_app/global/environment_mis_transacciones.dart';
import 'package:yerba_mate_app/view/mis_lotes/mis_lotes_view.dart';
import 'package:yerba_mate_app/view/mis_lotes/models/model.dart';
import 'package:yerba_mate_app/view/mis_lotes/paginado_widget.dart';
import 'package:yerba_mate_app/view/mis_lotes/temporalidad_widget.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/custom_button.dart';
import 'package:yerba_mate_app/widgets/contenedor_lote/contenedor_lote_widget.dart';
class DashboardWeb extends StatefulWidget {
  const DashboardWeb({
    super.key,
    required this.resumenes,
    required this.summaryCard,
    required this.filtrosActivos,
    required this.legend,
    required this.pasoActual,
  });
  final List<GroupSummary> resumenes;
  final PanelTotales summaryCard;
  final Map<String, dynamic> filtrosActivos;
  final List<GroupSlice> legend;
  final PasoActual pasoActual;
  static const _spacing = 16.0;
  static const _minCard = 200.0;
  @override
  State<DashboardWeb> createState() => _DashboardWebState();
}
class _DashboardWebState extends State<DashboardWeb> {
  ItemModel? itempTipoProducto;
  ItemModel? itempProcesoIndustrial;
  ItemModel? deposito;
  ItemModel? lote;
  @override
  Widget build(BuildContext context) {
    return BlocConsumer<MisTransaccionesBloc, MisTransaccionesState>(
      listenWhen: (_, current) => !current.isWorking,
      listener: (context, state) {
        if (state.accion == MisTransaccionesBloc.blocOnFiltrarTransacciones) {
          setState(() {
            itempTipoProducto = EnvironmentMisTransacciones.obtenerItem(
                EnvironmentMisTransacciones.misTransaccionesClaveProducto,
                state.filtrosActivos);
            itempProcesoIndustrial = EnvironmentMisTransacciones.obtenerItem(
                EnvironmentMisTransacciones
                    .misTransaccionesClaveProcesoIndustrial,
                state.filtrosActivos);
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
        return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
          builder: (context, stateUi) {
            double width = 350;
            if (stateUi.screenType == ScreenType.medium) {
              width = 270;
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: width,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Combo(
                          key: GlobalKey(),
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
                          key: GlobalKey(),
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
                                    pasoActual: PasoActual.productoProceso,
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
                                        temporalidadSeleccionada:
                                            state.temporalidadSeleccionada),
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
                        widget.summaryCard,
                        const SizedBox(height: 20),
                        FiltrosAplicados(filtros: widget.filtrosActivos),
                        const SizedBox(height: 28),
                        if (widget.legend.isNotEmpty) ...[
                          Text('Grupos',
                              style: Theme.of(context).textTheme.labelSmall),
                          const SizedBox(height: 8),
                          ...widget.legend.map((s) => Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 2),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 12,
                                      height: 12,
                                      decoration: BoxDecoration(
                                          color: s.color,
                                          shape: BoxShape.circle),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(s.label,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall),
                                  ],
                                ),
                              )),
                        ],
                      ],
                    ),
                  ),
                ),
                const VerticalDivider(width: 1),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final maxW = constraints.maxWidth;
                        int perRow = ((maxW + DashboardWeb._spacing) /
                                (DashboardWeb._minCard + DashboardWeb._spacing))
                            .floor();
                        perRow = perRow.clamp(
                            1,
                            state.accion ==
                                    MisTransaccionesBloc
                                        .blocOnObtenerMisTransacciones
                                ? 2
                                : 5);
                        perRow = perRow > widget.resumenes.length
                            ? widget.resumenes.length
                            : perRow;
                        final cardW =
                            (maxW - DashboardWeb._spacing * (perRow - 1)) /
                                perRow;
                        return Column(
                          children: [
                            Expanded(
                              child: SingleChildScrollView(
                                child: Wrap(
                                  spacing: DashboardWeb._spacing,
                                  runSpacing: DashboardWeb._spacing,
                                  children: [
                                    if (state.accion ==
                                        MisTransaccionesBloc
                                            .blocOnObtenerMisTransacciones)
                                      ...state.lstData.map((e) => SizedBox(
                                          width: cardW,
                                          child: ItemLista(item: e)))
                                    else
                                      ...widget.resumenes.map((s) => SizedBox(
                                            width: cardW,
                                            height: 190,
                                            child: GroupCard(
                                                summary: s,
                                                pasoActual: widget.pasoActual),
                                          ))
                                  ],
                                ),
                              ),
                            ),
                            if (state.paginado.skip > 0)
                              Visibility(
                                visible: state.totalRegistros >
                                    EnvironmentMisTransacciones.paginado,
                                child: PaginationWidget(
                                  currentPage: state.paginado.skip,
                                  totalItems: state.totalRegistros,
                                  itemsPerPage:
                                      EnvironmentMisTransacciones.paginado,
                                  onPageChanged: (pagina) {
                                    context.read<MisTransaccionesBloc>().add(
                                          OnCambiaPagina(pagina: pagina),
                                        );
                                  },
                                ),
                              )
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
class ItemLista extends StatelessWidget {
  const ItemLista({
    super.key,
    required this.item,
  });
  final Map<String, dynamic> item;
  @override
  Widget build(BuildContext context) {
    return ContenedorLoteWidget(
      isMostrarQr: true,
      idAuth: context.read<AuthBloc>().state.idColeccionAuth,
      isMobile: true,
      permiteFraccionar: false,
      data: item,
      listaIdCantidadParaTransferenciaAdministradador: [],
      edicionActivada: false,
      visualizarPlantaIndustrial: true,
      onElimina: (p0) {}, onTap: (data) {},
      onAnulaLoteInServer: (id) {
        context.read<MisTransaccionesBloc>().add(
              OnEliminarTransaccion(
                id: id,
              ),
            );
      },
    );
  }
}
class TemporalidadWidget extends StatefulWidget {
  const TemporalidadWidget({super.key});
  @override
  State<TemporalidadWidget> createState() => _TemporalidadWidgetState();
}
class _TemporalidadWidgetState extends State<TemporalidadWidget> {
  final fDesdeController = TextEditingController();
  final fHastaController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return BlocConsumer<MisTransaccionesBloc, MisTransaccionesState>(
      listenWhen: (_, current) => !current.isWorking,
      listener: (context, state) {
        if (state.error.isEmpty) {
          String fdesde = state.filtrosActivos[EnvironmentMisTransacciones
                  .misTransaccionesClaveFechaDesde] ??
              '';
          String fhasta = state.filtrosActivos[EnvironmentMisTransacciones
                  .misTransaccionesClaveFechaHasta] ??
              '';
          setState(() {
            if (fdesde.isEmpty) {
              fDesdeController.text = '';
            } else {
              fDesdeController.text =
                  FlutterUtilsProvider.convertFromISODate(fdesde) ?? '';
            }
            if (fhasta.isEmpty) {
              fHastaController.text = '';
            } else {
              fHastaController.text =
                  FlutterUtilsProvider.convertFromISODate(fhasta) ?? '';
            }
          });
        }
      },
      builder: (context, state) {
        return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
          builder: (context, stateUi) {
            return LayoutBuilder(builder: (context, constraints) {
              double width = (constraints.maxWidth * .5) - 2.5;
              if (stateUi.screenType != ScreenType.expanded) {
                width = constraints.maxWidth;
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  const SizedBox(height: 12),
                  Text('Temporalidad',
                      style: Theme.of(context).textTheme.labelSmall),
                  Wrap(
                    children: [
                      Container(
                        padding: EdgeInsets.only(top: 10),
                        width: width,
                        child: TemporalDatePicker(
                          fechaRaw: fDesdeController.text,
                          extremo: Extremo.inicio,
                          temporalidad: state.temporalidadSeleccionada,
                          label: 'Desde',
                          firstDateUtc: DateTime(2024),
                          lastDateUtc:
                              DateTime.now().add(const Duration(days: 1)),
                          onFechaSeleccionada: (value) {
                            setState(() {
                              fDesdeController.text = value;
                            });
                          },
                        ),
                      ),
                      SizedBox(width: 5),
                      Container(
                        padding: EdgeInsets.only(top: 10),
                        width: width,
                        child: TemporalDatePicker(
                          extremo: Extremo.fin,
                          fechaRaw: fHastaController.text,
                          temporalidad: state.temporalidadSeleccionada,
                          label: 'Hasta',
                          firstDateUtc: DateTime(2024),
                          lastDateUtc:
                              DateTime.now().add(const Duration(days: 7)),
                          onFechaSeleccionada: (value) {
                            setState(() {
                              fHastaController.text = value;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  CustomButton(
                      maxHeight: 35,
                      textoBoton: 'Filtrar',
                      onPressed: () {
                        context.read<MisTransaccionesBloc>().add(
                            OnFiltrarPorFecha(
                                fdesde: fDesdeController.text,
                                fhasta: fHastaController.text));
                      }),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: Temporalidad.values
                        .map((f) => InkWellWidget(
                              onTap: () {
                                String idDeposito =
                                    FlutterUtilsProvider.determinaValorCampo([
                                          EnvironmentMisTransacciones
                                              .misTransaccionesClaveDeposito
                                        ], state.filtrosActivos) ??
                                        '';
                                if (idDeposito.isNotEmpty) {
                                  context.read<MisTransaccionesBloc>().add(
                                        OnFiltrarTransacciones(
                                            pasoActual: state.pasoActual,
                                            clave: EnvironmentMisTransacciones
                                                .misTransaccionesClaveDeposito,
                                            valor: idDeposito,
                                            temporalidadSeleccionada: f),
                                      );
                                } else {
                                  String prosesoIndustrial =
                                      FlutterUtilsProvider.determinaValorCampo([
                                            EnvironmentMisTransacciones
                                                .misTransaccionesClaveProcesoIndustrial
                                          ], state.filtrosActivos) ??
                                          '';
                                  context.read<MisTransaccionesBloc>().add(
                                        OnFiltrarTransacciones(
                                            pasoActual: state.pasoActual,
                                            clave: EnvironmentMisTransacciones
                                                .misTransaccionesClaveLote,
                                            valor: prosesoIndustrial,
                                            temporalidadSeleccionada: f),
                                      );
                                }
                              },
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: _decoracion(context,
                                    state.temporalidadSeleccionada == f),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (state.temporalidadSeleccionada ==
                                        f) ...{
                                      const Icon(Icons.check, size: 16),
                                      SizedBox(width: 3)
                                    },
                                    Text(f.valor,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                                color:
                                                    state.temporalidadSeleccionada ==
                                                            f
                                                        ? Theme.of(context)
                                                            .colorScheme
                                                            .primary
                                                        : null)),
                                  ],
                                ),
                              ),
                            ))
                        .toList(),
                  ),
                ],
              );
            });
          },
        );
      },
    );
  }
  BoxDecoration _decoracion(BuildContext context, bool seleccionado) {
    return BoxDecoration(
      color: seleccionado
          ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.1)
          : Colors.transparent,
      border: Border.all(
        color: Theme.of(context).colorScheme.primary,
        width: 0.7,
      ),
      borderRadius: BorderRadius.circular(8),
    );
  }
}
class Combo extends StatelessWidget {
  const Combo(this.label,
      {super.key,
      required this.value,
      required this.lstOpciones,
      required this.onChanged});
  final String label;
  final ItemModel? value;
  final List<ItemModel> lstOpciones;
  final Function(ItemModel) onChanged;
  @override
  Widget build(BuildContext context) => TextfieldWidget.busqueda(
      valorDefecto: value,
      labelTitulo: label,
      onChanged: onChanged,
      lstOpciones: [...lstOpciones]);
}
