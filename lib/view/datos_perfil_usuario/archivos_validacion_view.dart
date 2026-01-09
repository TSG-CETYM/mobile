import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/visualizador/visualizador_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:flutter_utils_providers/flutter_utils_providers.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:view_ui_flutter/widgets/widgets.dart';
import 'package:yerba_mate_app/bloc/mis_documentos/mis_documentos_bloc.dart';
import 'package:yerba_mate_app/bloc/perfil_operador/perfil_operador_bloc.dart';
import 'package:yerba_mate_app/global/environment.dart';
import 'package:yerba_mate_app/view/datos_perfil_usuario/actividades_vinculadas_atm.dart';
import 'package:yerba_mate_app/view/vistas/documentos_pdf/lst_mis_documentos.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/custom_button.dart';
import 'package:yerba_mate_app/widgets/loading_texto_animado.dart';
class ArchivosValidacionView extends StatefulWidget {
  const ArchivosValidacionView({super.key});
  @override
  State<ArchivosValidacionView> createState() => _ArchivosValidacionViewState();
}
class _ArchivosValidacionViewState extends State<ArchivosValidacionView> {
  @override
  void initState() {
    context.read<MisDocumentosBloc>().add(OnObtenerArchivosRegistro(
        params: {}, operador: OperadorLogicoMongo.and));
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
      builder: (context, stateUI) {
        return LayoutBuilder(builder: (context, constrains) {
          double ancho = 300;
          if (stateUI.screenType == ScreenType.compact) {
            ancho = constrains.maxWidth;
          }
          return BlocBuilder<PerfilOperadorBloc, PerfilOperadorState>(
            builder: (context, stateOperador) {
              return BlocConsumer<MisDocumentosBloc, MisDocumentosState>(
                listenWhen: (previous, current) => !current.isWorking,
                listener: (context, state) {
                  if (state.accion ==
                          MisDocumentosBloc.blocOnObtieneArchivosRegistro &&
                      state.error.isEmpty) {
                    context
                        .read<PerfilOperadorBloc>()
                        .add(OnInitCargaImagenValidacion());
                  }
                },
                builder: (context, state) {
                  bool dataValida =
                      Environment.bloqueaEdicionRegistro(stateOperador.data);
                  String msj = '';
                  if (dataValida) {
                    msj =
                        'Tu identidad fue validada, estas imagenes no se pueden modificar';
                  } else {
                    msj =
                        'Estas imagenes son necesarias para validar tu identidad, si no las tienes, puedes cargar una nueva imagen presionando el boton "Cargar nueva imagen"';
                  }
                  return state.isWorking &&
                          state.accion ==
                              MisDocumentosBloc.blocOnObtieneArchivosRegistro
                      ? LoadingTextoAnimado(
                          mensaje_1: 'Cargando...',
                          mensaje_2: 'Aguarde un momento...')
                      : _buildItems(
                          state: state,
                          msj: msj,
                          context: context,
                          ancho: ancho,
                          dataValida: dataValida,
                          constrains: constrains,
                          stateInfoUi: stateUI);
                },
              );
            },
          );
        });
      },
    );
  }
  Widget _buildItems(
      {required MisDocumentosState state,
      required String msj,
      required BuildContext context,
      required double ancho,
      required bool dataValida,
      required BoxConstraints constrains,
      required InfoUiAppState stateInfoUi}) {
    Map<String, dynamic> dniFrente = FlutterUtilsProvider.determinaValorCampo(
            [EnvironmentApiRest.data, 'dniFrente'],
            state.dataArchivoRegistro) ??
        {};
    Map<String, dynamic> dniDorso = FlutterUtilsProvider.determinaValorCampo(
            [EnvironmentApiRest.data, 'dniDorso'], state.dataArchivoRegistro) ??
        {};
    Map<String, dynamic> selfieCerca = FlutterUtilsProvider.determinaValorCampo(
            [EnvironmentApiRest.data, 'selfieCerca'],
            state.dataArchivoRegistro) ??
        {};
    Map<String, dynamic> selfieLejos = FlutterUtilsProvider.determinaValorCampo(
            [EnvironmentApiRest.data, 'selfieLejos'],
            state.dataArchivoRegistro) ??
        {};
    Map<String, dynamic> selfieDni = FlutterUtilsProvider.determinaValorCampo(
            [EnvironmentApiRest.data, 'selfieDni'],
            state.dataArchivoRegistro) ??
        {};
    Map<String, String> contratoSocial = {
      ...FlutterUtilsProvider.determinaValorCampo(
              [EnvironmentApiRest.data, 'contratoSocial', 'contratoSocial'],
              state.dataArchivoRegistro) ??
          {}
    };
    return ListaDeDatosPerfil(
      children: [
        TextWidget.titleMedium(
          texto: 'Archivos de validacion',
          maxlineas: 3,
        ),
        SizedBox(height: 10),
        TextWidget.textMedium(
          texto: msj,
          maxlineas: 5,
        ),
        SizedBox(height: 15),
        SizedBox(
          width: constrains.maxWidth,
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              if (dniFrente.isNotEmpty)
                BuildItemImagen(
                  item: dniFrente,
                  ancho: ancho,
                  archivosValidos: dataValida,
                ),
              if (dniDorso.isNotEmpty)
                BuildItemImagen(
                  item: dniDorso,
                  ancho: ancho,
                  archivosValidos: dataValida,
                ),
              if (selfieCerca.isNotEmpty)
                BuildItemImagen(
                  item: selfieCerca,
                  ancho: ancho,
                  archivosValidos: dataValida,
                ),
              if (selfieLejos.isNotEmpty)
                BuildItemImagen(
                  item: selfieLejos,
                  ancho: ancho,
                  archivosValidos: dataValida,
                ),
              if ((selfieDni.isNotEmpty || !dataValida) &&
                  contratoSocial.isEmpty)
                BuildItemImagen(
                  item: {TipoImagen.selfieDni.clave: ''},
                  ancho: ancho,
                  archivosValidos: dataValida,
                ),
              if (contratoSocial.isNotEmpty) ...{
                SizedBox(
                  width: constrains.maxWidth,
                  child: TextWidget.headLineSmall(texto: 'Contrato Social'),
                ),
                Container(
                  padding: EdgeInsets.only(bottom: 10),
                  width: constrains.maxWidth,
                  child: TextWidget.titleSmall(
                      texto: 'Documentacion del alta de la empresa'),
                ),
                BuildItemPdf(
                  item: contratoSocial,
                  ancho: ancho,
                  archivosValidos: dataValida,
                )
              },
            ],
          ),
        ),
        SizedBox(height: 10),
        _buttonGuardar(
          state: state,
          stateInfoUi: stateInfoUi,
          dataValida: dataValida,
          context: context,
        ),
      ],
    );
  }
  Widget _buttonGuardar(
      {required MisDocumentosState state,
      required InfoUiAppState stateInfoUi,
      required bool dataValida,
      required BuildContext context}) {
    return SizedBox(
      width: double.infinity,
      child: Align(
        alignment: Alignment.centerRight,
        child: SizedBox(
          child: CustomButton(
              isWorking: state.isWorking,
              anchoBoton:
                  stateInfoUi.screenType != ScreenType.compact ? 250 : null,
              desactivarCampo: dataValida,
              textoBoton: 'Guardar',
              onPressed: () => context
                  .read<PerfilOperadorBloc>()
                  .add(OnGuardarImagenValidacion())),
        ),
      ),
    );
  }
}
class BuildItemPdf extends StatelessWidget {
  const BuildItemPdf(
      {super.key,
      required this.item,
      required this.ancho,
      required this.archivosValidos});
  final Map<String, dynamic> item;
  final double ancho;
  final bool archivosValidos;
  @override
  Widget build(BuildContext context) {
    String urlAdjunto = item.values.first;
    String titulo = item.keys.first;
    bool isPdf = urlAdjunto.endsWith('.pdf');
    return BlocBuilder<PerfilOperadorBloc, PerfilOperadorState>(
      builder: (context, state) {
        dynamic dataItem = FlutterUtilsProvider.determinaValorCampo(
                [EnvironmentApiRest.data, titulo], state.dataDocumentos) ??
            '{}';
        if (state.dataDocumentos.isEmpty) {
          dataItem = '{}';
        }
        if (dataItem is String) {
          dataItem = jsonDecode(dataItem);
        }
        bool archivoCargado = (!archivosValidos && dataItem.isNotEmpty);
        final String statusText = archivosValidos
            ? 'Documento válido'
            : archivoCargado
                ? 'Documento pendiente de aprobacion'
                : 'Documento no válido';
        final Color statusColor = archivosValidos
            ? Colors.green
            : archivoCargado
                ? Colors.deepOrange
                : Colors.redAccent;
        final IconData statusIconData = archivosValidos
            ? Icons.check_circle
            : archivoCargado
                ? Icons.warning
                : Icons.error;
        return Container(
          width: ancho,
          height: 300,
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
                    onTap: () {
                      context.read<VisualizadorBloc>().add(OnIniciaCarga(
                          urlArchivo: urlAdjunto, tituloPdf: titulo));
                    },
                    child: Stack(
                      children: [
                        AbsorbPointer(
                            child: isPdf
                                ? SfPdfViewer.network(urlAdjunto,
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
                                    interactionMode: PdfInteractionMode.pan)
                                : BuildItemImagen(
                                    item: item,
                                    ancho: ancho,
                                    archivosValidos: archivosValidos)),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: Tooltip(
                            message: statusText,
                            child: Icon(
                              statusIconData,
                              color: statusColor,
                              size: 24,
                            ),
                          ),
                        ),
                      ],
                    )),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 7, right: 5, top: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(titulo,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black)),
                          const SizedBox(height: 5),
                          Text(
                            statusText,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              color: statusColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 5),
                          if (!archivosValidos)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(
                                  16, 0, 16, 16),
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  context.read<PerfilOperadorBloc>().add(
                                      OnCargarImagenValidacion(
                                          tipo: TipoImagen.contratoSocial));
                                },
                                icon:
                                    const Icon(Icons.upload_outlined, size: 18),
                                label: Text(dataItem.isNotEmpty
                                    ? 'Seleccionar otra documento'
                                    : 'Cargar nueva documento'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors
                                      .blueGrey,
                                  side: BorderSide(
                                      color: Colors
                                          .grey.shade400),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 8),
                                ),
                              ),
                            )
                        ],
                      ),
                    ),
                    if (archivosValidos)
                      Opciones(
                          urlAdjunto: urlAdjunto,
                          child: Icon(Icons.more_vert_rounded,
                              color: Colors.black, size: 20)),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
