import 'package:auth_api_rest_mobile/bloc/auth/auth_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/socket/socket_bloc.dart';
import 'package:flutter_data_shp_provider/flutter_data_shp_provider.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:view_ui_flutter/widgets/loading/loading_widget.dart';
import 'package:yerba_mate_app/router/go_router.dart';
class LoadingView extends StatefulWidget {
  const LoadingView({super.key});
  @override
  State<LoadingView> createState() => _LoadingViewState();
}
class _LoadingViewState extends State<LoadingView> {
  final DataShpProvider shp = DataShpProvider();
  @override
  void initState() {
    if (shp.passwordLogin.isNotEmpty && shp.keyLogin.isNotEmpty) {
      context.read<AuthBloc>().add(
          OnLoginAuthV4(usuario: shp.keyLogin, password: shp.passwordLogin));
    } else {
      context.customGo(Gorouter.login);
    }
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (previous, current) => !current.isWorking,
      listener: (context, state) {
        if (state.error.isEmpty) {
          if (shp.keyLogin.startsWith(EnvironmentApiRest.userFlutter)) {
            context.customGo(Gorouter.login);
          } else {
            context.customGo(Gorouter.inicio);
            context.read<SocketBloc>().add(const InitSocketEvent());
          }
        } else {
          context.customGo(Gorouter.login);
        }
      },
      child: const LoadingWidget(),
    );
  }
}
