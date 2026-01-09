import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/dynamic_crud/dynamic_crud_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/socket/socket_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/stream_data/stream_data_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/wizard/wizard_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/dynamic_list_widget.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:flutter_utils_providers/flutter_utils_providers.dart';
import 'package:view_ui_flutter/bloc/menu/menu_bloc.dart';
import 'package:view_ui_flutter/bloc/notificaciones/notificaciones_bloc.dart';
import 'package:view_ui_flutter/models/notificacion.dart';
import 'package:view_ui_flutter/widgets/widgets.dart';
import 'package:yerba_mate_app/bloc/presentacion_ddjj/presentacion_ddjj_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/visualizador/visualizador_bloc.dart';
import 'package:yerba_mate_app/global/theme.dart';
import 'package:yerba_mate_app/router/go_router.dart';
import 'package:yerba_mate_app/widgets/appbar_con_sincronizar_mobile.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/custom_button.dart';
import 'package:yerba_mate_app/widgets/lista_vacia_view.dart';
import 'package:yerba_mate_app/widgets/listas_elementos/lista_de_elementos_mobile.dart';
class AdminDDJJProductorPrimario extends StatefulWidget {
  const AdminDDJJProductorPrimario(
      {super.key,
      required this.coleccion,
      required this.idFuncionBackend,
      required this.paramsConsulta,
      required this.modoBuscador});
  final String coleccion;
  final String idFuncionBackend;
  final Map<String, dynamic> paramsConsulta;
  final bool modoBuscador;
  @override
  State<AdminDDJJProductorPrimario> createState() =>
      _AdminDDJJProductorPrimarioState();
}
class _AdminDDJJProductorPrimarioState
    extends State<AdminDDJJProductorPrimario> {
  Map<String, dynamic> registroSeleccionado = <String, dynamic>{};
  @override
  void initState() {
    final bloc = context.read<DynamicCrudBloc>();
    if (widget.modoBuscador ||
        bloc.state.esquema.isEmpty ||
        widget.coleccion != bloc.state.coleccion) {
      bloc.add(OnEstablecerColeccionDynamicCrud(
          coleccion: widget.coleccion,
          idFuncionBackend: widget.idFuncionBackend));
    }
    super.initState();
  }
  @override
  void didUpdateWidget(covariant AdminDDJJProductorPrimario oldWidget) {
    if (oldWidget.coleccion != widget.coleccion) {
      context.read<DynamicCrudBloc>().add(OnEstablecerColeccionDynamicCrud(
          coleccion: widget.coleccion,
          idFuncionBackend: widget.idFuncionBackend));
    }
    super.didUpdateWidget(oldWidget);
  }
  void accionesComunesDynamicCrud(
      String accion, Map<String, dynamic> paginado, BuildContext context) {
    switch (accion) {
      case DynamicCrudBloc.blocOnNuevaDataDynamicCrud:
        setState(() {
          registroSeleccionado = {};
        });
        context.customPush(
          Gorouter.fichaDDJJProductorPrimario,
          extra: (
            context.read<DynamicCrudBloc>(),
            context.read<StreamDataBloc>()
          ),
        );
        break;
      case DynamicCrudBloc.blocOnValidarDataDynamicCrud:
        context.read<DynamicCrudBloc>().add(OnGuardarDataDynamicCrud());
        break;
      case DynamicCrudBloc.blocOnEstablecerColeccionDynamicCrud:
      case DynamicCrudBloc.blocOnGuardarDataDynamicCrud:
        context.read<DynamicCrudBloc>().add(OnObtenerDataDynamicCrud(
              operador: OperadorLogicoMongo.and,
              avanPage: AvanPage.none,
              params: {...paginado, ...widget.paramsConsulta},
            ));
        if (accion == DynamicCrudBloc.blocOnGuardarDataDynamicCrud) {
          context.read<NotificacionesBloc>().add(OnNuevaNotificacionEvent(
                nuevaNotificacion: Notificacion(
                  titulo: 'Guardado',
                  descripcion: 'Se guardaron los datos correctamente',
                ),
              ));
          if (Navigator.canPop(context)) {
            context.customPop(Gorouter.adminDDJJProductorPrimario);
            context.read<MenuBloc>().add(OnSeleccionMenuEvent(
                rutaActual: Gorouter.adminDDJJProductorPrimario));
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
                            ruta == Gorouter.adminDDJJProductorPrimario) {
                          context.read<DynamicCrudBloc>().add(
                              OnSincrornizarDataDynamicCrud(
                                  operador: OperadorLogicoMongo.and));
                          registroSeleccionado = {};
                        }
                      },
                    ),
                    BlocListener<PresentacionDDJJBloc, PresentacionDDJJState>(
                        listenWhen: (previous, current) => !current.isWorking,
                        listener: (context, state) {
                          if (state.error.isEmpty) {
                            if (state.accion ==
                                PresentacionDDJJBloc
                                    .blocOnGeneracionCertificado) {
                              setState(() {
                                registroSeleccionado = {};
                              });
                              context
                                  .read<DynamicCrudBloc>()
                                  .add(OnObtenerDataDynamicCrud(
                                    operador: OperadorLogicoMongo.and,
                                    avanPage: AvanPage.none,
                                    params: {
                                      ...stateDynamic.paginado.toJson(),
                                      ...widget.paramsConsulta
                                    },
                                  ));
                              context.read<VisualizadorBloc>().add(OnIniciaCarga(
                                  urlArchivo: state.urlCertificadoFirmada,
                                  tituloPdf:
                                      'Certificado de Estimación Anual de producción'));
                            }
                          }
                        }),
                    BlocListener<DynamicCrudBloc, DynamicCrudState>(
                        listenWhen: (previous, current) => !current.isWorking,
                        listener: (context, state) {
                          if (state.error.isEmpty) {
                            if (stateUi.screenType != ScreenType.compact) {
                              switch (state.accion) {
                                case DynamicCrudBloc
                                      .blocOnModificarDataDynamicCrud:
                                  if ((state.data[
                                              EnvironmentApiRest.idServer] ??
                                          '') !=
                                      (registroSeleccionado[
                                              EnvironmentApiRest.idServer] ??
                                          '')) {
                                    setState(() {
                                      registroSeleccionado = {...state.data};
                                    });
                                    context.read<PresentacionDDJJBloc>().add(
                                        OnLeeDDJJProduccionPrimaria(
                                            idDdjjProductorPrimario:
                                                registroSeleccionado[
                                                    EnvironmentApiRest
                                                        .idServer]));
                                  } else {
                                    context.customPush(
                                      Gorouter.fichaDDJJProductorPrimario,
                                      extra: (
                                        context.read<DynamicCrudBloc>(),
                                        context.read<StreamDataBloc>()
                                      ),
                                    );
                                  }
                                  break;
                              }
                              accionesComunesDynamicCrud(state.accion,
                                  state.paginado.toJson(), context);
                            } else {
                              registroSeleccionado = {};
                              if (state.accion ==
                                  DynamicCrudBloc
                                      .blocOnModificarDataDynamicCrud) {
                                context.customPush(
                                  Gorouter.fichaDDJJProductorPrimario,
                                  extra: (
                                    context.read<DynamicCrudBloc>(),
                                    context.read<StreamDataBloc>()
                                  ),
                                );
                              }
                              accionesComunesDynamicCrud(state.accion,
                                  state.paginado.toJson(), context);
                            }
                          } else {
                            context
                                .read<NotificacionesBloc>()
                                .add(OnNuevaNotificacionEvent(
                                    nuevaNotificacion: Notificacion(
                                  titulo: 'Error',
                                  descripcion: state.error,
                                  tipoNotificacion: TipoNotificacion.error,
                                )));
                          }
                        })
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
                                  registroSeleccionado.isNotEmpty);
                        }
                        return _VistaMobile(
                            widget: widget,
                            wizardState: stateWizard,
                            params: widget.paramsConsulta);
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
  const _VistaWeb(
      {required this.widget, required this.mostrarBotonCertificado});
  final AdminDDJJProductorPrimario widget;
  final bool mostrarBotonCertificado;
  @override
  State<_VistaWeb> createState() => _VistaWebState();
}
class _VistaWebState extends State<_VistaWeb> {
  @override
  void initState() {
    context.read<DynamicCrudBloc>().add(OnEstablecerColeccionDynamicCrud(
        coleccion: widget.widget.coleccion,
        idFuncionBackend: widget.widget.idFuncionBackend));
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WizardBloc, WizardState>(
      builder: (context, wizardState) {
        return BlocBuilder<PresentacionDDJJBloc, PresentacionDDJJState>(
          builder: (context, stateDDJJ) {
            return BlocBuilder<DynamicCrudBloc, DynamicCrudState>(
              builder: (context, state) {
                return Stack(
                  alignment: Alignment.center,
                  fit: StackFit.expand,
                  children: [
                    DinamicListWidget(
                        mostrarBotonReportes: widget.mostrarBotonCertificado,
                        btnReportes: Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: stateDDJJ.isWorking
                              ? _CargandoInformacion()
                              : _buildButtonVisualizarPdf(
                                  stateDDJJ: stateDDJJ,
                                  onPressed: () =>
                                      _visualizaPdf(stateDDJJ, context, state)),
                        ),
                        consultaPersonalizada: {},
                        titulo: wizardState.data[EnvironmentApiRest.data]
                                ?['titulo'] ??
                            '',
                        subtitulo: wizardState.data[EnvironmentApiRest.data]
                                ?['descripcion'] ??
                            '',
                        onModificaRegistro: (p0) {
                          context.read<DynamicCrudBloc>().add(
                              OnModificarDataDynamicCrud(
                                  key: TipoId.idServer.name, value: p0));
                        },
                        onAgregaRegistro: () {
                          context
                              .read<DynamicCrudBloc>()
                              .add(OnNuevaDataDynamicCrud());
                        },
                        coleccion: widget.widget.coleccion,
                        modoBuscador: widget.widget.modoBuscador),
                    if (state.isWorking ||
                        wizardState.isWorking ||
                        stateDDJJ.isWorking)
                      Container(
                        color: Theme.of(context)
                            .scaffoldBackgroundColor
                            .withValues(alpha: 0.5),
                        child: LoadingWidget(
                          descripcion: 'Cargando aguarde un momento...',
                        ),
                      )
                  ],
                );
              },
            );
          },
        );
      },
    );
  }
  CustomButton _buildButtonVisualizarPdf({
    required PresentacionDDJJState stateDDJJ,
    required Function() onPressed,
  }) =>
      CustomButton(
          anchoBoton: 150,
          maxHeight: 40,
          textoBoton: _buildTituloBoton(stateDDJJ),
          onPressed: onPressed);
  void _visualizaPdf(PresentacionDDJJState stateDDJJ, BuildContext context,
      DynamicCrudState state) {
    if (stateDDJJ.poseeDeclaracionDDJJFirmada) {
      context.read<VisualizadorBloc>().add(OnIniciaCarga(
          urlArchivo: stateDDJJ.urlCertificadoFirmada,
          tituloPdf: 'Certificado de Estimación Anual de producción'));
    } else {
      context.read<PresentacionDDJJBloc>().add(OnGeneracionCertificado(
          idDdjjProductorPrimario: state.data[EnvironmentApiRest.idServer]));
    }
  }
  String _buildTituloBoton(PresentacionDDJJState stateDDJJ) =>
      stateDDJJ.poseeDeclaracionDDJJFirmada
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
        child:
            CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5));
  }
}
class _VistaMobile extends StatefulWidget {
  const _VistaMobile(
      {required this.widget, required this.wizardState, required this.params});
  final AdminDDJJProductorPrimario widget;
  final WizardState wizardState;
  final Map<String, dynamic> params;
  @override
  State<_VistaMobile> createState() => _VistaMobileState();
}
class _VistaMobileState extends State<_VistaMobile> {
  bool showPdf = false;
  @override
  void initState() {
    context.read<DynamicCrudBloc>().add(OnEstablecerColeccionDynamicCrud(
        coleccion: widget.widget.coleccion,
        idFuncionBackend: widget.widget.idFuncionBackend));
    super.initState();
  }
  List<CardListaElementos> _cargarItems(
      List<Map<String, dynamic>> lstData, PresentacionDDJJState state) {
    List<CardListaElementos> items = [];
    String idRegistroVisualizacion =
        state.data[EnvironmentApiRest.idServer] ?? '';
    for (var partida in lstData) {
      Map<String, dynamic> data = partida[EnvironmentApiRest.data];
      bool enVisualizacion =
          partida[EnvironmentApiRest.idServer] == idRegistroVisualizacion;
      bool poseeCertificadoFirmada = state.poseeDeclaracionDDJJFirmada;
      items.add(
        CardListaElementos(
          color: kIsWeb ? ThemeCDM.colorBlanco : ThemeCDM.colorFondoMarron,
          contenido: [
            Row(
              children: [
                TextWidget.textMedium(texto: 'Año: '),
                Flexible(
                    child: TextWidget.titleSmall(
                        tipoFuente: FontWeight.bold,
                        colorTextoDark: Colors.black,
                        colorTextoLight: Colors.black,
                        texto: _obtenerDescripcion(data, 'anoDDJJ'))),
              ],
            ),
            Row(
              children: [
                TextWidget.textMedium(texto: 'Nro° RENSPA: '),
                Flexible(
                    child: TextWidget.titleSmall(
                        tipoFuente: FontWeight.bold,
                        colorTextoDark: Colors.black,
                        colorTextoLight: Colors.black,
                        texto: _obtenerDescripcion(data, 'numeroRENSPA'))),
              ],
            ),
            Row(
              children: [
                TextWidget.textMedium(texto: 'Internet: '),
                Flexible(
                    child: TextWidget.titleSmall(
                        tipoFuente: FontWeight.bold,
                        colorTextoDark: Colors.black,
                        colorTextoLight: Colors.black,
                        texto: _obtenerDescripcion(data,
                            'accesoInternet${EnvironmentApiRest.dynamicValue}'))),
              ],
            ),
            Row(
              spacing: 4,
              children: [
                TextWidget.textMedium(texto: 'Agua: '),
                Flexible(
                    child: TextWidget.titleSmall(
                        tipoFuente: FontWeight.bold,
                        colorTextoDark: Colors.black,
                        colorTextoLight: Colors.black,
                        maxlineas: 3,
                        texto: _obtenerDescripcion(data,
                            'idAccesoAgua${EnvironmentApiRest.dynamicValue}'))),
              ],
            ),
          ],
          isPieTarjeta: true,
          onTapBotonPieTarjeta: () {
            if (state.isWorking) return;
            context.read<DynamicCrudBloc>().add(OnModificarDataDynamicCrud(
                key: TipoId.idServer.name,
                value: partida[EnvironmentApiRest.idServer]));
          },
          onBtnReportes: () {
            if (state.isWorking) return;
            if (!enVisualizacion) {
              context.read<PresentacionDDJJBloc>().add(
                  OnLeeDDJJProduccionPrimaria(
                      idDdjjProductorPrimario:
                          partida[EnvironmentApiRest.idServer]));
            } else {
              if (poseeCertificadoFirmada) {
                context.read<VisualizadorBloc>().add(OnIniciaCarga(
                    urlArchivo: state.urlCertificadoFirmada,
                    tituloPdf: 'Certificado de Producción Primaria'));
              } else {
                context.read<PresentacionDDJJBloc>().add(
                    OnGeneracionCertificado(
                        idDdjjProductorPrimario:
                            partida[EnvironmentApiRest.idServer]));
              }
            }
          },
          textoBotonReporte: !enVisualizacion
              ? 'Certificado'
              : poseeCertificadoFirmada
                  ? 'Visualizar Certificado'
                  : 'Generar Certificado',
        ),
      );
    }
    return items;
  }
  String _obtenerDescripcion(Map<String, dynamic> data, String clave) {
    String titulo =
        '${FlutterUtilsProvider.determinaValorCampo(FlutterUtilsProvider.descomponerKey(clave), data)}';
    return titulo;
  }
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PresentacionDDJJBloc, PresentacionDDJJState>(
      builder: (context, state) {
        return BlocBuilder<DynamicCrudBloc, DynamicCrudState>(
          builder: (context, stateDynamicCrud) {
            return widget.wizardState.isWorking
                ? LoadingWidget(
                    descripcion: 'Cargando ddjj productor primario...',
                  )
                : Scaffold(
                    appBar: AppBarSyncButton(),
                    body: Stack(
                      alignment: Alignment.center,
                      fit: StackFit.expand,
                      children: [
                        ListaDeElementos(
                          lstElementos:
                              _cargarItems(stateDynamicCrud.lstData, state),
                        ),
                        if (_condicionIsWorking(state, stateDynamicCrud))
                          Container(
                            color: Theme.of(context)
                                .scaffoldBackgroundColor
                                .withValues(alpha: 0.9),
                            child: LoadingWidget(
                              descripcion: 'Cargando aguarde un momento...',
                            ),
                          ),
                        if (!stateDynamicCrud.isWorking &&
                            stateDynamicCrud.lstData.isEmpty)
                          ListaVaciaView()
                      ],
                    ),
                  );
          },
        );
      },
    );
  }
  bool _condicionIsWorking(
      PresentacionDDJJState stateDDJJ, DynamicCrudState stateDynamicCrud) {
    return stateDynamicCrud.isWorking || stateDDJJ.isWorking;
  }
}
