import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/dynamic_crud/dynamic_crud_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/wizard/wizard_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/dynamic_list_widget.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/pull_to_load_more.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:view_ui_flutter/widgets/loading/loading_widget.dart';
import 'package:view_ui_flutter/widgets/text/text_widget.dart';
import 'package:yerba_mate_app/bloc/bloc_listenner_dynamic_crud.dart';
import 'package:yerba_mate_app/bloc/mis_auditorias/mis_auditorias_bloc.dart';
import 'package:yerba_mate_app/global/theme.dart';
import 'package:yerba_mate_app/router/go_router.dart';
import 'package:yerba_mate_app/view/vistas/mis_auditorias/mis_auditorias.dart';
import 'package:yerba_mate_app/widgets/appbar_con_sincronizar_mobile.dart';
import 'package:yerba_mate_app/widgets/estado_fichas/card_estado_fichas.dart';
import 'package:yerba_mate_app/widgets/estado_fichas/estado_auditoria_boton.dart';
import 'package:yerba_mate_app/widgets/lista_vacia_view.dart';
import 'package:yerba_mate_app/widgets/listas_elementos/lista_de_elementos_mobile.dart';
class AdminDeposito extends StatefulWidget {
  const AdminDeposito({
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
  State<AdminDeposito> createState() => _AdminDepositoState();
}
class _AdminDepositoState extends State<AdminDeposito> {
  @override
  void initState() {
    final bloc = context.read<DynamicCrudBloc>();
    if (widget.modoBuscador ||
        bloc.state.esquema.isEmpty ||
        widget.coleccion != bloc.state.coleccion) {
      bloc.add(
        OnEstablecerColeccionDynamicCrud(
          coleccion: widget.coleccion,
          idFuncionBackend: widget.idFuncionBackend,
        ),
      );
    }
    super.initState();
  }
  @override
  void didUpdateWidget(covariant AdminDeposito oldWidget) {
    if (oldWidget.coleccion != widget.coleccion) {
      context.read<DynamicCrudBloc>().add(
        OnEstablecerColeccionDynamicCrud(
          coleccion: widget.coleccion,
          idFuncionBackend: widget.idFuncionBackend,
        ),
      );
    }
    super.didUpdateWidget(oldWidget);
  }
  @override
  Widget build(BuildContext context) {
    return BlocListener<MisAuditoriasBloc, MisAuditoriasState>(
      listenWhen: (previous, current) => !current.isWorking,
      listener: (context, state) async {
        if (state.error.isEmpty) {
          if (state.accion ==
                  MisAuditoriasBloc.blocOnVerificaSiPoseeAuditoriaActiva &&
              state.data.isNotEmpty) {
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
                    context: context,
                    data: state.data,
                  ),
                  auditoria: state.data,
                ),
              ),
            );
          }
        }
      },
      child: BlocListener<DynamicCrudBloc, DynamicCrudState>(
        listenWhen: (previous, current) => !current.isWorking,
        listener: (context, state) =>
            BlocListennerDynamicCrud.listennersBlocDynamic(
              rutaLista: Gorouter.adminDeposito,
              context: context,
              state: state,
              paramsConsulta: widget.paramsConsulta,
              rutaFicha: Gorouter.fichaDeposito,
            ),
        child: BlocBuilder<WizardBloc, WizardState>(
          builder: (context, stateWizard) =>
              BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
                builder: (context, state) {
                  if (state.screenType == ScreenType.expanded ||
                      state.screenType == ScreenType.medium) {
                    return _VistaWeb(widget: widget);
                  }
                  return _VistaMobile(widget: widget, wizardState: stateWizard);
                },
              ),
        ),
      ),
    );
  }
}
class _VistaWeb extends StatefulWidget {
  const _VistaWeb({required this.widget});
  final AdminDeposito widget;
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
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WizardBloc, WizardState>(
      builder: (context, wizardState) {
        return BlocBuilder<DynamicCrudBloc, DynamicCrudState>(
          builder: (context, state) {
            return BlocBuilder<DynamicCrudBloc, DynamicCrudState>(
              builder: (context, state) {
                return Stack(
                  alignment: Alignment.center,
                  fit: StackFit.expand,
                  children: [
                    DinamicListWidget(
                      consultaPersonalizada: {},
                      titulo:
                          wizardState.data[EnvironmentApiRest
                              .data]?['titulo'] ??
                          '',
                      subtitulo:
                          wizardState.data[EnvironmentApiRest
                              .data]?['descripcion'] ??
                          '',
                      onModificaRegistro: (p0) {
                        context.read<MisAuditoriasBloc>().add(
                          OnObtieneUltimoHistorialRegistro(idRegistro: p0),
                        );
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
                      coleccion: widget.widget.coleccion,
                      modoBuscador: widget.widget.modoBuscador,
                    ),
                    if (state.isWorking || wizardState.isWorking)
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
  }
}
class _VistaMobile extends StatefulWidget {
  const _VistaMobile({required this.widget, required this.wizardState});
  final AdminDeposito widget;
  final WizardState wizardState;
  @override
  State<_VistaMobile> createState() => _VistaMobileState();
}
class _VistaMobileState extends State<_VistaMobile> {
  final _scrollController = ScrollController();
  List<Map<String, dynamic>> _accumulatedData = [];
  int _currentPage = 0;
  @override
  void initState() {
    context.read<DynamicCrudBloc>().add(
      OnEstablecerColeccionDynamicCrud(
        coleccion: widget.widget.coleccion,
        idFuncionBackend: widget.widget.idFuncionBackend,
      ),
    );
    super.initState();
  }
  List<Widget> _cargarItems(List<Map<String, dynamic>> lstData) {
    List<Widget> items = [];
    for (var deposito in lstData) {
      items.add(_CardListaElementos(deposito: deposito));
    }
    return items;
  }
  @override
  Widget build(BuildContext context) {
    return BlocConsumer<DynamicCrudBloc, DynamicCrudState>(
      listener: (context, stateDynamicCrud) {
        if (!stateDynamicCrud.isWorking) {
          if (stateDynamicCrud.accion ==
                  DynamicCrudBloc.blocOnSincrornizarDataDynamicCrud ||
              stateDynamicCrud.accion ==
                  DynamicCrudBloc.blocOnEstablecerColeccionDynamicCrud) {
            setState(() {
              _accumulatedData = [];
              _currentPage = 0;
            });
          }
          else if (stateDynamicCrud.accion ==
              DynamicCrudBloc.blocOnObtenerDataDynamicCrud) {
            setState(() {
              final currentSkip = stateDynamicCrud.paginado.skip;
              if (currentSkip == 0) {
                _accumulatedData = List.from(stateDynamicCrud.lstData);
                _currentPage = 0;
              } else if (currentSkip >= _currentPage) {
                _accumulatedData.addAll(stateDynamicCrud.lstData);
                _currentPage = currentSkip;
              }
            });
          }
        }
      },
      builder: (context, stateDynamicCrud) {
        return widget.wizardState.isWorking
            ? LoadingWidget(descripcion: 'Cargando depósitos...')
            : Scaffold(
                appBar: AppBarSyncButton(),
                body: Stack(
                  alignment: Alignment.center,
                  fit: StackFit.expand,
                  children: [
                    EstirarParaCargarMas(
                      scrollController: _scrollController,
                      onLoadMore: () => _onLoadMoreInfo(stateDynamicCrud),
                      isWorking: stateDynamicCrud.isWorking,
                      child: ListaDeElementos(
                        lstElementos: _cargarItems(_accumulatedData),
                      ),
                    ),
                    if (stateDynamicCrud.isWorking)
                      Container(
                        color: Theme.of(
                          context,
                        ).scaffoldBackgroundColor.withValues(alpha: 0.5),
                        child: LoadingWidget(
                          descripcion: 'Cargando aguarde un momento...',
                        ),
                      ),
                    if (!stateDynamicCrud.isWorking &&
                        stateDynamicCrud.lstData.isEmpty)
                      ListaVaciaView(),
                  ],
                ),
              );
      },
    );
  }
  void _onLoadMoreInfo(DynamicCrudState stateDynamic) =>
      context.read<DynamicCrudBloc>().add(
        OnObtenerDataDynamicCrud(
          params: {...stateDynamic.paginado.params},
          avanPage: AvanPage.up,
          operador: OperadorLogicoMongo.and,
        ),
      );
}
class _CardListaElementos extends StatefulWidget {
  final Map<String, dynamic> deposito;
  const _CardListaElementos({required this.deposito});
  @override
  State<_CardListaElementos> createState() => _CardListaElementosState();
}
class _CardListaElementosState extends State<_CardListaElementos>
    with TickerProviderStateMixin {
  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;
  bool isMostrarEstadoAuditoria = false;
  Map<String, dynamic> dataDeposito = {};
  @override
  void initState() {
    super.initState();
    dataDeposito = widget.deposito[EnvironmentApiRest.data] ?? {};
    _slideController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 300),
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
  void didUpdateWidget(covariant _CardListaElementos oldWidget) {
    if (oldWidget.deposito != widget.deposito) {
      dataDeposito = widget.deposito[EnvironmentApiRest.data] ?? {};
    }
    super.didUpdateWidget(oldWidget);
  }
  @override
  void dispose() {
    _slideController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Card(
          margin: const EdgeInsets.only(bottom: 20),
          elevation: 1,
          color: kIsWeb ? ThemeCDM.colorBlanco : ThemeCDM.colorFondoMarron,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 15),
            width: double.infinity,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: TextWidget.titleMedium(
                        texto: _cargarDescripcion(dataDeposito),
                        tipoFuente: FontWeight.bold,
                        maxlineas: 3,
                      ),
                    ),
                    EstadoAuditoriaBoton(
                      data: widget.deposito,
                      onTap: () {
                        context.read<MisAuditoriasBloc>().add(
                          OnObtieneUltimoHistorialRegistro(
                            idRegistro:
                                widget.deposito[EnvironmentApiRest.idServer],
                          ),
                        );
                        setState(() {
                          isMostrarEstadoAuditoria = !isMostrarEstadoAuditoria;
                          if (isMostrarEstadoAuditoria) {
                            _slideController.forward();
                          }
                        });
                      },
                    ),
                  ],
                ),
                TextWidget.titleSmall(
                  texto: _cargarPlantaProcesamiento(dataDeposito),
                  maxlineas: 3,
                ),
                Row(
                  children: [
                    TextWidget.textMedium(texto: 'Tamaño en M2: '),
                    Flexible(
                      child: TextWidget.titleSmall(
                        texto: _cargarTamano(dataDeposito),
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    TextWidget.textMedium(texto: 'Capacidad en Tn: '),
                    Flexible(
                      child: TextWidget.titleSmall(
                        texto: _cargarCapacidad(dataDeposito),
                      ),
                    ),
                  ],
                ),
                Flexible(child: botonPieTarjeta()),
              ],
            ),
          ),
        ),
        isMostrarEstadoAuditoria
            ? SlideTransition(
                position: _slideAnimation,
                child: CardEstadoFichas(
                  tituloTarjeta: _cargarDescripcion(dataDeposito),
                  data: widget.deposito,
                  onTapCerrar: () {
                    isMostrarEstadoAuditoria = !isMostrarEstadoAuditoria;
                    _slideController.reverse();
                  },
                ),
              )
            : SizedBox.shrink(),
      ],
    );
  }
  TextButton botonPieTarjeta() {
    return TextButton.icon(
      onPressed: () {
        context.read<DynamicCrudBloc>().add(
          OnModificarDataDynamicCrud(
            key: TipoId.idServer.name,
            value: widget.deposito[EnvironmentApiRest.idServer],
          ),
        );
      },
      icon: Icon(
        _visualizarRegistro(widget.deposito)
            ? Icons.remove_red_eye_outlined
            : Icons.edit,
        size: 20,
        color: ThemeCDM.colorVerdeOscuroCeTYM,
      ),
      label: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          _visualizarRegistro(widget.deposito) ? "Ver" : "Modificar",
          style: TextStyle(fontSize: 18, color: ThemeCDM.colorVerdeOscuroCeTYM),
        ),
      ),
    );
  }
  bool _visualizarRegistro(Map<String, dynamic> partida) {
    bool visualizar = false;
    if (partida[EnvironmentApiRest.estado] == EstadoRegistro.activo.valor ||
        partida[EnvironmentApiRest.estado] == EstadoRegistro.bloqueado.valor) {
      visualizar = true;
    }
    return visualizar;
  }
  String _cargarPlantaProcesamiento(Map<String, dynamic> data) {
    String plantaProcesamiento = '';
    if (data.isNotEmpty) {
      if (data.containsKey('idPlantaProcesamiento_dynamicValue')) {
        plantaProcesamiento = data['idPlantaProcesamiento_dynamicValue'];
      }
    }
    return plantaProcesamiento;
  }
  String _cargarDescripcion(Map<String, dynamic> data) {
    String descripcion = '';
    if (data.isNotEmpty) {
      if (data.containsKey('descripcion')) {
        descripcion = data['descripcion'];
      }
    }
    return descripcion;
  }
  String _cargarTamano(Map<String, dynamic> data) {
    String tamano = '';
    if (data.isNotEmpty) {
      if (data.containsKey('tamanoM2')) {
        tamano = '${data['tamanoM2']}';
      }
    }
    return tamano;
  }
  String _cargarCapacidad(Map<String, dynamic> data) {
    String capacidad = '';
    if (data.isNotEmpty) {
      if (data.containsKey('capacidadToneladas')) {
        capacidad = '${data['capacidadToneladas']}';
      }
    }
    return capacidad;
  }
}
