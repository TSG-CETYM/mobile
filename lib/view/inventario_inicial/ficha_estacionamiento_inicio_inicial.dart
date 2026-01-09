import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/stream_data/stream_data_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/formulario_dinamico_view.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:yerba_mate_app/bloc/inventario_inicial/inventario_inicial_bloc.dart';
import 'package:yerba_mate_app/router/go_router.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/custom_button.dart';
import 'package:yerba_mate_app/widgets/contenedor_responsive_formularios.dart';
class FichaEstacionamientoInicioInventarioInicial extends StatelessWidget {
  const FichaEstacionamientoInicioInventarioInicial({super.key});
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InventarioInicialBloc, InventarioInicialState>(
      builder: (context, stateInventarioInicialState) {
        return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
          builder: (context, stateUi) {
            return BlocBuilder<StreamDataBloc, StreamDataState>(
              builder: (context, stateStreamData) {
                if (stateUi.screenType == ScreenType.expanded ||
                    stateUi.screenType == ScreenType.medium) {
                  return _VistaWeb(
                    stateInventarioInicialState: stateInventarioInicialState,
                    infoState: stateUi,
                  );
                }
                return _VistaMobile(
                  stateInventarioInicialState: stateInventarioInicialState,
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
    required this.stateInventarioInicialState,
  });
  final InfoUiAppState infoState;
  final InventarioInicialState stateInventarioInicialState;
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
                        data: stateInventarioInicialState.data,
                        esquema: stateInventarioInicialState.esquema,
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
                                        .customPop(Gorouter.inventarioInicial);
                                  }),
                            ),
                            CustomButton(
                                isWorking:
                                    stateInventarioInicialState.isWorking,
                                anchoBoton: 250,
                                textoBoton: 'Guardar',
                                onPressed: () {
                                  context.read<InventarioInicialBloc>().add(
                                      OnValidaInvetarioInicial(
                                          data:
                                              stateInventarioInicialState.data,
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
    required this.stateInventarioInicialState,
  });
  final InfoUiAppState infoState;
  final InventarioInicialState stateInventarioInicialState;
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
                data: stateInventarioInicialState.data,
                esquema: stateInventarioInicialState.esquema,
                screenType: infoState.screenType,
                modoEdicion: false,
                ignorarActualizaciones: false,
              ),
              Positioned(
                bottom: 10,
                child: CustomButton(
                    isWorking: stateInventarioInicialState.isWorking,
                    textoBoton: 'Guardar',
                    onPressed: () => context.read<InventarioInicialBloc>().add(
                        OnValidaInvetarioInicial(
                            data: stateInventarioInicialState.data,
                            streamValue: state.streamValue,
                            streamCampoValue: state.streamCampoValue))),
              )
            ],
          ),
        );
      },
    );
  }
}
