import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/dynamic_crud/dynamic_crud_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/stream_data/stream_data_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/wizard/wizard_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:flutter_utils_providers/flutter_utils_providers.dart';
import 'package:go_router/go_router.dart';
import 'package:view_ui_flutter/bloc/notificaciones/notificaciones_bloc.dart';
import 'package:view_ui_flutter/models/notificacion.dart';
import 'package:view_ui_flutter/widgets/widgets.dart';
import 'package:yerba_mate_app/bloc/liquidacion/liquidacion_bloc.dart';
import 'package:yerba_mate_app/bloc/mis_auditorias/mis_auditorias_bloc.dart';
import 'package:yerba_mate_app/bloc/navegacion/navegacion_bloc.dart';
import 'package:yerba_mate_app/global/environment.dart';
import 'package:yerba_mate_app/global/theme.dart';
import 'package:yerba_mate_app/router/go_router.dart';
import 'package:yerba_mate_app/utils/utils_ui.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/custom_button.dart';
import 'package:yerba_mate_app/widgets/custom_text_widget.dart';
import 'package:yerba_mate_app/widgets/listas_elementos/lista_de_elementos_mobile.dart';
import 'package:yerba_mate_app/widgets/loading_texto_animado.dart';
part 'mis_auditorias_model.dart';
class MisAuditorias extends StatefulWidget {
  const MisAuditorias({
    super.key,
  });
  @override
  State<MisAuditorias> createState() => _MisAuditoriasState();
}
class _MisAuditoriasState extends State<MisAuditorias> {
  VistasApp vistaApp = VistasApp.defaultValue;
  String coleccion = '';
  String idServer = '';
  String ruta = '';
  Map<String, dynamic> dataAuditoria = {};
  @override
  void initState() {
    context.read<MisAuditoriasBloc>().add(OnInitMisAuditorias());
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<DynamicCrudBloc, DynamicCrudState>(
          listenWhen: (previous, current) => !current.isWorking,
          listener: (context, state) async {
            if (state.error.isEmpty) {
              if (state.accion ==
                  DynamicCrudBloc.blocOnEstablecerColeccionDynamicCrud) {
                setState(() {
                  context.read<DynamicCrudBloc>().add(
                      OnModificarDataDynamicCrud(
                          key: EnvironmentApiRest.idServer, value: idServer));
                });
              }
              if (state.accion ==
                  DynamicCrudBloc.blocOnModificarDataDynamicCrud) {
                if (ruta != Gorouter.fichaAuditoriaUsuario) {
                  context.read<WizardBloc>().add(OnModificaFormularioColeccion(
                      idFormulario: vistaApp.idFormulario));
                } else {
                  context.customPush(ruta, extra: (
                    context.read<DynamicCrudBloc>(),
                    context.read<StreamDataBloc>()
                  ));
                }
              }
              if (state.accion ==
                  DynamicCrudBloc.blocOnValidarDataDynamicCrud) {
                context.read<DynamicCrudBloc>().add(OnGuardarDataDynamicCrud());
              }
              if (state.accion ==
                  DynamicCrudBloc.blocOnGuardarDataDynamicCrud) {
                await showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    backgroundColor: Colors.transparent,
                    insetPadding: EdgeInsets.zero,
                    contentPadding: EdgeInsets.zero,
                    titlePadding: EdgeInsets.zero,
                    actionsPadding: EdgeInsets.zero,
                    content: PopUpHistorialAuditoria(
                      cuerpoTarjeta: CardHistorialAuditoria.buildCuerpoTarjeta(
                          context: context, data: dataAuditoria),
                      auditoria: dataAuditoria,
                    ),
                  ),
                );
                if (context.mounted) Navigator.of(context).pop();
              }
            } else {
              context.read<NotificacionesBloc>().add(OnNuevaNotificacionEvent(
                    nuevaNotificacion: Notificacion(
                      descripcion: state.error,
                      tipoNotificacion: TipoNotificacion.error,
                    ),
                  ));
            }
          },
        ),
        BlocListener<WizardBloc, WizardState>(
          listenWhen: (previous, current) => !current.isWorking,
          listener: (context, state) {
            if (state.error.isEmpty) {
              if (state.accion == WizardBloc.onModificaFormularioColeccion) {
                if (ruta != Gorouter.fichaAuditoriaUsuario) {
                  context.customPush(ruta, extra: (
                    context.read<DynamicCrudBloc>(),
                    context.read<StreamDataBloc>()
                  ));
                }
              }
            }
          },
        ),
      ],
      child: BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
        builder: (context, stateInfo) {
          return BlocBuilder<DynamicCrudBloc, DynamicCrudState>(
            builder: (context, stateDynamic) {
              return BlocBuilder<MisAuditoriasBloc, MisAuditoriasState>(
                builder: (context, stateAuditoria) {
                  return stateAuditoria.isWorking &&
                          stateAuditoria.accion ==
                              MisAuditoriasBloc.blocOnObtenerMisAuditorias
                      ? Center(
                          child: LoadingWidget(
                              descripcion: 'Cargando mis auditorias...'))
                      : LayoutBuilder(builder: (context, constraints) {
                          return Stack(
                            fit: StackFit.expand,
                            alignment: Alignment.center,
                            children: [
                              CardListaElementos(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                color: Colors.white,
                                contenido: [
                                  _cabecera(),
                                  if (stateAuditoria.isWorking &&
                                      stateAuditoria.accion ==
                                          LiquidacionBloc
                                              .blocOnGenerarLiquidacion)
                                    Flexible(
                                        child: Center(
                                            child: LoadingWidget(
                                                descripcion:
                                                    stateAuditoria.msj)))
                                  else
                                    Expanded(
                                        child: SingleChildScrollView(
                                      child: Wrap(
                                        alignment: WrapAlignment.center,
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        runAlignment: WrapAlignment.center,
                                        spacing: constraints.maxWidth * .01,
                                        runSpacing: constraints.maxWidth * .01,
                                        children: [
                                          ...stateAuditoria.lstMisAuditorias
                                              .map((item) =>
                                                  CardHistorialAuditoria(
                                                    onEditItem: (coleccion,
                                                        idServer,
                                                        vistaApp,
                                                        ruta) {
                                                      setState(() {
                                                        this.coleccion =
                                                            coleccion;
                                                        this.idServer =
                                                            idServer;
                                                        this.vistaApp =
                                                            vistaApp;
                                                        this.ruta = ruta;
                                                        dataAuditoria = {
                                                          ...item
                                                        };
                                                      });
                                                    },
                                                    isDisabled: false,
                                                    width: determinaAncho(
                                                        stateInfo, constraints),
                                                    auditoria: item,
                                                  ))
                                        ],
                                      ),
                                    ))
                                ],
                              ),
                              if (stateDynamic.isWorking ||
                                  stateAuditoria.isWorking)
                                Positioned.fill(
                                  child: LoadingTextoAnimado(
                                      backgroundColor: Theme.of(context)
                                          .scaffoldBackgroundColor
                                          .withValues(alpha: .5),
                                      mensaje_1: 'Cargando...',
                                      mensaje_2: 'Espere un momento...'),
                                )
                            ],
                          );
                        });
                },
              );
            },
          );
        },
      ),
    );
  }
  double determinaAncho(
    InfoUiAppState state,
    BoxConstraints constraints,
  ) {
    switch (state.screenType) {
      case ScreenType.compact:
        return constraints.maxWidth;
      case ScreenType.medium:
        double ancho = constraints.maxWidth * .47;
        if (ancho < 350) {
          return 350;
        } else {
          return ancho;
        }
      case ScreenType.expanded:
        double ancho = constraints.maxWidth * .24;
        if (ancho < 350) {
          return 350;
        } else {
          return ancho;
        }
      case ScreenType.defaultScreen:
        return constraints.maxWidth;
      case ScreenType.unknown:
        return constraints.maxWidth;
    }
  }
  Row _cabecera() {
    return Row(
      children: [
        CustomTextWidget(
          'Estado de auditorias',
          baseFontSize: 24,
          maxFontSize: 24,
          minFontSize: 24,
          bold: true,
          maxLines: 4,
          ignorarEscalado: true,
        ),
        Spacer(),
        InkWellWidget(
          onTap: () => context
              .read<MisAuditoriasBloc>()
              .add(const OnBorrarCacheMisAuditoria()),
          child: const Card(
              child: Padding(
            padding: EdgeInsets.all(5.0),
            child: Icon(Icons.sync),
          )),
        )
      ],
    );
  }
}
