import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/custom_button.dart';
import 'package:flutter_tflite_mobile/bloc/reconocimiento/reconocimiento_bloc.dart';
import 'package:yerba_mate_app/widgets/custom_text_widget.dart';
import 'package:yerba_mate_app/widgets/loading_texto_animado.dart';
class InstruccionesFotoManual extends StatelessWidget {
  final String title;
  final Function() onPressed;
  const InstruccionesFotoManual(
      {super.key, required this.title, required this.onPressed});
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
      builder: (context, state) {
        switch (state.screenType) {
          case ScreenType.compact:
            return _TarjetaInformacionMobile(
                onPressed: onPressed, titulo: title);
          default:
            return Container();
        }
      },
    );
  }
}
class _TarjetaInformacionMobile extends StatelessWidget {
  final Function() onPressed;
  final String titulo;
  const _TarjetaInformacionMobile(
      {required this.onPressed, required this.titulo});
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ReconocimientoBloc, ReconocimientoState>(
      builder: (context, state) {
        return SafeArea(
          child: state.isWorking
              ? Center(
                  child: LoadingTextoAnimado(
                    mensaje_1: 'Procesando imágenes del DNI',
                    mensaje_2: 'Por favor, espere un momento',
                  ),
                )
              : Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: Column(
                    mainAxisSize: MainAxisSize.max,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _TituloSubtituloTarjeta(
                        titulo: titulo,
                      ),
                      SizedBox(height: 10),
                      CustomButton(
                        isWorking: state.isWorking,
                        textoBoton: 'Sacar fotografías',
                        onPressed: onPressed,
                      ),
                    ],
                  ),
                ),
        );
      },
    );
  }
  ButtonStyle styleButtonOutlined() => ButtonStyle(
      maximumSize: WidgetStatePropertyAll(Size(double.infinity, 40)),
      shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))));
}
class _TituloSubtituloTarjeta extends StatelessWidget {
  const _TituloSubtituloTarjeta({required this.titulo});
  final String titulo;
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 15,
      children: [
        _titulo(),
        _subtitulo(),
        _descripcionInstruccion(
          desc: '1. Fotografía del FRENTE de tu DNI',
        ),
        _descripcionInstruccion(
          desc: '2. Fotografía del DORSO de tu DNI',
        ),
      ],
    );
  }
  Widget _descripcionInstruccion({required String desc}) {
    return CustomTextWidget(
      desc,
      baseFontSize: 16,
      minFontSize: 14,
      maxFontSize: 20,
      maxLines: 6,
      color: Colors.black,
      bold: true,
      height: 1.33,
    );
  }
  CustomTextWidget _subtitulo() {
    return CustomTextWidget(
      'Para completar el proceso de validación, deberás tomar dos fotografías de tu documento de identidad:',
      baseFontSize: 22,
      minFontSize: 22,
      maxFontSize: 22,
      maxLines: 6,
      height: 1.33,
      ignorarEscalado: true,
    );
  }
  CustomTextWidget _titulo() {
    return CustomTextWidget(
      titulo,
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
