import 'package:auth_api_rest_mobile/bloc/auth/auth_bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:go_router/go_router.dart';
import 'package:view_ui_flutter/bloc/menu/menu_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:view_ui_flutter/global/environment_view.dart';
import 'package:yerba_mate_app/bloc/liquidacion/liquidacion_bloc.dart';
import 'package:yerba_mate_app/bloc/navegacion/navegacion_bloc.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/cosecha_hv/cosecha_hv_bloc.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/envasado/envasado_bloc.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/estacionamiento_ymc_fin_bloc/estacionamiento_ymc_fin_bloc.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/estacionamiento_ymc_inicio_bloc/estacionamiento_ymc_inicio_bloc.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/molienda/molienda_bloc.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/pesaje_bascula/pesaje_bascula_bloc.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/pesaje_hv/pesaje_hv_bloc.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/sapeco_secado_canchado_bloc/sapeco_secado_canchado_bloc.dart';
import 'package:yerba_mate_app/global/theme.dart';
import 'package:yerba_mate_app/router/go_router.dart';
import 'package:yerba_mate_app/router/go_router_model.dart';
import 'package:yerba_mate_app/utils/utils_ui.dart';
import 'package:yerba_mate_app/widgets/bottom_bar_personalizado.dart';
import 'package:yerba_mate_app/widgets/navegacion/navigation_rail.dart';
class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.child});
  final Widget child;
  @override
  State<HomePage> createState() => _HomePageState();
}
class _HomePageState extends State<HomePage> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.mounted) {
      UtilsUi.determinarTipoPantalla(
        context,
        callback: (ScreenType screenType, Color color) {
          context.read<InfoUiAppBloc>().add(
            OnEstablecerTipoPantalla(screenType, color),
          );
        },
      );
    }
  }
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
      builder: (context, state) {
        return BlocBuilder<MenuBloc, MenuState>(
          builder: (context, stateMenu) {
            return Scaffold(
              backgroundColor: state.screenType == ScreenType.compact
                  ? Theme.of(context).colorScheme.onPrimary
                  : Theme.of(context).scaffoldBackgroundColor,
              appBar:
                  (state.screenType == ScreenType.compact &&
                      rutasSinAppBar(stateMenu))
                  ? AppBar(title: _RutaActual())
                  : null,
              body: SafeArea(
                child: Center(
                  child: LayoutBuilder(
                    builder: (context, constains) {
                      switch (state.screenType) {
                        case ScreenType.compact:
                          return HomePageMobile(child: widget.child);
                        default:
                          return HomePageWeb(child: widget.child);
                      }
                    },
                  ),
                ),
              ),
              floatingActionButton: _buildBottomNavigationBar(state, stateMenu),
              floatingActionButtonLocation:
                  FloatingActionButtonLocation.centerFloat,
            );
          },
        );
      },
    );
  }
  Visibility _buildBottomNavigationBar(
    InfoUiAppState state,
    MenuState stateMenu,
  ) {
    return Visibility(
      visible: isCompactView(state) && rutasConBottomNavBar(stateMenu),
      child: FloatingBottomNavBar(currentIndex: stateMenu.menuSeleccionado),
    );
  }
  bool isCompactView(InfoUiAppState stateUI) {
    return stateUI.screenType == ScreenType.compact;
  }
  bool rutasConBottomNavBar(MenuState stateMenu) {
    switch (stateMenu.rutaActual) {
      case Gorouter.inicio:
      case Gorouter.notificationCeTYMMobile:
      case Gorouter.procesosIndustriales:
      case Gorouter.masOpcionesView:
        return true;
      default:
        return false;
    }
  }
  bool rutasSinAppBar(MenuState stateMenu) {
    switch (stateMenu.rutaActual) {
      case Gorouter.inicio:
      case Gorouter.adminDeposito:
      case Gorouter.adminDDJJProductorPrimario:
      case Gorouter.adminPartidaInmobiliaria:
      case Gorouter.adminPlantaProcesamiento:
      case Gorouter.adminProduccionPrimaria:
      case Gorouter.listaTransaccionVenta:
        return false;
      default:
        return true;
    }
  }
}
class _RutaActual extends StatefulWidget {
  const _RutaActual();
  @override
  State<_RutaActual> createState() => _RutaActualState();
}
class _RutaActualState extends State<_RutaActual> {
  List<String> _ruta = [];
  @override
  void initState() {
    _ruta = [
      ...Rutas.navegacionPorRuta(context.read<MenuBloc>().state.rutaActual),
    ];
    if (_ruta.isNotEmpty) {
      _ruta = [
        ..._ruta.expand((e) => [e, ' > ']).toList()..removeLast(),
      ];
    }
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    return BlocConsumer<MenuBloc, MenuState>(
      listener: (context, state) {
        if (state.accion == EnvironmentView.onSeleccionMenuEvent) {
          setState(() {
            _ruta = Rutas.navegacionPorRuta(state.rutaActual);
            if (_ruta.isNotEmpty) {
              _ruta = [
                ..._ruta.expand((e) => [e, ' > ']).toList()..removeLast(),
              ];
            }
          });
        }
      },
      builder: (context, state) => BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
        builder: (context, stateUi) {
          return SafeArea(
            child: stateUi.screenType == ScreenType.compact
                ? _vistaMobile(state, context)
                : _vistaWeb(context),
          );
        },
      ),
    );
  }
  Row _vistaMobile(MenuState state, BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        IconButton(
          icon: Icon(UtilsUi.isIOS() ? Icons.arrow_back_ios : Icons.arrow_back),
          onPressed: () {
            if (_ruta.isNotEmpty && _ruta.length > 2) {
              final previousRouteIndex = _ruta.length - 3;
              Rutas ruta = Rutas.values.firstWhere(
                (element) => element.ruta == _ruta[previousRouteIndex],
              );
              if (ruta.isAdminView) {
                if (context.canPop()) {
                  context.customPop(Gorouter.inicio);
                  context.read<MenuBloc>().add(
                    OnSeleccionMenuEvent(rutaActual: ruta.ruta),
                  );
                } else {
                  context.customGo(Gorouter.inicio);
                }
              } else {
                context.customGo(_ruta[previousRouteIndex]);
              }
            }
          },
        ),
        Expanded(
          child: Text(
            Rutas.tituloPorRuta(state.rutaActual),
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 23),
          ),
        ),
      ],
    );
  }
  RichText _vistaWeb(BuildContext context) {
    return RichText(
      text: TextSpan(
        children: [
          for (int i = 0; i < _ruta.length; i++)
            TextSpan(
              text: i % 2 == 0 ? Rutas.tituloPorRuta(_ruta[i]) : _ruta[i],
              recognizer: (i % 2 == 0 && i != _ruta.length - 1)
                  ? (TapGestureRecognizer()
                      ..onTap = () {
                        final path = _ruta[i];
                        Rutas ruta = Rutas.values.firstWhere(
                          (element) => element.ruta == path,
                        );
                        if (ruta.isAdminView) {
                          if (context.canPop()) {
                            context.customPop(Gorouter.inicio);
                            context.read<MenuBloc>().add(
                              OnSeleccionMenuEvent(rutaActual: ruta.ruta),
                            );
                          } else {
                            context.customGo(Gorouter.inicio);
                          }
                        } else {
                          context.customGo(path);
                        }
                      })
                  : null,
              style: TextStyle(
                color: i == _ruta.length - 1
                    ? Theme.of(context).primaryColor
                    : ThemeCDM.colorMarron,
                fontWeight: i == _ruta.length - 1
                    ? FontWeight.bold
                    : FontWeight.normal,
                fontSize: 27,
              ),
            ),
        ],
      ),
    );
  }
}
class HomePageMobile extends StatelessWidget {
  const HomePageMobile({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    return child;
  }
}
class HomePageWeb extends StatefulWidget {
  const HomePageWeb({super.key, required this.child});
  final Widget child;
  @override
  State<HomePageWeb> createState() => _HomePageWebState();
}
class _HomePageWebState extends State<HomePageWeb> {
  int selectedIndex = 0;
  int hoverItem = -1;
  bool isExpandedView = false;
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MenuBloc, MenuState>(
      builder: (context, stateMenu) {
        return BlocBuilder<NavegacionBloc, NavegacionState>(
          builder: (context, stateNavegacion) {
            return LayoutBuilder(
              builder: (context, constrains) {
                return Stack(
                  children: [
                    Row(
                      children: [
                        SizedBox(
                          height: constrains.maxHeight,
                          child: NavigationRailExpandedView(
                            elevation: 2,
                            destinos: stateNavegacion.menu,
                            backgroundColor: Colors.white,
                            onClick: (index) {
                              setState(() {
                                hoverItem = index;
                              });
                            },
                            onExpanded: (value) {
                              setState(() {
                                hoverItem = -1;
                                isExpandedView = value;
                              });
                            },
                          ),
                        ),
                        VerticalDivider(color: Colors.grey[100]),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(
                              top: 20,
                              left: 20,
                              right: 20,
                              bottom: 5,
                            ),
                            child: Column(
                              spacing: 20,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: _RutaActual(),
                                ),
                                Flexible(child: widget.child),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (hoverItem >= 0) ...{
                      Positioned(
                        left: isExpandedView ? 245 : 80,
                        child: MouseRegion(
                          onEnter: (_) {
                            if (hoverItem >= 0) {
                              setState(() {
                                hoverItem = -1;
                              });
                            }
                          },
                          child: Container(
                            alignment: Alignment.centerLeft,
                            color: Colors.black.withValues(alpha: 0.2),
                            width: constrains.maxWidth,
                            height: constrains.maxHeight,
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(
                          left: isExpandedView ? 245 : 80,
                        ),
                        child: Stack(
                          children: [
                            if (!kIsWeb)
                              GestureDetector(
                                onTap: () {
                                  setState(() {
                                    hoverItem = -1;
                                  });
                                },
                                child: Container(
                                  width: constrains.maxWidth,
                                  color: Colors.transparent,
                                ),
                              ),
                            Container(
                              decoration: decoracionSubMenu(context),
                              width: 240,
                              height: constrains.maxHeight,
                              child: _SubMenu(
                                subMenu: stateNavegacion.menu[hoverItem],
                              ),
                            ),
                          ],
                        ),
                      ),
                    },
                  ],
                );
              },
            );
          },
        );
      },
    );
  }
  BoxDecoration decoracionSubMenu(BuildContext context) {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: const BorderRadius.only(
        topRight: Radius.circular(10.0),
        bottomRight: Radius.circular(
          10.0,
        ),
      ),
    );
  }
}
class _SubMenu extends StatelessWidget {
  const _SubMenu({required this.subMenu});
  final RouteModel subMenu;
  @override
  Widget build(BuildContext context) {
    bool isMenu = subMenu is RouteGroup;
    late RouteGroup grupo;
    if (isMenu) {
      grupo = subMenu as RouteGroup;
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListTile(
          title: Text(
            subMenu.titulo,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        if (isMenu)
          Flexible(
            child: ListView(
              children: grupo.views
                  .map((e) => _BuildItemMenu(item: e))
                  .toList(),
            ),
          ),
      ],
    );
  }
}
class _BuildItemMenu extends StatefulWidget {
  const _BuildItemMenu({required this.item});
  final RouteModel item;
  @override
  State<_BuildItemMenu> createState() => BuildItemMenuState();
}
class BuildItemMenuState extends State<_BuildItemMenu> {
  bool isExpanded = false;
  @override
  Widget build(BuildContext context) {
    bool isMenu = widget.item is RouteGroup;
    late RouteGroup grupo;
    late RouteItem item;
    if (isMenu) {
      grupo = widget.item as RouteGroup;
    } else {
      item = widget.item as RouteItem;
    }
    return !isMenu
        ? _buildRouteITem(item)
        : ExpansionPanelList(
            elevation: 0,
            expandedHeaderPadding: EdgeInsets.zero,
            expandIconColor: isMenu
                ? ThemeCDM.colorPrimario
                : Colors.transparent,
            expansionCallback: _expandirMenu,
            children: [
              ExpansionPanel(
                backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                canTapOnHeader: true,
                isExpanded: isExpanded,
                headerBuilder: (BuildContext context, bool isExpanded) {
                  return ListTile(
                    leading: Icon(
                      IconData(
                        grupo.icono.codePoint,
                        fontFamily: 'MaterialIcons',
                        matchTextDirection: grupo.icono.matchTextDirection,
                      ),
                      color: Theme.of(context).primaryColor,
                    ),
                    title: Text(grupo.titulo),
                  );
                },
                body: Column(
                  children: grupo.views
                      .map(
                        (e) => e is RouteGroup
                            ? Padding(
                                padding: const EdgeInsets.only(left: 30),
                                child: _BuildItemMenu(item: e),
                              )
                            : Padding(
                                padding: const EdgeInsets.only(left: 30),
                                child: _buildRouteITem(e as RouteItem),
                              ),
                      )
                      .toList(),
                ),
              ),
            ],
          );
  }
  Widget _buildRouteITem(RouteItem i) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        return Visibility(
          visible: UtilsUi.rutaHabilitada(
            ruta: i.path,
            usuarioAuth: state.usuarioAuth,
          ),
          child: Tooltip(
            message: i.descripcion,
            child: Padding(
              padding: const EdgeInsets.only(top: 3, right: 5),
              child: ListTile(
                onTap: () {
                  context.read<NavegacionBloc>().add(
                    OnSeleccionaRuta(ruta: i, isFichaView: false),
                  );
                  final coleccion = VistasApp.values
                      .firstWhere(
                        (element) => element.idFormulario == i.id,
                        orElse: () =>
                            VistasApp.defaultValue,
                      )
                      .coleccion;
                  eventosBlocOnInit(
                    path: i.path,
                    context: context,
                    usuario: state.usuarioAuth,
                  );
                  context.customGo(i.path, extra: (coleccion, ''));
                },
                trailing: Icon(
                  Icons.arrow_forward,
                  color: Theme.of(context).primaryColor,
                ),
                title: Text(i.titulo),
              ),
            ),
          ),
        );
      },
    );
  }
  static void eventosBlocOnInit({
    required String path,
    required BuildContext context,
    required Map<String, dynamic> usuario,
  }) {
    switch (path) {
      case Gorouter.seleccionTipoPesaje:
        context.read<PesajeHvBloc>().add(OnNuevoPesajeHv(usuarioAuth: usuario));
      case Gorouter.loteHojaVerdeSapecadoSecadoCanchado:
        context.read<SapecoSecadoCanchadoBloc>().add(
          OnInitSapecoSecadoCanchado(),
        );
      case Gorouter.seleccionLstPesajes:
        context.read<EstacionamientoYmcInicioBloc>().add(
          OnInitEstacionamientoYmcInicio(),
        );
      case Gorouter.seleccionEstacionamientoInicio:
        context.read<EstacionamientoYmcFinBloc>().add(
          OnInitEstacionamientoYmcFin(),
        );
      case Gorouter.filtroParaMolienda:
        context.read<MoliendaBloc>().add(OnInitMolienda());
      case Gorouter.filtroParaEnvasado:
        context.read<EnvasadoBloc>().add(OnInitEnvasado());
      case Gorouter.misLotesYerba:
        context.read<CosechaHvBloc>().add(OnInitCosechaHv(usuario));
      case Gorouter.listaTransaccionVenta || Gorouter.misLiquidaciones:
        context.read<LiquidacionBloc>().add(OnInitLiquidacion(usuario));
      case Gorouter.adminPesajeBascula:
        context.read<PesajeBasculaBloc>().add(
          OnInitPesajeBascula(
            idRegistroPesaje: '',
            isObtieneHistorialRegistroPesaje: false,
          ),
        );
      case Gorouter.historialRegistroPesajeBascula:
        context.read<PesajeBasculaBloc>().add(
          OnInitPesajeBascula(
            isObtieneHistorialRegistroPesaje: true,
            idRegistroPesaje: '',
          ),
        );
        break;
      default:
    }
  }
  void _expandirMenu(int index, bool isExpanded) {
    setState(() {
      this.isExpanded = isExpanded;
    });
  }
}
