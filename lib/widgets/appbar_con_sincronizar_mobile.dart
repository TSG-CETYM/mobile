import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/dynamic_crud/dynamic_crud_bloc.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:go_router/go_router.dart';
import 'package:view_ui_flutter/bloc/menu/menu_bloc.dart';
import 'package:view_ui_flutter/global/environment_view.dart';
import 'package:view_ui_flutter/widgets/widgets.dart';
import 'package:yerba_mate_app/global/theme.dart';
import 'package:yerba_mate_app/router/go_router.dart';
import 'package:yerba_mate_app/utils/utils_ui.dart';
class AppBarSyncButton extends StatefulWidget implements PreferredSizeWidget {
  const AppBarSyncButton({super.key});
  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
  @override
  State<AppBarSyncButton> createState() => _AppBarSyncButtonState();
}
class _AppBarSyncButtonState extends State<AppBarSyncButton> {
  List<String> _ruta = [];
  @override
  void initState() {
    super.initState();
    _ruta = [
      ...Rutas.navegacionPorRuta(context.read<MenuBloc>().state.rutaActual)
    ];
    if (_ruta.isNotEmpty) {
      _ruta = [
        ..._ruta.expand((e) => [e, ' > ']).toList()..removeLast()
      ];
    }
  }
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: AppBar(
        title: _buildTitleAppBar(),
        actions: [_syncButton(context)],
      ),
    );
  }
  BlocConsumer<MenuBloc, MenuState> _buildTitleAppBar() {
    return BlocConsumer<MenuBloc, MenuState>(
      listenWhen: (previous, current) =>
          previous.rutaActual != current.rutaActual,
      listener: (_, state) => _listenerMenuBloc(state),
      builder: (context, stateMenu) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            _iconBack(context),
            _title(stateMenu),
          ],
        );
      },
    );
  }
  void _listenerMenuBloc(MenuState state) {
    if (state.accion == EnvironmentView.onSeleccionMenuEvent) {
      setState(() {
        _ruta = Rutas.navegacionPorRuta(state.rutaActual);
        if (_ruta.isNotEmpty) {
          _ruta = [
            ..._ruta.expand((e) => [e, ' > ']).toList()..removeLast()
          ];
        }
      });
    }
  }
  Expanded _title(MenuState stateMenu) {
    return Expanded(
      child: Text(
        Rutas.tituloPorRuta(stateMenu.rutaActual),
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 23,
        ),
      ),
    );
  }
  IconButton _iconBack(BuildContext context) {
    return IconButton(
      icon: Icon(UtilsUi.isIOS() ? Icons.arrow_back_ios : Icons.arrow_back),
      onPressed: () => _ejecutaVolverVistaAnterior(),
    );
  }
  void _ejecutaVolverVistaAnterior() {
    if (_ruta.isNotEmpty && _ruta.length > 2) {
      final previousRouteIndex = _ruta.length - 3;
      Rutas ruta = Rutas.values
          .firstWhere((element) => element.ruta == _ruta[previousRouteIndex]);
      if (ruta.isAdminView) {
        if (context.canPop()) {
          context.customPop(Gorouter.inicio);
          context
              .read<MenuBloc>()
              .add(OnSeleccionMenuEvent(rutaActual: ruta.ruta));
        } else {
          context.customGo(Gorouter.inicio);
        }
      } else {
        context.customGo(_ruta[previousRouteIndex]);
      }
    }
  }
  InkWellWidget _syncButton(BuildContext context) => InkWellWidget(
        onTap: () => _ejecutaSincronizar(),
        child: Padding(
          padding: const EdgeInsets.only(right: 12),
          child: Icon(
            Icons.sync,
            color: ThemeCDM.colorVerdeClaroCeTYM.withValues(alpha: .3),
          ),
        ),
      );
  void _ejecutaSincronizar() => context.read<DynamicCrudBloc>().add(
        OnSincrornizarDataDynamicCrud(
          operador: OperadorLogicoMongo.and,
          consultaPersonalizada: const {},
        ),
      );
}
