import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/stream_data/stream_data_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/formulario_dinamico_view.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/sapeco_secado_canchado_bloc/sapeco_secado_canchado_bloc.dart';
import 'package:yerba_mate_app/router/go_router.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/custom_button.dart';
import 'package:yerba_mate_app/widgets/contenedor_responsive_formularios.dart';
class FichaSapecadoHumedadAlcanzada extends StatelessWidget {
  const FichaSapecadoHumedadAlcanzada({super.key});
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SapecoSecadoCanchadoBloc, SapecoSecadoCanchadoState>(
        builder: (context, stateEstacionamientoYmcInicio) {
      if (stateEstacionamientoYmcInicio.isWorkingContinuo) {
        context
            .read<SapecoSecadoCanchadoBloc>()
            .add(OnFinalizaIsWorkingContinuoSecadoCanchado());
      }
      return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
        builder: (context, stateUi) {
          return BlocBuilder<StreamDataBloc, StreamDataState>(
            builder: (context, stateStreamData) {
              if (stateUi.screenType == ScreenType.expanded ||
                  stateUi.screenType == ScreenType.medium) {
                return _VistaWeb(
                  infoState: stateUi,
                );
              }
              return _VistaMobile(
                streamDataState: stateStreamData,
                infoState: stateUi,
              );
            },
          );
        },
      );
    });
  }
}
class _VistaWeb extends StatelessWidget {
  const _VistaWeb({
    required this.infoState,
  });
  final InfoUiAppState infoState;
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SapecoSecadoCanchadoBloc, SapecoSecadoCanchadoState>(
      builder: (context, stateSapeco) {
        return BlocBuilder<StreamDataBloc, StreamDataState>(
          builder: (context, stateStream) {
            return LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
              return Stack(
                alignment: Alignment.center,
                children: [
                  ContenedorResponsiveFormularios(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          FormularioDinamicoView(
                            data: stateSapeco.data,
                            esquema: stateSapeco.esquema,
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
                                            .loteHojaVerdeSapecadoSecadoCanchado);
                                      }),
                                ),
                                CustomButton(
                                    isWorking: stateSapeco.isWorking,
                                    anchoBoton: 250,
                                    textoBoton: 'Guardar',
                                    onPressed: () {
                                      context
                                          .read<SapecoSecadoCanchadoBloc>()
                                          .add(OnValidaSapecoSecadoCanchado(
                                              data: stateSapeco.data,
                                              streamValue:
                                                  stateStream.streamValue,
                                              streamCampoValue: stateStream
                                                  .streamCampoValue));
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
      },
    );
  }
}
class _VistaMobile extends StatelessWidget {
  const _VistaMobile({
    required this.streamDataState,
    required this.infoState,
  });
  final StreamDataState streamDataState;
  final InfoUiAppState infoState;
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SapecoSecadoCanchadoBloc, SapecoSecadoCanchadoState>(
      builder: (context, stateSapecoSecadoCanchado) {
        return Container(
          color: Theme.of(context).colorScheme.onPrimary,
          child: Stack(
            alignment: Alignment.topCenter,
            children: [
              FormularioDinamicoView(
                data: stateSapecoSecadoCanchado.data,
                esquema: stateSapecoSecadoCanchado.esquema,
                screenType: infoState.screenType,
                modoEdicion: false,
                ignorarActualizaciones: false,
              ),
              Positioned(
                bottom: 10,
                child: CustomButton(
                    isWorking: stateSapecoSecadoCanchado.isWorking,
                    textoBoton: 'Guardar',
                    onPressed: () {
                      context.read<SapecoSecadoCanchadoBloc>().add(
                          OnValidaSapecoSecadoCanchado(
                              data: stateSapecoSecadoCanchado.data,
                              streamValue: streamDataState.streamValue,
                              streamCampoValue:
                                  streamDataState.streamCampoValue));
                    }),
              )
            ],
          ),
        );
      },
    );
  }
}
