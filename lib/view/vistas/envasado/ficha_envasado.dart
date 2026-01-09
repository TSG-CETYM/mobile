import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/stream_data/stream_data_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/wizard/wizard_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/formulario_dinamico_view.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/envasado/envasado_bloc.dart';
import 'package:yerba_mate_app/router/go_router.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/custom_button.dart';
import 'package:yerba_mate_app/widgets/contenedor_responsive_formularios.dart';
class FichaEnvasado extends StatelessWidget {
  const FichaEnvasado({super.key});
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EnvasadoBloc, EnvasadoState>(
      builder: (context, stateEnvasado) {
        return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
          builder: (context, stateUi) {
            return BlocBuilder<StreamDataBloc, StreamDataState>(
              builder: (context, stateStreamData) {
                return BlocBuilder<WizardBloc, WizardState>(
                  builder: (context, stateWizard) {
                    if (stateWizard.accion ==
                            WizardBloc.onModificaFormularioColeccion &&
                        stateWizard.isWorking) {
                      return const Center(
                        child: CircularProgressIndicator(),
                      );
                    } else {
                      if (stateEnvasado.isWorkingContinuo) {
                        context
                            .read<EnvasadoBloc>()
                            .add(OnFinalizaIsWorkingContinuoEnvasado());
                      }
                    }
                    if (stateUi.screenType == ScreenType.expanded ||
                        stateUi.screenType == ScreenType.medium) {
                      return _VistaWeb(
                        stateEnvasado: stateEnvasado,
                        infoState: stateUi,
                      );
                    }
                    return _VistaMobile(
                      stateEnvasado: stateEnvasado,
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
    required this.stateEnvasado,
  });
  final InfoUiAppState infoState;
  final EnvasadoState stateEnvasado;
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
                        data: stateEnvasado.data,
                        esquema: stateEnvasado.esquema,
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
                                    context
                                        .customPop(Gorouter.filtroParaEnvasado);
                                  }),
                            ),
                            CustomButton(
                                isWorking: stateEnvasado.isWorking,
                                anchoBoton: 250,
                                textoBoton: 'Guardar',
                                onPressed: () {
                                  context.read<EnvasadoBloc>().add(
                                      OnValidaEnvasado(
                                          data: stateEnvasado.data,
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
    required this.stateEnvasado,
  });
  final InfoUiAppState infoState;
  final EnvasadoState stateEnvasado;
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
                data: stateEnvasado.data,
                esquema: stateEnvasado.esquema,
                screenType: infoState.screenType,
                modoEdicion: false,
                ignorarActualizaciones: false,
              ),
              Positioned(
                bottom: 10,
                child: CustomButton(
                    isWorking: stateEnvasado.isWorking,
                    textoBoton: 'Guardar',
                    onPressed: () {
                      context.read<EnvasadoBloc>().add(OnValidaEnvasado(
                          data: stateEnvasado.data,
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
