import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:yerba_mate_app/utils/utils_ui.dart';
class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.child});
  final Widget child;
  @override
  State<LoginPage> createState() => _LoginPageState();
}
class _LoginPageState extends State<LoginPage> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.mounted) {
      UtilsUi.determinarTipoPantalla(context,
          callback: (ScreenType screenType, Color color) {
        context
            .read<InfoUiAppBloc>()
            .add(OnEstablecerTipoPantalla(screenType, color));
      });
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
        builder: (context, state) {
          return SafeArea(
            child: LayoutBuilder(builder: (context, constains) {
              switch (state.screenType) {
                case ScreenType.compact:
                  return widget.child;
                default:
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      Center(
                        child: _VistaLogin(
                          widget: widget,
                          height: constains.maxHeight * 0.9,
                          width: constains.maxWidth * 0.6,
                        ),
                      ),
                    ],
                  );
              }
            }),
          );
        },
      ),
    );
  }
}
class _VistaLogin extends StatelessWidget {
  const _VistaLogin({
    required this.widget,
    required this.width,
    required this.height,
  });
  final LoginPage widget;
  final double width;
  final double height;
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: widget.child,
    );
  }
}
