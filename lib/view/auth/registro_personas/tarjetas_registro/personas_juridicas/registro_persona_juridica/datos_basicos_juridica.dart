import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'dart:math' as math;
import 'package:view_ui_flutter/widgets/widgets.dart';
import 'package:yerba_mate_app/bloc/registro/registro_bloc.dart';
import 'package:yerba_mate_app/global/theme.dart';
import 'package:yerba_mate_app/widgets/buttons/btn_siguiente.dart';
import 'package:yerba_mate_app/widgets/pdf_preview_widget.dart';
import 'package:yerba_mate_app/widgets/vista_base_registro_mobile.dart';
class DatosBasicosJuridica extends StatefulWidget {
  const DatosBasicosJuridica({
    super.key,
  });
  @override
  State<DatosBasicosJuridica> createState() => _DatosBasicosJuridicaState();
}
class _DatosBasicosJuridicaState extends State<DatosBasicosJuridica> {
  late TextEditingController cuitController;
  @override
  void initState() {
    super.initState();
    cuitController = TextEditingController();
  }
  @override
  void dispose() {
    cuitController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RegistroBloc, RegistroState>(
      builder: (context, stateRegistro) {
        return Stack(
          children: [
            SingleChildScrollView(
              child: VistaBaseRegistroMobile(
                titulo: 'Paso 1°: Cuit',
                children: [
                  TextfieldWidget.texto(
                    controller: cuitController,
                    labelTitulo: '',
                  ),
                  SizedBox(height: 50),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10.0),
                    child: Text(
                      'Paso 2°: Documentación',
                      style: TextStyle(
                          color: Theme.of(context).textTheme.titleMedium?.color,
                          fontWeight: FontWeight.bold,
                          fontSize: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.fontSize),
                    ),
                  ),
                  if (stateRegistro.documentos.isEmpty)
                    InkWellWidget(
                      onTap: () => context
                          .read<RegistroBloc>()
                          .add(OnAdjuntaDocumentacion()),
                      child: DottedBorderContainer(),
                    )
                  else
                    _buildPrevisualizacionArchivo(
                        documento: stateRegistro.documentos),
                ],
              ),
            ),
            Positioned(
              bottom: 20,
              right: 20,
              child: Align(
                  alignment: Alignment.bottomRight,
                  child: BtnSiguiente(
                    onPressed: () {
                      context.read<RegistroBloc>().add(
                          OnCargaDataPersonaJuridica(
                              cuit: cuitController.text));
                    },
                    anchoBoton: 150,
                    borderRadius: 15,
                    isWorking: stateRegistro.isWorking,
                  )),
            )
          ],
        );
      },
    );
  }
  Widget _buildPrevisualizacionArchivo(
          {required Map<String, dynamic> documento}) =>
      Container(
        width: MediaQuery.sizeOf(context).width,
        padding: const EdgeInsets.all(20.0),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(
            color: Colors.black,
            style: BorderStyle.solid,
          ),
          borderRadius: BorderRadius.circular(15.0),
        ),
        child: PdfPreviewWidget(
          fileName: _nombreDelArchivo(
            keyDocumento: documento.keys.last,
          ),
        ),
      );
  String _nombreDelArchivo({required String keyDocumento}) {
    final List<String> nombreArchivo = keyDocumento.split('/');
    return nombreArchivo.last;
  }
}
class DottedBorderContainer extends StatelessWidget {
  const DottedBorderContainer({super.key});
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
      builder: (context, stateInfoUiApp) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            border: stateInfoUiApp.screenType == ScreenType.compact
                ? Border.all(
                    color: Colors.black,
                    style: BorderStyle.solid,
                  )
                : null,
            borderRadius: BorderRadius.circular(15.0),
          ),
          padding: EdgeInsets.all(12.0),
          width: MediaQuery.sizeOf(context).width,
          child: CustomPaint(
            painter: _DashedBorderPainter(
              color: Colors.black26,
              strokeWidth: 1.0,
              dashLength: 15.0,
              dashGap: 10.0,
              borderRadius: 15.0,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.backup_outlined,
                    size: 110, color: ThemeCDM.colorPrimario),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: TextWidget.titleSmall(
                    texto: 'Subir archivo\n(Contrato Social)',
                    textAling: TextAlign.center,
                    colorTextoDark: Colors.black26,
                    colorTextoLight: Colors.black26,
                  ),
                ),
                SizedBox(height: 5),
              ],
            ),
          ),
        );
      },
    );
  }
}
class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double dashLength;
  final double dashGap;
  final double borderRadius;
  _DashedBorderPainter({
    required this.color,
    required this.strokeWidth,
    required this.dashLength,
    required this.dashGap,
    required this.borderRadius,
  });
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(
      rect,
      Radius.circular(borderRadius),
    );
    final path = Path()..addRRect(rrect);
    for (final pathMetric in path.computeMetrics()) {
      double distance = 0.0;
      while (distance < pathMetric.length) {
        final nextDistance = math.min(pathMetric.length, distance + dashLength);
        final segment = pathMetric.extractPath(distance, nextDistance);
        canvas.drawPath(segment, paint);
        distance = nextDistance + dashGap;
      }
    }
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
