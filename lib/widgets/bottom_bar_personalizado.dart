import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/socket/socket_bloc.dart';
import 'package:view_ui_flutter/bloc/menu/menu_bloc.dart';
import 'package:view_ui_flutter/widgets/widgets.dart';
import 'package:yerba_mate_app/global/theme.dart';
import 'package:yerba_mate_app/router/go_router.dart';
class FloatingBottomNavBar extends StatefulWidget {
  final int currentIndex;
  const FloatingBottomNavBar({super.key, required this.currentIndex});
  @override
  State<FloatingBottomNavBar> createState() => _FloatingBottomNavBarState();
}
class _FloatingBottomNavBarState extends State<FloatingBottomNavBar> {
  int getIndexFromRoute(String ruta) {
    switch (ruta) {
      case Gorouter.inicio:
        return 0;
      case Gorouter.notificationCeTYMMobile:
        return 1;
      case Gorouter.procesosIndustriales:
        return 2;
      case Gorouter.masOpcionesView:
        return 3;
      default:
        return 0;
    }
  }
  void navigateTo(BuildContext context, String ruta) {
    final int index = getIndexFromRoute(ruta);
    context.read<MenuBloc>().add(
      OnSeleccionMenuEvent(menuSeleccionado: index, rutaActual: ruta),
    );
    if (index == 1) {
      context.read<SocketBloc>().add(const InitSocketEvent());
    }
    context.customGo(ruta);
  }
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 40),
      height: 65,
      decoration: BoxDecoration(
        color: ThemeCDM
            .colorAzulCeTYM,
        borderRadius: BorderRadius.circular(30),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 4)),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Flexible(
            child: _buildNavItem(
              icon: Icons.home_outlined,
              ruta: Gorouter.inicio,
              context: context,
            ),
          ),
          Flexible(
            child: _buildNavItem(
              icon: Icons.notifications,
              ruta: Gorouter.notificationCeTYMMobile,
              context: context,
            ),
          ),
          Flexible(
            child: _buildNavItem(
              icon: Icons.factory_outlined,
              ruta: Gorouter.procesosIndustriales,
              context: context,
            ),
          ),
          Flexible(
            child: _buildNavItem(
              icon: Icons.menu_outlined,
              ruta: Gorouter.masOpcionesView,
              context: context,
            ),
          ),
        ],
      ),
    );
  }
  Positioned _dotIndicatedNotification() {
    return Positioned(
      top: 1,
      right: 1,
      child: CircleAvatar(radius: 4, backgroundColor: ThemeCDM.colorRojo),
    );
  }
  Widget _buildNavItem({
    required IconData icon,
    required String ruta,
    required BuildContext context,
  }) {
    final int index = getIndexFromRoute(ruta);
    final bool isSelected = index == widget.currentIndex;
    return BlocBuilder<SocketBloc, SocketState>(
      builder: (context, stateSocket) {
        return InkWellWidget(
          onTap: () => navigateTo(context, ruta),
          child: AnimatedContainer(
            duration: Duration(milliseconds: 500),
            curve: Curves.easeOutCubic,
            constraints: BoxConstraints(
              maxWidth: 65,
              minWidth: 50,
              maxHeight: 60,
              minHeight: 50,
            ),
            decoration: isSelected
                ? const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  )
                : null,
            alignment: Alignment.center,
            child: TweenAnimationBuilder<double>(
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeInOut,
              tween: Tween<double>(
                begin: isSelected ? 28 : 45,
                end: isSelected ? 45 : 28,
              ),
              builder: (context, value, _) {
                return Stack(
                  children: [
                    Icon(
                      icon,
                      size: value,
                      color: isSelected
                          ? ThemeCDM.colorAzulCeTYM
                          : Colors.white,
                    ),
                    if (stateSocket.mensajesSinLeer > 0 && index == 1)
                      _dotIndicatedNotification(),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }
}
