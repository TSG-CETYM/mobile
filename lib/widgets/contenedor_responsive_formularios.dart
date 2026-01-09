import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
class ContenedorResponsiveFormularios extends StatelessWidget {
  const ContenedorResponsiveFormularios({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
        builder: (context, state) {
          switch (state.screenType) {
            case ScreenType.expanded:
              return SizedBox(
                width: constraints.maxWidth * .6,
                child: child,
              );
            case ScreenType.medium:
              return SizedBox(
                width: constraints.maxWidth * .9,
                child: child,
              );
            case ScreenType.compact:
              return Container(
                color: Theme.of(context).colorScheme.onPrimary,
                width: constraints.maxWidth,
                child: child,
              );
            case ScreenType.defaultScreen || ScreenType.unknown:
              return SizedBox(
                width: constraints.maxWidth,
                child: child,
              );
          }
        },
      );
    });
  }
}
