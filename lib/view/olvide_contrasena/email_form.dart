import 'package:auth_api_rest_mobile/bloc/auth/auth_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:view_ui_flutter/widgets/widgets.dart';
import 'package:yerba_mate_app/router/go_router.dart';
import 'package:yerba_mate_app/view/olvide_contrasena/widgets_model.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/custom_button.dart';
class OlvideContrasena extends StatelessWidget {
  const OlvideContrasena({super.key});
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
      builder: (context, state) {
        if (state.screenType == ScreenType.compact) {
          return _VistaMobile(
            infoUiAppState: state,
          );
        } else {
          return _VistaWeb(
            infoUiAppState: state,
          );
        }
      },
    );
  }
}
class _VistaMobile extends StatelessWidget {
  const _VistaMobile({required this.infoUiAppState});
  final InfoUiAppState infoUiAppState;
  @override
  Widget build(BuildContext context) {
    return BuildPlaceholderMobile(
      body: _EmailForm(
        infoUiAppState: infoUiAppState,
      ),
    );
  }
}
class _VistaWeb extends StatelessWidget {
  const _VistaWeb({required this.infoUiAppState});
  final InfoUiAppState infoUiAppState;
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        double containerWidth = constraints.maxWidth * 0.6;
        if (containerWidth > 600) containerWidth = 600;
        return Center(
          child: Container(
            width: containerWidth,
            height: 400,
            padding: const EdgeInsets.all(10),
            decoration: _decoracionContenedorCampos(),
            child: _EmailForm(infoUiAppState: infoUiAppState),
          ),
        );
      },
    );
  }
  BoxDecoration _decoracionContenedorCampos() => BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      );
}
class _EmailForm extends StatefulWidget {
  const _EmailForm({required this.infoUiAppState});
  final InfoUiAppState infoUiAppState;
  @override
  State<_EmailForm> createState() => _EmailFormState();
}
class _EmailFormState extends State<_EmailForm> {
  final TextEditingController _emailController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listenWhen: (previous, current) => !current.isWorking,
      listener: (context, state) => _listenerAuth(context, state),
      builder: (context, stateAuth) {
        final bool isCompactView =
            widget.infoUiAppState.screenType == ScreenType.compact;
        final bottomInset = MediaQuery.of(context).viewInsets.bottom;
        return Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: _ContenidoFormulario(
                  isCompact: isCompactView,
                  emailController: _emailController,
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, bottomInset + 8),
              child: SizedBox(
                  width: isCompactView ? double.infinity : 250,
                  child: _botonEnviarCodigo(isCompactView, stateAuth, context)),
            ),
          ],
        );
      },
    );
  }
  CustomButton _botonEnviarCodigo(
      bool isCompactView, AuthState stateAuth, BuildContext context) {
    return CustomButton(
        anchoBoton: isCompactView ? null : 250,
        isWorking: stateAuth.isWorking,
        textoBoton: 'Enviar código',
        onPressed: () => context.read<AuthBloc>().add(
            OnOlvideMiPasswordPaso1Auth(
                mail: _emailController.text.toLowerCase())));
  }
  void _listenerAuth(BuildContext context, AuthState state) {
    if (state.error.isEmpty) {
      if (state.accion == AuthBloc.blocOnOlvideMiPasswordPaso1Auth) {
        context.customPush(Gorouter.codigoOTPVerificacion);
      }
    }
  }
}
class _ContenidoFormulario extends StatelessWidget {
  const _ContenidoFormulario({
    required this.isCompact,
    required this.emailController,
  });
  final bool isCompact;
  final TextEditingController emailController;
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!isCompact) ...[
          const IconButtonBack(),
          const SizedBox(height: 5),
        ],
        _buildTitle(),
        _buildSubtitle(),
        const SizedBox(height: 30),
        EmailInputField(controller: emailController),
      ],
    );
  }
  Widget _buildTitle() => isCompact
      ? TextWidget.titleLarge(
          texto: 'Restablecer contraseña',
          tipoFuente: FontWeight.bold,
        )
      : TextWidget.headLineMedium(
          texto: 'Restablecer contraseña',
          tipoFuente: FontWeight.bold,
        );
  Widget _buildSubtitle() => isCompact
      ? TextWidget.textMedium(
          texto:
              'Por favor, ingresá tu correo electrónico para recibir un código OTP y continuar con el proceso para restablecer la contraseña.',
          maxlineas: 7,
          colorTextoDark: Colors.black38,
          colorTextoLight: Colors.black38,
        )
      : TextWidget.textLarge(
          texto:
              'Por favor, ingresá tu correo electrónico para recibir un código OTP y continuar con el proceso para restablecer la contraseña.',
          maxlineas: 4,
          colorTextoDark: Colors.black38,
          colorTextoLight: Colors.black38,
        );
}
