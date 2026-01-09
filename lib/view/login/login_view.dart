import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:view_ui_flutter/widgets/widgets.dart';
import 'package:yerba_mate_app/global/theme.dart';
import 'package:yerba_mate_app/init_config.dart';
import 'package:yerba_mate_app/router/go_router.dart';
import 'package:yerba_mate_app/view/auth/registro_personas/tarjetas_registro/estructuras_base_registro/taretas_informacion_registro_web.dart';
import 'package:yerba_mate_app/view/terminos_y_condiciones/terminos_y_condiciones_view.dart';
import 'package:yerba_mate_app/widgets/custom_text_widget.dart';
class LoginView extends StatefulWidget {
  const LoginView({super.key});
  @override
  State<LoginView> createState() => _LoginViewState();
}
class _LoginViewState extends State<LoginView> {
  final initCfg = InitConfig();
  @override
  void initState() {
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constrains) {
        return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
          builder: (context, state) {
            switch (state.screenType) {
              case ScreenType.compact:
                return _MobileView(initCfg: initCfg);
              case ScreenType.medium || ScreenType.expanded:
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constrains.maxHeight,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          height: constrains.maxHeight * 0.7,
                          child: Center(child: _DescktopView()),
                        ),
                        SizedBox(height: 20),
                        Align(
                          alignment: Alignment.center,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              BtnTerminosCondiciones(),
                              CustomTextWidget(
                                'V ${initCfg.versionApp}',
                                bold: true,
                                color: Colors.black,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              default:
                return const LoadingWidget();
            }
          },
        );
      },
    );
  }
}
class _DescktopView extends StatelessWidget {
  const _DescktopView();
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: TarjetasInformacionRegistroWeb(
        titulo: _buildTitulo(),
        subtitulo: _buildSubtitulo(),
        imagen: _buildLogoApp(),
        boton: _buildButtons(context),
      ),
    );
  }
  Flexible _buildButtons(BuildContext context) {
    return Flexible(
      child: Wrap(
        alignment: WrapAlignment.end,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 20,
        runSpacing: 10,
        children: [
          _BuildButtonCrearCuenta(),
          _ButtonIniciarSesion(
            anchoBoton: 250,
            onIniciaSesion: () => context.customPush(Gorouter.loginSDK),
          ),
        ],
      ),
    );
  }
  TextWidget _buildTitulo() {
    return TextWidget.headLineMedium(
      texto: 'Bienvenido al CeTYM,\nCentro de Transacciones de YERBA MATE',
      maxlineas: 6,
      tipoFuente: FontWeight.bold,
    );
  }
  TextWidget _buildSubtitulo() {
    return TextWidget.textLarge(
      texto:
          'Gestioná de forma ágil, transparente y segura cada etapa del proceso y logra la trazabilidad de tu YERBA MATE:\ndesde la cosecha hasta el envasado.',
      maxlineas: 7,
    );
  }
  Image _buildLogoApp() {
    return Image.asset('assets/logo.png', width: 500);
  }
}
class _MobileView extends StatelessWidget {
  const _MobileView({required this.initCfg});
  final InitConfig initCfg;
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomTextWidget(
                    'Bienvenido al CeTYM,\nCentro de Transacciones de YERBA MATE',
                    baseFontSize: 36,
                    minFontSize: 24,
                    maxFontSize: 36,
                    color: Colors.black,
                    bold: true,
                    maxLines: 6,
                    height: 1.33,
                    ignorarEscalado: true,
                  ),
                  const SizedBox(height: 20),
                  CustomTextWidget(
                    'Gestioná de forma ágil, transparente y segura cada etapa del proceso y logra\nla trazabilidad de tu YERBA MATE:\ndesde la cosecha hasta el envasado.',
                    baseFontSize: 16,
                    minFontSize: 14,
                    maxFontSize: 20,
                    color: Colors.black87,
                    maxLines: 7,
                    overflow: TextOverflow.ellipsis,
                    height: 1.4,
                    ignorarEscalado: true,
                  ),
                  const SizedBox(height: 30),
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.3,
                    child: Center(
                      child: Image.asset(
                        'assets/logo.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                Botones(),
                Divider(color: Color(0xFFE0E0E0), height: 1, thickness: 1),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.center,
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 10,
                    children: [
                      BtnTerminosCondiciones(),
                      Text(
                        '-',
                        style: TextStyle(
                          color: ThemeCDM.colorMarron,
                          fontSize: 16,
                        ),
                      ),
                      CustomTextWidget(
                        'V ${initCfg.versionApp}',
                        baseFontSize: 14,
                        minFontSize: 14,
                        maxFontSize: 14,
                        bold: true,
                        color: Colors.black,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
class Botones extends StatelessWidget {
  const Botones({super.key});
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        _ButtonIniciarSesion(
          anchoBoton: double.infinity,
          onIniciaSesion: () => context.customPush(Gorouter.loginSDK),
        ),
        SizedBox(height: 10),
        _BuildButtonCrearCuenta(),
        SizedBox(height: 20),
      ],
    );
  }
}
class _BuildButtonCrearCuenta extends StatelessWidget {
  const _BuildButtonCrearCuenta();
  @override
  Widget build(BuildContext context) {
    return InkWellWidget(
      onTap: () => context.customPush(Gorouter.registro),
      child: CustomTextWidget(
        'Registrarme ahora',
        baseFontSize: 18,
        minFontSize: 18,
        maxFontSize: 18,
        ignorarEscalado: true,
        bold: true,
        color: ThemeCDM.colorVerdeOscuroCeTYM,
      ),
    );
  }
}
class _ButtonIniciarSesion extends StatefulWidget {
  const _ButtonIniciarSesion({
    required this.onIniciaSesion,
    required this.anchoBoton,
  });
  final Function() onIniciaSesion;
  final double anchoBoton;
  @override
  State<_ButtonIniciarSesion> createState() => _ButtonIniciarSesionState();
}
class _ButtonIniciarSesionState extends State<_ButtonIniciarSesion> {
  bool _isHoverButton = false;
  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHoverButton = true),
      onExit: (_) => setState(() => _isHoverButton = false),
      child: InkWellWidget(
        onTap: widget.onIniciaSesion,
        child: AnimatedScale(
          scale: _isHoverButton ? 1.03 : 1,
          duration: const Duration(milliseconds: 220),
          child: AnimatedContainer(
            width: widget.anchoBoton,
            height: 50,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: Alignment.center,
            padding: EdgeInsets.symmetric(vertical: 7.0, horizontal: 10.0),
            decoration: _decoracionBotonIniciarSesion(),
            child: _buildChildButtonIniciarSesion(),
          ),
        ),
      ),
    );
  }
  BoxDecoration _decoracionBotonIniciarSesion() {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(12.0),
      color: ThemeCDM.colorVerdeOscuroCeTYM,
      boxShadow: [
        BoxShadow(
          color: ThemeCDM.colorVerdeOscuroCeTYM.withValues(alpha: 0.45),
          blurRadius: 16,
          offset: const Offset(0, 8),
        ),
      ],
    );
  }
  Widget _buildChildButtonIniciarSesion() => CustomTextWidget(
    'Acceder a mi cuenta',
    baseFontSize: 18,
    minFontSize: 18,
    maxFontSize: 18,
    ignorarEscalado: true,
    bold: true,
    color: ThemeCDM.colorBlanco,
  );
}
