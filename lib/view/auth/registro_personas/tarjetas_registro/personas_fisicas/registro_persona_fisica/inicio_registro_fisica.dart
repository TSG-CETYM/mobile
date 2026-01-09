import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:view_ui_flutter/widgets/text/text_widget.dart';
import 'package:yerba_mate_app/global/theme.dart';
import 'package:yerba_mate_app/view/auth/registro_personas/tarjetas_registro/estructuras_base_registro/taretas_informacion_registro_web.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/custom_button.dart';
import 'package:yerba_mate_app/widgets/imagen_view.dart';
class InicioRegistroPersonaFisica extends StatelessWidget {
  final Function() onPressed;
  const InicioRegistroPersonaFisica({super.key, required this.onPressed});
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
      builder: (context, state) {
        switch (state.screenType) {
          case ScreenType.compact:
            return _TarjetaInformacionMobile(onPressed: onPressed);
          default:
            return TarjetasInformacionRegistroWeb(
              titulo: _TituloTarjeta(),
              subtitulo: _SubtituloTarjeta(),
              imagen: ImagenView(
                  isWebView: true, imagePath: 'assets/credencial.svg'),
              boton: _BotonTarjeta(onPressed: onPressed),
            );
        }
      },
    );
  }
}
class _TarjetaInformacionMobile extends StatelessWidget {
  const _TarjetaInformacionMobile({
    required this.onPressed,
  });
  final Function() onPressed;
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          mainAxisSize: MainAxisSize.max,
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _tituloSubtituloApartado(),
            ImagenView(isWebView: false, imagePath: 'assets/credencial.svg'),
            CustomButton(
              textoBoton: 'Empezar',
              onPressed: onPressed,
            ),
          ],
        ),
      ),
    );
  }
  Column _tituloSubtituloApartado() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.start,
      spacing: 10,
      children: [
        _TituloTarjeta(),
        _SubtituloTarjeta(),
      ],
    );
  }
}
class _SubtituloTarjeta extends StatelessWidget {
  const _SubtituloTarjeta();
  @override
  Widget build(BuildContext context) {
    return TextWidget.textLarge(
      texto:
          'Escanea tu DNI para confirmar tu identidad y acceder a todas las funcionalidades.',
      maxlineas: 5,
    );
  }
}
class _TituloTarjeta extends StatelessWidget {
  const _TituloTarjeta();
  @override
  Widget build(BuildContext context) {
    return Text(
      maxLines: 5,
      'Escanea tu documento y verifica tu identidadde forma rápida y fácil',
      style: ThemeCDM.style.copyWith(
        fontSize: 30,
        fontWeight: FontWeight.bold,
        color: Colors.black,
      ),
    );
  }
}
class _BotonTarjeta extends StatelessWidget {
  final Function() onPressed;
  const _BotonTarjeta({required this.onPressed});
  @override
  Widget build(BuildContext context) {
    return CustomButton(
      textoBoton: 'Empezar',
      onPressed: onPressed,
      anchoBoton: 200,
    );
  }
}
