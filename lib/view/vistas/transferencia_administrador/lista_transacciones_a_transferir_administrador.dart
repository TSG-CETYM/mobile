import 'package:auth_api_rest_mobile/bloc/auth/auth_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/stream_data/stream_data_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:flutter_data_cloud_provider/flutter_data_cloud_provider.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:view_ui_flutter/models/item_model.dart';
import 'package:view_ui_flutter/widgets/widgets.dart';
import 'package:yerba_mate_app/bloc/transferencia_administrador_propietario/transferencia_administrador_propietario_bloc.dart';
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

class ListaTransaccionesATransferirAdministrador extends StatefulWidget {
  const ListaTransaccionesATransferirAdministrador({super.key});
  @override
  State<ListaTransaccionesATransferirAdministrador> createState() =>
      _ListaTransaccionesATransferirAdministradorState();
}

class _ListaTransaccionesATransferirAdministradorState
    extends State<ListaTransaccionesATransferirAdministrador> {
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
      context.read<TransferenciaAdministradorBloc>().add(
        OnInitTransferenciaAdministrador(
          tipoTransferencia: TipoTransferencia.administrador,
        ),
      );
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

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return BlocConsumer<
      TransferenciaAdministradorBloc,
      TransferenciaAdministradorState
    >(
      listenWhen: (previous, current) => !current.isWorking,
      listener: (context, state) {
        if (state.error.isEmpty) {
          if (state.accion ==
              TransferenciaAdministradorBloc
                  .blocOnEstableceIdsOrigenNuevoAdministrador) {
            context.customPush(Gorouter.fichaTransferenciaAdministrador);
          }
          if (state.accion ==
              TransferenciaAdministradorBloc
                  .blocOnGuardaTransferenciaAdministrador) {
            setState(() {
              _lstIds.clear();
            });
          }
        }
      },
      builder: (context, stateTransferenciaAdministrador) {
        return Scaffold(
          key: _scaffoldKey,
          drawerScrimColor: Colors.transparent,
          onEndDrawerChanged: (isOpen) =>
              setState(() => _endDrawerOpen = isOpen),
          endDrawer: Drawer(
            elevation: 4,
            backgroundColor: Theme.of(context).colorScheme.onPrimary,
            child: const _Filtros(mostrarBotonLimpiar: true),
          ),
          body: BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
            builder: (context, stateInfoUiApp) {
              return Stack(
                children: [
                  _construirContenido(
                    context,
                    stateTransferenciaAdministrador,
                    stateInfoUiApp.screenType == ScreenType.compact,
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

  Widget _construirContenido(
    BuildContext context,
    TransferenciaAdministradorState state,
    bool isCompactView,
  ) {
    CloudDb.logDebug(
      '_construirContenido ==> sate.isWorking: ${state.isWorking} ... state.accion: ${state.accion}',
    );
    if (_isLoading(state)) {
      return const Center(
        child: LoadingWidget(descripcion: 'Cargando lotes de yerba...'),
      );
    }
    return ListaDeElementos(
      key:
          state.accion ==
              TransferenciaAdministradorBloc
                  .blocOnInitTransferenciaAdministrador
          ? GlobalKey()
          : null,
      botonAtras: _construirBotonAtras(isCompactView),
      botonSiguiente: _construirBotonSiguiente(isCompactView),
      lstElementos: [_construirTarjetaPrincipal(context, state)],
    );
  }

  bool _isLoading(TransferenciaAdministradorState state) {
    return state.isWorking ||
        state.accion ==
            TransferenciaAdministradorBloc.blocOnNuevaTransaccionTransferencia;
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

  Widget _construirBotonSiguiente(bool isCompactView) {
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
        context.read<TransferenciaAdministradorBloc>().add(
          OnEstableceIdsOrigenNuevoAdministrador(
            listaIdCantidadParaEstacionado: _lstIds,
          ),
        );
      },
    );
  }

  CardListaElementos _construirTarjetaPrincipal(
    BuildContext context,
    TransferenciaAdministradorState state,
  ) {
    return CardListaElementos(
      color: Theme.of(context).colorScheme.onPrimary,
      titulo: 'Lotes de Yerba a transferir',
      btnSubtitulo: _construirBotonesEncabezado(context, state),
      ocultarFiltroFecha: true,
      isWorking: state.isWorking,
      contenido: [
        if (state.lstData.isEmpty)
          const Center(child: ListaVaciaView())
        else
          _construirContenidoLista(context, state),
      ],
    );
  }

  Widget _construirBotonesEncabezado(
    BuildContext context,
    TransferenciaAdministradorState state,
  ) {
    final int cantidadFiltros = state.filtrosActivos.length;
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
    TransferenciaAdministradorState state,
  ) {
    return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
      builder: (context, uiState) {
        if (uiState.screenType == ScreenType.compact) {
          return _construirListaMobile(state);
        }
        return _construirGrillaDesktop(context, state, uiState);
      },
    );
  }

  Widget _construirListaMobile(TransferenciaAdministradorState state) {
    return Builder(
      builder: (context) {
        return Center(
          child: Column(
            children: [
              ListView.builder(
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
                    edicionActivada: (_estadoSeleccion > 0),
                    permiteFraccionar: true,
                    data: item,
                    listaIdCantidadParaTransferenciaAdministradador: _lstIds,
                    visualizarPlantaIndustrial: true,
                    onTap: _actualizarData,
                    onElimina: _eliminarElemento,
                    onAnulaLoteInServer: null,
                  );
                },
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
    TransferenciaAdministradorState state,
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
                      permiteFraccionar: true,
                      visualizarPlantaIndustrial: true,
                      data: e,
                      listaIdCantidadParaTransferenciaAdministradador: _lstIds,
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

  void _cargarMasDatos(TransferenciaAdministradorState state) {
    context.read<TransferenciaAdministradorBloc>().add(
      OnObtenerTransaccionesDestino(
        avanPage: AvanPage.up,
        criterio: CriterioPeticion.like,
        params: state.paginado.params,
      ),
    );
  }
}

class _Filtros extends StatefulWidget {
  const _Filtros({required this.mostrarBotonLimpiar});
  final bool mostrarBotonLimpiar;
  @override
  State<_Filtros> createState() => _FiltrosState();
}

class _FiltrosState extends State<_Filtros> {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<
      TransferenciaAdministradorBloc,
      TransferenciaAdministradorState
    >(
      builder: (context, transferenciaState) {
        return BlocBuilder<StreamDataBloc, StreamDataState>(
          builder: (context, streamState) {
            return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
              builder: (context, uiState) {
                return _construirContenidoFiltros(
                  context,
                  transferenciaState,
                  streamState,
                  uiState,
                );
              },
            );
          },
        );
      },
    );
  }

  List<ItemModel> _listaDeProcesosIndustriales() => [
    ItemModel(
      idItem: ProcesosIndustriales.cosecha.clave,
      descripcionItem: ProcesosIndustriales.cosecha.descripcion,
    ),
    ItemModel(
      idItem: ProcesosIndustriales.pesaje.clave,
      descripcionItem: ProcesosIndustriales.pesaje.descripcion,
    ),
    ItemModel(
      idItem: ProcesosIndustriales.sapecadoSecadoCanchado.clave,
      descripcionItem: ProcesosIndustriales.sapecadoSecadoCanchado.descripcion,
    ),
    ItemModel(
      idItem: ProcesosIndustriales.estacionamientoInicio.clave,
      descripcionItem: ProcesosIndustriales.estacionamientoInicio.descripcion,
    ),
    ItemModel(
      idItem: ProcesosIndustriales.estacionado.clave,
      descripcionItem: ProcesosIndustriales.estacionado.descripcion,
    ),
    ItemModel(
      idItem: ProcesosIndustriales.molienda.clave,
      descripcionItem: ProcesosIndustriales.molienda.descripcion,
    ),
    ItemModel(
      idItem: ProcesosIndustriales.envasado.clave,
      descripcionItem: ProcesosIndustriales.envasado.descripcion,
    ),
  ];
  List<ItemModel> _listaProductos() => [
    ItemModel(
      idItem: TipoProducto.hojaVerde.valor,
      descripcionItem: TipoProducto.hojaVerde.descripcion,
    ),
    ItemModel(
      idItem: TipoProducto.yerbaMateCanchada.valor,
      descripcionItem: TipoProducto.yerbaMateCanchada.descripcion,
    ),
    ItemModel(
      idItem: TipoProducto.yerbaMateEstacionada.valor,
      descripcionItem: TipoProducto.yerbaMateEstacionada.descripcion,
    ),
    ItemModel(
      idItem: TipoProducto.yerbaMateMolida.valor,
      descripcionItem: TipoProducto.yerbaMateMolida.descripcion,
    ),
    ItemModel(
      idItem: TipoProducto.yerbaMateFraccionada.valor,
      descripcionItem: TipoProducto.yerbaMateFraccionada.descripcion,
    ),
  ];
  Widget _construirContenidoFiltros(
    BuildContext context,
    TransferenciaAdministradorState transferenciaState,
    StreamDataState streamState,
    InfoUiAppState infoState,
  ) {
    final procesoSeleccionado =
        transferenciaState.filtroProcesoSeleccionado.isEmpty
        ? null
        : _listaDeProcesosIndustriales().firstWhere(
            (p) => p.idItem == transferenciaState.filtroProcesoSeleccionado,
            orElse: () => ItemModel(),
          );
    final productoSeleccionado =
        transferenciaState.filtroProductoSeleccionado.isEmpty
        ? null
        : _listaProductos().firstWhere(
            (p) => p.idItem == transferenciaState.filtroProductoSeleccionado,
            orElse: () => ItemModel(),
          );
    return Padding(
      padding: const EdgeInsets.all(10.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _construirEncabezado(transferenciaState),
          const SizedBox(height: 15),
          TextfieldWidget.busqueda(
            labelTitulo: 'Seleccionar proceso',
            lstOpciones: _listaDeProcesosIndustriales(),
            valorDefecto: procesoSeleccionado,
            onChanged: (p0) {
              final Map<String, dynamic> nuevosParams = {
                ...transferenciaState.filtrosActivos,
              };
              if (p0.idItem.isNotEmpty) {
                nuevosParams[Environment.transaccionKeyEstadoProcesamiento] =
                    p0.idItem;
              } else {
                nuevosParams.remove(
                  Environment.transaccionKeyEstadoProcesamiento,
                );
              }
              context.read<TransferenciaAdministradorBloc>().add(
                OnActualizarFiltros(
                  procesoSeleccionado: p0.idItem,
                  productoSeleccionado:
                      transferenciaState.filtroProductoSeleccionado,
                  filtrosActivos: nuevosParams,
                ),
              );
            },
          ),
          const SizedBox(height: 20),
          TextfieldWidget.busqueda(
            labelTitulo: 'Seleccionar producto',
            lstOpciones: _listaProductos(),
            valorDefecto: productoSeleccionado,
            onChanged: (p0) {
              final Map<String, dynamic> nuevosParams = {
                ...transferenciaState.filtrosActivos,
              };
              if (p0.idItem.isNotEmpty) {
                nuevosParams[Environment.transaccionKeyProducto] = p0.idItem;
              } else {
                nuevosParams.remove(Environment.transaccionKeyProducto);
              }
              context.read<TransferenciaAdministradorBloc>().add(
                OnActualizarFiltros(
                  procesoSeleccionado:
                      transferenciaState.filtroProcesoSeleccionado,
                  productoSeleccionado: p0.idItem,
                  filtrosActivos: nuevosParams,
                ),
              );
            },
          ),
          const SizedBox(height: 20),
          _filtrosRangeWidget(transferenciaState),
          const Spacer(),
          _construirBotones(transferenciaState),
        ],
      ),
    );
  }

  Widget _construirEncabezado(TransferenciaAdministradorState state) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextWidget.titleLarge(texto: 'Filtros'),
              const SizedBox(height: 4),
              TextWidget.textMedium(
                texto: 'Transferencia de lotes',
                colorTextoDark: Theme.of(context).colorScheme.primary,
                colorTextoLight: Theme.of(context).colorScheme.primary,
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: () => context.pop(),
          icon: Icon(
            Icons.close,
            color: Theme.of(context).colorScheme.onSurface,
          ),
          tooltip: 'Cerrar filtros',
        ),
      ],
    );
  }

  Widget _construirBotones(TransferenciaAdministradorState transferenciaState) {
    return Row(
      children: [
        if (widget.mostrarBotonLimpiar) ...[
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => _limpiarFiltros(transferenciaState),
              icon: const Icon(Icons.clear_all),
              label: const Text('Limpiar'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                side: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          flex: 2,
          child: CustomButton(
            isWorking: transferenciaState.isWorking,
            onPressed: () => _aplicarFiltros(transferenciaState),
            textoBoton: 'Aplicar Filtros',
          ),
        ),
      ],
    );
  }

  void _aplicarFiltros(TransferenciaAdministradorState transferenciaState) {
    context.read<TransferenciaAdministradorBloc>().add(
      OnObtenerTransaccionesDestino(
        avanPage: AvanPage.initial,
        criterio: CriterioPeticion.like,
        params: transferenciaState.filtrosActivos,
      ),
    );
    _cerrarDrawer(transferenciaState);
  }

  void _limpiarFiltros(TransferenciaAdministradorState transferenciaState) {
    context.read<TransferenciaAdministradorBloc>().add(
      const OnActualizarFiltros(
        procesoSeleccionado: '',
        productoSeleccionado: '',
        filtrosActivos: {},
      ),
    );
    context.read<TransferenciaAdministradorBloc>().add(
      OnObtenerTransaccionesDestino(
        avanPage: AvanPage.initial,
        criterio: CriterioPeticion.like,
        params: {},
      ),
    );
    _cerrarDrawer(transferenciaState);
  }

  void _cerrarDrawer(TransferenciaAdministradorState transferenciaState) {
    if (!transferenciaState.isWorking) {
      context.pop();
    }
  }

  Builder _filtrosRangeWidget(TransferenciaAdministradorState state) {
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
                  context.read<TransferenciaAdministradorBloc>().add(
                    OnFiltrarPorFecha(fdesde: fechaDesde, fhasta: fechaHasta),
                  );
                }
              },
              onClear: () {
                context.read<TransferenciaAdministradorBloc>().add(
                  OnFiltrarPorFecha(fdesde: '', fhasta: ''),
                );
              },
            ),
          ),
        );
      },
    );
  }
}
