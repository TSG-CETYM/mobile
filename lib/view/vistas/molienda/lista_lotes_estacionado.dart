import 'package:auth_api_rest_mobile/bloc/auth/auth_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:flutter_data_cloud_provider/flutter_data_cloud_provider.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:intl/intl.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:view_ui_flutter/widgets/widgets.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/molienda/molienda_bloc.dart';
import 'package:yerba_mate_app/global/environment.dart';
import 'package:yerba_mate_app/router/go_router.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/custom_button.dart';
import 'package:yerba_mate_app/widgets/back_drop_filter.dart';
import 'package:yerba_mate_app/widgets/buttons/cargar_mas_info_btn.dart';
import 'package:yerba_mate_app/widgets/contenedor_lote/contenedor_lote_widget.dart';
import 'package:yerba_mate_app/widgets/filtros_widget.dart';
import 'package:yerba_mate_app/widgets/lista_vacia_view.dart';
import 'package:yerba_mate_app/widgets/listas_elementos/lista_de_elementos_mobile.dart';
import 'package:yerba_mate_app/widgets/listas_elementos/new_filtro_fecha_widget.dart';
import 'package:yerba_mate_app/widgets/snack_bar_widget.dart';

class ListaLotesEstacionado extends StatefulWidget {
  const ListaLotesEstacionado({super.key});
  @override
  State<ListaLotesEstacionado> createState() => _ListaLotesEstacionadoState();
}

class _ListaLotesEstacionadoState extends State<ListaLotesEstacionado> {
  final List<Map<String, dynamic>> _lstIds = [];
  int _estadoSeleccion = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late final String _idAuth;
  bool _isInitialized = false;
  bool _endDrawerOpen = false;
  @override
  void initState() {
    super.initState();
    _inicializar();
  }

  void _inicializar() async {
    try {
      final authBloc = context.read<AuthBloc>();
      _idAuth = authBloc.state.idColeccionAuth;
      _isInitialized = true;
    } catch (e, stackTrace) {
      await Sentry.captureException(e, stackTrace: stackTrace);
      CloudDb.logDebug('Error al inicializar: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return BlocConsumer<MoliendaBloc, MoliendaState>(
      listenWhen: (previous, current) => !current.isWorking,
      listener: (context, state) {
        if (!state.isWorking &&
            state.error.isEmpty &&
            state.accion == MoliendaBloc.blocOnGuardarMolienda) {
          _lstIds.clear();
        }
      },
      builder: (context, stateMolienda) {
        return Scaffold(
          key: _scaffoldKey,
          drawerScrimColor: Colors.transparent,
          onEndDrawerChanged: (isOpen) =>
              setState(() => _endDrawerOpen = isOpen),
          endDrawer: Drawer(
            elevation: 4,
            backgroundColor: Theme.of(context).colorScheme.onPrimary,
            child: FiltrosReutilizableWidget(
              proceso: ProcesoIndustrial.molienda,
              plantaProcesoAnterior: Environment
                  .transaccionKeyEstacionamientoFinIdPlantaEstacionado,
              depositoProcesoAnterior:
                  Environment.transaccionKeyEstacionamientoFinIdDeposito,
              widgetAdicional: _filtrosRangeWidget(stateMolienda),
            ),
          ),
          body: BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
            builder: (context, stateInfoUiApp) {
              return Stack(
                children: [
                  _buildMainContent(context, stateInfoUiApp, stateMolienda),
                  if (_endDrawerOpen) const BoxDecorationBackDropFilter(),
                ],
              );
            },
          ),
        );
      },
    );
  }

