import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:yerba_mate_app/global/environment.dart';
import 'package:yerba_mate_app/widgets/buttons/boton_txt_personalizado.dart';
class BtnTerminosCondiciones extends StatefulWidget {
  const BtnTerminosCondiciones({super.key});
  static final Uri _terminosUrl = Uri.parse(Environment.urlTerminosCondiciones);
  @override
  State<BtnTerminosCondiciones> createState() => _BtnTerminosCondicionesState();
}
class _BtnTerminosCondicionesState extends State<BtnTerminosCondiciones> {
  @override
  Widget build(BuildContext context) => ButtonTxt(
        onPressed: () => _openUrl(context),
        descripcion: Environment.literalTerminosCondiciones,
      );
  Future<void> _openUrl(BuildContext context) async {
    final ok = await launchUrl(
      BtnTerminosCondiciones._terminosUrl,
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
