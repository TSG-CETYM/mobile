import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:yerba_mate_app/bloc/config_app/config_app_bloc.dart';
import 'package:yerba_mate_app/env/env.dart';
import 'package:yerba_mate_app/global/environment.dart';
import 'package:yerba_mate_app/global/theme.dart';
import 'package:yerba_mate_app/init_config.dart';
import 'package:yerba_mate_app/utils/utils_ui.dart';
import 'package:yerba_mate_app/widgets/buttons/boton_txt_personalizado.dart';
import 'package:yerba_mate_app/widgets/custom_text_widget.dart';
class InfoAppSection extends StatelessWidget {
  const InfoAppSection({super.key, required this.config});
  final InitConfig config;
  @override
  Widget build(BuildContext context) {
    final Color green = ThemeCDM.colorVerdeOscuroCeTYM;
    final Widget body = Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _Logo(),
        const SizedBox(height: 24),
        CustomTextWidget(
          'CeTYM',
          baseFontSize: 40,
          color: ThemeCDM.colorAzulCeTYM,
          bold: true,
        ),
        const SizedBox(height: 8),
        CustomTextWidget(
          'Centro de Transacciones de Yerba Mate\nSistema integral para la gestión y trazabilidad de yerba mate desde la cosecha hasta el envasado.',
          maxLines: 8,
          baseFontSize: 15,
          minFontSize: 12,
          maxFontSize: 15,
          color: Colors.black38,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 30),
        _InfoTile(
          icon: Icons.refresh_rounded,
          title: 'Versión actual',
          value: '${config.versionApp} (${Env.typeEnvironment})',
          green: green,
        ),
        const SizedBox(height: 30),
        BlocBuilder<ConfigAppBloc, ConfigAppState>(
          builder: (context, stateConfigApp) {
            return _InfoTile(
              icon: Icons.eco_rounded,
              title: 'Última actualización',
              value: _ultimaActualizacionApp(stateConfigApp.data),
              green: green,
            );
          },
        ),
        const SizedBox(height: 35),
        _InfoTile(
          icon: Icons.edit_document,
          title: 'Términos y condiciones',
          isTerminosYCondiciones: true,
          value: '',
          green: green,
        ),
      ],
    );
    final Widget webView = Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900),
        child: Container(
          margin: const EdgeInsets.only(top: 24),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 6,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: body,
        ),
      ),
    );
    return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
      builder: (context, stateInfoUi) {
        final isMobileView = stateInfoUi.screenType == ScreenType.compact;
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: isMobileView ? body : webView,
        );
      },
    );
  }
  String _ultimaActualizacionApp(Map<String, dynamic> dataApp) {
    final fecha = dataApp[EnvironmentApiRest.creadoEl];
    if (fecha == null || fecha.toString().isEmpty) return 'No disponible';
    return UtilsUi.formateaFechaCustom(fecha.toString());
  }
}
class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color green;
  final bool isTerminosYCondiciones;
  const _InfoTile({
    required this.icon,
    required this.title,
    required this.value,
    required this.green,
    this.isTerminosYCondiciones = false,
  });
  @override
  Widget build(BuildContext context) {
    const double iconBoxSize = 40;
    return Row(
      children: [
        _iconBox(iconBoxSize),
        const SizedBox(width: 16),
        isTerminosYCondiciones
            ? Flexible(
                child: ButtonTxt(
                  onPressed: () => _openUrl(context),
                  descripcion: 'Términos y condiciones',
                ),
              )
            : _descripcionInfo(context),
      ],
    );
  }
  Flexible _descripcionInfo(BuildContext context) {
    return Flexible(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomTextWidget(
            title,
            baseFontSize: 16,
            maxFontSize: 16,
            minFontSize: 16,
            color: Colors.black54,
          ),
          const SizedBox(height: 4),
          CustomTextWidget(
            value,
            baseFontSize: 14,
            maxFontSize: 14,
            minFontSize: 14,
            bold: true,
          ),
        ],
      ),
    );
  }
  Container _iconBox(double iconBoxSize) {
    return Container(
      width: iconBoxSize,
      height: iconBoxSize,
      decoration: BoxDecoration(
        color: green.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, color: green),
    );
  }
  Future<void> _openUrl(BuildContext context) async {
    final ok = await launchUrl(
      Uri.parse(Environment.urlTerminosCondiciones),
      mode: LaunchMode.externalApplication,
    );
    if (!ok && context.mounted) _showError(context);
  }
  void _showError(BuildContext context) =>
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No pudimos abrir los Términos y Condiciones'),
        ),
      );
}
class _Logo extends StatelessWidget {
  const _Logo();
  @override
  Widget build(BuildContext context) =>
      Image.asset('assets/logo.png', width: 200, height: 200);
}
