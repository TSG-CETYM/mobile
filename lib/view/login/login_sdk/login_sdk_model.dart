part of 'login_sdk.dart';
extension on _LoginScreenState {
  void _inicializaControllers() {
    _emailController = TextEditingController();
    _cuitController = TextEditingController();
    _passwordController = TextEditingController();
  }
  void _finalizaControllers() {
    _emailController.dispose();
    _cuitController.dispose();
    _passwordController.dispose();
  }
  void _initializeWithKeyLogin() {
    if (widget.keyLogin.isNotEmpty) _emailController.text = widget.keyLogin;
  }
}
class _CustomPanelTabletView extends StatelessWidget {
  const _CustomPanelTabletView();
  @override
  Widget build(BuildContext context) {
    return Container(
        width: double.infinity,
        height: 200,
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(25),
            topRight: Radius.circular(25),
          ),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              ThemeCDM.colorAzulCeTYM.withValues(alpha: 0.9),
              ThemeCDM.colorVerdeOscuroCeTYM,
            ],
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              painter: BackgroundCirclesPainter(),
              size: Size.infinite,
            ),
            _LogoCeTYM(
              logoWidth: 420,
              logoPath: 'assets/cetym_logo_blanco.png',
            ),
          ],
        ));
  }
}
class _CustomPanel extends StatelessWidget {
  const _CustomPanel({
    required this.child,
    required this.isLeftPanel,
  });
  final Widget child;
  final bool isLeftPanel;
  @override
  Widget build(BuildContext context) {
    return Container(
        padding: isLeftPanel ? null : const EdgeInsets.all(25.0),
        decoration: BoxDecoration(
            color: ThemeCDM.colorBlancoLoginPage,
            borderRadius: isLeftPanel
                ? BorderRadius.only(
                    topLeft: Radius.circular(25),
                    bottomLeft: Radius.circular(25),
                  )
                : null,
            gradient: isLeftPanel
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      ThemeCDM.colorAzulCeTYM.withValues(alpha: 0.9),
                      ThemeCDM.colorVerdeOscuroCeTYM,
                    ],
                  )
                : null),
        child: child);
  }
}
class CeTYMLeftPanel extends StatelessWidget {
  const CeTYMLeftPanel({super.key});
  @override
  Widget build(BuildContext context) {
    return _CustomPanel(
      isLeftPanel: true,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            painter: BackgroundCirclesPainter(),
            size: Size.infinite,
          ),
          _buildTextDescription(),
          Center(
            child: _LogoCeTYM(logoPath: 'assets/cetym_logo_blanco.png'),
          ),
        ],
      ),
    );
  }
  Positioned _buildTextDescription() {
    return Positioned(
      top: 50.0,
      child: Text(
        'Valoramos tu trabajo,\naseguramos su origen.',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: Colors.white70,
          fontSize: 20.0,
          height: 2.0,
          fontWeight: FontWeight.bold,
          letterSpacing: 5.0,
        ),
      ),
    );
  }
}
class _LogoCeTYM extends StatelessWidget {
  const _LogoCeTYM({this.logoWidth, this.logoPath});
  final double? logoWidth;
  final String? logoPath;
  @override
  Widget build(BuildContext context) {
    return Image.asset(
      logoPath ?? 'assets/cetym_logo.png',
      width: logoWidth ?? 520,
      fit: BoxFit.contain,
    );
  }
}
class _ButtonTxt extends StatefulWidget {
  const _ButtonTxt({
    required this.descripcion,
    required this.onPressed,
  });
  final String descripcion;
  final Function() onPressed;
  @override
  State<_ButtonTxt> createState() => _ButtonTxtState();
}
class _ButtonTxtState extends State<_ButtonTxt> {
  bool _isHovering = false;
  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      child: InkWellWidget(
        onTap: widget.onPressed,
        child: AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
          style: TextStyle(),
          child: CustomTextWidget(widget.descripcion,
              baseFontSize: 16,
              minFontSize: 16,
              maxFontSize: 16,
              ignorarEscalado: true,
              color: _isHovering
                  ? ThemeCDM.colorVerdeOscuroCeTYM
                  : ThemeCDM.colorAzulCeTYM),
        ),
      ),
    );
  }
}
class _ButtonIniciarSesion extends StatefulWidget {
  const _ButtonIniciarSesion({required this.onIniciaSesion});
  final Function() onIniciaSesion;
  @override
  State<_ButtonIniciarSesion> createState() => _ButtonIniciarSesionState();
}
class _ButtonIniciarSesionState extends State<_ButtonIniciarSesion> {
  bool _isHoverButton = false;
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, stateAuth) {
        return MouseRegion(
          onEnter: (_) => setState(() => _isHoverButton = true),
          onExit: (_) => setState(() => _isHoverButton = false),
          child: InkWellWidget(
            onTap: widget.onIniciaSesion,
            child: AnimatedScale(
              scale: _isHoverButton ? 1.03 : 1,
              duration: const Duration(milliseconds: 220),
              child: AnimatedContainer(
                  height: 60,
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.center,
                  padding: EdgeInsets.symmetric(vertical: 15.0),
                  decoration: _decoracionBotonIniciarSesion(),
                  child: _buildChildButtonIniciarSesion(stateAuth)),
            ),
          ),
        );
      },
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
  Widget _buildChildButtonIniciarSesion(AuthState stateAuth) =>
      stateAuth.isWorking
          ? CircularProgressIndicator(
              color: ThemeCDM.colorBlanco,
              constraints: BoxConstraints(
                minWidth: 25.0,
                minHeight: 25.0,
              ),
            )
          : CustomTextWidget(
              'Iniciar sesión',
              baseFontSize: 18,
              minFontSize: 18,
              maxFontSize: 18,
              ignorarEscalado: true,
              bold: true,
              color: ThemeCDM.colorBlanco,
            );
}
class _PasswordField extends StatelessWidget {
  const _PasswordField({
    required this.stateInfoUiApp,
    required this.passwordController,
    required this.onSubmitted,
  });
  final InfoUiAppState stateInfoUiApp;
  final TextEditingController passwordController;
  final Function(String) onSubmitted;
  @override
  Widget build(BuildContext context) {
    return CustomTextField(
      controller: passwordController,
      hintText: 'Contraseña',
      isPassword: true,
      stateInfoUiApp: stateInfoUiApp,
      onSubmitted: onSubmitted,
    );
  }
}
class _BuildButtonOlvidoContrasena extends StatelessWidget {
  const _BuildButtonOlvidoContrasena();
  @override
  Widget build(BuildContext context) => Align(
      alignment: Alignment.centerRight,
      child: _ButtonTxt(
        descripcion: '¿Olvidaste tu contraseña?',
        onPressed: () => context.customPush(Gorouter.olvideContrasena),
      ));
}
class _BuildButtonCrearCuenta extends StatelessWidget {
  const _BuildButtonCrearCuenta();
  @override
  Widget build(BuildContext context) {
    return InkWellWidget(
      onTap: () => context.customPush(Gorouter.registro),
      child: Center(
        child: CustomTextWidget(
          'Crear cuenta',
          baseFontSize: 18,
          minFontSize: 18,
          maxFontSize: 18,
          ignorarEscalado: true,
          bold: true,
          color: ThemeCDM.colorVerdeOscuroCeTYM,
        ),
      ),
    );
  }
}
class _BuildButtonSupportView extends StatelessWidget {
  const _BuildButtonSupportView({required this.stateInfoUiApp});
  final InfoUiAppState stateInfoUiApp;
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.help_outline,
          size: 22,
          color: Colors.grey[600]!,
        ),
        const SizedBox(width: 3),
        Flexible(
          child: CustomTextWidget('¿Necesitas ayuda? ',
              baseFontSize: 14,
              minFontSize: 14,
              maxFontSize: 14,
              ignorarEscalado: true,
              color: Colors.grey[600]!),
        ),
        const SizedBox(width: 6),
        _ButtonTxt(
          descripcion: 'Contáctanos',
          onPressed: () => context.customPush(Gorouter.contactoSoporteLogin),
        ),
      ],
    );
  }
}
class _EmailCuitField extends StatefulWidget {
  const _EmailCuitField({
    required this.selectedMethod,
    required this.emailController,
    required this.cuitController,
    required this.onMethodChanged,
    required this.stateInfoUiApp,
  });
  final LoginMethod selectedMethod;
  final TextEditingController emailController;
  final TextEditingController cuitController;
  final Function(LoginMethod) onMethodChanged;
  final InfoUiAppState stateInfoUiApp;
  @override
  State<_EmailCuitField> createState() => _EmailCuitFieldState();
}
class _EmailCuitFieldState extends State<_EmailCuitField> {
  @override
  Widget build(BuildContext context) {
    return CustomTextField(
      controller: widget.selectedMethod == LoginMethod.email
          ? widget.emailController
          : widget.cuitController,
      hintText: widget.selectedMethod == LoginMethod.email
          ? 'Correo electrónico'
          : 'CUIT / CUIL',
      stateInfoUiApp: widget.stateInfoUiApp,
      suffixIcon: _buildMethodSelector(),
    );
  }
  Widget _buildMethodSelector() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildMethodButton(
          icon: Icons.email_outlined,
          method: LoginMethod.email,
        ),
        const SizedBox(width: 3.0),
        _buildMethodButton(
          icon: Icons.badge_outlined,
          method: LoginMethod.cuit,
        ),
        const SizedBox(width: 8.0),
      ],
    );
  }
  Widget _buildMethodButton({
    required IconData icon,
    required LoginMethod method,
  }) {
    final isSelected = widget.selectedMethod == method;
    return InkWellWidget(
      onTap: () => widget.onMethodChanged(method),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 8.0),
        decoration: BoxDecoration(
          color: isSelected
              ? ThemeCDM.colorVerdeClaroCeTYM.withValues(alpha: 0.2)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          size: 22,
          color: isSelected ? ThemeCDM.colorVerdeClaroCeTYM : Colors.black38,
        ),
      ),
    );
  }
}
class BackgroundCirclesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    final colorCircle = ThemeCDM.colorVerdeClaroCeTYM;
    paint.color = colorCircle.withValues(alpha: 0.06);
    canvas.drawCircle(
      Offset(size.width * 0.12, size.height * 0.42),
      size.width * 0.45,
      paint,
    );
    paint.color = colorCircle.withValues(alpha: 0.15);
    canvas.drawCircle(
      Offset(size.width * 0.94, size.height * 0.03),
      size.width * 0.1,
      paint,
    );
    paint.color = colorCircle.withValues(alpha: 0.1);
    canvas.drawCircle(
      Offset(size.width * 0.95, size.height * 0.98),
      size.width * 0.2,
      paint,
    );
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
