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
import 'package:yerba_mate_app/bloc/procesos_industriales/sapeco_secado_canchado_bloc/sapeco_secado_canchado_bloc.dart';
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

class LoteHojaVerdeSapecadoSecadoCanchado extends StatefulWidget {
  const LoteHojaVerdeSapecadoSecadoCanchado({super.key});
  @override
  State<LoteHojaVerdeSapecadoSecadoCanchado> createState() =>
      _LoteHojaVerdeSapecadoSecadoCanchadoState();
}

class _LoteHojaVerdeSapecadoSecadoCanchadoState
    extends State<LoteHojaVerdeSapecadoSecadoCanchado> {
  final List<Map<String, dynamic>> _listaIdCantidadParaPesajeHv = [];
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
      final index = _listaIdCantidadParaPesajeHv.indexWhere(
        (e) => e[Environment.transferenciaIdTransaccion] == transferenciaId,
      );
      if (index >= 0) {
        _listaIdCantidadParaPesajeHv[index] = Map<String, dynamic>.from(data);
      } else {
        _listaIdCantidadParaPesajeHv.add(Map<String, dynamic>.from(data));
      }
    });
  }

  void _eliminarElemento(String id) {
    if (!mounted) return;
    setState(() {
      _listaIdCantidadParaPesajeHv.removeWhere(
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
        _listaIdCantidadParaPesajeHv.clear();
        _listaIdCantidadParaPesajeHv.addAll(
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
        _listaIdCantidadParaPesajeHv.clear();
      }
    });
  }

  void _cargarMasDatos(SapecoSecadoCanchadoState state) {
    context.read<SapecoSecadoCanchadoBloc>().add(
      OnObtenerSecaderoSapecoSecadoCanchado(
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
    return BlocConsumer<SapecoSecadoCanchadoBloc, SapecoSecadoCanchadoState>(
      listenWhen: (previous, current) => !current.isWorking,
      listener: (context, state) {
        if (!state.isWorking &&
            state.error.isEmpty &&
            state.accion ==
                SapecoSecadoCanchadoBloc.blocOnGuardarSapecoSecadoCanchado) {
          _listaIdCantidadParaPesajeHv.clear();
        }
      },
      builder: (context, stateSapecoSecadoCanchado) {
        return Scaffold(
          key: _scaffoldKey,
          drawerScrimColor: Colors.transparent,
          onEndDrawerChanged: (isOpen) =>
              setState(() => _endDrawerOpen = isOpen),
          endDrawer: Drawer(
            elevation: 4,
            backgroundColor: Theme.of(context).colorScheme.onPrimary,
            child: FiltrosReutilizableWidget(
              proceso: ProcesoIndustrial.sapecoSecadoCanchado,
              plantaProcesoAnterior: Environment.transaccionKeyPesajeIdSecadero,
              depositoProcesoAnterior:
                  Environment.transaccionKeyPesajeIdDeposito,
              mostrarBotonLimpiar: false,
              widgetAdicional: _filtrosRangeWidget(stateSapecoSecadoCanchado),
            ),
          ),
          body: BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
            builder: (context, stateInfoUiApp) {
              return Stack(
                children: [
                  _construirContenido(
                    context,
                    stateInfoUiApp,
                    stateSapecoSecadoCanchado,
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

  Builder _filtrosRangeWidget(SapecoSecadoCanchadoState state) {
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
                  context.read<SapecoSecadoCanchadoBloc>().add(
                    OnFiltrarPorFecha(fdesde: fechaDesde, fhasta: fechaHasta),
                  );
                }
              },
              onClear: () {
                context.read<SapecoSecadoCanchadoBloc>().add(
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
    SapecoSecadoCanchadoState stateSapecoCanchado,
  ) {
    if (stateSapecoCanchado.isWorking ||
        stateSapecoCanchado.isWorkingContinuo) {
      return const Center(
        child: LoadingWidget(
          descripcion: 'Cargando lotes de hoja verde pesada...',
        ),
      );
    }
    final bool isCompactView = stateInfoUiApp.screenType == ScreenType.compact;
    final bool condicionIsEmptyData = stateSapecoCanchado.lstData.isEmpty;
    return ListaDeElementos(
      botonAtras: _construirBotonAtras(isCompactView),
      botonSiguiente: _construirBotonSiguiente(
        isCompactView,
        stateSapecoCanchado,
      ),
      lstElementos: [
        _construirTarjetaPrincipal(
          context,
          condicionIsEmptyData,
          stateSapecoCanchado,
        ),
      ],
    );
  }

  Widget? _construirBotonAtras(bool isCompactView) {
    if (isCompactView) return null;
    return TextButton(
      child: const Text('Volver', style: TextStyle(fontSize: 18)),
      onPressed: () {
        context.customPop(Gorouter.inicio);
      },
    );
  }

  Widget _construirBotonSiguiente(
    bool isCompactView,
    SapecoSecadoCanchadoState state,
  ) {
    return CustomButton(
      anchoBoton: isCompactView ? null : 200,
      textoBoton: 'Siguiente',
      onPressed: () {
        if (_listaIdCantidadParaPesajeHv.isEmpty) {
          NotificacionWidgetSnack.show(
            context,
            mensaje: 'Debe seleccionar al menos un lote para continuar',
            titulo: 'Error',
          );
          return;
        }
        context.read<SapecoSecadoCanchadoBloc>().add(
          OnEstableceIdsOrigenNuevaTransaccionYMCSapecoSecadoCanchado(
            listaIdCantidadParaPesajeYMC: _listaIdCantidadParaPesajeHv,
          ),
        );
      },
    );
  }

  CardListaElementos _construirTarjetaPrincipal(
    BuildContext context,
    bool condicionIsEmptyData,
    SapecoSecadoCanchadoState state,
  ) {
    return CardListaElementos(
      color: Theme.of(context).colorScheme.onPrimary,
      titulo: ' Lotes de Hoja Verde a Procesar',
      btnSubtitulo: _construirBotonesEncabezado(context, state),
      fDesde: state.fDesde,
      fHasta: state.fHasta,
      isWorking: state.isWorking,
      ocultarFiltroFecha: true,
      onFiltrarPorFecha: (p0, p1) {},
      contenido: [
        if (condicionIsEmptyData)
          const Center(
            child: ListaVaciaView(
              msj: 'No se encontraron lotes de hoja verde pesada',
            ),
          )
        else
          _construirContenidoLista(context, state),
      ],
    );
  }

  Widget _construirBotonesEncabezado(
    BuildContext context,
    SapecoSecadoCanchadoState state,
  ) {
    final int cantidadFiltros = state.paginado.params.keys
        .where(
          (key) =>
              key == Environment.transaccionKeyPesajeIdSecadero ||
              key == Environment.transaccionKeyPesajeIdDeposito,
        )
        .length;
    final bool hayFiltrosActivos = cantidadFiltros > 0;
    return Row(
      mainAxisSize: MainAxisSize.min,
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
    SapecoSecadoCanchadoState state,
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

  Widget _construirListaMobile(SapecoSecadoCanchadoState state) {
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
                    data: item,
                    listaIdCantidadParaTransferenciaAdministradador:
                        _listaIdCantidadParaPesajeHv,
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
    SapecoSecadoCanchadoState state,
    InfoUiAppState stateUi,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Center(
          child: Column(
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
                        data: e,
                        listaIdCantidadParaTransferenciaAdministradador:
                            _listaIdCantidadParaPesajeHv,
                        edicionActivada: (_estadoSeleccion > 0),
                        onTap: _actualizarData,
                        onElimina: _eliminarElemento,
                        onAnulaLoteInServer: null,
                      ),
                    );
                  }),
                ],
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
}