class BuildItemImagen extends StatelessWidget {
  const BuildItemImagen(
      {super.key,
      required this.item,
      required this.ancho,
      required this.archivosValidos});
  final Map<String, dynamic> item;
  final double ancho;
  final bool archivosValidos;
  @override
  Widget build(BuildContext context) {
    String urlAdjunto = item.values.first;
    String titulo = item.keys.first;
    return BlocBuilder<PerfilOperadorBloc, PerfilOperadorState>(
      builder: (context, state) {
        dynamic dataItem = FlutterUtilsProvider.determinaValorCampo(
                [EnvironmentApiRest.data, titulo], state.dataDocumentos) ??
            '{}';
        if (state.dataDocumentos.isEmpty) {
          dataItem = '{}';
        }
        if (dataItem is String) {
          dataItem = jsonDecode(dataItem);
        }
        return BuilItem(
          isWorking: state.isWorking &&
              state.tipoImagen == TipoImagen.fromString(titulo),
          width: ancho,
          imageUrl: dataItem.isEmpty ? urlAdjunto : dataItem.values.first,
          title: TipoImagen.getTitulo(titulo),
          isValid: archivosValidos || (!archivosValidos && dataItem.isNotEmpty),
          showUploadButton: !(archivosValidos),
          imagenCargada: (!archivosValidos && dataItem.isNotEmpty),
          onUploadPressed: () {
            context.read<PerfilOperadorBloc>().add(
                OnCargarImagenValidacion(tipo: TipoImagen.fromString(titulo)));
          },
        );
      },
    );
  }
}
class BuilItem extends StatelessWidget {
  final String imageUrl;
  final String title;
  final bool isValid;
  final bool
      showUploadButton;
  final VoidCallback? onViewPressed;
  final VoidCallback? onUploadPressed;
  final double width;
  final bool imagenCargada;
  final bool isWorking;
  const BuilItem({
    super.key,
    required this.imageUrl,
    required this.title,
    required this.isValid,
    this.showUploadButton = false,
    required this.imagenCargada,
    required this.isWorking,
    this.onViewPressed,
    this.onUploadPressed,
    required this.width,
  });
  @override
  Widget build(BuildContext context) {
    final String statusText =
        !showUploadButton ? 'Imagen válida' : 'Imagen pendiente de aprobacion';
    final Color statusColor =
        !showUploadButton ? Colors.green : Colors.deepOrange;
    final IconData statusIconData =
        !showUploadButton ? Icons.check_circle : Icons.error;
    return Container(
      width: width,
      decoration: BoxDecoration(
        color: Theme.of(context)
            .colorScheme
            .onPrimary,
        border: Border.all(
            color: Theme.of(context).dividerColor),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize:
            MainAxisSize.min,
        children: [
          Stack(
            children: [
              Container(
                height: width * 0.75,
                width: width,
                padding: const EdgeInsets.all(
                    16.0),
                margin: const EdgeInsets.only(
                    bottom: 8.0),
                decoration: BoxDecoration(
                  color: Theme.of(context).scaffoldBackgroundColor.withValues(
                      alpha: .8),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(8),
                    topRight: Radius.circular(8),
                  ),
                ),
                child: isWorking
                    ? LoadingTextoAnimado(
                        mensaje_1: 'Cargando imagen...',
                        mensaje_2: 'Aguarde un momento...',
                      )
                    : Image.network(
                        imageUrl,
                        alignment: Alignment.center,
                        fit: BoxFit.contain,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) {
                            return child;
                          }
                          return Center(
                            child: LoadingTextoAnimado(
                              mensaje_1: 'Cargando imagen...',
                              mensaje_2: 'Aguarde un momento...',
                            ),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) {
                          return Center(
                            child: Icon(
                                Icons.broken_image_outlined,
                                size: 40,
                                color: Colors.grey.shade400),
                          );
                        },
                      ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: Tooltip(
                  message: statusText,
                  child: Icon(
                    statusIconData,
                    color: statusColor,
                    size: 24,
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Text(
              statusText,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: statusColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (showUploadButton)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  16, 0, 16, 16),
              child: OutlinedButton.icon(
                onPressed: onUploadPressed,
                icon: const Icon(Icons.upload_outlined, size: 18),
                label: Text(imagenCargada
                    ? 'Seleccionar otra imagen'
                    : 'Cargar nueva imagen'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.blueGrey,
                  side: BorderSide(
                      color: Colors.grey.shade400),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                ),
              ),
            )
          else
            const SizedBox(
                height:
                    16),
        ],
      ),
    );
  }
}
