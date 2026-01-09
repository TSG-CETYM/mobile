import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:flutter_utils_providers/flutter_utils_providers.dart';
import 'package:view_ui_flutter/widgets/widgets.dart';
import 'package:yerba_mate_app/bloc/perfil_operador/perfil_operador_bloc.dart';
import 'package:yerba_mate_app/global/environment.dart';
import 'package:yerba_mate_app/global/theme.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/custom_button.dart';
class ValidacionCorreoElectronicoView extends StatelessWidget {
  const ValidacionCorreoElectronicoView({super.key});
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
  bool isEditing = false;
  final _emailController = TextEditingController();
  final FocusNode _emailFocusNode = FocusNode();
  Map<String, dynamic> dataUsuario = {};
  void toggleEditing() {
    setState(() {
      isEditing = !isEditing;
    });
    solicitaFoco();
  }
  void solicitaFoco() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (isEditing) {
        _emailFocusNode.requestFocus();
      } else {
        _emailFocusNode.unfocus();
      }
    });
  }
  void obtieneDataUsuario(PerfilOperadorState statePerfilOperador) {
    final data = statePerfilOperador.data[EnvironmentApiRest.data] ?? {};
    if (data is Map<String, dynamic>) {
      dataUsuario = data;
    } else {
      dataUsuario = {};
    }
  }
  bool get isEmailVerificado => dataUsuario['email_V'] == 'S';
  @override
  void dispose() {
    _emailController.dispose();
    _emailFocusNode.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PerfilOperadorBloc, PerfilOperadorState>(
      listenWhen: (previous, current) => !current.isWorking,
      listener: (context, state) {
        if (state.error.isEmpty) {
          if (state.accion == PerfilOperadorBloc.blocOnModificaEmailPerfil) {
            toggleEditing();
          }
        }
      },
      builder: (context, statePerfilOperador) {
        obtieneDataUsuario(statePerfilOperador);
        final email = FlutterUtilsProvider.determinaValorCampo(
                [Environment.registroKeyEmail],
                statePerfilOperador.data[EnvironmentApiRest.data]) ??
            '';
        if (!isEditing) {
          _emailController.text = email;
        }
        return Stack(
          alignment: Alignment.topCenter,
          children: [
            _BuildPlaceholderContenidoInicial(
              isEmailVerificado: isEmailVerificado,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildTitle(isEmailVerificado),
                  _buildSubTitle(),
                  const SizedBox(height: 10),
                  _buildEmailField(),
                  const SizedBox(height: 20),
                  _buildActionButtons(context, statePerfilOperador.isWorking),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
  Row _buildTitle(bool isEmailVerificado) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        spacing: 10,
        children: [
          Flexible(
            child: TextWidget.headLineMedium(
              texto: 'Verificación correo electrónico',
              tipoFuente: FontWeight.bold,
              colorTextoDark: Colors.black,
              colorTextoLight: Colors.black,
              maxlineas: 3,
            ),
          ),
          _buildLeyendaCorreoVerificado(),
        ],
      );
  Flexible _buildLeyendaCorreoVerificado() {
    return Flexible(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.new_releases_outlined,
            color: isEmailVerificado
                ? ThemeCDM.colorVerdeOscuroCeTYM
                : Colors.red[400]!,
            size: 20,
          ),
          const SizedBox(width: 10),
          Flexible(
            child: TextWidget.textMedium(
              texto: isEmailVerificado
                  ? 'Correo electrónico verificado'
                  : 'Correo electrónico no verificado',
              colorTextoDark: isEmailVerificado
                  ? ThemeCDM.colorVerdeOscuroCeTYM
                  : Colors.red[400]!,
              colorTextoLight: isEmailVerificado
                  ? ThemeCDM.colorVerdeOscuroCeTYM
                  : Colors.red[400]!,
              overflow: TextOverflow
                  .ellipsis,
            ),
          ),
        ],
      ),
    );
  }
  TextWidget _buildSubTitle() => TextWidget.titleSmall(
        texto:
            'Enviaremos un enlace a la dirección de correo electrónico que proporciones.',
        tipoFuente: FontWeight.w400,
        colorTextoDark: Colors.black38,
        colorTextoLight: Colors.black38,
        maxlineas: 3,
      );
  TextfieldWidget _buildEmailField() {
    return TextfieldWidget.email(
      labelTitulo: 'Correo electrónico',
      controller: _emailController,
      focusNode: _emailFocusNode,
      disabled: !isEditing,
      tituloNegrita: true,
      rightWidget: IconButton(
        onPressed: toggleEditing,
        icon: const Icon(
          Icons.edit,
          size: 20,
        ),
      ),
    );
  }
  Align _buildActionButtons(BuildContext context, bool isWorking) {
    return Align(
      alignment: Alignment.bottomRight,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isEditing)
            TextButton(
              onPressed: toggleEditing,
              child: TextWidget.textMedium(texto: 'Cancelar'),
            ),
          CustomButton(
            desactivarCampo: isEmailVerificado && !isEditing,
            isWorking: isWorking,
            textoBoton: isEditing ? 'Guardar' : 'Enviar enlace',
            onPressed: () {
              if (isEditing) {
                context.read<PerfilOperadorBloc>().add(
                      OnModificaEmailPerfil(email: _emailController.text),
                    );
              } else {
                context.read<PerfilOperadorBloc>().add(OnValidaEmailPerfil());
              }
            },
            anchoBoton: 250,
          ),
        ],
      ),
    );
  }
}
class _BuildPlaceholderContenidoInicial extends StatelessWidget {
  const _BuildPlaceholderContenidoInicial(
      {required this.child, required this.isEmailVerificado});
  final Widget child;
  final bool isEmailVerificado;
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
                  color: isEmailVerificado
                      ? ThemeCDM.colorVerdeOscuroCeTYM
                      : Colors.red[400]!,
                  width: 8.0,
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
  bool isEditing = false;
  bool isEmailEnviado = false;
  final _emailController = TextEditingController();
  final FocusNode _emailFocusNode = FocusNode();
  Map<String, dynamic> dataUsuario = {};
  void toggleEditing() {
    setState(() {
      isEditing = !isEditing;
    });
    solicitaFoco();
  }
  void toggleIsEmailEnviado() {
    setState(() {
      isEmailEnviado = !isEmailEnviado;
    });
  }
  void solicitaFoco() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (isEditing) {
        _emailFocusNode.requestFocus();
      } else {
        _emailFocusNode.unfocus();
      }
    });
  }
  void obtieneDataUsuario(PerfilOperadorState statePerfilOperador) {
    final data = statePerfilOperador.data[EnvironmentApiRest.data] ?? {};
    if (data is Map<String, dynamic>) {
      dataUsuario = data;
    } else {
      dataUsuario = {};
    }
  }
  bool get isEmailVerificado => dataUsuario['email_V'] == 'S';
  @override
  void dispose() {
    _emailController.dispose();
    _emailFocusNode.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PerfilOperadorBloc, PerfilOperadorState>(
      listenWhen: (previous, current) => !current.isWorking,
      listener: (context, state) {
        if (state.error.isEmpty) {
          if (state.accion == PerfilOperadorBloc.blocOnModificaEmailPerfil) {
            toggleEditing();
          }
          if (state.accion == PerfilOperadorBloc.blocOnValidaEmailPerfil) {
            toggleIsEmailEnviado();
          }
        }
      },
      builder: (context, statePerfilOperador) {
        obtieneDataUsuario(statePerfilOperador);
        final email = FlutterUtilsProvider.determinaValorCampo(
                [Environment.registroKeyEmail],
                statePerfilOperador.data[EnvironmentApiRest.data]) ??
            '';
        if (!isEditing) {
          _emailController.text = email;
        }
        return Stack(
          alignment: Alignment.topCenter,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildTitle(),
                    _buildSubTitle(),
                    const SizedBox(height: 10),
                    _buildEmailFieldConButton(),
                    const SizedBox(height: 5),
                    _buildLeyendaCorreoVerificado(),
                    const SizedBox(height: 40),
                    if (isEmailEnviado)
                      EmailVerificationContent(
                        email: _emailController.text,
                      ),
                  ],
                ),
              ),
            ),
            if (!isEditing)
              Positioned(
                  bottom: 10,
                  child: _buildActionButtons(
                    context,
                    statePerfilOperador.isWorking,
                  )),
          ],
        );
      },
    );
  }
  Row _buildLeyendaCorreoVerificado() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.new_releases_outlined,
          color: isEmailVerificado
              ? ThemeCDM.colorVerdeOscuroCeTYM
              : Colors.red[400]!,
          size: 20,
        ),
        const SizedBox(width: 10),
        Flexible(
          child: TextWidget.textMedium(
            texto: isEmailVerificado
                ? 'Correo electrónico verificado'
                : 'Correo electrónico no verificado',
            colorTextoDark: isEmailVerificado
                ? ThemeCDM.colorVerdeOscuroCeTYM
                : Colors.red[400]!,
            colorTextoLight: isEmailVerificado
                ? ThemeCDM.colorVerdeOscuroCeTYM
                : Colors.red[400]!,
            maxlineas: 3,
          ),
        ),
      ],
    );
  }
  TextWidget _buildTitle() => TextWidget.titleLarge(
        texto: 'Verificación correo electrónico',
        tipoFuente: FontWeight.bold,
        colorTextoDark: Colors.black,
        colorTextoLight: Colors.black,
        maxlineas: 3,
      );
  TextWidget _buildSubTitle() => TextWidget.textLarge(
        texto:
            'Enviaremos un enlace a la dirección de correo electrónico que proporciones.',
        tipoFuente: FontWeight.w400,
        colorTextoDark: Colors.black38,
        colorTextoLight: Colors.black38,
        maxlineas: 5,
      );
  Row _buildEmailFieldConButton() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Expanded(
          child: _buildEmailField(),
        ),
        if (isEditing) ...[
          SizedBox(
            width: 7,
          ),
          InkWellWidget(
            padding: EdgeInsets.only(top: 45),
            onTap: () {
              context.read<PerfilOperadorBloc>().add(OnModificaEmailPerfil(
                    email: _emailController.text,
                  ));
            },
            child: const Icon(
              Icons.check,
              color: ThemeCDM.colorVerdeOscuroCeTYM,
              size: 30,
            ),
          ),
        ]
      ],
    );
  }
  TextfieldWidget _buildEmailField() {
    return TextfieldWidget.email(
      labelTitulo: 'Correo electrónico',
      controller: _emailController,
      focusNode: _emailFocusNode,
      disabled: !isEditing,
      tituloNegrita: true,
      rightWidget: IconButton(
        onPressed: toggleEditing,
        icon: const Icon(
          Icons.edit,
          size: 20,
        ),
      ),
    );
  }
  CustomButton _buildActionButtons(
    BuildContext context,
    bool isWorking,
  ) {
    return CustomButton(
      desactivarCampo: isEmailVerificado && !isEditing,
      isWorking: isWorking,
      textoBoton: 'Enviar enlace',
      onPressed: () =>
          context.read<PerfilOperadorBloc>().add(OnValidaEmailPerfil()),
    );
  }
}
class EmailVerificationContent extends StatelessWidget {
  final String email;
  const EmailVerificationContent({
    super.key,
    required this.email,
  });
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildEmailImage(),
              const SizedBox(height: 10.0),
              _buildVerificationContainer(),
            ],
          ),
        ),
      ),
    );
  }
  Image _buildEmailImage() {
    return Image.asset('assets/email_verify.gif',
        repeat: ImageRepeat.noRepeat,
        width: 100,
        height: 100,
        fit: BoxFit.cover);
  }
  Container _buildVerificationContainer() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey),
        borderRadius: BorderRadius.circular(15.0),
      ),
      child: Column(
        children: [
          _buildSubTitleText('Te enviamos un enlace de verificación a:'),
          const SizedBox(height: 8.0),
          _buildEmailText(email),
          const SizedBox(height: 8.0),
          _buildLeyendaBuscarCorreoSpam(
              'Si no encuentras el correo, revisa tu carpeta de spam o correo no deseado'),
        ],
      ),
    );
  }
  TextWidget _buildLeyendaBuscarCorreoSpam(String leyenda) {
    return TextWidget.textSmall(
      texto: leyenda,
      colorTextoDark: Colors.black26,
      colorTextoLight: Colors.black26,
      maxlineas: 3,
      textAling: TextAlign.center,
    );
  }
  TextWidget _buildSubTitleText(String subtitle) {
    return TextWidget.textLarge(
      texto: subtitle,
      colorTextoDark: Colors.black54,
      colorTextoLight: Colors.black54,
      tipoFuente: FontWeight.w400,
      maxlineas: 3,
      textAling: TextAlign.center,
    );
  }
  TextWidget _buildEmailText(String email) {
    return TextWidget.titleSmall(
      texto: email,
      colorTextoDark: ThemeCDM.colorVerdeClaroCeTYM,
      colorTextoLight: ThemeCDM.colorVerdeClaroCeTYM,
      tipoFuente: FontWeight.bold,
      maxlineas: 3,
      textAling: TextAlign.center,
    );
  }
}
