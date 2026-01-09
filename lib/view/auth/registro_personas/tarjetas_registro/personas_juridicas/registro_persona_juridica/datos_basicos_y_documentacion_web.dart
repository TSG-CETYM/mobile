import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:view_ui_flutter/bloc/notificaciones/notificaciones_bloc.dart';
import 'package:view_ui_flutter/models/notificacion.dart';
import 'package:view_ui_flutter/widgets/widgets.dart';
import 'package:yerba_mate_app/bloc/registro/registro_bloc.dart';
import 'package:yerba_mate_app/view/auth/registro_personas/tarjetas_registro/personas_juridicas/registro_persona_juridica/datos_basicos_juridica.dart';
import 'package:yerba_mate_app/view/auth/registro_personas/tarjetas_registro/personas_juridicas/registro_persona_juridica/registro_persona_juridica_func.dart';
import 'package:yerba_mate_app/widgets/buttons/btn_siguiente.dart';
import 'package:yerba_mate_app/widgets/pdf_preview_widget.dart';
class DatosBasicosYDocumentacionWeb extends StatefulWidget {
  const DatosBasicosYDocumentacionWeb({super.key});
  @override
  State<DatosBasicosYDocumentacionWeb> createState() =>
      _DatosBasicosYDocumentacionWebState();
}
class _DatosBasicosYDocumentacionWebState
    extends State<DatosBasicosYDocumentacionWeb> {
  late TextEditingController razonSocialController;
  late TextEditingController cuitController;
  @override
  void initState() {
    super.initState();
    razonSocialController = TextEditingController();
    cuitController = TextEditingController();
  }
  @override
  void dispose() {
    razonSocialController.dispose();
    cuitController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RegistroBloc, RegistroState>(
      builder: (context, state) {
        return LayoutBuilder(builder: (context, constraints) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10.0),
                child: RegistroPersonaJuridicaFunc
                    .tituloRegistroPersonaJuridicaWeb(context,
                        descripcion: 'Sociedad'),
              ),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      _tarjetaContenido(
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _tituloCardDatosPersonaJuridica(
                                context, 'Paso 1°: Cuit'),
                            SizedBox(height: 10),
                            TextfieldWidget.texto(
                              controller: cuitController,
                              labelTitulo: 'Cuit',
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 15),
                      _tarjetaContenido(
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 5,
                          children: [
                            _tituloCardDatosPersonaJuridica(
                                context, 'Paso 2°: Documentación'),
                            Align(
                                alignment: Alignment.center,
                                child: (state.documentos.isEmpty)
                                    ? InkWellWidget(
                                        onTap: () {
                                          context
                                              .read<RegistroBloc>()
                                              .add(OnAdjuntaDocumentacion());
                                        },
                                        child: DottedBorderContainer(),
                                      )
                                    : PdfPreviewWidget(
                                        fileName: _nombreDelArchivo(
                                            keyDocumento:
                                                state.documentos.keys.last),
                                      ))
                          ],
                        ),
                      ),
                      SizedBox(height: 10),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            BtnSiguiente(
                              isWorking: state.isWorking,
                              anchoBoton: 150,
                              borderRadius: 15,
                              onPressed: () => _validarYEnviarDatosSociedad(
                                context: context,
                                stateRegistro: state,
                                cuit: cuitController.text,
                              ),
                            )
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        });
      },
    );
  }
  void _validarYEnviarDatosSociedad({
    required BuildContext context,
    required RegistroState stateRegistro,
    required String cuit,
  }) {
    if (stateRegistro.documentos.isEmpty) {
      context.read<NotificacionesBloc>().add(
            OnNuevaNotificacionEvent(
              nuevaNotificacion: Notificacion(
                tipoNotificacion: TipoNotificacion.error,
                descripcion: 'Debe adjuntar el contrato social',
              ),
            ),
          );
    } else {
      context.read<RegistroBloc>().add(
            OnCargaDataPersonaJuridica(
              cuit: cuit,
            ),
          );
    }
  }
  Text _tituloCardDatosPersonaJuridica(BuildContext context, String titulo) =>
      Text(
        titulo,
        style: TextStyle(
            color: Theme.of(context).textTheme.headlineSmall?.color,
            fontWeight: FontWeight.bold,
            fontSize: Theme.of(context).textTheme.headlineSmall?.fontSize),
      );
  Container _tarjetaContenido(Widget child) => Container(
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.black26),
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
        ),
        child: child,
      );
  String _nombreDelArchivo({required String keyDocumento}) {
    final List<String> nombreArchivo = keyDocumento.split('/');
    return nombreArchivo.last;
  }
}
