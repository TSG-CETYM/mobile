import 'package:auth_api_rest_mobile/bloc/auth/auth_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:view_ui_flutter/widgets/widgets.dart';
import 'package:yerba_mate_app/global/theme.dart';
import 'package:yerba_mate_app/init_config.dart';
import 'package:yerba_mate_app/router/go_router.dart';
import 'package:yerba_mate_app/view/login/login_sdk/custom_text_field.dart';
import 'package:yerba_mate_app/widgets/custom_text_widget.dart';
part 'login_sdk_model.dart';
enum LoginMethod { email, cuit }
class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.keyLogin,
    required this.initConfig,
  });
  final String keyLogin;
  final InitConfig initConfig;
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}
class _LoginScreenState extends State<LoginScreen> {
  late LoginMethod _selectedMethod;
  late TextEditingController _emailController;
  late TextEditingController _cuitController;
  late TextEditingController _passwordController;
  @override
  void initState() {
    super.initState();
    _inicializaControllers();
    _initializeWithKeyLogin();
    _selectedMethod = LoginMethod.email;
  }
  @override
  void dispose() {
    _finalizaControllers();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
        builder: (context, stateInfoUiApp) {
          return LayoutBuilder(
            builder: (context, constraints) {
              switch (stateInfoUiApp.screenType) {
                case ScreenType.expanded:
                  return _buildDesktopLayout(
                    maxWidth: constraints.maxWidth,
                    stateInfoUi: stateInfoUiApp,
                  );
                case ScreenType.medium:
                  return _buildTabletLayout(stateInfoUiApp);
                case ScreenType.compact:
                  return _buildMobileLayout(stateInfoUiApp);
                default:
                  return _buildDesktopLayout(
                    maxWidth: constraints.maxWidth,
                    stateInfoUi: stateInfoUiApp,
                  );
              }
            },
          );
        },
      ),
    );
  }
  Widget _buildDesktopLayout({
    required double maxWidth,
    required InfoUiAppState stateInfoUi,
  }) {
    return Row(
      children: [
        Expanded(child: CeTYMLeftPanel()),
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.only(
                topRight: Radius.circular(25),
                bottomRight: Radius.circular(25),
              ),
            ),
            child: _loginForm(stateInfoUi),
          ),
        ),
      ],
    );
  }
  Widget _buildTabletLayout(InfoUiAppState stateInfoUi) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _CustomPanelTabletView(),
        Expanded(
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(40),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(25),
                bottomRight: Radius.circular(25),
              ),
              color: Colors.white,
            ),
            child: Center(child: _buildLoginFormExpanded(stateInfoUi)),
          ),
        ),
      ],
    );
  }
  Widget _buildMobileLayout(InfoUiAppState stateInfoUiApp) => _CustomPanel(
        isLeftPanel: false,
        child: Stack(
          children: [
            CustomPaint(
              painter: BackgroundCirclesPainter(),
              size: Size.infinite,
            ),
            _buildLoginFormCompact(stateInfoUiApp),
          ],
        ),
      );
  Center _loginForm(InfoUiAppState stateInfoUi) {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 520),
        padding: const EdgeInsets.all(40),
        child: _buildLoginFormExpanded(stateInfoUi),
      ),
    );
  }
  Widget _buildLoginFormExpanded(InfoUiAppState stateInfoUi) {
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildTitle(),
          const SizedBox(height: 30),
          _buildEmailCuitField(stateInfoUi),
          const SizedBox(height: 30),
          _buildPasswordField(stateInfoUi),
          const SizedBox(height: 12),
          _buildForgotPassword(),
          const SizedBox(height: 30),
          _botonIniciarSesion(),
          const SizedBox(height: 25),
          _botonCrearCuenta(stateInfoUi),
          const SizedBox(height: 30),
          _buildSupportView(stateInfoUi),
        ],
      ),
    );
  }
  Widget _buildLoginFormCompact(InfoUiAppState stateInfoUiApp) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 60),
                Center(
                  child: _LogoCeTYM(logoWidth: 320),
                ),
                const SizedBox(height: 70),
                _buildEmailCuitField(stateInfoUiApp),
                const SizedBox(height: 30),
                _buildPasswordField(stateInfoUiApp),
                const SizedBox(height: 15),
                _buildForgotPassword(),
              ],
            ),
          ),
        ),
        Column(
          children: [
            SizedBox(
              width: double.infinity,
              child: _botonIniciarSesion(),
            ),
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              child: _botonCrearCuenta(stateInfoUiApp),
            ),
            const SizedBox(height: 30),
            _buildSupportView(stateInfoUiApp),
          ],
        )
      ],
    );
  }
  Widget _buildSupportView(InfoUiAppState stateInfoUiApp) {
    return _BuildButtonSupportView(stateInfoUiApp: stateInfoUiApp);
  }
  Widget _botonCrearCuenta(InfoUiAppState stateInfoUiApp) {
    return _BuildButtonCrearCuenta();
  }
  _ButtonIniciarSesion _botonIniciarSesion() {
    return _ButtonIniciarSesion(
        onIniciaSesion: () => context.read<AuthBloc>().add(OnLoginAuthV4(
            usuario: _getEmailOrCuit(), password: _passwordController.text)));
  }
  Widget _buildPasswordField(InfoUiAppState stateInfoUiApp) {
    return _PasswordField(
        stateInfoUiApp: stateInfoUiApp,
        passwordController: _passwordController,
        onSubmitted: (value) => context.read<AuthBloc>().add(
              OnLoginAuthV4(
                usuario: _getEmailOrCuit(),
                password: _passwordController.text,
              ),
            ));
  }
  String _getEmailOrCuit() {
    if (_selectedMethod == LoginMethod.email) {
      return _emailController.text;
    }
    return _cuitController.text;
  }
  Text _buildTitle() {
    return Text(
      'Iniciar sesión',
      style: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.bold,
        color: Color(0xFF1A1A1A),
      ),
    );
  }
  Widget _buildForgotPassword() {
    return const _BuildButtonOlvidoContrasena();
  }
  Widget _buildEmailCuitField(InfoUiAppState stateInfoUiApp) => _EmailCuitField(
        selectedMethod: _selectedMethod,
        emailController: _emailController,
        cuitController: _cuitController,
        onMethodChanged: (method) {
          setState(() {
            _selectedMethod = method;
          });
        },
        stateInfoUiApp: stateInfoUiApp,
      );
}
