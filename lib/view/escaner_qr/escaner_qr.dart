import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/custom_button.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:view_ui_flutter/widgets/text/text_widget.dart';
import 'package:yerba_mate_app/bloc/navegacion/navegacion_bloc.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/pesaje_hv/pesaje_hv_bloc.dart';
import 'package:yerba_mate_app/global/environment.dart';
import 'package:yerba_mate_app/router/go_router.dart';
import 'package:yerba_mate_app/widgets/loading_texto_animado.dart';
class QrScanPage extends StatefulWidget {
  const QrScanPage({super.key});
  @override
  State<QrScanPage> createState() => _QrScanPageState();
}
class _QrScanPageState extends State<QrScanPage> {
  bool isExpandirEscaneados = false;
  MobileScannerController? _cameraController;
  bool _showCheck = false;
  bool _showCheckError = false;
  @override
  void initState() {
    iniciarCamara();
    super.initState();
  }
  void iniciarCamara() {
    _cameraController ??= MobileScannerController(
      formats: [BarcodeFormat.qrCode],
      autoStart: true,
      autoZoom: true,
      detectionTimeoutMs: 1500,
    );
  }
  @override
  void dispose() {
    _cameraController?.stop();
    _cameraController?.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PesajeHvBloc, PesajeHvState>(
      listenWhen: (previous, current) => !current.isWorking,
      listener: (context, state) async {
        if (state.error.isEmpty) {
          if (state.accion ==
              PesajeHvBloc.blocOnEstableceIdsOrigenNuevoPesajeHv) {
            await _cameraController?.stop();
            await _cameraController?.dispose();
            _cameraController = null;
            if (context.mounted) {
              await context.customPush(
                Gorouter.fichaPesajeQr,
                extra: (VistasApp.pesajeFicha.coleccion, ''),
              );
              setState(() {
                iniciarCamara();
              });
            }
          }
          if (state.accion == PesajeHvBloc.blocOnAgregaLoteQR) {
            log('OnAgregaLoteQR msj ${state.msj}');
            if (state.msj == Environment.loteQRAgregadoOK) {
              setState(() {
                _showCheck = true;
                log('OnAgregaLoteQR msj $_showCheck');
              });
              await Future.delayed(const Duration(seconds: 2), () {
                setState(() {
                  _showCheck = false;
                });
              });
            }
          }
        } else {
          if (state.accion == PesajeHvBloc.blocOnAgregaLoteQR) {
            setState(() {
              _showCheckError = true;
            });
            await Future.delayed(const Duration(seconds: 2), () {
              setState(() {
                _showCheckError = false;
              });
            });
          }
        }
      },
      builder: (context, state) {
        return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
          builder: (context, stateUI) {
            return LayoutBuilder(builder: (context, constraints) {
              double height = constraints.maxHeight;
              double width = constraints.maxWidth;
              if (stateUI.screenType == ScreenType.expanded) {
                width = 500;
                height = 500;
              }
              if (stateUI.screenType == ScreenType.medium) {
                width = constraints.maxWidth * .8;
                height = constraints.maxHeight * .8;
              }
              return Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                      height: height,
                      width: width,
                      child: _cameraController != null
                          ? _buildScannerQr(context)
                          : SizedBox.shrink()),
                  SizedBox(
                      width: width,
                      height: height,
                      child: _buildRecuadroLectorQr()),
                  if (_showCheck) _buildCheckLecturaQrCorrecta(),
                  if (_showCheckError) _buildCheckLecturaQrError(),
                  Positioned(
                    bottom: 15,
                    child: SafeArea(
                      child: SizedBox(
                        width: width,
                        child: Column(
                          children: [
                            _buildListaItemsEscaneados(
                                context, constraints, state),
                            const SizedBox(height: 10),
                            _buildBotonContinuar(state, context),
                          ],
                        ),
                      ),
                    ),
                  )
                ],
              );
            });
          },
        );
      },
    );
  }
  CustomButton _buildBotonContinuar(PesajeHvState state, BuildContext context) {
    return CustomButton(
      textoBoton: 'Continuar (${state.lstData.length.toString()})',
      onPressed: () {
        context.read<PesajeHvBloc>().add(OnEstableceIdsOrigenNuevoPesajeHv(
            listaIdCantidadParaPesajeHv: state.listaIdQR));
      },
    );
  }
  Container _buildListaItemsEscaneados(
      BuildContext context, BoxConstraints constraints, PesajeHvState state) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: Theme.of(context).scaffoldBackgroundColor,
      ),
      width: constraints.maxWidth - 40,
      child: Column(
        children: [
          buildCabeceraListaEscaneados(context, state),
          buildListaEscaneados(state)
        ],
      ),
    );
  }
  AnimatedOpacity _buildCheckLecturaQrCorrecta() {
    return AnimatedOpacity(
      opacity: _showCheck ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 500),
      child: const Icon(
        Icons.check_circle,
        color: Colors.green,
        size: 100,
      ),
    );
  }
  AnimatedOpacity _buildCheckLecturaQrError() {
    return AnimatedOpacity(
      opacity: _showCheckError ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 500),
      child: Transform.rotate(
        angle: 50 * 3.141592653589793238 / 180,
        child: const Icon(
          Icons.add_circle_outlined,
          color: Colors.red,
          size: 100,
        ),
      ),
    );
  }
  ClipRRect _buildRecuadroLectorQr() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: const QrScannerOverlay(
        overlayTime: Duration(seconds: 3),
      ),
    );
  }
  ClipRRect _buildScannerQr(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BlocBuilder<PesajeHvBloc, PesajeHvState>(
        builder: (context, state) {
          return Stack(
            children: [
              MobileScanner(
                controller: _cameraController,
                onDetect: (capture) {
                  final code = capture.barcodes.first.rawValue;
                  if (code != null && !state.isWorking) {
                    context.read<PesajeHvBloc>().add(OnAgregaLoteQR(code));
                  }
                },
              ),
              if (state.isWorking)
                LoadingTextoAnimado(
                    backgroundColor: Colors.transparent,
                    mensaje_1: 'Cargando...',
                    mensaje_2: 'Por favor espere')
            ],
          );
        },
      ),
    );
  }
  AnimatedContainer buildListaEscaneados(PesajeHvState state) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      height: isExpandirEscaneados
          ? state.lstData.isEmpty
              ? 41
              : state.lstData.length * 41 < 170
                  ? state.lstData.length * 41
                  : 170
          : 0,
      child: SingleChildScrollView(
        child: Column(
          children: [
            if (state.lstData.isEmpty)
              ItemQrEscaneado(
                contenido: Container(
                  padding: const EdgeInsets.all(10),
                  child: TextWidget.textMedium(
                    texto: 'No hay items escaneados',
                  ),
                ),
              )
            else
              ...state.lstData.map((e) => ItemQrEscaneado(
                    contenido: Container(
                      padding: const EdgeInsets.all(10),
                      child: TextWidget.textMedium(
                        texto: 'Lote N° - ${e['idServer'].substring(0, 9)}',
                      ),
                    ),
                  )),
          ],
        ),
      ),
    );
  }
  ItemQrEscaneado buildCabeceraListaEscaneados(
      BuildContext context, PesajeHvState state) {
    return ItemQrEscaneado(
      contenido: Container(
        padding: const EdgeInsets.all(10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                TextWidget.textMedium(
                  texto: 'Lote/s',
                  tipoFuente: FontWeight.bold,
                ),
                const SizedBox(width: 10),
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color:
                        Theme.of(context).primaryColor.withValues(alpha: 0.15),
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  child: TextWidget.textMedium(
                    texto: state.lstData.length.toString(),
                    tipoFuente: FontWeight.bold,
                    colorTextoDark: Theme.of(context).primaryColor,
                    colorTextoLight: Theme.of(context).scaffoldBackgroundColor,
                  ),
                ),
              ],
            ),
            GestureDetector(
              onTap: () {
                setState(() {
                  isExpandirEscaneados = !isExpandirEscaneados;
                });
              },
              child: Icon(
                isExpandirEscaneados
                    ? Icons.keyboard_arrow_down_rounded
                    : Icons.keyboard_arrow_up_rounded,
                size: 30,
              ),
            )
          ],
        ),
      ),
    );
  }
}
class ItemQrEscaneado extends StatelessWidget {
  final Widget contenido;
  const ItemQrEscaneado({
    super.key,
    required this.contenido,
  });
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        contenido,
        Divider(
          height: 0,
        )
      ],
    );
  }
}
class QrScannerOverlay extends StatefulWidget {
  final Duration overlayTime;
  final Color color;
  const QrScannerOverlay({
    super.key,
    this.overlayTime = const Duration(seconds: 3),
    this.color = Colors.green,
  });
  @override
  State<QrScannerOverlay> createState() => _QrScannerOverlayState();
}
class _QrScannerOverlayState extends State<QrScannerOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat();
  }
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double side = constraints.maxWidth * 0.7;
        final Offset topLeft = Offset(
          (constraints.maxWidth - side) / 2,
          (constraints.maxHeight - side) / 2,
        );
        return Stack(
          children: [
            ColorFiltered(
              colorFilter: const ColorFilter.mode(
                  Colors.black54, BlendMode.srcOut),
              child: Stack(children: [
                Container(color: Colors.black54),
                Positioned(
                  left: topLeft.dx,
                  top: topLeft.dy,
                  width: side,
                  height: side,
                  child: Container(color: Colors.transparent),
                ),
              ]),
            ),
            Positioned.fromRect(
              rect: Rect.fromLTWH(topLeft.dx, topLeft.dy, side, side),
              child: CustomPaint(
                painter: _CornerPainter(color: widget.color, stroke: 4),
              ),
            ),
          ],
        );
      },
    );
  }
}
class _CornerPainter extends CustomPainter {
  final Color color;
  final double stroke;
  const _CornerPainter({required this.color, required this.stroke});
  @override
  void paint(Canvas canvas, Size size) {
    final Paint p = Paint()
      ..color = color
      ..strokeWidth = stroke
      ..style = PaintingStyle.stroke;
    const double len = 28;
    canvas.drawLine(Offset(0, 0), Offset(len, 0), p);
    canvas.drawLine(Offset(0, 0), Offset(0, len), p);
    canvas.drawLine(Offset(size.width - len, 0), Offset(size.width, 0), p);
    canvas.drawLine(Offset(size.width, 0), Offset(size.width, len), p);
    canvas.drawLine(Offset(0, size.height - len), Offset(0, size.height), p);
    canvas.drawLine(Offset(0, size.height), Offset(len, size.height), p);
    canvas.drawLine(Offset(size.width, size.height - len),
        Offset(size.width, size.height), p);
    canvas.drawLine(Offset(size.width - len, size.height),
        Offset(size.width, size.height), p);
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
