import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_tflite_mobile/bloc/reconocimiento/reconocimiento_bloc.dart';
import 'package:yerba_mate_app/global/theme.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/custom_button.dart';
import 'package:yerba_mate_app/widgets/buttons/boton_txt_personalizado.dart';
import 'package:yerba_mate_app/widgets/custom_text_widget.dart';
import 'package:yerba_mate_app/widgets/imagen_view.dart';
class ErrorValidacionIdentidadView extends StatelessWidget {
  final Function() onPressedContinuarManualmente;
  final Function() onPressedReintentarValidacion;
  const ErrorValidacionIdentidadView(
      {super.key,
      required this.onPressedContinuarManualmente,
      required this.onPressedReintentarValidacion});
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ReconocimientoBloc, ReconocimientoState>(
      builder: (context, stateReconocimient) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Column(
              mainAxisSize: MainAxisSize.max,
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _tituloSubtituloApartado(),
                _imagenApartado(),
                _botonApartado(),
              ],
            ),
          ),
        );
      },
    );
  }
  Column _botonApartado() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      spacing: 10,
      children: [
        CustomButton(
          textoBoton: 'Reintentar validación',
          onPressed: onPressedReintentarValidacion,
        ),
        ButtonTxt(
          onPressed: onPressedContinuarManualmente,
          descripcion: 'Continuar manualmente',
          colorTexto: ThemeCDM.colorVerdeOscuroCeTYM,
          fontSize: 22,
        )
      ],
    );
  }
  ImagenView _imagenApartado() {
    return ImagenView(
      imagePath: 'assets/no_validacion.svg',
      isWebView: false,
    );
  }
  Column _tituloSubtituloApartado() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        CustomTextWidget(
          'No pudimos validar tu identidad',
          baseFontSize: 37,
          minFontSize: 37,
          maxFontSize: 37,
          bold: true,
          color: Colors.black,
          maxLines: 3,
          ignorarEscalado: true,
        ),
        const SizedBox(height: 12),
        CustomTextWidget(
          'Por algún motivo, el proceso de validación no fue exitoso. Pero no te preocupes, puedes volver a intentar el proceso o continuar de forma manual.',
          baseFontSize: 22,
          minFontSize: 22,
          maxFontSize: 24,
          color: Colors.black45,
          maxLines: 6,
          textAlign: TextAlign.start,
          height: 1.4,
          ignorarEscalado: true,
        ),
      ],
    );
  }
}
