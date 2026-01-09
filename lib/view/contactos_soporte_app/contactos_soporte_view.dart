import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:view_ui_flutter/bloc/menu/menu_bloc.dart';
import 'package:view_ui_flutter/widgets/widgets.dart';
import 'package:yerba_mate_app/global/theme.dart';
import 'package:yerba_mate_app/router/go_router.dart';
import 'package:yerba_mate_app/utils/utils_ui.dart';
import 'package:yerba_mate_app/widgets/buttons/boton_txt_personalizado.dart';
import 'package:yerba_mate_app/widgets/custom_text_widget.dart';
class ContactoSoporteView extends StatelessWidget {
  const ContactoSoporteView({super.key});
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
      builder: (context, stateUi) {
        return _Vista(
          stateInfoUi: stateUi,
        );
      },
    );
  }
}
class _Vista extends StatelessWidget {
  const _Vista({required this.stateInfoUi});
  final InfoUiAppState stateInfoUi;
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MenuBloc, MenuState>(
      builder: (context, stateMenu) {
        bool condicionMostrarAppBar =
            stateMenu.rutaActual == Gorouter.contactoSoporteLogin &&
                stateInfoUi.screenType == ScreenType.compact;
        bool condicionMostrarBack =
            stateMenu.rutaActual == Gorouter.contactoSoporteLogin &&
                stateInfoUi.screenType != ScreenType.compact;
        return Scaffold(
          appBar: condicionMostrarAppBar ? _buildAppBar(context) : null,
          body: _buildBody(context, condicionMostrarBack),
        );
      },
    );
  }
  AppBar _buildAppBar(BuildContext context) => AppBar(
        title: Text(
          'Contacto soporte',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 23,
          ),
        ),
        leading: IconButton(
          icon: Icon(UtilsUi.isIOS() ? Icons.arrow_back_ios : Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      );
  Stack _buildBody(BuildContext context, bool condicionMostrarBack) {
    return Stack(
      alignment: Alignment.topCenter,
      children: [
        _BuildPlaceholderContenidoInicial(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildPlaceholderTitle(child: _buildTitleAndSubtitle()),
              _buildComentario(),
              const SizedBox(height: 20),
              const _InfoBlock(
                leadingIcon: Icons.calendar_month_outlined,
                title: 'Horario de atención',
                subtitles: ['Lunes a viernes, de 08:00 a 16:00 hs'],
              ),
              _InfoBlock(
                leadingIcon: Icons.phone_android_outlined,
                title: 'Líneas de WhatsApp:',
                subtitles: const [
                  '\n+54 9 3764 675963\n',
                  '+54 9 3764 675984\n',
                  '(Solo mensajes de WhatsApp)',
                ],
                linkifyPhones: true,
              ),
              const _InfoBlock(
                leadingIcon: Icons.email_outlined,
                title: 'Correo electrónico',
                subtitles: ['cetym.agro@gmail.com'],
              ),
              if (condicionMostrarBack) _buttonBack(context),
            ],
          ),
        ),
      ],
    );
  }
  Align _buttonBack(BuildContext context) {
    return Align(
      alignment: Alignment.bottomRight,
      child: InkWellWidget(
          margin: EdgeInsets.only(right: 30),
          onTap: () => context.pop(),
          child: CustomTextWidget(
            'Volver',
            baseFontSize: 19,
            maxFontSize: 25,
            minFontSize: 17,
            color: ThemeCDM.colorAzulCeTYM,
            ignorarEscalado: true,
          )),
    );
  }
  Padding _buildComentario() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      child: CustomTextWidget(
        'Comunicate con nuestra mesa de ayuda ante cualquier consulta, reporte de incidentes técnicos o solicitudes de eliminación de cuenta.\n¡Estamos para ayudarte!',
        baseFontSize: 22,
        minFontSize: 22,
        maxFontSize: 22,
        maxLines: 8,
        ignorarEscalado: true,
      ),
    );
  }
  Container _buildPlaceholderTitle({required Widget child}) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: ThemeCDM.colorAzulCeTYM.withValues(alpha: 0.8),
        borderRadius: BorderRadius.only(
            topLeft: Radius.circular(7), topRight: Radius.circular(7)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
      child: child,
    );
  }
  Column _buildTitleAndSubtitle() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomTextWidget(
          'Mesa de ayuda',
          baseFontSize: 28,
          minFontSize: 28,
          maxFontSize: 32,
          color: Colors.white,
          bold: true,
          maxLines: 2,
          ignorarEscalado: true,
        ),
        const SizedBox(height: 4),
        CustomTextWidget(
          '¿Necesitás ayuda con la app?',
          baseFontSize: 24,
          minFontSize: 24,
          maxFontSize: 24,
          color: Colors.white,
          maxLines: 2,
          ignorarEscalado: true,
        ),
      ],
    );
  }
}
class _InfoBlock extends StatelessWidget {
  const _InfoBlock({
    required this.leadingIcon,
    required this.title,
    required this.subtitles,
    this.linkifyPhones = false,
  });
  final IconData leadingIcon;
  final String title;
  final List<String> subtitles;
  final bool linkifyPhones;
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(24, 0, 24, 16),
      padding: const EdgeInsets.all(16),
      decoration: _decoracionContenedor(context),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            leadingIcon,
            color: ThemeCDM.colorVerdeOscuroCeTYM,
            size: 25,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextWidget.titleSmall(
                  texto: title,
                  tipoFuente: FontWeight.w600,
                  colorTextoDark: Colors.black,
                  colorTextoLight: Colors.black,
                  maxlineas: 3,
                ),
                ...subtitles.map(
                  (text) => _SubtitleLine(
                    text: text,
                    isPhone: linkifyPhones && _esNumeroTelefonico(text),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  bool _esNumeroTelefonico(String text) =>
      RegExp(r'^\+\d[\d\s]+$').hasMatch(text.trim());
  BoxDecoration _decoracionContenedor(BuildContext context) => BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.black12),
        borderRadius: BorderRadius.circular(15),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 2,
            offset: Offset(0, 1),
          )
        ],
      );
}
class _SubtitleLine extends StatefulWidget {
  const _SubtitleLine({required this.text, required this.isPhone});
  final String text;
  final bool isPhone;
  @override
  State<_SubtitleLine> createState() => _SubtitleLineState();
}
class _SubtitleLineState extends State<_SubtitleLine> {
  bool _hovering = false;
  @override
  Widget build(BuildContext context) {
    if (widget.isPhone) return _buildPhoneLink(context);
    if (_esEmail(widget.text)) return _buildEmailLink(context);
    return CustomTextWidget(
      widget.text,
      baseFontSize: 22,
      minFontSize: 22,
      maxFontSize: 22,
      color: Colors.black54,
      maxLines: 2,
      ignorarEscalado: true,
    );
  }
  Widget _buildPhoneLink(BuildContext context) {
    final digits = widget.text.replaceAll(RegExp(r'\D'), '');
    final Uri waAppUrl = Uri.parse('whatsapp://send?phone=$digits');
    final Uri waWebUrl = Uri.parse('https://wa.me/$digits');
    Widget link = ButtonTxt(
      onPressed: () => _launchWhatsApp(
          context: context, waAppUrl: waAppUrl, waWebUrl: waWebUrl),
      descripcion: widget.text,
      colorTexto: ThemeCDM.colorVerdeOscuroCeTYM,
    );
    if (kIsWeb) {
      link = MouseRegion(
        onEnter: (_) => setState(() => _hovering = true),
        onExit: (_) => setState(() => _hovering = false),
        cursor: SystemMouseCursors.click,
        child: AnimatedScale(
          scale: _hovering ? 1.10 : 1.0,
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOut,
          child: link,
        ),
      );
    }
    return link;
  }
  Widget _buildEmailLink(BuildContext context) {
    final email = widget.text.trim();
    final Uri mailUri = Uri.parse('mailto:$email');
    Widget link = ButtonTxt(
      onPressed: () => _launchEmail(context: context, mailUri: mailUri),
      descripcion: email,
      colorTexto: ThemeCDM.colorAzulCeTYM,
    );
    if (kIsWeb) {
      link = MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovering = true),
        onExit: (_) => setState(() => _hovering = false),
        child: AnimatedScale(
          scale: _hovering ? 1.10 : 1.0,
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOut,
          child: link,
        ),
      );
    }
    return link;
  }
  bool _esEmail(String text) =>
      RegExp(r'^[\w\.-]+@[\w\.-]+\.\w+$').hasMatch(text.trim());
  Future<void> _launchEmail({
    required BuildContext context,
    required Uri mailUri,
  }) async {
    final mode =
        kIsWeb ? LaunchMode.platformDefault : LaunchMode.externalApplication;
    final ok = await launchUrl(mailUri, mode: mode);
    if (!ok && context.mounted) _showError(context);
  }
  Future<void> _launchWhatsApp(
      {required BuildContext context,
      required Uri waAppUrl,
      required Uri waWebUrl}) async {
    try {
      if (_isNotWebApp()) {
        if (await launchUrl(waAppUrl, mode: LaunchMode.externalApplication)) {
          return;
        }
      }
      final ok =
          await launchUrl(waWebUrl, mode: LaunchMode.externalApplication);
      if (!ok && context.mounted) _showError(context);
    } catch (_) {}
  }
  bool _isNotWebApp() =>
      !UtilsUi.isWeb() && (UtilsUi.isAndroid() || UtilsUi.isIOS());
  void _showError(BuildContext context) =>
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No pudimos abrir el link'),
        ),
      );
}
class _BuildPlaceholderContenidoInicial extends StatelessWidget {
  const _BuildPlaceholderContenidoInicial({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
      builder: (context, stateInfoUiApp) {
        return LayoutBuilder(
          builder: (context, constraints) {
            return Align(
              alignment: Alignment.topCenter,
              child: FractionallySizedBox(
                widthFactor: _determinaAnchoPantalla(stateInfoUiApp),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: 320,
                    maxWidth: 720,
                  ),
                  child: Material(
                    color: Colors.white,
                    elevation: 4,
                    shadowColor: Colors.black54,
                    child: ClipRRect(
                      borderRadius:
                          !(stateInfoUiApp.screenType == ScreenType.compact)
                              ? BorderRadius.circular(10)
                              : BorderRadius.circular(0),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.only(bottom: 24),
                        child: child,
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
  double _determinaAnchoPantalla(InfoUiAppState stateInfoUi) {
    double widthFactor;
    switch (stateInfoUi.screenType) {
      case ScreenType.compact:
        return widthFactor = 1.0;
      case ScreenType.medium:
        return widthFactor = 0.92;
      case ScreenType.expanded:
        return widthFactor = 0.70;
      default:
        widthFactor = 0.70;
        return widthFactor;
    }
  }
}
