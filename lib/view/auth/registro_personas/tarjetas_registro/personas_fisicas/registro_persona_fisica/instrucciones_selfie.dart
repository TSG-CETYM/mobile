import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:flutter_tflite_mobile/bloc/reconocimiento/reconocimiento_bloc.dart';
import 'package:view_ui_flutter/widgets/widgets.dart';
import 'package:yerba_mate_app/bloc/registro/registro_bloc.dart';
import 'package:yerba_mate_app/global/theme.dart';
import 'package:yerba_mate_app/view/auth/registro_personas/tarjetas_registro/estructuras_base_registro/taretas_informacion_registro_web.dart';
import 'package:yerba_mate_app/widgets/custom_text_widget.dart';
import 'package:yerba_mate_app/widgets/imagen_view.dart';
import 'package:yerba_mate_app/widgets/loading_texto_animado.dart';
class InstrucionesSelfie extends StatelessWidget {
  final Function() onPressed;
  const InstrucionesSelfie({super.key, required this.onPressed});
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RegistroBloc, RegistroState>(
      builder: (context, stateRegistro) {
        return BlocBuilder<ReconocimientoBloc, ReconocimientoState>(
          builder: (context, stateReconocimiento) {
            bool condicionIsLoading = stateReconocimiento.isWorking;
            return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
              builder: (context, state) {
                switch (state.screenType) {
                  case ScreenType.compact:
                    return condicionIsLoading
                        ? LoadingTextoAnimado(
                            mensaje_1: 'Validando tu identidad...',
                            mensaje_2: 'Por favor, espera un momento.',
                          )
                        : _TarjetaInformacionMobile(onPressed: onPressed);
                  default:
                    return TarjetasInformacionRegistroWeb(
                      titulo: _TituloTarjeta(),
                      subtitulo: _SubtituloTarjeta(),
                      imagen: ImagenView(
                        isWebView: true,
                        imagePath: 'assets/instruccion_selfie.svg',
                      ),
                      boton: _BotonTarjeta(onPressed: onPressed),
                    );
                }
              },
            );
          },
        );
      },
    );
  }
}
class _TarjetaInformacionMobile extends StatelessWidget {
  final Function() onPressed;
  const _TarjetaInformacionMobile({required this.onPressed});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Column(
        mainAxisSize: MainAxisSize.max,
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _TituloTarjeta(),
          _SubtituloTarjeta(),
          ImagenView(
            isWebView: false,
            imagePath: 'assets/instruccion_selfie.svg',
          ),
          _BotonTomarSelfie(onPressed: onPressed),
        ],
      ),
    );
  }
}
class _SubtituloTarjeta extends StatelessWidget {
  const _SubtituloTarjeta();
  @override
  Widget build(BuildContext context) {
    return CustomTextWidget(
      'Grabá un video siguiendo las instrucciones para confirmar tu identidad.',
      baseFontSize: 16,
      minFontSize: 14,
      maxFontSize: 20,
      color: Colors.black87,
      maxLines: 7,
      overflow: TextOverflow.ellipsis,
      height: 1.4,
      ignorarEscalado: true,
    );
  }
}
class _TituloTarjeta extends StatelessWidget {
  const _TituloTarjeta();
  @override
  Widget build(BuildContext context) {
    return CustomTextWidget(
      'Validación de identidad en proceso',
      baseFontSize: 36,
      minFontSize: 24,
      maxFontSize: 36,
      color: Colors.black,
      bold: true,
      maxLines: 6,
      height: 1.33,
      ignorarEscalado: true,
    );
  }
}
class _BotonTomarSelfie extends StatelessWidget {
  const _BotonTomarSelfie({
    required this.onPressed,
  });
  final Function() onPressed;
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ReconocimientoBloc, ReconocimientoState>(
      builder: (context, state) {
        return AbsorbPointer(
          absorbing: state.isWorking,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                style: ButtonStyle(
                  padding: WidgetStateProperty.resolveWith<EdgeInsetsGeometry?>(
                    (Set<WidgetState> states) {
                      return EdgeInsets.all(15);
                    },
                  ),
                  backgroundColor: WidgetStateProperty.resolveWith<Color>(
                    (Set<WidgetState> states) {
                      return ThemeCDM.colorVerde;
                    },
                  ),
                ),
                onPressed: onPressed,
                icon: state.isWorking
                    ? CircularProgressIndicator()
                    : Icon(Icons.play_arrow_outlined, size: 40),
                color: ThemeCDM.colorBlanco,
              ),
              TextWidget.textMedium(texto: 'Grabar video')
            ],
          ),
        );
      },
    );
  }
}
class _BotonTarjeta extends StatelessWidget {
  final Function() onPressed;
  const _BotonTarjeta({required this.onPressed});
  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      style: styleButtonOutlined(),
      onPressed: onPressed,
      child: Text(
        'Tomar Selfie',
        style: TextStyle(
          fontSize: 16,
        ),
      ),
    );
  }
  ButtonStyle styleButtonOutlined() => ButtonStyle(
      maximumSize: WidgetStatePropertyAll(Size(double.infinity, 40)),
      shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))));
}
