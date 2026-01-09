import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:view_ui_flutter/widgets/widgets.dart';
import 'package:yerba_mate_app/bloc/perfil_operador/perfil_operador_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/custom_button.dart';
class RestablecerContrasenaView extends StatelessWidget {
  const RestablecerContrasenaView({super.key});
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
      builder: (context, stateUi) {
        if (stateUi.screenType == ScreenType.expanded ||
            stateUi.screenType == ScreenType.medium) {
          return _VistaWeb();
        }
        return _VistaMobile();
      },
    );
  }
}
class _VistaWeb extends StatefulWidget {
  const _VistaWeb();
  @override
  State<_VistaWeb> createState() => _VistaWebState();
}
class _VistaWebState extends State<_VistaWeb> {
  bool ocultar = true;
  final controllerPasswordActual = TextEditingController();
  final controllerPasswordNuvo = TextEditingController();
  void _toggleVisibility() {
    setState(() {
      ocultar = !ocultar;
    });
  }
  @override
  void dispose() {
    controllerPasswordActual.dispose();
    controllerPasswordNuvo.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PerfilOperadorBloc, PerfilOperadorState>(
      builder: (context, statePerfilOperador) {
        return Stack(
          alignment: Alignment.topCenter,
          children: [
            _BuildPlaceholderContenidoInicial(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildTitle(),
                  _buildSubTitle(),
                  const SizedBox(height: 25),
                  _buildPasswordForm(),
                  const SizedBox(height: 20),
                  _buildResetPasswordButton(
                      context, statePerfilOperador.isWorking),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
  TextfieldWidget _buildPasswordField(
      String label, TextEditingController controller) {
    return TextfieldWidget.contrasena(
      habilitarSeleccionInteractiva: false,
      labelTitulo: label,
      obscureText: ocultar,
      controller: controller,
      ontap: _toggleVisibility,
    );
  }
  TextWidget _buildTitle() => TextWidget.headLineMedium(
        texto: 'Restablecer contraseña',
        tipoFuente: FontWeight.bold,
        colorTextoDark: Colors.black,
        colorTextoLight: Colors.black,
      );
  TextWidget _buildSubTitle() => TextWidget.titleSmall(
        texto:
            'Para restablecer la contraseña deberás ingresar la contraseña actual y la nueva contraseña',
        tipoFuente: FontWeight.w400,
        colorTextoDark: Colors.black38,
        colorTextoLight: Colors.black38,
        maxlineas: 3,
      );
  Column _buildPasswordForm() {
    return Column(
      spacing: 15,
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        _buildPasswordField('Contraseña actual', controllerPasswordActual),
        _buildPasswordField('Nueva contraseña', controllerPasswordNuvo),
      ],
    );
  }
  Align _buildResetPasswordButton(BuildContext context, bool isWorking) {
    return Align(
      alignment: Alignment.bottomRight,
      child: CustomButton(
        isWorking: isWorking,
        textoBoton: 'Restablecer contraseña',
        onPressed: () {
          context.read<PerfilOperadorBloc>().add(
                OnCambiaPasswordPerfil(
                  currentPassword: controllerPasswordActual.text,
                  newPassword: controllerPasswordNuvo.text,
                ),
              );
        },
        anchoBoton: 250,
      ),
    );
  }
}
class _BuildPlaceholderContenidoInicial extends StatelessWidget {
  const _BuildPlaceholderContenidoInicial({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        return Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            width: constraints.maxWidth * 0.6,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              border: Border(
                top: BorderSide(
                  color: Colors.green,
                  width: 6.0,
                ),
              ),
            ),
            child: child);
      },
    );
  }
}
class _VistaMobile extends StatefulWidget {
  const _VistaMobile();
  @override
  State<_VistaMobile> createState() => _VistaMobileState();
}
class _VistaMobileState extends State<_VistaMobile> {
  bool ocultar = true;
  final controllerPasswordActual = TextEditingController();
  final controllerPasswordNuvo = TextEditingController();
  void _toggleVisibility() {
    setState(() {
      ocultar = !ocultar;
    });
  }
  @override
  void dispose() {
    controllerPasswordActual.dispose();
    controllerPasswordNuvo.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PerfilOperadorBloc, PerfilOperadorState>(
      builder: (context, statePerfilOperador) {
        return Stack(
          alignment: Alignment.topCenter,
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildTitle(),
                  _buildSubTitle(),
                  const SizedBox(height: 25),
                  _buildPasswordForm(),
                ],
              ),
            ),
            Positioned(
                bottom: 10,
                child: _buildResetPasswordButton(
                    context, statePerfilOperador.isWorking)),
          ],
        );
      },
    );
  }
  TextfieldWidget _buildPasswordField(
      String label, TextEditingController controller) {
    return TextfieldWidget.contrasena(
      habilitarSeleccionInteractiva: false,
      labelTitulo: label,
      obscureText: ocultar,
      controller: controller,
      ontap: _toggleVisibility,
    );
  }
  TextWidget _buildTitle() => TextWidget.titleLarge(
        texto: 'Restablecer contraseña',
        tipoFuente: FontWeight.bold,
        colorTextoDark: Colors.black,
        colorTextoLight: Colors.black,
      );
  TextWidget _buildSubTitle() => TextWidget.textLarge(
        texto:
            'Para restablecer la contraseña deberás ingresar la contraseña actual y la nueva contraseña',
        tipoFuente: FontWeight.w400,
        colorTextoDark: Colors.black38,
        colorTextoLight: Colors.black38,
        maxlineas: 5,
      );
  Column _buildPasswordForm() {
    return Column(
      spacing: 15,
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        _buildPasswordField('Contraseña actual', controllerPasswordActual),
        _buildPasswordField('Nueva contraseña', controllerPasswordNuvo),
      ],
    );
  }
  Align _buildResetPasswordButton(BuildContext context, bool isWorking) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: CustomButton(
        isWorking: isWorking,
        padding: EdgeInsets.symmetric(horizontal: 15),
        textoBoton: 'Restablecer',
        onPressed: () {
          context.read<PerfilOperadorBloc>().add(
                OnCambiaPasswordPerfil(
                  currentPassword: controllerPasswordActual.text,
                  newPassword: controllerPasswordNuvo.text,
                ),
              );
        },
      ),
    );
  }
}
