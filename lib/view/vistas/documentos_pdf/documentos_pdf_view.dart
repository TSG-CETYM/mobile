import 'dart:math' show max;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:view_ui_flutter/widgets/widgets.dart';
import 'package:yerba_mate_app/bloc/mis_documentos/mis_documentos_bloc.dart';
import 'package:yerba_mate_app/view/vistas/documentos_pdf/lst_mis_documentos.dart'
    show LstMisDocumentos;
class DocumentosPDFView extends StatelessWidget {
  const DocumentosPDFView({super.key});
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
      builder: (context, stateInfoUiApp) {
        return BlocConsumer<MisDocumentosBloc, MisDocumentosState>(
            listenWhen: (previous, current) =>
                !current.isWorking &&
                current.accion == MisDocumentosBloc.blocOnInitMisDocumentos,
            listener: (context, state) {},
            builder: (context, stateMisDocumentos) {
              final lstDocumentos = stateMisDocumentos.lstArchivos;
              return Stack(
                alignment: Alignment.center,
                children: [
                  _WebView(
                    lstDocumentos: stateMisDocumentos.accion ==
                            MisDocumentosBloc.blocOnInitMisDocumentos
                        ? []
                        : lstDocumentos,
                  ),
                  if (stateMisDocumentos.isWorking &&
                      stateMisDocumentos.accion ==
                          MisDocumentosBloc.blocOnObtieneMisDocumentos)
                    LoadingWidget(descripcion: 'Cargando documentos...'),
                ],
              );
            });
      },
    );
  }
}
class _WebView extends StatefulWidget {
  const _WebView({
    required this.lstDocumentos,
  });
  final List<ArchivoModel> lstDocumentos;
  @override
  State<_WebView> createState() => _WebViewState();
}
class _WebViewState extends State<_WebView> {
  Map<String, bool> isLoadingFile = {};
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constrains) {
        const double spacing =
            10.0;
        const double runSpacing =
            10.0;
        const double a4AspectRatio =
            1.4142;
        const double horizontalParentPadding = spacing;
        return SizedBox(
          width: constrains.maxWidth,
          height: constrains.maxHeight,
          child: BlocBuilder<MisDocumentosBloc, MisDocumentosState>(
            builder: (context, stateDocumentos) {
              return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
                builder: (context, stateUi) {
                  int itemsPerRow;
                  switch (stateUi.screenType) {
                    case ScreenType
                          .expanded:
                      itemsPerRow = 5;
                      break;
                    case ScreenType.medium:
                      itemsPerRow = 4;
                      break;
                    case ScreenType.compact:
                      itemsPerRow = 2;
                    default:
                      itemsPerRow = 4;
                  }
                  final double widthAvailableForWrap =
                      max(0.0, constrains.maxWidth - horizontalParentPadding);
                  final double totalHorizontalSpacingInWrap = max(
                      0.0, itemsPerRow > 1 ? (itemsPerRow - 1) * spacing : 0.0);
                  final double itemWidth = itemsPerRow > 0
                      ? max(
                          0.0,
                          (widthAvailableForWrap -
                                  totalHorizontalSpacingInWrap) /
                              itemsPerRow)
                      : 0.0;
                  final double itemHeight = itemWidth * a4AspectRatio;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration:
                        _decoracionContenedor(),
                    child: SingleChildScrollView(
                      physics:
                          isLoadingFile.entries.any((element) => element.value)
                              ? const NeverScrollableScrollPhysics()
                              : null,
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: spacing / 2),
                        child: Wrap(
                          spacing: spacing,
                          runSpacing:
                              runSpacing,
                          children: [
                            ...widget.lstDocumentos.map((documento) {
                              if (!isLoadingFile
                                  .containsKey(documento.idServer)) {
                                isLoadingFile[documento.idServer] = true;
                              }
                              return SizedBox(
                                width: itemWidth,
                                height: itemHeight,
                                child: LstMisDocumentos(
                                  archivo: documento,
                                  onLoading: (p0) {
                                    isLoadingFile[documento.idServer] = p0;
                                    if (isLoadingFile.entries
                                            .where((element) =>
                                                element.value == false)
                                            .length ==
                                        stateDocumentos.lstArchivos.length) {
                                      setState(() {});
                                    }
                                  },
                                ),
                              );
                            }),
                            if (widget.lstDocumentos.isNotEmpty)
                              Container(
                                alignment: Alignment.centerRight,
                                width: constrains.maxWidth,
                                child: _LoadingCargarMas(),
                              )
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
  BoxDecoration _decoracionContenedor() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
    );
  }
}
class _LoadingCargarMas extends StatelessWidget {
  const _LoadingCargarMas();
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MisDocumentosBloc, MisDocumentosState>(
      builder: (context, state) {
        bool cargando = state.isWorking;
        return Visibility(
          visible: !cargando,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              InkWellWidget(
                onTap: () {
                  if (!cargando) {
                    context.read<MisDocumentosBloc>().add(
                          OnObtienerMisDocumentos(
                              params: <String, dynamic>{},
                              operador: OperadorLogicoMongo.and,
                              avanPage: AvanPage.up),
                        );
                  }
                },
                child: Container(
                  margin: EdgeInsets.only(top: 5, bottom: 10, right: 10),
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: cargando
                          ? Theme.of(context).primaryColor.withValues(alpha: .6)
                          : Theme.of(context).primaryColor),
                  padding: EdgeInsetsDirectional.symmetric(
                      horizontal: 25, vertical: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      cargando
                          ? const CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            )
                          : const Icon(Icons.add, color: Colors.white),
                      SizedBox(width: 10),
                      Text(
                        cargando ? 'Cargando...' : 'Cargar más',
                        maxLines: 2,
                        style: TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
class DocumentoItem extends StatelessWidget {
  const DocumentoItem(
      {super.key, required this.tituloPdf, required this.idUsuario});
  final String tituloPdf;
  final String idUsuario;
  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      elevation: 1,
      margin: const EdgeInsets.symmetric(vertical: 7, horizontal: 10),
      child: ListTile(
        leading: Icon(Icons.picture_as_pdf, color: Colors.red, size: 40),
        title: Text(tituloPdf,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
        trailing: _PopUpMenuOptionDocument(idUsuario: idUsuario),
      ),
    );
  }
}
class _PopUpMenuOptionDocument extends StatelessWidget {
  const _PopUpMenuOptionDocument({
    required this.idUsuario,
  });
  final String idUsuario;
  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      tooltip: '',
      elevation: 1,
      offset: Offset(0, 30),
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      onSelected: (value) {},
      itemBuilder: (BuildContext context) => [
        PopupMenuItem(
          value: 'copiar',
          child: ListTile(
            leading: Icon(Icons.link_outlined,
                color: Theme.of(context).primaryColor),
            title: Text('Copiar link del PDF'),
          ),
        ),
        if (kIsWeb)
          PopupMenuItem(
            value: 'imprimir',
            child: ListTile(
              leading: Icon(Icons.print, color: Theme.of(context).primaryColor),
              title: Text('Imprimir'),
            ),
          ),
      ],
      child: Icon(Icons.more_vert),
    );
  }
}
class PdfListItem extends StatelessWidget {
  final String title;
  final String time;
  final String idUsuario;
  const PdfListItem({
    super.key,
    required this.title,
    required this.time,
    required this.idUsuario,
  });
  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 3,
      margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.picture_as_pdf, color: Colors.red, size: 40),
            SizedBox(width: 12),
            Expanded(
              child: TextWidget.titleSmall(
                texto: title,
                maxlineas: 3,
              ),
            ),
            _PopUpMenuOptionDocument(idUsuario: idUsuario),
          ],
        ),
      ),
    );
  }
}
