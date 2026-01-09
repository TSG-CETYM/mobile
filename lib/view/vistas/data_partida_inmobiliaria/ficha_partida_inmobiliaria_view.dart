import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/dynamic_crud/dynamic_crud_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/stream_data/stream_data_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/formulario_dinamico_view.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:view_ui_flutter/widgets/widgets.dart';
import 'package:yerba_mate_app/bloc/partida_inmobiliaria/partida_inmobiliaria_bloc.dart';
import 'package:yerba_mate_app/global/environment.dart';
import 'package:yerba_mate_app/view/vistas/data_partida_inmobiliaria/pop_up_baja_partida_inmobiliaria.dart';
import 'package:yerba_mate_app/view/vistas/ficha_generica_model.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/custom_button.dart';
import 'package:yerba_mate_app/widgets/contenedor_responsive_formularios.dart';
import 'package:yerba_mate_app/widgets/estado_fichas/card_estado_fichas.dart';
import 'package:yerba_mate_app/widgets/estado_fichas/estado_auditoria_boton.dart';
class FichaPartidaInmobiliariaView extends StatelessWidget {
  const FichaPartidaInmobiliariaView({
    super.key,
    required this.dynamicCrudBloc,
    required this.streamDataBloc,
  });
  final DynamicCrudBloc dynamicCrudBloc;
  final StreamDataBloc streamDataBloc;
  @override
  Widget build(BuildContext context) {
    return BlocListener<PartidaInmobiliariaBloc, PartidaInmobiliariaState>(
      listenWhen: (previous, current) => !current.isWorking,
      listener: (context, state) {
        if (state.error.isEmpty) {
          if (state.accion ==
              PartidaInmobiliariaBloc.blocOnBajaPartidaInmobiliaria) {
            Navigator.pop(context);
          }
        }
      },
      child: BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
        builder: (context, stateUi) {
          return FichaGenericaModel(
            dynamicCrudBloc: dynamicCrudBloc,
            streamDataBloc: streamDataBloc,
            vistaWeb: _VistaWeb(
              infoState: stateUi,
              streamDataBloc: streamDataBloc,
            ),
            vistaMobile: _VistaMobile(
              infoState: stateUi,
              streamDataBloc: streamDataBloc,
            ),
          );
        },
      ),
    );
  }
}
class _VistaWeb extends StatefulWidget {
  const _VistaWeb({required this.streamDataBloc, required this.infoState});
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
    _slideAnimation =
        Tween<Offset>(
          begin: Offset(-1.0, 0.0),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(parent: _slideController, curve: Curves.easeInOut),
        );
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
                            FormularioDinamicoView(
                              data: stateDynamic.data,
                              esquema: stateDynamic.esquema,
                              screenType: widget.infoState.screenType,
                              modoEdicion: false,
                              ignorarActualizaciones: false,
                              padding: EdgeInsets.zero,
                            ),
                            Positioned(
                              top: 20,
                              right: 20,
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
                                      tituloTarjeta: 'Partida Inmobiliaria',
                                      onTapCerrar: () {
                                        _slideController.reverse();
                                        isMostrarEstadoAuditoria = false;
                                      },
                                      data: stateDynamic.data,
                                    ),
                                  )
                                : SizedBox.shrink(),
                          ],
                        ),
                        Padding(
                          padding: EdgeInsets.only(top: 7, right: 15),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              if (isMostrarAnularPartida(
                                data: stateDynamic.data,
                              ))
                                InkWell(
                                  onTap: () async {
                                    await showDialog(
                                      context: context,
                                      builder: (_) =>
                                          PopUpBajaPartidaInmobiliaria(
                                            idPartida:
                                                stateDynamic
                                                    .data[EnvironmentApiRest
                                                    .idServer] ??
                                                '',
                                          ),
                                    );
                                  },
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.red,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    alignment: Alignment.center,
                                    width: 250,
                                    padding: EdgeInsets.all(13),
                                    child: TextWidget.textMedium(
                                      texto: 'Anular Partida',
                                      colorTextoDark: Colors.white,
                                      colorTextoLight: Colors.white,
                                      tipoFuente: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              SizedBox(width: 10),
                              CustomButton(
                                desactivarCampo:
                                    Environment.bloqueaEdicionRegistro(
                                      stateDynamic.data,
                                    ) ||
                                    stateDynamic.isWorking,
                                anchoBoton: 250,
                                textoBoton: 'Guardar',
                                isWorking: stateDynamic.isWorking,
                                onPressed: () {
                                  context.read<DynamicCrudBloc>().add(
                                    OnValidarDataDynamicCrud(
                                      data: stateDynamic.data,
                                      streamValue: widget
                                          .streamDataBloc
                                          .state
                                          .streamValue,
                                      streamCampoValue: widget
                                          .streamDataBloc
                                          .state
                                          .streamCampoValue,
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
  bool isMostrarAnularPartida({required Map<String, dynamic> data}) {
    return data[EnvironmentApiRest.estado] ==
            EstadoRegistro.preAprobado.valor ||
        data[EnvironmentApiRest.estado] == EstadoRegistro.activo.valor;
  }
}
class _VistaMobile extends StatelessWidget {
  const _VistaMobile({required this.streamDataBloc, required this.infoState});
  final StreamDataBloc streamDataBloc;
  final InfoUiAppState infoState;
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DynamicCrudBloc, DynamicCrudState>(
      builder: (context, state) {
        return Stack(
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
                isWorking: state.isWorking,
                desactivarCampo: Environment.bloqueaEdicionRegistro(state.data),
                textoBoton: 'Guardar',
                onPressed: () {
                  context.read<DynamicCrudBloc>().add(
                    OnValidarDataDynamicCrud(
                      data: state.data,
                      streamValue: streamDataBloc.state.streamValue,
                      streamCampoValue: streamDataBloc.state.streamCampoValue,
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
