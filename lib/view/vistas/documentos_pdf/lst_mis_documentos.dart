import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_utils_providers/flutter_utils_providers.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:view_ui_flutter/widgets/inwell_widget.dart' show InkWellWidget;
import 'package:yerba_mate_app/bloc/mis_documentos/mis_documentos_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/visualizador/visualizador_bloc.dart';
import 'package:yerba_mate_app/widgets/custom_text_widget.dart';
class LstMisDocumentos extends StatefulWidget {
  final ArchivoModel archivo;
  final Function(bool) onLoading;
  const LstMisDocumentos(
      {super.key, required this.archivo, required this.onLoading});
  @override
  State<LstMisDocumentos> createState() => _LstMisDocumentosState();
}
class _LstMisDocumentosState extends State<LstMisDocumentos> {
  late Widget pdfViewer;
  Widget _generarWidget(Uint8List file) {
    return SfPdfViewer.memory(file, onDocumentLoaded: (details) {
      widget.onLoading(false);
    },
        pageLayoutMode: PdfPageLayoutMode.single,
        enableTextSelection: false,
        initialZoomLevel: 1.0,
        canShowHyperlinkDialog: false,
        enableDocumentLinkAnnotation: false,
        enableDoubleTapZooming: false,
        enableHyperlinkNavigation: false,
        canShowScrollHead: false,
        canShowTextSelectionMenu: false,
        canShowScrollStatus: false,
        interactionMode: PdfInteractionMode.pan);
  }
  @override
  void initState() {
    super.initState();
    widget.onLoading(true);
    pdfViewer = Center(
      child: CircularProgressIndicator(),
    );
  }
  @override
  Widget build(BuildContext context) {
    return BlocListener<MisDocumentosBloc, MisDocumentosState>(
      listenWhen: (previous, current) =>
          !current.isWorking &&
          current.idArchivoActualizado == widget.archivo.idServer,
      listener: (context, state) {
        if (state.lstArchivos.any((element) =>
            element.idServer == widget.archivo.idServer &&
            element.archivo.isNotEmpty)) {
          pdfViewer = _generarWidget(state.lstArchivos
              .firstWhere(
                  (element) => element.idServer == widget.archivo.idServer)
              .archivo);
        } else {
          pdfViewer = const Center(
            child: Text('No se pudo cargar el archivo'),
          );
        }
      },
      child: Container(
        padding: EdgeInsets.all(3),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: InkWellWidget(
                  onTap: () => context.read<VisualizadorBloc>().add(
                      OnIniciaCarga(
                          urlArchivo: widget.archivo.urlArchivo,
                          tituloPdf: widget.archivo.nombreArchivo)),
                  child: AbsorbPointer(child: pdfViewer)),
            ),
            Divider(),
            Padding(
              padding: const EdgeInsets.only(left: 7, right: 5),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomTextWidget(
                          widget.archivo.nombreArchivo,
                          baseFontSize: 18,
                          minFontSize: 18,
                          maxFontSize: 18,
                          ignorarEscalado: true,
                          bold: true,
                          color: Colors.black,
                          maxLines: 4,
                        ),
                        CustomTextWidget(
                            FlutterUtilsProvider.formateaCreadoEl(
                                    creadoEl: widget.archivo.fecha)
                                .substring(0, 16),
                            baseFontSize: 16,
                            minFontSize: 16,
                            maxFontSize: 16,
                            ignorarEscalado: true,
                            maxLines: 4,
                            color: Colors.black45),
                      ],
                    ),
                  ),
                  Opciones(
                      urlAdjunto: widget.archivo.urlArchivo,
                      child: Icon(Icons.more_vert_rounded,
                          color: Colors.black, size: 20)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
class Opciones extends StatefulWidget {
  const Opciones({super.key, required this.child, required this.urlAdjunto});
  final Widget child;
  final String urlAdjunto;
  @override
  State<Opciones> createState() => _OpcionesState();
}
class _OpcionesState extends State<Opciones> {
  final controller = MenuController();
  @override
  void dispose() {
    controller.close();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return MenuAnchor(
      controller:
          controller,
      style: MenuStyle(
        backgroundColor: WidgetStateProperty.all(Colors.white),
        elevation:
            WidgetStateProperty.all(4.0),
        padding: WidgetStateProperty.all(
          EdgeInsets.zero,
        ),
        shape: WidgetStateProperty.all(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10.0),
          ),
        ),
      ),
      menuChildren: [
        MenuItemButton(
          onPressed: () {
            context
                .read<VisualizadorBloc>()
                .add(OnCompartir(urlPdf: widget.urlAdjunto));
          },
          child: Row(
            children: [
              SizedBox(width: 10),
              Icon(
                Icons.share,
                color: Theme.of(context).primaryColor,
                size: 20,
              ),
              SizedBox(width: 10),
              Text('Compartir'),
              SizedBox(width: 10),
            ],
          ),
        ),
        MenuItemButton(
          onPressed: () {
            context
                .read<VisualizadorBloc>()
                .add(OnImprimir(urlPdf: widget.urlAdjunto));
          },
          child: Row(
            children: [
              SizedBox(width: 10),
              Icon(
                Icons.print,
                color: Theme.of(context).primaryColor,
                size: 20,
              ),
              SizedBox(width: 10),
              Text('Imprimir'),
              SizedBox(width: 10),
            ],
          ),
        ),
      ],
      child: InkWellWidget(
          onTap: () {
            controller.open();
          },
          child: widget.child),
    );
  }
}
