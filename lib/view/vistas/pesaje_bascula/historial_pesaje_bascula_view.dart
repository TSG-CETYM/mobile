import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:view_ui_flutter/widgets/loading/loading_widget.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/pesaje_bascula/pesaje_bascula_bloc.dart';
import 'package:yerba_mate_app/view/vistas/pesaje_bascula/restriccion_mobile_view.dart';
import 'package:yerba_mate_app/view/vistas/pesaje_bascula/widgets/filtro/filtros_view.dart';
import 'package:yerba_mate_app/view/vistas/pesaje_bascula/widgets/tabla_historial_pesaje.dart';
class HistorialPesajeBasculaView extends StatefulWidget {
  const HistorialPesajeBasculaView({super.key});
  @override
  State<HistorialPesajeBasculaView> createState() =>
      _HistorialPesajeBasculaViewState();
}
class _HistorialPesajeBasculaViewState
    extends State<HistorialPesajeBasculaView> {
  String? fechaDesde;
  String? fechaHasta;
  @override
  Widget build(BuildContext context) {
    return BlocConsumer<InfoUiAppBloc, InfoUiAppState>(
      listenWhen: (previous, current) =>
          previous.screenType != current.screenType &&
          (current.screenType == ScreenType.expanded ||
           current.screenType == ScreenType.medium),
      listener: (context, state) {
        context.read<PesajeBasculaBloc>().add(OnInitPesajeBascula(
            idRegistroPesaje: '', isObtieneHistorialRegistroPesaje: true));
      },
      builder: (context, state) {
        if (state.screenType == ScreenType.expanded ||
            state.screenType == ScreenType.medium) {
          return _vistaWeb();
        }
        return PesajeBasculaRestrictionScreen();
      },
    );
  }
  Widget _vistaWeb() {
    return BlocBuilder<PesajeBasculaBloc, PesajeBasculaState>(
      builder: (context, statePesajeBascula) {
        return Stack(
          alignment: Alignment.center,
          fit: StackFit.expand,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DateRangeFilter(),
                Expanded(
                  child: TablaHistorialPesaje(
                    mostrarBotonReportes: false,
                    btnAccionAdicional: Container(),
                    titulo: 'Historial de Pesaje',
                    subtitulo: 'Consulta de registros históricos',
                  ),
                ),
              ],
            ),
            if (statePesajeBascula.isWorking)
              Container(
                color: Theme.of(context)
                    .scaffoldBackgroundColor
                    .withValues(alpha: 0.5),
                child: LoadingWidget(
                  descripcion: 'Cargando aguarde un momento...',
                ),
              )
          ],
        );
      },
    );
  }
}
