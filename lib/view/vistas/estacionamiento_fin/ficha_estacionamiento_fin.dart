import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/stream_data/stream_data_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/formulario_dinamico_view.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/estacionamiento_ymc_fin_bloc/estacionamiento_ymc_fin_bloc.dart';
import 'package:yerba_mate_app/router/go_router.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/custom_button.dart';
import 'package:yerba_mate_app/widgets/contenedor_responsive_formularios.dart';
class FichaEstacionamientoFin extends StatelessWidget {
  const FichaEstacionamientoFin({super.key});
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EstacionamientoYmcFinBloc, EstacionamientoYmcFinState>(
      builder: (context, stateEstacionamientoYmcFinState) {
        if (stateEstacionamientoYmcFinState.isWorkingContinuo) {
          context
              .read<EstacionamientoYmcFinBloc>()
              .add(OnFinalizaIsWorkingContinuoYmcFin());
        }
        return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
          builder: (context, stateUi) {
            return BlocBuilder<StreamDataBloc, StreamDataState>(
              builder: (context, stateStreamData) {
                if (stateUi.screenType == ScreenType.expanded ||
                    stateUi.screenType == ScreenType.medium) {
                  return _VistaWeb(
                    stateEstacionamientoYmcFinState:
                        stateEstacionamientoYmcFinState,
                    infoState: stateUi,
                  );
                }
                return _VistaMobile(
                  stateEstacionamientoYmcFinState:
                      stateEstacionamientoYmcFinState,
                  infoState: stateUi,
                );
              },
            );
          },
        );
      },
    );
  }
}
class _VistaWeb extends StatelessWidget {
  const _VistaWeb({
    required this.infoState,
    required this.stateEstacionamientoYmcFinState,
  });
  final InfoUiAppState infoState;
  final EstacionamientoYmcFinState stateEstacionamientoYmcFinState;
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StreamDataBloc, StreamDataState>(
      builder: (context, state) {
        return LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
          return Stack(
            alignment: Alignment.center,
            children: [
              ContenedorResponsiveFormularios(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      FormularioDinamicoView(
                        data: stateEstacionamientoYmcFinState.data,
                        esquema: stateEstacionamientoYmcFinState.esquema,
                        screenType: infoState.screenType,
                        modoEdicion: false,
                        ignorarActualizaciones: false,
                        padding: EdgeInsets.zero,
                      ),
                      Padding(
                        padding: EdgeInsets.only(top: 7, right: 15),
                        child: Row(
                          spacing: 15,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Flexible(
                              child: TextButton(
                                  child: Text(
                                    'Anterior',
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  onPressed: () {
                                    context.customPop(Gorouter
                                        .seleccionEstacionamientoInicio);
                                  }),
                            ),
                            CustomButton(
                                isWorking:
                                    stateEstacionamientoYmcFinState.isWorking,
                                anchoBoton: 250,
                                textoBoton: 'Guardar',
                                onPressed: () {
                                  context.read<EstacionamientoYmcFinBloc>().add(
                                      OnValidaEstacionamientoYmcFin(
                                          data: stateEstacionamientoYmcFinState
                                              .data,
                                          streamValue: state.streamValue,
                                          streamCampoValue:
                                              state.streamCampoValue));
                                }),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              ),
            ],
          );
        });
      },
    );
  }
}
class _VistaMobile extends StatelessWidget {
  const _VistaMobile({
    required this.infoState,
    required this.stateEstacionamientoYmcFinState,
  });
  final InfoUiAppState infoState;
  final EstacionamientoYmcFinState stateEstacionamientoYmcFinState;
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StreamDataBloc, StreamDataState>(
      builder: (context, state) {
        return Container(
          color: Theme.of(context).colorScheme.onPrimary,
          child: Stack(
            alignment: Alignment.topCenter,
            children: [
              FormularioDinamicoView(
                data: stateEstacionamientoYmcFinState.data,
                esquema: stateEstacionamientoYmcFinState.esquema,
                screenType: infoState.screenType,
                modoEdicion: false,
                ignorarActualizaciones: false,
              ),
              Positioned(
                bottom: 10,
                child: CustomButton(
                    isWorking: stateEstacionamientoYmcFinState.isWorking,
                    textoBoton: 'Guardar',
                    onPressed: () {
                      context.read<EstacionamientoYmcFinBloc>().add(
                          OnValidaEstacionamientoYmcFin(
                              data: stateEstacionamientoYmcFinState.data,
                              streamValue: state.streamValue,
                              streamCampoValue: state.streamCampoValue));
                    }),
              )
            ],
          ),
        );
      },
    );
  }
}
