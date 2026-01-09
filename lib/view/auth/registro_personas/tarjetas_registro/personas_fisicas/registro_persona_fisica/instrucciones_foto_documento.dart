import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter_tflite_mobile/bloc/reconocimiento/reconocimiento_bloc.dart';
import 'package:yerba_mate_app/global/theme.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/custom_button.dart';
import 'package:yerba_mate_app/widgets/custom_text_widget.dart';
import 'package:yerba_mate_app/widgets/loading_texto_animado.dart';
class InstruccionesFotoDocumento extends StatelessWidget {
  final Function() onPressed;
  const InstruccionesFotoDocumento({super.key, required this.onPressed});
  @override
  Widget build(BuildContext context) {
    return _TarjetaInformacionMobile(onPressed: onPressed);
  }
}
class _TarjetaInformacionMobile extends StatelessWidget {
  final Function() onPressed;
  const _TarjetaInformacionMobile({required this.onPressed});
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
              : Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            SvgPicture.asset(
                              'assets/frame.svg',
                              fit: BoxFit.contain,
                              height: 260,
                            ),
                            _TituloTarjet(),
                            const SizedBox(height: 20),
                            _SubtituloTarjeta(),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        children: [
                          const SizedBox(height: 20),
                          CustomButton(
                            textoBoton: 'Escanear',
                            onPressed: () {
                              onPressed.call();
                            },
                          ),
                          const SizedBox(height: 10),
                        ],
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }
  ButtonStyle styleButtonOutlined() => ButtonStyle(
      maximumSize: const WidgetStatePropertyAll(Size(double.infinity, 40)),
      shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))));
}
class _SubtituloTarjeta extends StatelessWidget {
  const _SubtituloTarjeta();
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: double.infinity,
            child: CustomTextWidget(
              'La aplicación capturará las fotos para verificar tu identidad',
              baseFontSize: 22,
              minFontSize: 18,
              maxFontSize: 22,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              color: Colors.black87,
              height: 1.4,
              ignorarEscalado: true,
            ),
          ),
          const SizedBox(height: 20),
          _InfoItem(
            iconInfo: Icons.wb_incandescent_outlined,
            textoInfo: 'Evita los reflejos de luz que oculten los datos',
          ),
          const SizedBox(height: 15),
          _InfoItem(
            iconInfo: Icons.format_size,
            textoInfo: 'Asegúrate de sostener el documento en un fondo neutro',
          )
        ],
      ),
    );
  }
}
class _TituloTarjet extends StatelessWidget {
  const _TituloTarjet();
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: CustomTextWidget(
        'Escaneá\ntu documento',
        baseFontSize: 36,
        minFontSize: 24,
        maxFontSize: 36,
        bold: true,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        color: Colors.black,
        height: 1.4,
        ignorarEscalado: true,
      ),
    );
  }
}
class _InfoItem extends StatelessWidget {
  const _InfoItem({required this.textoInfo, required this.iconInfo});
  final String textoInfo;
  final IconData iconInfo;
  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          iconInfo,
          color: ThemeCDM.colorVerde,
          size: 22,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: CustomTextWidget(
            textoInfo,
            baseFontSize: 22,
            minFontSize: 18,
            maxFontSize: 22,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.start,
            color: Colors.black87,
            height: 1.4,
            ignorarEscalado: true,
          ),
        ),
      ],
    );
  }
}
