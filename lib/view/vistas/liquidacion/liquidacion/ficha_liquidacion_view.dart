import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/dynamic_crud/dynamic_crud_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/stream_data/stream_data_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/formulario_dinamico_view.dart';
import 'package:yerba_mate_app/view/vistas/ficha_generica_model.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/custom_button.dart';
class FichaLiquidacion extends StatelessWidget {
  const FichaLiquidacion(
      {super.key, required this.dynamicCrudBloc, required this.streamDataBloc});
  final DynamicCrudBloc dynamicCrudBloc;
  final StreamDataBloc streamDataBloc;
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
      builder: (context, stateUi) {
        return FichaGenericaModel(
          streamDataBloc: streamDataBloc,
          dynamicCrudBloc: dynamicCrudBloc,
          vistaWeb:
              _VistaWeb(infoState: stateUi, streamDataBloc: streamDataBloc),
          vistaMobile:
              _VistaMobile(infoState: stateUi, streamDataBloc: streamDataBloc),
        );
      },
    );
  }
}
class _VistaWeb extends StatelessWidget {
  const _VistaWeb({
    required this.streamDataBloc,
    required this.infoState,
  });
  final StreamDataBloc streamDataBloc;
  final InfoUiAppState infoState;
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DynamicCrudBloc, DynamicCrudState>(
      builder: (context, state) {
        return LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
          return Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: constraints.maxWidth * 0.8,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(15),
                        child: FormularioDinamicoView(
                          data: state.data,
                          esquema: state.esquema,
                          screenType: infoState.screenType,
                          modoEdicion: false,
                          ignorarActualizaciones: false,
                          padding: EdgeInsets.zero,
                        ),
                      ),
                      Padding(
                          padding: EdgeInsets.only(top: 15, right: 15),
                          child: CustomButton(
                            isWorking: streamDataBloc.state.isWorking,
                            anchoBoton: 250,
                            textoBoton: 'Guardar',
                            onPressed: () {
                              context.read<DynamicCrudBloc>().add(
                                  OnValidarDataDynamicCrud(
                                      data: state.data,
                                      streamValue:
                                          streamDataBloc.state.streamValue,
                                      streamCampoValue: streamDataBloc
                                          .state.streamCampoValue));
                            },
                          ))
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
    required this.streamDataBloc,
    required this.infoState,
  });
  final StreamDataBloc streamDataBloc;
  final InfoUiAppState infoState;
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DynamicCrudBloc, DynamicCrudState>(
      builder: (context, state) {
        return Container(
          color: Theme.of(context).colorScheme.onPrimary,
          child: Stack(
            alignment: Alignment.topCenter,
            children: [
              FormularioDinamicoView(
                data: state.data,
                esquema: state.esquema,
                screenType: infoState.screenType,
                modoEdicion: false,
                ignorarActualizaciones: false,
              ),
              Positioned(
                  bottom: 10,
                  child: CustomButton(
                    isWorking: streamDataBloc.state.isWorking,
                    textoBoton: 'Guardar',
                    onPressed: () {
                      context.read<DynamicCrudBloc>().add(
                          OnValidarDataDynamicCrud(
                              data: state.data,
                              streamValue: streamDataBloc.state.streamValue,
                              streamCampoValue:
                                  streamDataBloc.state.streamCampoValue));
                    },
                  ))
            ],
          ),
        );
      },
    );
  }
}
