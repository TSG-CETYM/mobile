import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:view_ui_flutter/widgets/widgets.dart';
import 'package:yerba_mate_app/global/theme.dart';
import 'package:yerba_mate_app/router/go_router.dart';
import 'package:yerba_mate_app/widgets/custom_text_widget.dart';
class SeleccionTipoPesaje extends StatefulWidget {
  const SeleccionTipoPesaje({super.key});
  @override
  State<SeleccionTipoPesaje> createState() => _SeleccionTipoPesajeState();
}
class _SeleccionTipoPesajeState extends State<SeleccionTipoPesaje> {
  @override
  void initState() {
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
      builder: (context, stateUI) {
        return LayoutBuilder(builder: (context, constraints) {
          return Container(
            padding: EdgeInsets.all(10),
            child: stateUI.screenType == ScreenType.compact
                ? _buildSeccionMobile(constraints)
                : _buildSeccionWeb(
                    constraints),
          );
        });
      },
    );
  }
  Row _buildSeccionWeb(BoxConstraints constraints) => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: _SelectorTipoPesaje(
              titulo: 'Selección Manual',
              subtitulo: 'Selecciona manualmente los Lotes',
              ruta: Gorouter.fichaPesajePropietario,
              icon: Icons.back_hand_outlined,
            ),
          ),
          SizedBox(
            width: constraints.maxWidth * 0.05,
          ),
          Flexible(
            child: _SelectorTipoPesaje(
              titulo: 'Selección por QR',
              subtitulo: 'Escanea el codigo QR del Lote',
              ruta: Gorouter.escanerQr,
              icon: Icons.qr_code_2_outlined,
            ),
          )
        ],
      );
  Column _buildSeccionMobile(BoxConstraints constraints) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _SelectorTipoPesaje(
          titulo: 'Selección Manual',
          subtitulo: 'Selecciona manualmente los Lotes',
          ruta: Gorouter.fichaPesajePropietario,
          icon: Icons.back_hand_outlined,
        ),
        SizedBox(
          height: constraints.maxWidth * 0.05,
        ),
        _SelectorTipoPesaje(
          titulo: 'Selección por QR',
          subtitulo: 'Escanea el codigo QR del Lote',
          ruta: Gorouter.escanerQr,
          icon: Icons.qr_code_2_outlined,
        )
      ],
    );
  }
}
class _SelectorTipoPesaje extends StatelessWidget {
  final IconData icon;
  final String ruta;
  final String titulo;
  final String subtitulo;
  const _SelectorTipoPesaje({
    required this.icon,
    required this.ruta,
    required this.titulo,
    required this.subtitulo,
  });
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
      builder: (context, stateUi) {
        return LayoutBuilder(builder: (context, constraints) {
          return InkWellWidget(
            onTap: () => context.customPush(ruta),
            child: Card(
                child: Container(
                    constraints: BoxConstraints(
                      maxHeight: stateUi.screenType == ScreenType.expanded
                          ? 500
                          : double.infinity,
                      maxWidth: stateUi.screenType == ScreenType.expanded
                          ? 500
                          : double.infinity,
                    ),
                    color: stateUi.screenType == ScreenType.compact
                        ? ThemeCDM.colorFondoMarron
                        : ThemeCDM.colorBlanco,
                    padding: EdgeInsets.all(10),
                    width: stateUi.screenType == ScreenType.medium
                        ? 400
                        : constraints.maxWidth * 0.95,
                    height: stateUi.screenType == ScreenType.medium
                        ? 300
                        : constraints.maxWidth * 0.6,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircleAvatar(
                          backgroundColor: Theme.of(context)
                              .primaryColor
                              .withValues(alpha: 0.1),
                          radius: 30,
                          child: Icon(
                            icon,
                            size: 40,
                            color: Theme.of(context).primaryColor,
                          ),
                        ),
                        SizedBox(
                          height: 10,
                        ),
                        CustomTextWidget(
                          titulo,
                          baseFontSize: 36,
                          minFontSize: 36,
                          maxFontSize: 36,
                          ignorarEscalado: true,
                          bold: true,
                          color: Colors.black,
                        ),
                        CustomTextWidget(
                          subtitulo,
                          baseFontSize: 22,
                          minFontSize: 22,
                          maxFontSize: 22,
                          ignorarEscalado: true,
                          maxLines: 3,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ))),
          );
        });
      },
    );
  }
}
