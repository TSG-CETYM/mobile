import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:flutter_data_cloud_provider/flutter_data_cloud_provider.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:view_ui_flutter/widgets/widgets.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/mis_transacciones/mis_transacciones_bloc.dart';
import 'package:yerba_mate_app/global/environment.dart';
import 'package:yerba_mate_app/widgets/buttons/cargar_mas_info_btn.dart';
import 'package:yerba_mate_app/widgets/contenedor_lote/contenedor_lote_widget.dart';
import 'package:yerba_mate_app/widgets/lista_vacia_view.dart';
import 'package:yerba_mate_app/widgets/listas_elementos/lista_de_elementos_mobile.dart';
class MisLiquidaciones extends StatefulWidget {
  const MisLiquidaciones({super.key});
  @override
  State<MisLiquidaciones> createState() => _MisLiquidacionesState();
}
class _MisLiquidacionesState extends State<MisLiquidaciones> {
  bool seleccionActivada = false;
  bool _isInitialized = false;
  @override
  void initState() {
    super.initState();
    _inicializar();
  }
  void _inicializar() {
    try {
      _isInitialized = true;
    } catch (e, stackTrace) {
      Sentry.captureException(e, stackTrace: stackTrace);
      CloudDb.logDebug('Error al inicializar: $e');
    }
  }
  void _cargarMasDatos(MisTransaccionesState state) {
    context.read<MisTransaccionesBloc>().add(
      OnObtenerMisLiquidaciones(
        avanPage: AvanPage.up,
        criterio: CriterioPeticion.like,
        params: state.paginado.params,
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
      builder: (context, stateInfo) {
        return BlocBuilder<MisTransaccionesBloc, MisTransaccionesState>(
          builder: (context, stateMisTransacciones) {
            final condicionIsEmptyData =
                stateMisTransacciones.liquidaciones.isEmpty;
            final isWorking = _isWorking(stateMisTransacciones);
            return (isWorking)
                ? const Center(
                    child: LoadingWidget(
                      descripcion: 'Cargando Liquidaciones...',
                    ),
                  )
                : ListaDeElementos(
                    botonSiguiente: SizedBox.shrink(),
                    lstElementos: [
                      CardListaElementos(
                        color: Theme.of(context).colorScheme.onPrimary,
                        titulo: 'Mis Liquidaciones',
                        fDesde: stateMisTransacciones.fDesde,
                        fHasta: stateMisTransacciones.fHasta,
                        onFiltrarPorFecha: (desde, hasta) =>
                            _onFiltrarPorFecha(desde, hasta),
                        contenido: [
                          if (condicionIsEmptyData)
                            const Center(child: ListaVaciaView())
                          else
                            _construirContenidoLista(
                              context,
                              stateMisTransacciones,
                            ),
                        ],
                      ),
                    ],
                  );
          },
        );
      },
    );
  }
  void _onFiltrarPorFecha(String desde, String hasta) =>
      context.read<MisTransaccionesBloc>().add(
        OnObtenerMisLiquidaciones(
          avanPage: AvanPage.initial,
          criterio: CriterioPeticion.like,
          params: <String, dynamic>{},
          fechaDesde: desde,
          fechaHasta: hasta,
        ),
      );
  bool _isWorking(MisTransaccionesState state) {
    return state.isWorking || !_isInitialized;
  }
  Widget _construirContenidoLista(
    BuildContext context,
    MisTransaccionesState state,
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
  Widget _construirListaMobile(MisTransaccionesState state) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Center(
          child: Column(
            children: [
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: state.liquidaciones.length,
                itemBuilder: (context, index) {
                  final item = state.liquidaciones[index];
                  final idServer = item[EnvironmentApiRest.idServer] ?? '';
                  return ContenedorLoteWidget(
                    key: ValueKey(idServer),
                    isTarjetaMisLiquidaciones: true,
                    edicionActivada: false,
                    idAuth: '',
                    isMobile: true,
                    maxHeight: 250,
                    data: item,
                    listaIdCantidadParaTransferenciaAdministradador: [],
                    onTap: (_) {},
                    onElimina: (_) {},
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
    MisTransaccionesState state,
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
                ...state.liquidaciones.map((e) {
                  final idServer = e[EnvironmentApiRest.idServer] ?? '';
                  return SizedBox(
                    width: Environment.itemsPorFila(constraints, stateUi),
                    child: ContenedorLoteWidget(
                      key: ValueKey(idServer),
                      isTarjetaMisLiquidaciones: true,
                      data: e,
                      edicionActivada: false,
                      idAuth: '',
                      listaIdCantidadParaTransferenciaAdministradador: [],
                      onTap: (Map<String, dynamic> data) {},
                      onElimina: (_) {},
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
