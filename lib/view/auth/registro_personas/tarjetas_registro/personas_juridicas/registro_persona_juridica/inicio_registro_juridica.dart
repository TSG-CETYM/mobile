import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:view_ui_flutter/widgets/widgets.dart';
import 'package:yerba_mate_app/global/theme.dart';
import 'package:yerba_mate_app/view/auth/registro_personas/tarjetas_registro/estructuras_base_registro/taretas_informacion_registro_web.dart';
import 'package:yerba_mate_app/view/auth/registro_personas/tarjetas_registro/estructuras_base_registro/tarjetas_informacion_registro_base_mobile.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/custom_button.dart';
import 'package:yerba_mate_app/widgets/custom_text_widget.dart';
class InicioRegistroPersonaJuridica extends StatelessWidget {
  final Function() onPressed;
  const InicioRegistroPersonaJuridica({super.key, required this.onPressed});
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
        builder: (context, state) {
      switch (state.screenType) {
        case ScreenType.compact:
          return _TarjetaInformacionMobile(onPressed: onPressed);
        default:
          return _TarjetaInformacionWeb(
            onPressed: onPressed,
          );
      }
    });
  }
}
class _TarjetaInformacionWeb extends StatelessWidget {
  final Function() onPressed;
  const _TarjetaInformacionWeb({required this.onPressed});
  @override
  Widget build(BuildContext context) {
    return TarjetasInformacionRegistroWeb(
      titulo: _TituloTarjeta(),
      subtitulo: _SubtituloTarjeta(),
      imagen: _ImagenTarjeta(),
      boton: _BotonTarjeta(
        onPressed: onPressed,
      ),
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
    return TarjetasInformacionRegistroMobile(
      onPressed: onPressed,
      children: [
        _TituloTarjeta(),
        SizedBox(height: 10),
        _SubtituloTarjeta(),
        Center(
          child: SvgPicture.asset(
            'assets/documentos.svg',
            fit: BoxFit.contain,
            height: 260,
          ),
        )
      ],
    );
  }
}
class _TituloTarjeta extends StatelessWidget {
  const _TituloTarjeta();
  final String titulo =
      'Sube tus documentos\ny completa los datos\npara realizar el registro\nde tu empresa';
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
      builder: (context, stateInfoUi) {
        return (stateInfoUi.screenType == ScreenType.compact)
            ? CustomTextWidget(
                titulo,
                baseFontSize: 36,
                minFontSize: 24,
                maxFontSize: 36,
                color: Colors.black,
                bold: true,
                maxLines: 6,
                height: 1.33,
                ignorarEscalado: true,
              )
            : Text(
                titulo,
                style: ThemeCDM.style.copyWith(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              );
      },
    );
  }
}
class _SubtituloTarjeta extends StatelessWidget {
  const _SubtituloTarjeta();
  final String subTitulo =
      'Completa los requisitos y accede\na todas las funcionalidades\nde forma rápida.';
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
      builder: (context, stateInfoUi) {
        return (stateInfoUi.screenType == ScreenType.compact)
            ? CustomTextWidget(
                subTitulo,
                baseFontSize: 16,
                minFontSize: 14,
                maxFontSize: 20,
                color: Colors.black87,
                maxLines: 7,
                overflow: TextOverflow.ellipsis,
                height: 1.4,
                ignorarEscalado: true,
              )
            : TextWidget.textLarge(
                texto: subTitulo,
                maxlineas: 5,
                overflow: TextOverflow.ellipsis);
      },
    );
  }
}
class _ImagenTarjeta extends StatelessWidget {
  const _ImagenTarjeta();
  @override
  Widget build(BuildContext context) {
    return FittedBox(
        child: SvgPicture.asset(
      'assets/documentos.svg',
    ));
  }
}
class _BotonTarjeta extends StatelessWidget {
  final Function() onPressed;
  const _BotonTarjeta({required this.onPressed});
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      crossAxisAlignment: CrossAxisAlignment.center,
      spacing: 10,
      children: [
        TextButton(
            child: Text(
              'Volver',
              style: TextStyle(
                color: ThemeCDM.colorMarron,
                fontSize: 16,
              ),
            ),
            onPressed: () {
              context.pop();
            }),
        CustomButton(
          anchoBoton: 250,
          textoBoton: 'Empezar',
          onPressed: onPressed,
        ),
      ],
    );
  }
}
