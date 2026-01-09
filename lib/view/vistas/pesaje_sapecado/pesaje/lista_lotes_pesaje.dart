import 'package:auth_api_rest_mobile/bloc/auth/auth_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:flutter_data_cloud_provider/flutter_data_cloud_provider.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:yerba_mate_app/bloc/navegacion/navegacion_bloc.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/pesaje_hv/pesaje_hv_bloc.dart';
import 'package:yerba_mate_app/global/environment.dart';
import 'package:yerba_mate_app/router/go_router.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/custom_button.dart';
import 'package:yerba_mate_app/widgets/contenedor_lote/contenedor_lote_widget.dart';
import 'package:yerba_mate_app/widgets/lista_vacia_view.dart';
import 'package:yerba_mate_app/widgets/listas_elementos/lista_de_elementos_mobile.dart';
import 'package:yerba_mate_app/widgets/snack_bar_widget.dart';
class ListaLotePesaje extends StatefulWidget {
  const ListaLotePesaje({super.key});
  @override
  State<ListaLotePesaje> createState() => _ListaLotePesajeState();
}
class _ListaLotePesajeState extends State<ListaLotePesaje> {
  final List<Map<String, dynamic>> _listaIdCantidadParaPesajeHv = [];
  int _estadoSeleccion = 0;
  late String _idAuth;
  bool _isInitialized = false;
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
  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
      builder: (context, stateInfo) {
        return BlocConsumer<PesajeHvBloc, PesajeHvState>(
          listenWhen: (previous, current) => !current.isWorking,
          listener: (context, state) {
            if (state.error.isEmpty) {
              if (state.accion ==
                  PesajeHvBloc.blocOnEstableceIdsOrigenNuevoPesajeHv) {
                context.customPush(
                  Gorouter.fichaPesaje,
                  extra: (VistasApp.pesajeFicha.coleccion, ''),
                );
              }
            }
          },
          builder: (context, statePesajeHv) {
            return _construirContenido(context, stateInfo, statePesajeHv);
          },
        );
      },
    );
  }
  Widget _construirContenido(
    BuildContext context,
    InfoUiAppState stateInfo,
    PesajeHvState statePesajeHv,
  ) {
    final bool isCompactView = stateInfo.screenType == ScreenType.compact;
    final bool condicionIsEmptyData = statePesajeHv.lstData.isEmpty;
    return ListaDeElementos(
      botonAtras: _construirBotonAtras(isCompactView),
      botonSiguiente: _construirBotonSiguiente(isCompactView),
      lstElementos: [
        _construirTarjetaPrincipal(
          context,
          condicionIsEmptyData,
          statePesajeHv,
        ),
      ],
    );
  }
  Widget? _construirBotonAtras(bool isCompactView) {
    if (isCompactView) return null;
    return TextButton(
      child: const Text('Anterior', style: TextStyle(fontSize: 18)),
      onPressed: () {
        context.customPop(Gorouter.fichaPesajePropietario);
      },
    );
  }
  Widget _construirBotonSiguiente(bool isCompactView) {
    return CustomButton(
      anchoBoton: isCompactView ? null : 250,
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
        context.read<PesajeHvBloc>().add(
          OnEstableceIdsOrigenNuevoPesajeHv(
            listaIdCantidadParaPesajeHv: _listaIdCantidadParaPesajeHv,
          ),
        );
      },
    );
  }
  CardListaElementos _construirTarjetaPrincipal(
    BuildContext context,
    bool condicionIsEmptyData,
    PesajeHvState statePesajeHv,
  ) {
    return CardListaElementos(
      color: Theme.of(context).colorScheme.onPrimary,
      titulo: 'Lotes de hoja verde',
      btnSubtitulo: _construirBotonSeleccionar(statePesajeHv),
      fDesde: statePesajeHv.fDesde,
      fHasta: statePesajeHv.fHasta,
      isWorking: statePesajeHv.isWorking,
      onFiltrarPorFecha: (p0, p1) {
        context.read<PesajeHvBloc>().add(
          OnFiltrarPorFecha(fdesde: p0, fhasta: p1),
        );
      },
      contenido: [
        if (condicionIsEmptyData)
          const Center(
            child: ListaVaciaView(msj: 'No se encontraron lotes de hoja verde'),
          )
        else
          _construirContenidoLista(context, statePesajeHv),
      ],
    );
  }
  Widget _construirBotonSeleccionar(PesajeHvState statePesajeHv) {
    return TextButton(
      onPressed: () => _toggleSeleccionarTodos(statePesajeHv.lstData),
      child: Text(
        Environment.literalSeleccion[_estadoSeleccion],
        style: TextStyle(fontSize: 18),
      ),
    );
  }
  Widget _construirContenidoLista(
    BuildContext context,
    PesajeHvState statePesajeHv,
  ) {
    return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
      builder: (context, stateUi) {
        if (stateUi.screenType == ScreenType.compact) {
          return _construirListaMobile(statePesajeHv);
        }
        return _construirGrillaDesktop(context, statePesajeHv, stateUi);
      },
    );
  }
  Widget _construirListaMobile(PesajeHvState statePesajeHv) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: statePesajeHv.lstData.length,
      itemBuilder: (context, index) {
        final item = statePesajeHv.lstData[index];
        final idServer = item[EnvironmentApiRest.idServer] ?? '';
        return ContenedorLoteWidget(
          key: ValueKey(idServer),
          idAuth: _idAuth,
          isMobile: true,
          maxHeight: 250,
          visualizaPrecio: false,
          data: item,
          listaIdCantidadParaTransferenciaAdministradador:
              _listaIdCantidadParaPesajeHv,
          edicionActivada: (_estadoSeleccion > 0),
          onTap: _actualizarData,
          onElimina: _eliminarElemento,
          onAnulaLoteInServer: null,
        );
      },
    );
  }
  Widget _construirGrillaDesktop(
    BuildContext context,
    PesajeHvState statePesajeHv,
    InfoUiAppState stateUi,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Center(
          child: Wrap(
            spacing: Environment.spacing,
            runSpacing: Environment.runSpacing,
            children: [
              ...statePesajeHv.lstData.map((e) {
                final idServer = e[EnvironmentApiRest.idServer] ?? '';
                return SizedBox(
                  width: Environment.itemsPorFila(constraints, stateUi),
                  child: ContenedorLoteWidget(
                    key: ValueKey(idServer),
                    idAuth: _idAuth,
                    visualizaPrecio: false,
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
        );
      },
    );
  }
}
