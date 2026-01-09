import 'package:auth_api_rest_mobile/bloc/auth/auth_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/custom_text_widget.dart';
import 'package:flutter_data_cloud_provider/flutter_data_cloud_provider.dart';
import 'package:view_ui_flutter/models/item_model.dart';
import 'package:view_ui_flutter/widgets/widgets.dart';
import 'package:yerba_mate_app/bloc/navegacion/navegacion_bloc.dart';
import 'package:yerba_mate_app/global/theme.dart';
import 'package:yerba_mate_app/router/go_router.dart';
import 'package:yerba_mate_app/router/go_router_model.dart';
import 'package:yerba_mate_app/utils/utils_ui.dart';
import 'package:yerba_mate_app/view/home_page.dart';
class NavigationRailExpandedView extends StatefulWidget {
  const NavigationRailExpandedView({
    super.key,
    required this.destinos,
    required this.backgroundColor,
    this.onClick,
    required this.onExpanded,
    required this.elevation,
  });
  final List<RouteModel> destinos;
  final Color backgroundColor;
  final double elevation;
  final Function(int index)? onClick;
  final Function(bool) onExpanded;
  @override
  State<NavigationRailExpandedView> createState() =>
      _NavigationRailExpandedViewState();
}
class _NavigationRailExpandedViewState extends State<NavigationRailExpandedView>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  bool _isExpanded = false;
  bool isMediumView = false;
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _animation = Tween<double>(begin: 85, end: 250).animate(_controller)
      ..addListener(_handleAnimation);
  }
  void _handleAnimation() {
    bool newState = _animation.value > 150;
    if (newState != _isExpanded) {
      setState(() {
        _isExpanded = newState;
        widget.onExpanded(newState);
      });
    }
  }
  @override
  Widget build(BuildContext context) {
    if (widget.destinos.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        return AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return Container(
                width: _animation.value,
                decoration: BoxDecoration(boxShadow: [
                  BoxShadow(
                    color:
                        Theme.of(context).disabledColor.withValues(alpha: 0.1),
                    blurRadius: widget.elevation,
                    offset: const Offset(2, 0),
                  ),
                ], color: widget.backgroundColor),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _popUpBusquedaApartados(context),
                    SizedBox(height: 10),
                    _iconoHomeView(context),
                    Divider(),
                    Flexible(child: _buildMenuItems(constraints)),
                  ],
                ));
          },
        );
      },
    );
  }
  Widget _buildMenuItems(BoxConstraints constraints) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        return ListView.builder(
          itemCount: widget.destinos.length,
          itemBuilder: (context, index) {
            final destino = widget.destinos[index];
            if (destino is RouteGroup &&
                (destino.views.isEmpty ||
                    !destino.views.any((e) =>
                        e is RouteItem &&
                        UtilsUi.rutaHabilitada(
                            ruta: e.path, usuarioAuth: state.usuarioAuth)))) {
              return const SizedBox.shrink();
            }
            return InkWellWidget(
              onTap: () => widget.onClick?.call(index),
              child: NavigationRailCustomItem(
                leadingIcon: Icon(
                  destino.icono,
                  color: ThemeCDM.colorVerdeOscuroCeTYM,
                  size: 32,
                ),
                title: destino.titulo,
              ),
            );
          },
        );
      },
    );
  }
  Padding _popUpBusquedaApartados(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: FloatingActionButton(
        backgroundColor: ThemeCDM.colorAzulCeTYM,
        elevation: 1,
        onPressed: () => showDialog(
          context: context,
          builder: (context) => DropdownApartados(),
        ),
        child: Icon(
          Icons.search,
          color: Colors.white,
          size: 32,
        ),
      ),
    );
  }
  InkWellWidget _iconoHomeView(BuildContext context) {
    return InkWellWidget(
        onTap: () => context.customGo(Gorouter.inicio),
        child: _IconItemNavigationRail(
            leadingIcon: Icon(
              Icons.home,
              color: ThemeCDM.colorVerdeOscuroCeTYM,
              size: 32,
            ),
            title: 'Inicio',
            isHovered: false));
  }
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
class DropdownApartados extends StatefulWidget {
  const DropdownApartados({
    super.key,
  });
  @override
  State<DropdownApartados> createState() => _DropdownApartadosState();
}
class _DropdownApartadosState extends State<DropdownApartados>
    with SingleTickerProviderStateMixin {
  String? idItemSeleccionado;
  List<ItemModel> items = [];
  List<ItemModel> itemsFiltrados = [];
  ItemModel selectedItem = const ItemModel(idItem: '', descripcionItem: '');
  final controller = TextEditingController();
  final focusNode = FocusNode();
  late AnimationController controllerAnimacion;
  late Animation<double> expandir;
  int indiceFoco = -1;
  @override
  void initState() {
    super.initState();
    controllerAnimacion = AnimationController(
      duration: const Duration(milliseconds: 250),
      vsync: this,
    );
    expandir = Tween<double>(begin: 0, end: 1).animate(controllerAnimacion);
    final stateNavegacion = context.read<NavegacionBloc>().state;
    final stateAuth = context.read<AuthBloc>().state;
    final currentRouteId = stateNavegacion.rutaActual.path;
    idItemSeleccionado = currentRouteId.isNotEmpty ? currentRouteId : null;
    items = _aplanarRoutes(stateNavegacion.menu)
        .where((e) => UtilsUi.rutaHabilitada(
            ruta: e.path, usuarioAuth: stateAuth.usuarioAuth))
        .map((routeItem) {
      return ItemModel(
        idItem: routeItem.id,
        descripcionItem: routeItem.titulo,
      );
    }).toList();
    items.sort((a, b) => a.descripcionItem.compareTo(b.descripcionItem));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FocusScope.of(context).requestFocus(focusNode);
      controllerAnimacion.forward();
    });
  }
  @override
  void dispose() {
    controller.dispose();
    focusNode.dispose();
    controllerAnimacion.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constrains) {
      return AnimatedBuilder(
          animation: controllerAnimacion,
          builder: (context, widget) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Material(
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: EdgeInsets.only(top: 20),
                    width: constrains.maxWidth * 0.4,
                    height:
                        ((constrains.maxHeight * 0.43) * expandir.value) + 150,
                    child: BlocListener<NavegacionBloc, NavegacionState>(
                      listenWhen: (previous, current) => !current.isWorking,
                      listener: (context, state) {
                        if (state.error.isEmpty) {
                          if (state.accion == 'onSeleccionaRuta') {
                            setState(() {
                              idItemSeleccionado =
                                  state.rutaActual.path.isNotEmpty
                                      ? state.rutaActual.path
                                      : null;
                              selectedItem = items.firstWhere(
                                  (item) => item.idItem == idItemSeleccionado,
                                  orElse: () {
                                return const ItemModel();
                              });
                            });
                          }
                        }
                      },
                      child: BlocBuilder<NavegacionBloc, NavegacionState>(
                        builder: (context, state) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                  padding: const EdgeInsets.only(left: 12),
                                  child: CustomTextWidget(
                                    'Apartados',
                                    baseFontSize: 30,
                                    minFontSize: 25,
                                    maxFontSize: 30,
                                    bold: true,
                                    color: Colors.black,
                                  )),
                              Container(
                                padding: const EdgeInsets.all(10),
                                child: TextfieldWidget.texto(
                                  focusNode: focusNode,
                                  controller: controller,
                                  onChanged: (p0) => setState(() {
                                    indiceFoco = -1;
                                    idItemSeleccionado = null;
                                    itemsFiltrados = items
                                        .where((item) => item.descripcionItem
                                            .toLowerCase()
                                            .contains(
                                                controller.text.toLowerCase()))
                                        .toList();
                                  }),
                                ),
                              ),
                              Flexible(
                                child: BlocBuilder<AuthBloc, AuthState>(
                                  builder: (context, stateAuth) {
                                    return ListView(
                                      shrinkWrap: true,
                                      children: items
                                          .where(
                                        (item) => item.descripcionItem
                                            .toLowerCase()
                                            .contains(
                                                controller.text.toLowerCase()),
                                      )
                                          .map((item) {
                                        bool isSelected =
                                            item.idItem == idItemSeleccionado;
                                        return ListTile(
                                          title: Text(item.descripcionItem,
                                              style: TextStyle(
                                                  fontWeight: isSelected
                                                      ? FontWeight.bold
                                                      : FontWeight.normal)),
                                          onTap: () {
                                            setState(() {
                                              selectedItem = item;
                                              idItemSeleccionado = item.idItem;
                                              FocusScope.of(context).unfocus();
                                              final selectedRouteItem =
                                                  _buscaRutaPorTitulo(
                                                state.menu,
                                                selectedItem.idItem,
                                                selectedItem.descripcionItem,
                                              );
                                              if (selectedRouteItem.path !=
                                                  '') {
                                                context
                                                    .read<NavegacionBloc>()
                                                    .add(
                                                      OnSeleccionaRuta(
                                                          ruta:
                                                              selectedRouteItem),
                                                    );
                                                String coleccion = VistasApp
                                                    .values
                                                    .firstWhere(
                                                        (element) =>
                                                            element
                                                                .idFormulario ==
                                                            selectedRouteItem
                                                                .id,
                                                        orElse: () => VistasApp
                                                            .defaultValue)
                                                    .coleccion;
                                                BuildItemMenuState
                                                    .eventosBlocOnInit(
                                                        usuario: stateAuth
                                                            .usuarioAuth,
                                                        path: selectedRouteItem
                                                            .path,
                                                        context: context);
                                                context.customGo(
                                                    selectedRouteItem.path,
                                                    extra: (coleccion, ''));
                                                Navigator.of(context).pop();
                                              } else {
                                                CloudDb.logDebug(
                                                    'No se encontró la ruta seleccionada.');
                                              }
                                            });
                                          },
                                          selected: isSelected,
                                        );
                                      }).toList(),
                                    );
                                  },
                                ),
                              )
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ],
            );
          });
    });
  }
  List<RouteItem> _aplanarRoutes(List<RouteModel> routes) {
    List<RouteItem> result = [];
    Set<String> idsEncontrados = {};
    for (var route in routes) {
      if (route is RouteItem) {
        idsEncontrados.add(route.path);
        result.add(route);
      } else if (route is RouteGroup) {
        result.addAll(_aplanarRoutes(route.views));
      }
    }
    return result;
  }
  RouteItem _buscaRutaPorTitulo(
      List<RouteModel> routes, String id, String descripcion) {
    for (var route in routes) {
      if (route is RouteItem &&
          ((route.id == id || route.path == id) &&
              descripcion == route.titulo)) {
        return route;
      } else if (route is RouteGroup) {
        final found = _buscaRutaPorTitulo(route.views, id, descripcion);
        if (found.path != '') {
          return found;
        }
      }
    }
    return RouteItem(titulo: '', path: '', descripcion: '');
  }
}
class NavigationRailCustomItem extends StatefulWidget {
  final Icon leadingIcon;
  final String title;
  const NavigationRailCustomItem({
    super.key,
    required this.leadingIcon,
    required this.title,
  });
  @override
  State<NavigationRailCustomItem> createState() =>
      _NavigationRailCustomItemState();
}
class _NavigationRailCustomItemState extends State<NavigationRailCustomItem> {
  bool _isHovered = false;
  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => _setHoverState(true),
      onExit: (_) => _setHoverState(false),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 10),
        alignment: Alignment.center,
        child: _IconItemNavigationRail(
          isHovered: _isHovered,
          leadingIcon: widget.leadingIcon,
          title: widget.title,
        ),
      ),
    );
  }
  void _setHoverState(bool isHovered) {
    setState(() => _isHovered = isHovered);
  }
}
class _IconItemNavigationRail extends StatelessWidget {
  const _IconItemNavigationRail(
      {required this.leadingIcon,
      required this.title,
      required this.isHovered});
  final Widget leadingIcon;
  final String title;
  final bool isHovered;
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [_buildLeadingIcon(), _buildTitle()],
    );
  }
  TextWidget _buildTitle() {
    return TextWidget.textSmall(
      maxlineas: 3,
      texto: title,
      colorTextoDark:
          isHovered ? ThemeCDM.colorVerdeOscuroCeTYM : Colors.black54,
      colorTextoLight:
          isHovered ? ThemeCDM.colorVerdeOscuroCeTYM : Colors.black54,
    );
  }
  Container _buildLeadingIcon() {
    return Container(
        padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 15),
        decoration: BoxDecoration(
            color: isHovered
                ? ThemeCDM.colorVerdeClaroCeTYM.withValues(alpha: 0.2)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(15)),
        child: leadingIcon);
  }
}
