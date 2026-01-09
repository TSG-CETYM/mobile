import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_data_cloud_provider/flutter_data_cloud_provider.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:view_ui_flutter/widgets/widgets.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/mis_transacciones/mis_transacciones_bloc.dart';
import 'package:yerba_mate_app/global/environment.dart';
import 'package:yerba_mate_app/view/mis_lotes/mis_lotes_view.dart';
class MisLotesYerba extends StatefulWidget {
  const MisLotesYerba({super.key});
  @override
  State<MisLotesYerba> createState() => _MisLotesYerbaState();
}
class _MisLotesYerbaState extends State<MisLotesYerba> {
  bool seleccionActivada = false;
  bool _isInitialized = false;
  @override
  void initState() {
    super.initState();
    _inicializar();
  }
  void _inicializar() {
    try {
      context.read<MisTransaccionesBloc>().add(
            OnFiltrarTransacciones(
                pasoActual: PasoActual.general, clave: '', valor: ''),
          );
      _isInitialized = true;
    } catch (e, stackTrace) {
      Sentry.captureException(e, stackTrace: stackTrace);
      CloudDb.logDebug('Error al inicializar: $e');
    }
  }
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
      builder: (context, stateInfo) {
        return BlocConsumer<MisTransaccionesBloc, MisTransaccionesState>(
          listener: (context, state) {
            if (!state.isWorking &&
                state.error.isEmpty &&
                state.accion ==
                    MisTransaccionesBloc.blocOnInitMisTransacciones) {
            }
          },
          builder: (context, state) {
            return BlocBuilder<MisTransaccionesBloc, MisTransaccionesState>(
              builder: (context, stateMisTransacciones) {
                final isWorking = _isWorking(stateMisTransacciones);
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    DashboardLote(
                      data: state.lstDataGeneral,
                      pasoActual: state.pasoActual,
                    ),
                    if (isWorking)
                      Center(
                          child: LoadingWidget(
                        descripcion: 'Cargando lotes de Yerba...',
                      ))
                  ],
                );
              },
            );
          },
        );
      },
    );
  }
  bool _isWorking(MisTransaccionesState state) {
    return state.isWorking || !_isInitialized;
  }
}
