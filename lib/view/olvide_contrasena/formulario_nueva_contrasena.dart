import 'package:auth_api_rest_mobile/bloc/auth/auth_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:view_ui_flutter/bloc/notificaciones/notificaciones_bloc.dart';
import 'package:view_ui_flutter/models/notificacion.dart';
import 'package:view_ui_flutter/widgets/text/text_widget.dart';
import 'package:view_ui_flutter/widgets/textfield/textfield_widget.dart';
import 'package:yerba_mate_app/router/go_router.dart';
import 'package:yerba_mate_app/view/olvide_contrasena/widgets_model.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/custom_button.dart';
class FormularioNuevaContrasena extends StatelessWidget {
  const FormularioNuevaContrasena({super.key});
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
        body: _NewPasswordForm(
      infoUiAppState: infoUiAppState,
    ));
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
          child: _NewPasswordForm(infoUiAppState: infoUiAppState),
        ),
      );
    });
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
class _NewPasswordForm extends StatefulWidget {
  const _NewPasswordForm({required this.infoUiAppState});
  final InfoUiAppState infoUiAppState;
  @override
  State<_NewPasswordForm> createState() => _NewPasswordFormState();
}
class _NewPasswordFormState extends State<_NewPasswordForm> {
  final controllerContrasena = TextEditingController();
  final controllerRepContrasena = TextEditingController();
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
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: _ContenidoNuevaPwd(
                  isCompact: isCompactView,
                  controllerPwd: controllerContrasena,
                  controllerRepPwd: controllerRepContrasena,
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, bottomInset + 8),
              child: SizedBox(
                  width: isCompactView ? double.infinity : 250,
                  child: _botonGuardarNuevaContrasena(
                      isCompactView, stateAuth, context)),
            ),
          ],
        );
      },
    );
  }
  CustomButton _botonGuardarNuevaContrasena(
      bool isCompactView, AuthState stateAuth, BuildContext context) {
    return CustomButton(
      isWorking: stateAuth.isWorking,
      anchoBoton: isCompactView ? null : 250,
      textoBoton: 'Guardar',
      onPressed: () => context.read<AuthBloc>().add(
            OnOlvideMiPasswordPaso3Auth(
              password1: controllerContrasena.text,
              password2: controllerRepContrasena.text,
            ),
          ),
    );
  }
  void _listenerAuth(BuildContext context, AuthState state) {
    if (state.error.isEmpty) {
      if (state.accion == AuthBloc.blocOnOlvideMiPasswordPaso3Auth) {
        context.customPush(Gorouter.loginSDK);
        context.read<NotificacionesBloc>().add(OnNuevaNotificacionEvent(
                nuevaNotificacion: Notificacion(
              descripcion: 'Contraseña actualizada correctamente',
              tipoNotificacion: TipoNotificacion.confirmacion,
              titulo: 'Contraseña actualizada',
            )));
      }
    }
  }
  @override
  void dispose() {
    controllerContrasena.dispose();
    controllerRepContrasena.dispose();
    super.dispose();
  }
}
class _ContenidoNuevaPwd extends StatelessWidget {
  const _ContenidoNuevaPwd({
    required this.isCompact,
    required this.controllerPwd,
    required this.controllerRepPwd,
  });
  final bool isCompact;
  final TextEditingController controllerPwd;
  final TextEditingController controllerRepPwd;
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!isCompact) ...[
          const IconButtonBack(),
          const SizedBox(height: 8),
        ],
        isCompact
            ? TextWidget.titleLarge(
                texto: 'Crear nueva contraseña',
                tipoFuente: FontWeight.bold,
              )
            : TextWidget.headLineMedium(
                texto: 'Crear nueva contraseña',
                tipoFuente: FontWeight.bold,
              ),
        const SizedBox(height: 20),
        _PasswordInputField(
          controllerContrasena: controllerPwd,
          controllerRepContrasena: controllerRepPwd,
        ),
      ],
    );
  }
}
class _PasswordInputField extends StatefulWidget {
  const _PasswordInputField({
    required this.controllerContrasena,
    required this.controllerRepContrasena,
  });
  final TextEditingController controllerContrasena;
  final TextEditingController controllerRepContrasena;
  @override
  State<_PasswordInputField> createState() => _FormularioDatosUsuarioState();
}
class _FormularioDatosUsuarioState extends State<_PasswordInputField> {
  bool _obscurePassword = true;
  List<String> _passwordErrors = [];
  void _validatePassword() {
    final password = widget.controllerContrasena.text.trim();
    List<String> errors = [];
    if (password.isEmpty) {
      errors.add('La contraseña no puede ser vacía.');
    } else {
      if (password.length < 6) {
        errors.add('La contraseña debe tener al menos 6 caracteres.');
      }
      if (!RegExp(r'[A-Z]').hasMatch(password)) {
        errors.add('Debe contener al menos una letra mayúscula.');
      }
      if (!RegExp(r'[a-z]').hasMatch(password)) {
        errors.add('Debe contener al menos una letra minúscula.');
      }
      if (!RegExp(r'\d').hasMatch(password)) {
        errors.add('Debe contener al menos un número.');
      }
      if (!RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(password)) {
        errors.add('Debe contener al menos un caracter especial.');
      }
    }
    setState(() {
      _passwordErrors = errors;
    });
  }
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_passwordErrors.isNotEmpty) _mensajeValidacionContrasena(),
        const SizedBox(height: 20),
        TextfieldWidget.contrasena(
          habilitarSeleccionInteractiva: false,
          controller: widget.controllerContrasena,
          labelTitulo: 'Nueva contraseña',
          obscureText: _obscurePassword,
          ontap: () => setState(() => _obscurePassword = !_obscurePassword),
          onChanged: (_) => _validatePassword(),
        ),
        const SizedBox(height: 20),
        TextfieldWidget.contrasena(
          habilitarSeleccionInteractiva: false,
          controller: widget.controllerRepContrasena,
          labelTitulo: 'Confirmar contraseña',
          obscureText: _obscurePassword,
          ontap: () => setState(() => _obscurePassword = !_obscurePassword),
          onChanged: (_) => _validatePassword(),
        ),
      ],
    );
  }
  Row _mensajeValidacionContrasena() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.center,
      spacing: 5,
      children: [
        const Icon(
          Icons.error_outline,
          color: Colors.red,
        ),
        Flexible(
          child: TextWidget.textSmall(
            maxlineas: 5,
            texto: _passwordErrors.isNotEmpty ? _passwordErrors.join(' ') : '',
            colorTextoDark: Colors.red,
            colorTextoLight: Colors.red,
          ),
        ),
      ],
    );
  }
}
