import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/dynamic_crud/dynamic_crud_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/stream_data/stream_data_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/formulario_dinamico_view.dart';
import 'package:yerba_mate_app/global/environment.dart';
import 'package:yerba_mate_app/view/vistas/ficha_generica_model.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/custom_button.dart';
import 'package:yerba_mate_app/widgets/contenedor_responsive_formularios.dart';
import 'package:yerba_mate_app/widgets/estado_fichas/card_estado_fichas.dart';
import 'package:yerba_mate_app/widgets/estado_fichas/estado_auditoria_boton.dart';
class FichaPlantaProcesamientoView extends StatelessWidget {
  const FichaPlantaProcesamientoView(
      {super.key, required this.dynamicCrudBloc, required this.streamDataBloc});
  final DynamicCrudBloc dynamicCrudBloc;
  final StreamDataBloc streamDataBloc;
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
      builder: (context, stateUi) {
        return FichaGenericaModel(
          dynamicCrudBloc: dynamicCrudBloc,
          streamDataBloc: streamDataBloc,
          vistaWeb:
              _VistaWeb(infoState: stateUi, streamDataBloc: streamDataBloc),
          vistaMobile:
              _VistaMobile(infoState: stateUi, streamDataBloc: streamDataBloc),
        );
      },
    );
  }
}
class _VistaWeb extends StatefulWidget {
  const _VistaWeb({
    required this.streamDataBloc,
    required this.infoState,
  });
  final StreamDataBloc streamDataBloc;
  final InfoUiAppState infoState;
  @override
  State<_VistaWeb> createState() => _VistaWebState();
}
class _VistaWebState extends State<_VistaWeb> with TickerProviderStateMixin {
  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;
  bool isMostrarEstadoAuditoria = false;
  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 600),
    );
    _slideAnimation = Tween<Offset>(
      begin: Offset(-2.0, 0.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeInOut,
    ));
  }
  @override
  void dispose() {
    _slideController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DynamicCrudBloc, DynamicCrudState>(
      builder: (context, stateDynamic) {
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
                      Stack(
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 30),
                            child: FormularioDinamicoView(
                              data: stateDynamic.data,
                              esquema: stateDynamic.esquema,
                              screenType: widget.infoState.screenType,
                              modoEdicion: false,
                              ignorarActualizaciones: false,
                              padding: EdgeInsets.zero,
                            ),
                          ),
                          Positioned(
                            top: 7,
                            right: 15,
                            child: EstadoAuditoriaBoton(
                              data: stateDynamic.data,
                              onTap: () => setState(() {
                                isMostrarEstadoAuditoria =
                                    !isMostrarEstadoAuditoria;
                                if (isMostrarEstadoAuditoria) {
                                  _slideController.forward();
                                }
                              }),
                            ),
                          ),
                          isMostrarEstadoAuditoria
                              ? SlideTransition(
                                  position: _slideAnimation,
                                  child: CardEstadoFichas(
                                      tituloTarjeta: 'Planta de Procesamiento',
                                      onTapCerrar: () {
                                        _slideController.reverse();
                                        isMostrarEstadoAuditoria = false;
                                      },
                                      data: stateDynamic.data),
                                )
                              : SizedBox.shrink(),
                        ],
                      ),
                      Padding(
                          padding: EdgeInsets.only(top: 7, right: 15),
                          child: CustomButton(
                            isWorking: stateDynamic.isWorking,
                            anchoBoton: 250,
                            textoBoton: 'Guardar',
                            desactivarCampo: Environment.bloqueaEdicionRegistro(
                                stateDynamic.data),
                            onPressed: () {
                              context.read<DynamicCrudBloc>().add(
                                  OnValidarDataDynamicCrud(
                                      data: stateDynamic.data,
                                      streamValue: widget
                                          .streamDataBloc.state.streamValue,
                                      streamCampoValue: widget.streamDataBloc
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
              Padding(
                padding: const EdgeInsets.only(bottom: 40),
                child: FormularioDinamicoView(
                  data: state.data,
                  esquema: state.esquema,
                  screenType: infoState.screenType,
                  modoEdicion: false,
                  ignorarActualizaciones: false,
                ),
              ),
              Positioned(
                  bottom: 10,
                  child: CustomButton(
                    isWorking: state.isWorking,
                    textoBoton: 'Guardar',
                    desactivarCampo:
                        Environment.bloqueaEdicionRegistro(state.data),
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
