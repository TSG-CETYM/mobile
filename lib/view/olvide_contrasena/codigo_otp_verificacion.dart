import 'package:auth_api_rest_mobile/bloc/auth/auth_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:view_ui_flutter/widgets/widgets.dart';
import 'package:yerba_mate_app/global/theme.dart';
import 'package:yerba_mate_app/router/go_router.dart';
import 'package:yerba_mate_app/view/olvide_contrasena/widgets_model.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/custom_button.dart';
class CodigoOTPVerificacion extends StatelessWidget {
  const CodigoOTPVerificacion({super.key});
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
      body: OtpCodeInput(infoUiAppState: infoUiAppState),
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
          child: OtpCodeInput(infoUiAppState: infoUiAppState),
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
class OtpCodeInput extends StatefulWidget {
  final int length;
  final ValueChanged<String>? onCompleted;
  final InfoUiAppState infoUiAppState;
  const OtpCodeInput({
    super.key,
    this.length = 6,
    this.onCompleted,
    required this.infoUiAppState,
  });
  @override
  State<OtpCodeInput> createState() => _OtpCodeInputState();
}
class _OtpCodeInputState extends State<OtpCodeInput> {
  late final List<TextEditingController> _controllers;
  late final List<FocusNode> _focusNodes;
  String code = '';
  @override
  void initState() {
    super.initState();
    _controllers = List.generate(widget.length, (_) => TextEditingController());
    _focusNodes = List.generate(widget.length, (_) => FocusNode());
  }
  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }
  void _onChanged(String value, int index) {
    if (value.length == 1) {
      if (index < widget.length - 1) {
        FocusScope.of(context).requestFocus(_focusNodes[index + 1]);
      }
    }
    code = _controllers.map((c) => c.text).join();
    if (code.length == widget.length && !code.contains('')) {
      widget.onCompleted?.call(code);
    }
  }
  void _onBackspace(String value, int index) {
    if (value.isEmpty) {
      if (index > 0) {
        FocusScope.of(context).requestFocus(_focusNodes[index - 1]);
      }
    }
  }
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
                child: _ContenidoOtp(
                  isCompact: isCompactView,
                  email: stateAuth.email,
                  otpRow: _otpCodeRow(),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, bottomInset + 8),
              child: SizedBox(
                  width: isCompactView ? double.infinity : 250,
                  child: _botonVerificar(isCompactView, stateAuth, context)),
            ),
          ],
        );
      },
    );
  }
  Row _otpCodeRow() => Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(widget.length, (i) {
          return SingleDigitInput(
            controller: _controllers[i],
            focusNode: _focusNodes[i],
            onChanged: (v) => _onChanged(v, i),
            onBackspace: (v) => _onBackspace(v, i),
          );
        }),
      );
  CustomButton _botonVerificar(
      bool isCompactView, AuthState stateAuth, BuildContext context) {
    return CustomButton(
        anchoBoton: isCompactView ? null : 250,
        isWorking: stateAuth.isWorking,
        textoBoton: 'Verificar',
        onPressed: () => context
            .read<AuthBloc>()
            .add(OnOlvideMiPasswordPaso2Auth(codigo: code)));
  }
  void _listenerAuth(BuildContext context, AuthState state) {
    if (state.error.isEmpty) {
      if (state.accion == AuthBloc.blocOnOlvideMiPasswordPaso2Auth) {
        context.customPush(Gorouter.formularioNuevaContrasena);
      }
    }
  }
}
class _ContenidoOtp extends StatelessWidget {
  const _ContenidoOtp({
    required this.isCompact,
    required this.email,
    required this.otpRow,
  });
  final bool isCompact;
  final String email;
  final Widget otpRow;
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
                texto: 'Código de verificación OTP',
                tipoFuente: FontWeight.bold,
                maxlineas: 3,
              )
            : TextWidget.headLineMedium(
                maxlineas: 3,
                texto: 'Código de verificación OTP',
                tipoFuente: FontWeight.bold,
              ),
        const SizedBox(height: 8),
        _buildSubtitle(
          email: email,
          isCompactView: isCompact,
        ),
        const SizedBox(height: 30),
        otpRow,
      ],
    );
  }
  Text _buildSubtitle({required String email, required bool isCompactView}) {
    return Text.rich(
      TextSpan(
        text: 'Hemos enviado un código OTP a tu correo electrónico ',
        style: _estiloTextoDescripcion(isCompactView),
        children: [
          TextSpan(
            text: '$email\n',
            style: _estiloTextoCorreoElectronico(isCompactView),
          ),
          TextSpan(
            text: 'Ingresa el código a continuación para verificar.',
            style: _estiloTextoDescripcion(isCompactView),
          ),
        ],
      ),
      textAlign: TextAlign.left,
    );
  }
  TextStyle _estiloTextoCorreoElectronico(bool isCompactView) => TextStyle(
      fontWeight: FontWeight.bold,
      color: ThemeCDM.colorVerdeOscuroCeTYM,
      fontSize: isCompactView ? 16 : 18);
  TextStyle _estiloTextoDescripcion(bool isCompactView) =>
      TextStyle(color: Colors.black38, fontSize: isCompactView ? 14 : 16);
}
class SingleDigitInput extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onBackspace;
  const SingleDigitInput({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onBackspace,
  });
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 40,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        textAlign: TextAlign.center,
        maxLength: 1,
        decoration: const InputDecoration(
          counterText: '',
          border: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(15))),
        ),
        onChanged: (value) {
          if (value.isEmpty) {
            onBackspace(value);
          } else {
            onChanged(value);
          }
        },
        onSubmitted: (_) => FocusScope.of(context).unfocus(),
      ),
    );
  }
}
