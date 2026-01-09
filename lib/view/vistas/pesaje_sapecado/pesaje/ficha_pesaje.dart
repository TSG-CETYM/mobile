import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/stream_data/stream_data_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/formulario_dinamico_view.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/pesaje_hv/pesaje_hv_bloc.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/pesaje_bascula/pesaje_bascula_bloc.dart';
import 'package:yerba_mate_app/router/go_router.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/custom_button.dart';
import 'package:yerba_mate_app/widgets/contenedor_responsive_formularios.dart';
class FichaPesaje extends StatelessWidget {
  const FichaPesaje({super.key});
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PesajeHvBloc, PesajeHvState>(
      builder: (context, statePesaje) {
        return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
          builder: (context, stateUi) {
            return BlocBuilder<StreamDataBloc, StreamDataState>(
              builder: (context, stateStreamData) {
                return BlocBuilder<PesajeBasculaBloc, PesajeBasculaState>(
                  builder: (context, statePesajeBascula) {
                    if (stateUi.screenType == ScreenType.expanded ||
                        stateUi.screenType == ScreenType.medium) {
                      return _VistaWeb(
                        condicionIsWorking: statePesaje.isWorking &&
                            statePesaje.accion ==
                                PesajeHvBloc.blocOnValidaPesajeHv,
                        data: statePesaje.data,
                        esquema: statePesaje.esquema,
                        infoState: stateUi,
                      );
                    }
                    return _VistaMobile(
                      condicionIsWorking: statePesaje.isWorking &&
                          statePesaje.accion ==
                              PesajeHvBloc.blocOnValidaPesajeHv,
                      data: statePesaje.data,
                      esquema: statePesaje.esquema,
                      infoState: stateUi,
                    );
                  },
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
    required this.data,
    required this.esquema,
    required this.condicionIsWorking,
  });
  final Map<String, dynamic> data;
  final Map<String, dynamic> esquema;
  final InfoUiAppState infoState;
  final bool condicionIsWorking;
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
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      FormularioDinamicoView(
                        data: data,
                        esquema: esquema,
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
                            TextButton(
                                child: Text('Anterior'),
                                onPressed: () => context
                                    .customPop(Gorouter.listaLotesPesaje)),
                            CustomButton(
                                isWorking: condicionIsWorking,
                                anchoBoton: 250,
                                textoBoton: 'Guardar',
                                onPressed: () {
                                  context.read<PesajeHvBloc>().add(
                                      OnValidaPesajeHv(
                                          data: data,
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
    required this.data,
    required this.esquema,
    required this.condicionIsWorking,
  });
  final Map<String, dynamic> data;
  final Map<String, dynamic> esquema;
  final InfoUiAppState infoState;
  final bool condicionIsWorking;
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StreamDataBloc, StreamDataState>(
      builder: (context, state) {
        return Container(
          color: Theme.of(context).colorScheme.onPrimary,
          child: Stack(
            alignment: Alignment.topCenter,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: FormularioDinamicoView(
                  data: data,
                  esquema: esquema,
                  screenType: infoState.screenType,
                  modoEdicion: false,
                  ignorarActualizaciones: false,
                ),
              ),
              Positioned(
                bottom: 10,
                child: CustomButton(
                    isWorking: condicionIsWorking,
                    textoBoton: 'Guardar',
                    onPressed: () {
                      context.read<PesajeHvBloc>().add(OnValidaPesajeHv(
                          data: data,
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
