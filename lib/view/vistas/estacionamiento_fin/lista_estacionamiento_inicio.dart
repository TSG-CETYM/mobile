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
import 'package:yerba_mate_app/bloc/procesos_industriales/estacionamiento_ymc_fin_bloc/estacionamiento_ymc_fin_bloc.dart';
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

class ListaEstacionamientoInicio extends StatefulWidget {
  const ListaEstacionamientoInicio({super.key});
  @override
  State<ListaEstacionamientoInicio> createState() =>
      _ListaEstacionamientoInicioState();
}

class _ListaEstacionamientoInicioState
    extends State<ListaEstacionamientoInicio> {
  final List<Map<String, dynamic>> _lstIds = [];
  int _estadoSeleccion = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late String _idAuth;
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

  void _actualizarData(Map<String, dynamic> data) {
    if (!mounted) return;
    final transferenciaId = data[Environment.transferenciaIdTransaccion];
    if (transferenciaId == null) return;
    setState(() {
      final index = _lstIds.indexWhere(
        (e) => e[Environment.transferenciaIdTransaccion] == transferenciaId,
      );
      if (index >= 0) {
        _lstIds[index] = Map<String, dynamic>.from(data);
      } else {
        _lstIds.add(Map<String, dynamic>.from(data));
      }
    });
  }

  void _eliminarElemento(String id) {
    if (!mounted) return;
    setState(() {
      _lstIds.removeWhere(
        (element) => element[Environment.transferenciaIdTransaccion] == id,
      );
    });
  }

  void _toggleSeleccionarTodos(List<Map<String, dynamic>> lstData) {
    if (!mounted) return;
    setState(() {
      _estadoSeleccion++;
      if (_estadoSeleccion > 2) _estadoSeleccion = 0;
      if (_estadoSeleccion == 1) {
        _lstIds.clear();
        _lstIds.addAll(
          lstData
              .map((e) {
                final idServer = e[EnvironmentApiRest.idServer];
                final dataMap = e[EnvironmentApiRest.data];
                if (idServer == null || dataMap == null) return null;
                final cantidad = dataMap[Environment.transaccionKeyCantidad];
                if (cantidad == null) return null;
                return {
                  Environment.transferenciaIdTransaccion: idServer,
                  'cantidad': cantidad,
                };
              })
              .whereType<Map<String, dynamic>>()
              .toList(),
        );
      } else {
        _lstIds.clear();
      }
    });
  }

  void _cargarMasDatos(EstacionamientoYmcFinState state) {
    context.read<EstacionamientoYmcFinBloc>().add(
      OnObtenerEstacionamientoYmcFin(
        avanPage: AvanPage.up,
        criterio: CriterioPeticion.like,
        params: state.paginado.params,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return BlocConsumer<EstacionamientoYmcFinBloc, EstacionamientoYmcFinState>(
      listenWhen: (previous, current) => !current.isWorking,
      listener: (context, state) {
        if (!state.isWorking &&
            state.error.isEmpty &&
            state.accion ==
                EstacionamientoYmcFinBloc.blocOnGuardarEstacionamientoYmcFin) {
          _lstIds.clear();
        }
      },
      builder: (context, stateEstacionamiento) {
        return Scaffold(
          drawerScrimColor: Colors.transparent,
          onEndDrawerChanged: (isOpen) =>
              setState(() => _endDrawerOpen = isOpen),
          key: _scaffoldKey,
          endDrawer: Drawer(
            elevation: 4,
            backgroundColor: Theme.of(context).colorScheme.onPrimary,
            child: FiltrosReutilizableWidget(
              proceso: ProcesoIndustrial.estacionamientoFin,
              plantaProcesoAnterior: Environment
                  .transaccionKeyEstacionamientoInicioIdPlantaEstacionado,
              depositoProcesoAnterior:
                  Environment.transaccionKeyEstacionamientoInicioIdDeposito,
              widgetAdicional: _filtrosRangeWidget(stateEstacionamiento),
            ),
          ),
          body: BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
            builder: (context, stateInfoUiApp) {
              return Stack(
                children: [
                  _construirContenido(
                    context,
                    stateInfoUiApp,
                    stateEstacionamiento,
                  ),
                  if (_endDrawerOpen) const BoxDecorationBackDropFilter(),
                ],
              );
            },
          ),
        );
      },
    );
  }

  Builder _filtrosRangeWidget(EstacionamientoYmcFinState state) {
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
                  context.read<EstacionamientoYmcFinBloc>().add(
                    OnFiltrarPorFecha(fdesde: fechaDesde, fhasta: fechaHasta),
                  );
                }
              },
              onClear: () {
                context.read<EstacionamientoYmcFinBloc>().add(
                  OnFiltrarPorFecha(fdesde: '', fhasta: ''),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _construirContenido(
    BuildContext context,
    InfoUiAppState stateInfoUiApp,
    EstacionamientoYmcFinState stateEstacionamiento,
  ) {
    if (stateEstacionamiento.isWorking ||
        stateEstacionamiento.isWorkingContinuo) {
      return const Center(
        child: LoadingWidget(
          descripcion: 'Cargando lotes disponibles en estacionamiento...',
        ),
      );
    }
    final bool isCompactView = stateInfoUiApp.screenType == ScreenType.compact;
    final bool condicionIsEmptyData = stateEstacionamiento.lstData.isEmpty;
    return ListaDeElementos(
      botonAtras: _construirBotonAtras(isCompactView),
      botonSiguiente: _construirBotonSiguiente(
        isCompactView,
        stateEstacionamiento,
      ),
      lstElementos: [
        _construirTarjetaPrincipal(
          context,
          condicionIsEmptyData,
          stateEstacionamiento,
        ),
      ],
    );
  }

  Widget? _construirBotonAtras(bool isCompactView) {
    if (isCompactView) return null;
    return TextButton(
      child: const Text('Anterior', style: TextStyle(fontSize: 18)),
      onPressed: () {
        context.customPop(Gorouter.inicio);
      },
    );
  }

  Widget _construirBotonSiguiente(
    bool isCompactView,
    EstacionamientoYmcFinState state,
  ) {
    return CustomButton(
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
        context.read<EstacionamientoYmcFinBloc>().add(
          OnEstableceIdsOrigenNuevaTransaccionEstacionamientoYmcFin(
            listaIdCantidadParaFinalizarEstacionamiento: _lstIds,
          ),
        );
      },
    );
  }

  CardListaElementos _construirTarjetaPrincipal(
    BuildContext context,
    bool condicionIsEmptyData,
    EstacionamientoYmcFinState state,
  ) {
    return CardListaElementos(
      color: Theme.of(context).colorScheme.onPrimary,
      titulo: 'Lotes de YMC en Estacionado',
      fDesde: state.fDesde,
      fHasta: state.fHasta,
      isWorking: state.isWorking,
      ocultarFiltroFecha: true,
      btnSubtitulo: _construirBotonesEncabezado(context, state),
      contenido: [
        if (condicionIsEmptyData)
          const Center(child: ListaVaciaView())
        else
          _construirContenidoLista(context, state),
      ],
    );
  }

  Widget _construirBotonesEncabezado(
    BuildContext context,
    EstacionamientoYmcFinState state,
  ) {
    final int cantidadFiltros = state.paginado.params.keys
        .where(
          (key) =>
              key ==
                  Environment
                      .transaccionKeyEstacionamientoInicioIdPlantaEstacionado ||
              key == Environment.transaccionKeyEstacionamientoInicioIdDeposito,
        )
        .length;
    final bool hayFiltrosActivos = cantidadFiltros > 0;
    return Row(
      children: [
        TextButton(
          onPressed: () => _toggleSeleccionarTodos(state.lstData),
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

  Widget _construirContenidoLista(
    BuildContext context,
    EstacionamientoYmcFinState state,
  ) {
    return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
      builder: (context, stateUi) {
        if (stateUi.screenType == ScreenType.compact) {
          return _construirListaMobile(state);
        }
        return _construirGrillaDesktop(context, state, stateUi);
      },
    );
  }

  Widget _construirListaMobile(EstacionamientoYmcFinState state) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Center(
          child: Column(
            children: [
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: state.lstData.length,
                itemBuilder: (context, index) {
                  final item = state.lstData[index];
                  final idServer = item[EnvironmentApiRest.idServer] ?? '';
                  return ContenedorLoteWidget(
                    key: ValueKey(idServer),
                    idAuth: _idAuth,
                    isMobile: true,
                    maxHeight: 250,
                    permiteFraccionar: true,
                    visualizarPlantaIndustrial: true,
                    data: item,
                    listaIdCantidadParaTransferenciaAdministradador: _lstIds,
                    edicionActivada: (_estadoSeleccion > 0),
                    onTap: _actualizarData,
                    onElimina: _eliminarElemento,
                    onAnulaLoteInServer: null,
                  );
                },
                separatorBuilder: (_, _) => const SizedBox(height: 10),
              ),
              if (state.paginado.subTotal < state.paginado.totalItems)
                ButtonCargarMasInfo(
                  cargarMasDatos: () => _cargarMasDatos(state),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _construirGrillaDesktop(
    BuildContext context,
    EstacionamientoYmcFinState state,
    InfoUiAppState stateUi,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Column(
          children: [
            Wrap(
              spacing: Environment.spacing,
              runSpacing: Environment.runSpacing,
              children: [
                ...state.lstData.map((e) {
                  final idServer = e[EnvironmentApiRest.idServer] ?? '';
                  return SizedBox(
                    width: Environment.itemsPorFila(constraints, stateUi),
                    child: ContenedorLoteWidget(
                      key: ValueKey(idServer),
                      idAuth: _idAuth,
                      edicionActivada: (_estadoSeleccion > 0),
                      visualizarPlantaIndustrial: true,
                      data: e,
                      listaIdCantidadParaTransferenciaAdministradador: _lstIds,
                      permiteFraccionar: true,
                      onTap: _actualizarData,
                      onElimina: _eliminarElemento,
                      onAnulaLoteInServer: null,
                    ),
                  );
                }),
              ],
            ),
            if (state.paginado.subTotal < state.paginado.totalItems)
              ButtonCargarMasInfo(cargarMasDatos: () => _cargarMasDatos(state)),
          ],
        );
      },
    );
  }
}
