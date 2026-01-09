import 'package:auth_api_rest_mobile/bloc/auth/auth_bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/dynamic_crud/dynamic_crud_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/socket/socket_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/stream_data/stream_data_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/wizard/wizard_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:view_ui_flutter/bloc/menu/menu_bloc.dart';
import 'package:view_ui_flutter/bloc/notificaciones/notificaciones_bloc.dart';
import 'package:view_ui_flutter/models/notificacion.dart';
import 'package:view_ui_flutter/widgets/widgets.dart';
import 'package:yerba_mate_app/bloc/produccion_primaria/produccion_primaria_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/visualizador/visualizador_bloc.dart';
import 'package:yerba_mate_app/global/environment.dart';
import 'package:yerba_mate_app/global/theme.dart';
import 'package:yerba_mate_app/router/go_router.dart';
import 'package:yerba_mate_app/view/vistas/produccion_primaria/tabla_produccion_primaria.dart';
import 'package:yerba_mate_app/widgets/appbar_con_sincronizar_mobile.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/custom_button.dart';
import 'package:yerba_mate_app/widgets/lista_vacia_view.dart';
import 'package:yerba_mate_app/widgets/listas_elementos/lista_de_elementos_mobile.dart';
class AdminProduccionPrimaria extends StatefulWidget {
  const AdminProduccionPrimaria({
    super.key,
    required this.coleccion,
    required this.idFuncionBackend,
    required this.paramsConsulta,
    required this.modoBuscador,
  });
  final String coleccion;
  final String idFuncionBackend;
  final Map<String, dynamic> paramsConsulta;
  final bool modoBuscador;
  @override
  State<AdminProduccionPrimaria> createState() =>
      _AdminProduccionPrimariaState();
}
class _AdminProduccionPrimariaState extends State<AdminProduccionPrimaria> {
  Map<String, dynamic> registroSeleccionado = <String, dynamic>{};
  @override
  void initState() {
    super.initState();
  }
  @override
  void didUpdateWidget(covariant AdminProduccionPrimaria oldWidget) {
    if (oldWidget.coleccion != widget.coleccion) {
    }
    super.didUpdateWidget(oldWidget);
  }
  void accionesComunesDynamicCrud(
    String accion,
    Map<String, dynamic> paginado,
    BuildContext context,
  ) async {
    switch (accion) {
      case DynamicCrudBloc.blocOnNuevaDataDynamicCrud:
        setState(() {
          registroSeleccionado = {};
        });
        await context.customPush(
          Gorouter.fichaProduccionPrimaria,
          extra: (
            context.read<DynamicCrudBloc>(),
            context.read<StreamDataBloc>(),
          ),
        );
        if (context.mounted) {
          final ruta = context.read<MenuBloc>().state.rutaActual;
          if (ruta != Gorouter.adminProduccionPrimaria) {
            context.read<MenuBloc>().add(
              OnSeleccionMenuEvent(
                rutaActual: Gorouter.adminProduccionPrimaria,
              ),
            );
          }
        }
        break;
      case DynamicCrudBloc.blocOnValidarDataDynamicCrud:
        context.read<DynamicCrudBloc>().add(OnGuardarDataDynamicCrud());
        break;
      case DynamicCrudBloc.blocOnGuardarDataDynamicCrud:
        context.read<ProduccionPrimariaBloc>().add(
          OnObtenerLstProduccionPrimaria(),
        );
        if (accion == DynamicCrudBloc.blocOnGuardarDataDynamicCrud) {
          context.read<NotificacionesBloc>().add(
            OnNuevaNotificacionEvent(
              nuevaNotificacion: Notificacion(
                titulo: 'Guardado',
                descripcion: 'Se guardaron los datos correctamente',
              ),
            ),
          );
          if (Navigator.canPop(context)) {
            context.customPop(Gorouter.adminProduccionPrimaria);
            context.read<MenuBloc>().add(
              OnSeleccionMenuEvent(
                rutaActual: Gorouter.adminProduccionPrimaria,
              ),
            );
          }
        }
        break;
    }
  }
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DynamicCrudBloc, DynamicCrudState>(
      builder: (context, stateDynamic) {
        return BlocBuilder<MenuBloc, MenuState>(
          builder: (context, stateMenu) {
            return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
              builder: (context, stateUi) {
                return MultiBlocListener(
                  listeners: [
                    BlocListener<SocketBloc, SocketState>(
                      listenWhen: (previous, current) => !current.isWorking,
                      listener: (context, state) {
                        final ruta = stateMenu.rutaActual;
                        if (state.accion ==
                                SocketBloc.blocOnObtieneMensajeSocket &&
                            ruta == Gorouter.adminProduccionPrimaria) {
                          context.read<DynamicCrudBloc>().add(
                            OnSincrornizarDataDynamicCrud(
                              operador: OperadorLogicoMongo.and,
                            ),
                          );
                          registroSeleccionado = {};
                        }
                      },
                    ),
                    BlocListener<
                      ProduccionPrimariaBloc,
                      ProduccionPrimariaState
                    >(
                      listenWhen: (previous, current) => !current.isWorking,
                      listener: (context, state) {
                        if (state.error.isEmpty) {
                          if (stateUi.screenType != ScreenType.compact) {
                          }
                          if (state.accion ==
                              ProduccionPrimariaBloc
                                  .blocOnGeneracionCertificado) {
                            setState(() {
                              registroSeleccionado = {};
                            });
                            context.read<DynamicCrudBloc>().add(
                              OnObtenerDataDynamicCrud(
                                operador: OperadorLogicoMongo.and,
                                avanPage: AvanPage.none,
                                params: {
                                  ...stateDynamic.paginado.toJson(),
                                  ...widget.paramsConsulta,
                                },
                              ),
                            );
                            context.read<VisualizadorBloc>().add(
                              OnIniciaCarga(
                                urlArchivo: state.urlCertificadoFirmada,
                                tituloPdf: state.nombreCertificadoFirmada,
                              ),
                            );
                          }
                        }
                      },
                    ),
                    BlocListener<DynamicCrudBloc, DynamicCrudState>(
                      listenWhen: (previous, current) => !current.isWorking,
                      listener: (context, state) async {
                        if (state.error.isEmpty) {
                          if (stateUi.screenType != ScreenType.compact) {
                            switch (state.accion) {
                              case DynamicCrudBloc
                                  .blocOnModificarDataDynamicCrud:
                                if ((state.data[EnvironmentApiRest.idServer] ??
                                        '') !=
                                    (registroSeleccionado[EnvironmentApiRest
                                            .idServer] ??
                                        '')) {
                                  setState(() {
                                    registroSeleccionado = {...state.data};
                                  });
                                  context.read<ProduccionPrimariaBloc>().add(
                                    OnLeeCertificadoProduccionPrimaria(
                                      idProduccionPrimaria:
                                          registroSeleccionado[EnvironmentApiRest
                                              .idServer],
                                    ),
                                  );
                                } else {
                                  await context.customPush(
                                    Gorouter.fichaProduccionPrimaria,
                                    extra: (
                                      context.read<DynamicCrudBloc>(),
                                      context.read<StreamDataBloc>(),
                                    ),
                                  );
                                  if (context.mounted) {
                                    final ruta = context
                                        .read<MenuBloc>()
                                        .state
                                        .rutaActual;
                                    if (ruta !=
                                        Gorouter.adminProduccionPrimaria) {
                                      context.read<MenuBloc>().add(
                                        OnSeleccionMenuEvent(
                                          rutaActual:
                                              Gorouter.adminProduccionPrimaria,
                                        ),
                                      );
                                    }
                                  }
                                }
                                break;
                            }
                            if (context.mounted) {
                              accionesComunesDynamicCrud(
                                state.accion,
                                state.paginado.toJson(),
                                context,
                              );
                            }
                          } else {
                            registroSeleccionado = {};
                            if (state.accion ==
                                DynamicCrudBloc
                                    .blocOnModificarDataDynamicCrud) {
                              await context.customPush(
                                Gorouter.fichaProduccionPrimaria,
                                extra: (
                                  context.read<DynamicCrudBloc>(),
                                  context.read<StreamDataBloc>(),
                                ),
                              );
                              if (context.mounted) {
                                final ruta = context
                                    .read<MenuBloc>()
                                    .state
                                    .rutaActual;
                                if (ruta != Gorouter.adminProduccionPrimaria) {
                                  context.read<MenuBloc>().add(
                                    OnSeleccionMenuEvent(
                                      rutaActual:
                                          Gorouter.adminProduccionPrimaria,
                                    ),
                                  );
                                }
                              }
                            }
                            if (context.mounted) {
                              accionesComunesDynamicCrud(
                                state.accion,
                                state.paginado.toJson(),
                                context,
                              );
                            }
                          }
                        } else {
                          context.read<NotificacionesBloc>().add(
                            OnNuevaNotificacionEvent(
                              nuevaNotificacion: Notificacion(
                                titulo: 'Error',
                                descripcion: state.error,
                                tipoNotificacion: TipoNotificacion.error,
                              ),
                            ),
                          );
                        }
                      },
                      child: Container(),
                    ),
                  ],
                  child: BlocBuilder<WizardBloc, WizardState>(
                    builder: (context, stateWizard) =>
                        BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
                          builder: (context, state) {
                            if (state.screenType == ScreenType.expanded ||
                                state.screenType == ScreenType.medium) {
                              return _VistaWeb(
                                widget: widget,
                                mostrarBotonCertificado:
                                    registroSeleccionado.isNotEmpty,
                              );
                            }
                            return _VistaMobile(
                              widget: widget,
                              wizardState: stateWizard,
                              params: widget.paramsConsulta,
                            );
                          },
                        ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}
class _VistaWeb extends StatefulWidget {
  const _VistaWeb({
    required this.widget,
    required this.mostrarBotonCertificado,
  });
  final AdminProduccionPrimaria widget;
  final bool mostrarBotonCertificado;
  @override
  State<_VistaWeb> createState() => _VistaWebState();
}
class _VistaWebState extends State<_VistaWeb> {
  @override
  void initState() {
    context.read<DynamicCrudBloc>().add(
      OnEstablecerColeccionDynamicCrud(
        coleccion: widget.widget.coleccion,
        idFuncionBackend: widget.widget.idFuncionBackend,
      ),
    );
    context.read<ProduccionPrimariaBloc>().add(
      OnInitCertificadoProduccionPrimaria(),
    );
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WizardBloc, WizardState>(
      builder: (context, wizardState) {
        return BlocConsumer<ProduccionPrimariaBloc, ProduccionPrimariaState>(
          listenWhen: (previous, current) => !current.isWorking,
          listener: (context, state) {
            if (state.error.isEmpty) {
              if (state.accion ==
                  ProduccionPrimariaBloc
                      .blocOnInitCertificadoProduccionPrimaria) {
                context.read<ProduccionPrimariaBloc>().add(
                  OnObtenerLstProduccionPrimaria(),
                );
              }
            }
          },
          builder: (context, stateProduccionPrimaria) {
            return BlocBuilder<AuthBloc, AuthState>(
              builder: (context, stateAuth) {
                return BlocBuilder<DynamicCrudBloc, DynamicCrudState>(
                  builder: (context, stateDynamicCrud) {
                    return Stack(
                      alignment: Alignment.center,
                      fit: StackFit.expand,
                      children: [
                        TablaProduccionPrimaria(
                          mostrarBotonReportes: widget.mostrarBotonCertificado,
                          btnReportes: Padding(
                            padding: const EdgeInsets.only(right: 10),
                            child: stateProduccionPrimaria.isWorking
                                ? _CargandoInformacion()
                                : _buildButtonVisualizarPdf(
                                    stateCertificado: stateProduccionPrimaria,
                                    onPressed: () => _visualizarPdf(
                                      stateProduccionPrimaria,
                                      context,
                                      stateProduccionPrimaria,
                                      stateAuth,
                                    ),
                                  ),
                          ),
                          titulo:
                              wizardState.data[EnvironmentApiRest
                                  .data]?['titulo'] ??
                              '',
                          subtitulo:
                              wizardState.data[EnvironmentApiRest
                                  .data]?['descripcion'] ??
                              '',
                          onModificaRegistro: (p0) {
                            context.read<DynamicCrudBloc>().add(
                              OnModificarDataDynamicCrud(
                                key: TipoId.idServer.name,
                                value: p0,
                              ),
                            );
                          },
                          onAgregaRegistro: () {
                            context.read<DynamicCrudBloc>().add(
                              OnNuevaDataDynamicCrud(),
                            );
                          },
                        ),
                        if (stateProduccionPrimaria.isWorking ||
                            wizardState.isWorking ||
                            stateDynamicCrud.isWorking)
                          Container(
                            color: Theme.of(
                              context,
                            ).scaffoldBackgroundColor.withValues(alpha: 0.5),
                            child: LoadingWidget(
                              descripcion: 'Cargando aguarde un momento...',
                            ),
                          ),
                      ],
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
  CustomButton _buildButtonVisualizarPdf({
    required ProduccionPrimariaState stateCertificado,
    required Function() onPressed,
  }) => CustomButton(
    anchoBoton: 150,
    maxHeight: 40,
    textoBoton: _buildTituloBoton(stateCertificado),
    onPressed: onPressed,
  );
  void _visualizarPdf(
    ProduccionPrimariaState stateCertificado,
    BuildContext context,
    ProduccionPrimariaState state,
    AuthState stateAuth,
  ) {
    if (stateCertificado.poseeCertificadoFirmada) {
      context.read<VisualizadorBloc>().add(
        OnIniciaCarga(
          urlArchivo: stateCertificado.urlCertificadoFirmada,
          tituloPdf: stateCertificado.nombreCertificadoFirmada,
        ),
      );
    } else {
      context.read<ProduccionPrimariaBloc>().add(
        OnGeneracionCertificado(
          idColeccionAuth: stateAuth.idColeccionAuth,
          idProduccionPrimaria: state.data[EnvironmentApiRest.idServer],
        ),
      );
    }
  }
  String _buildTituloBoton(ProduccionPrimariaState stateCertificado) =>
      stateCertificado.poseeCertificadoFirmada
      ? 'Visualizar Certificado'
      : 'Generar Certificado';
}
class _CargandoInformacion extends StatelessWidget {
  const _CargandoInformacion();
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 100,
      height: 35,
      padding: EdgeInsets.symmetric(vertical: 7, horizontal: 42),
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
    );
  }
}
class _VistaMobile extends StatefulWidget {
  const _VistaMobile({
    required this.widget,
    required this.wizardState,
    required this.params,
  });
  final AdminProduccionPrimaria widget;
  final WizardState wizardState;
  final Map<String, dynamic> params;
  @override
  State<_VistaMobile> createState() => _VistaMobileState();
}
class _VistaMobileState extends State<_VistaMobile> {
  @override
  void initState() {
    context.read<DynamicCrudBloc>().add(
      OnEstablecerColeccionDynamicCrud(
        coleccion: widget.widget.coleccion,
        idFuncionBackend: widget.widget.idFuncionBackend,
      ),
    );
    context.read<ProduccionPrimariaBloc>().add(
      OnInitCertificadoProduccionPrimaria(),
    );
    super.initState();
  }
  List<CardListaElementos> _cargarItems(
    List<Map<String, dynamic>> lstData,
    ProduccionPrimariaState state,
    AuthState stateAuth,
  ) {
    List<CardListaElementos> items = [];
    for (var partida in lstData) {
      Map<String, dynamic> data = partida[EnvironmentApiRest.data];
      bool poseeCertificadoFirmada =
          data['fechaVencimiento'] != null && data['fechaVencimiento'] != '';
      items.add(
        CardListaElementos(
          color: kIsWeb ? ThemeCDM.colorBlanco : ThemeCDM.colorFondoMarron,
          titulo: _cargarNombrePartida(data),
          contenido: [],
          isPieTarjeta: true,
          ocultarFiltroFecha: true,
          onTapBotonPieTarjeta: () {
            if (state.isWorking) return;
            context.read<DynamicCrudBloc>().add(
              OnModificarDataDynamicCrud(
                key: TipoId.idServer.name,
                value: partida[EnvironmentApiRest.idServer],
              ),
            );
          },
          onBtnReportes: () {
            if (state.isWorking) return;
            if (poseeCertificadoFirmada) {
              context.read<ProduccionPrimariaBloc>().add(
                OnLeeCertificadoProduccionPrimaria(
                  idProduccionPrimaria: partida[EnvironmentApiRest.idServer],
                ),
              );
            } else {
              context.read<ProduccionPrimariaBloc>().add(
                OnGeneracionCertificado(
                  idColeccionAuth: stateAuth.idColeccionAuth,
                  idProduccionPrimaria: partida[EnvironmentApiRest.idServer],
                ),
              );
            }
          },
          textoBotonReporte: poseeCertificadoFirmada
              ? 'Visualizar Certificado'
              : 'Generar Certificado',
        ),
      );
    }
    return items;
  }
  Row contenidoCartListaElementos({
    required String titulo,
    required String descripcion,
  }) {
    return Row(
      children: [
        TextWidget.textMedium(texto: titulo),
        Flexible(child: TextWidget.titleSmall(texto: descripcion)),
      ],
    );
  }
  String _cargarNombrePartida(Map<String, dynamic> data) {
    String nombrePartida = '';
    if (data.isNotEmpty) {
      if (data.containsKey(
        Environment.produccionPrimariaIdPartidaInmobiliariaDynamic,
      )) {
        nombrePartida =
            data[Environment.produccionPrimariaIdPartidaInmobiliariaDynamic];
      }
    }
    return nombrePartida;
  }
  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProduccionPrimariaBloc, ProduccionPrimariaState>(
      listenWhen: (previous, current) => !current.isWorking,
      listener: (context, state) {
        if (state.error.isEmpty) {
          if (state.accion ==
              ProduccionPrimariaBloc.blocOnInitCertificadoProduccionPrimaria) {
            context.read<ProduccionPrimariaBloc>().add(
              OnObtenerLstProduccionPrimaria(),
            );
          }
          if (state.accion ==
              ProduccionPrimariaBloc.blocOnLeeCertificadoProduccionPrimaria) {
            context.read<VisualizadorBloc>().add(
              OnIniciaCarga(
                urlArchivo: state.urlCertificadoFirmada,
                tituloPdf: state.nombreCertificadoFirmada,
              ),
            );
          }
        }
      },
      builder: (context, state) {
        return BlocBuilder<AuthBloc, AuthState>(
          builder: (context, stateAuth) {
            return BlocBuilder<DynamicCrudBloc, DynamicCrudState>(
              builder: (context, stateDynamicCrud) {
                return widget.wizardState.isWorking
                    ? LoadingWidget(
                        descripcion: 'Cargando producción primaria...',
                      )
                    : Scaffold(
                        appBar: AppBarSyncButton(),
                        body: Stack(
                          alignment: Alignment.center,
                          fit: StackFit.expand,
                          children: [
                            ListaDeElementos(
                              lstElementos: _cargarItems(
                                state.lstData,
                                state,
                                stateAuth,
                              ),
                            ),
                            if (_condicionIsWorking(state, stateDynamicCrud))
                              Container(
                                color: Theme.of(context).scaffoldBackgroundColor
                                    .withValues(alpha: 0.9),
                                child: LoadingWidget(
                                  descripcion: 'Cargando aguarde un momento...',
                                ),
                              ),
                            if (!state.isWorking && state.lstData.isEmpty)
                              ListaVaciaView(),
                          ],
                        ),
                      );
              },
            );
          },
        );
      },
    );
  }
  bool _condicionIsWorking(
    ProduccionPrimariaState stateCertificado,
    DynamicCrudState stateDynamicCrud,
  ) {
    return stateDynamicCrud.isWorking || stateCertificado.isWorking;
  }
}