  Builder _filtrosRangeWidget(MoliendaState state) {
    return Builder(
      builder: (context) {
        final DateFormat dateFormat = DateFormat('dd/MM/yyyy');
        DateTime? initialStart;
        DateTime? initialEnd;
        final fDesde = state.fDesde;
        final fHasta = state.fHasta;
        if (fDesde.isNotEmpty) {
          try {
            initialStart = dateFormat.parse(fDesde);
          } catch (e) {
            // Ignore parsing error
          }
        }
        if (fHasta.isNotEmpty) {
          try {
            initialEnd = dateFormat.parse(fHasta);
          } catch (e) {
            // Ignore parsing error
          }
        }
        return AbsorbPointer(
          absorbing: false,
          child: Opacity(
            opacity: state.isWorking ? 0.5 : 1.0,
            child: NewDateRangeFilter(
              isWorking: state.isWorking,
              config: DateRangeFilterConfig(
                labelDesde: 'Desde',
                labelHasta: 'Hasta',
                initialStartDate: initialStart,
                initialEndDate: initialEnd,
                firstDate: DateTime(2000),
                lastDate: DateTime(2100),
                restrictWeekends: false,
                showQuickRanges: true,
                mostrarWidgetColumn: true,
                primaryColor: Theme.of(context).colorScheme.primary,
              ),
              onDateRangeChanged: (DateRangeModel? range) {
                if (range != null) {
                  final fechaDesde = dateFormat.format(range.startDate);
                  final fechaHasta = dateFormat.format(range.endDate);
                  context.read<MoliendaBloc>().add(
                    OnFiltrarPorFecha(fdesde: fechaDesde, fhasta: fechaHasta),
                  );
                }
              },
              onClear: () {
                context.read<MoliendaBloc>().add(
                  OnFiltrarPorFecha(fdesde: '', fhasta: ''),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildMainContent(
    BuildContext context,
    InfoUiAppState stateInfoUiApp,
    MoliendaState stateMolienda,
  ) {
    final bool isEmpty = stateMolienda.lstData.isEmpty;
    final bool isCompactView = stateInfoUiApp.screenType == ScreenType.compact;
    if (stateMolienda.isWorking) {
      return const Center(
        child: LoadingWidget(
          descripcion: 'Cargando lotes disponibles para molienda...',
        ),
      );
    }
    return ListaDeElementos(
      botonAtras: isCompactView
          ? null
          : TextButton(
              onPressed: () => context.customPop(Gorouter.inicio),
              child: const Text('Anterior', style: TextStyle(fontSize: 18)),
            ),
      botonSiguiente: CustomButton(
        anchoBoton: isCompactView ? null : 250,
        textoBoton: 'Siguiente',
        onPressed: () {
          if (_lstIds.isEmpty) {
            NotificacionWidgetSnack.show(
              context,
              mensaje: 'Debe seleccionar al menos un lote para continuar',
              titulo: 'Error',
            );
            return;
          }
          context.read<MoliendaBloc>().add(
            OnEstableceIdsOrigenNuevaTransaccionMolienda(
              listaIdCantidadParaMolinenda: List<Map<String, dynamic>>.from(
                _lstIds,
              ),
            ),
          );
        },
      ),
      lstElementos: [_buildCardListaElementos(context, stateMolienda, isEmpty)],
    );
  }

  CardListaElementos _buildCardListaElementos(
    BuildContext context,
    MoliendaState stateMolienda,
    bool isEmpty,
  ) {
    return CardListaElementos(
      color: Theme.of(context).colorScheme.onPrimary,
      titulo: 'Lotes YME para Molienda',
      fDesde: stateMolienda.fDesde,
      fHasta: stateMolienda.fHasta,
      isWorking: stateMolienda.isWorking,
      ocultarFiltroFecha: true,
      btnSubtitulo: _construirBotonesEncabezado(stateMolienda, context),
      contenido: [
        isEmpty
            ? const Center(child: ListaVaciaView())
            : _buildListaContenido(stateMolienda),
      ],
    );
  }

  Row _construirBotonesEncabezado(
    MoliendaState stateMolienda,
    BuildContext context,
  ) {
    final int cantidadFiltros = stateMolienda.paginado.params.keys
        .where(
          (key) =>
              key ==
                  Environment
                      .transaccionKeyEstacionamientoFinIdPlantaEstacionado ||
              key == Environment.transaccionKeyEstacionamientoFinIdDeposito,
        )
        .length;
    final bool hayFiltrosActivos = cantidadFiltros > 0;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextButton(
          onPressed: () => _toggleSeleccion(stateMolienda),
          child: Text(
            Environment.literalSeleccion[_estadoSeleccion],
            style: TextStyle(fontSize: 18),
          ),
        ),
        const SizedBox(width: 5),
        FilterButton(
          onTap: () => _scaffoldKey.currentState?.openEndDrawer(),
          hasActiveFilters: hayFiltrosActivos,
        ),
      ],
    );
  }

  Widget _buildListaContenido(MoliendaState stateMolienda) {
    return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
      builder: (context, stateUi) {
        if (stateUi.screenType == ScreenType.compact) {
          return _buildMobileList(stateMolienda);
        }
        return _buildDesktopGrid(stateMolienda, stateUi);
      },
    );
  }

  Widget _buildMobileList(MoliendaState stateMolienda) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Center(
          child: Column(
            children: [
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: stateMolienda.lstData.length,
                itemBuilder: (context, index) {
                  final item = stateMolienda.lstData[index];
                  final idServer = item[EnvironmentApiRest.idServer] ?? '';
                  return ContenedorLoteWidget(
                    key: ValueKey(idServer),
                    idAuth: _idAuth,
                    isMobile: true,
                    maxHeight: 250,
                    edicionActivada: (_estadoSeleccion > 0),
                    data: item,
                    listaIdCantidadParaTransferenciaAdministradador: _lstIds,
                    visualizarPlantaIndustrial: true,
                    onTap: _actualizaData,
                    onElimina: _eliminarItem,
                    onAnulaLoteInServer: null,
                  );
                },
                separatorBuilder: (_, _) => const SizedBox(height: 10),
              ),
              if (stateMolienda.paginado.subTotal <
                  stateMolienda.paginado.totalItems)
                ButtonCargarMasInfo(
                  cargarMasDatos: () =>
                      _cargarMasElementos(context, stateMolienda),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDesktopGrid(
    MoliendaState stateMolienda,
    InfoUiAppState stateUi,
  ) {
    return LayoutBuilder(
      builder: (context, constrains) {
        return Wrap(
          spacing: Environment.spacing,
          runSpacing: Environment.runSpacing,
          children: [
            ...stateMolienda.lstData.map((e) {
              final idServer = e[EnvironmentApiRest.idServer] ?? '';
              return SizedBox(
                width: Environment.itemsPorFila(constrains, stateUi),
                child: ContenedorLoteWidget(
                  key: ValueKey(idServer),
                  idAuth: _idAuth,
                  edicionActivada: (_estadoSeleccion > 0),
                  visualizarPlantaIndustrial: true,
                  data: e,
                  listaIdCantidadParaTransferenciaAdministradador: _lstIds,
                  onTap: _actualizaData,
                  onElimina: _eliminarItem,
                  onAnulaLoteInServer: null,
                ),
              );
            }),
            if (stateMolienda.paginado.subTotal <
                stateMolienda.paginado.totalItems)
              ButtonCargarMasInfo(
                cargarMasDatos: () =>
                    _cargarMasElementos(context, stateMolienda),
              ),
          ],
        );
      },
    );
  }

  void _cargarMasElementos(BuildContext context, MoliendaState stateMolienda) {
    context.read<MoliendaBloc>().add(
      OnObtenerMolienda(
        avanPage: AvanPage.up,
        criterio: CriterioPeticion.like,
        params: stateMolienda.paginado.params,
      ),
    );
  }

  void _toggleSeleccion(MoliendaState stateMolienda) {
    setState(() {
      _estadoSeleccion++;
      if (_estadoSeleccion > 2) _estadoSeleccion = 0;
      if (_estadoSeleccion == 1) {
        _lstIds.clear();
        _lstIds.addAll(
          stateMolienda.lstData.map((e) {
            return {
              Environment.transferenciaIdTransaccion:
                  e[EnvironmentApiRest.idServer],
              'cantidad':
                  e[EnvironmentApiRest.data][Environment
                      .transaccionKeyCantidad],
            };
          }).toList(),
        );
      } else {
        _lstIds.clear();
      }
    });
  }

  void _actualizaData(Map<String, dynamic> data) {
    if (data.isEmpty) return;
    final String transaccionId =
        data[Environment.transferenciaIdTransaccion]?.toString() ?? '';
    if (transaccionId.isEmpty) return;
    setState(() {
      final int index = _lstIds.indexWhere(
        (e) => e[Environment.transferenciaIdTransaccion] == transaccionId,
      );
      if (index != -1) {
        _lstIds[index] = Map<String, dynamic>.from(data);
      } else {
        _lstIds.add(Map<String, dynamic>.from(data));
      }
    });
  }

  void _eliminarItem(String id) {
    if (id.isEmpty) return;
    setState(() {
      _lstIds.removeWhere(
        (element) => element[Environment.transferenciaIdTransaccion] == id,
      );
    });
  }
}
