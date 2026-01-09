import 'package:auth_api_rest_mobile/bloc/auth/auth_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_data_cloud_provider/flutter_data_cloud_provider.dart';
import 'package:view_ui_flutter/models/item_model.dart';
import 'package:view_ui_flutter/widgets/textfield/textfield_widget.dart';
import 'package:yerba_mate_app/bloc/navegacion/navegacion_bloc.dart';
import 'package:yerba_mate_app/router/go_router.dart';
import 'package:yerba_mate_app/router/go_router_model.dart';
import 'package:yerba_mate_app/utils/utils_ui.dart';
import 'package:yerba_mate_app/view/home_page.dart';
import 'package:yerba_mate_app/widgets/custom_text_widget.dart';
class SearchBarMobile extends StatefulWidget {
  const SearchBarMobile({super.key});
  @override
  State<SearchBarMobile> createState() => _SearchBarMobileState();
}
class _SearchBarMobileState extends State<SearchBarMobile> {
  String? idItemSeleccionado;
  List<ItemModel> items = [];
  List<ItemModel> itemsFiltrados = [];
  ItemModel selectedItem = const ItemModel(idItem: '', descripcionItem: '');
  final controller = TextEditingController();
  final focusNode = FocusNode();
  int indiceFoco = -1;
  @override
  void initState() {
    super.initState();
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
    });
  }
  @override
  void dispose() {
    controller.dispose();
    focusNode.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return BlocConsumer<NavegacionBloc, NavegacionState>(
          listenWhen: (previous, current) => !current.isWorking,
          listener: (context, state) => _listenerBlocNavegacion(state),
          builder: (context, stateNavegacion) {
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
                    onChanged: (value) => setState(() {
                      indiceFoco = -1;
                      idItemSeleccionado = null;
                      itemsFiltrados = items
                          .where((item) => item.descripcionItem
                              .toLowerCase()
                              .contains(controller.text.toLowerCase()))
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
                            .where((item) => item.descripcionItem
                                .toLowerCase()
                                .contains(controller.text.toLowerCase()))
                            .map((item) {
                          bool isSelected = item.idItem == idItemSeleccionado;
                          return ListTile(
                            title: Text(
                              item.descripcionItem,
                              style: TextStyle(
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                            onTap: () => _onTapListTile(
                              stateNavegacion: stateNavegacion,
                              item: item,
                              stateAuth: stateAuth,
                            ),
                            selected: isSelected,
                          );
                        }).toList(),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
  void _onTapListTile(
      {required NavegacionState stateNavegacion,
      required ItemModel item,
      required AuthState stateAuth}) {
    setState(() {
      selectedItem = item;
      idItemSeleccionado = item.idItem;
      FocusScope.of(context).unfocus();
      final selectedRouteItem = _buscaRutaPorTitulo(
        stateNavegacion.menu,
        selectedItem.idItem,
        selectedItem.descripcionItem,
      );
      if (selectedRouteItem.path.isNotEmpty) {
        context.read<NavegacionBloc>().add(OnSeleccionaRuta(
              ruta: selectedRouteItem,
            ));
        String coleccion = VistasApp.values
            .firstWhere(
              (element) => element.idFormulario == selectedRouteItem.id,
              orElse: () => VistasApp.defaultValue,
            )
            .coleccion;
        BuildItemMenuState.eventosBlocOnInit(
          usuario: stateAuth.usuarioAuth,
          path: selectedRouteItem.path,
          context: context,
        );
        context.customGo(
          selectedRouteItem.path,
          extra: (coleccion, ''),
        );
        Navigator.of(context).pop();
      } else {
        CloudDb.logDebug('No se encontró la ruta seleccionada.');
      }
    });
  }
  void _listenerBlocNavegacion(NavegacionState state) {
    if (state.error.isEmpty && state.accion == 'onSeleccionaRuta') {
      setState(() {
        idItemSeleccionado =
            state.rutaActual.path.isNotEmpty ? state.rutaActual.path : null;
        selectedItem = items.firstWhere(
          (item) => item.idItem == idItemSeleccionado,
          orElse: () => const ItemModel(),
        );
      });
    }
  }
  List<RouteItem> _aplanarRoutes(List<RouteModel> routes) {
    List<RouteItem> result = [];
    for (var route in routes) {
      if (route is RouteItem) {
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
        if (found.path.isNotEmpty) {
          return found;
        }
      }
    }
    return RouteItem(titulo: '', path: '', descripcion: '');
  }
}
