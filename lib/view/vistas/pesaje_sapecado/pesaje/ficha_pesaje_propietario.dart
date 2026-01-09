import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/environment_form.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/dynamic_list_widget.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/field_search_widget/field_search_widget.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/widget_text.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:flutter_models_provider/model/campo_esquema_model.dart';
import 'package:view_ui_flutter/bloc/notificaciones/notificaciones_bloc.dart';
import 'package:view_ui_flutter/models/item_model.dart';
import 'package:view_ui_flutter/models/notificacion.dart';
import 'package:view_ui_flutter/widgets/widgets.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/pesaje_hv/pesaje_hv_bloc.dart';
import 'package:yerba_mate_app/global/environment.dart';
import 'package:yerba_mate_app/router/go_router.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/custom_button.dart';
import 'package:yerba_mate_app/widgets/contenedor_responsive_formularios.dart';
class FichaPesajePropietarioView extends StatelessWidget {
  const FichaPesajePropietarioView({super.key});
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
      builder: (context, stateUi) {
        if (stateUi.screenType == ScreenType.expanded ||
            stateUi.screenType == ScreenType.medium) {
          return _VistaWeb(infoState: stateUi);
        }
        return _VistaMobile(infoState: stateUi);
      },
    );
  }
}
class _VistaWeb extends StatefulWidget {
  const _VistaWeb({
    required this.infoState,
  });
  final InfoUiAppState infoState;
  @override
  State<_VistaWeb> createState() => _VistaWebState();
}
class _VistaWebState extends State<_VistaWeb> {
  String idUsuario = '';
  PerfilUsuario? perfilUsuario;
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PesajeHvBloc, PesajeHvState>(
      builder: (context, statePesajeHv) {
        return LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
          return Stack(
            alignment: Alignment.center,
            children: [
              ContenedorResponsiveFormularios(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      FormularioPropietario(
                        condicionIsWorking: statePesajeHv.isWorking,
                        isMobile: false,
                        onChangedPerfilUsuario: (perfil) {
                          setState(() {
                            perfilUsuario = perfil;
                          });
                        },
                        onChangedUsuario: (usuario) {
                          setState(() {
                            idUsuario = usuario;
                          });
                        },
                      ),
                      ButtonsBackNextCustom(
                        stateUi: widget.infoState,
                        condicionIsWorking: statePesajeHv.isWorking,
                        onPressedVolver: () {
                          context.customPop(Gorouter.inicio);
                        },
                        onPressedSiguiente: () {
                          if (perfilUsuario == null || idUsuario.isEmpty) {
                            context
                                .read<NotificacionesBloc>()
                                .add(OnNuevaNotificacionEvent(
                                    nuevaNotificacion: Notificacion(
                                  tipoNotificacion: TipoNotificacion.error,
                                  descripcion: 'Complete los campos requeridos',
                                )));
                            return;
                          }
                          context.read<PesajeHvBloc>().add(OnObtenerPesajeHv(
                              criterio: CriterioPeticion.like,
                              avanPage: AvanPage.up,
                              params: {},
                              perfilUsuario: perfilUsuario!,
                              idUsuario: idUsuario));
                        },
                      )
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
}
class _VistaMobile extends StatefulWidget {
  const _VistaMobile({
    required this.infoState,
  });
  final InfoUiAppState infoState;
  @override
  State<_VistaMobile> createState() => _VistaMobileState();
}
class _VistaMobileState extends State<_VistaMobile> {
  String idUsuario = '';
  PerfilUsuario? perfilUsuario;
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PesajeHvBloc, PesajeHvState>(
      builder: (context, statePesajeHv) {
        return Container(
          color: Theme.of(context).colorScheme.onPrimary,
          child: Stack(
            alignment: Alignment.topCenter,
            children: [
              FormularioPropietario(
                condicionIsWorking: statePesajeHv.isWorking,
                isMobile: true,
                onChangedPerfilUsuario: (perfil) {
                  setState(() {
                    perfilUsuario = perfil;
                  });
                },
                onChangedUsuario: (usuario) {
                  setState(() {
                    idUsuario = usuario;
                  });
                },
              ),
              Positioned(
                bottom: 10,
                child: CustomButton(
                  isWorking: statePesajeHv.isWorking,
                  textoBoton: 'Siguiente',
                  onPressed: () {
                    if (perfilUsuario == null || idUsuario.isEmpty) {
                      context
                          .read<NotificacionesBloc>()
                          .add(OnNuevaNotificacionEvent(
                              nuevaNotificacion: Notificacion(
                            tipoNotificacion: TipoNotificacion.error,
                            descripcion: 'Complete los campos requeridos',
                          )));
                      return;
                    }
                    context.read<PesajeHvBloc>().add(OnObtenerPesajeHv(
                        criterio: CriterioPeticion.like,
                        avanPage: AvanPage.up,
                        params: {},
                        perfilUsuario: perfilUsuario!,
                        idUsuario: idUsuario));
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
class FormularioPropietario extends StatefulWidget {
  const FormularioPropietario(
      {super.key,
      required this.onChangedUsuario,
      required this.onChangedPerfilUsuario,
      required this.isMobile,
      required this.condicionIsWorking});
  final Function(String) onChangedUsuario;
  final Function(PerfilUsuario) onChangedPerfilUsuario;
  final bool isMobile;
  final bool condicionIsWorking;
  @override
  State<FormularioPropietario> createState() => _FormularioPropietarioState();
}
class _FormularioPropietarioState extends State<FormularioPropietario> {
  late CampoEsquema campoEsquema;
  Map<String, dynamic> paramsConsulta = {
    "estado": "A",
    "data.usuarioEnATM": "S"
  };
  ItemModel? perfilUsuario;
  @override
  void initState() {
    super.initState();
    campoEsquema = CampoEsquema(
      key: TipoId.idServer.name,
      currentKeyController: 'usuario',
      valor: '',
      campoColeccion: Environment.coleccionUsuario,
      controller: TextEditingController(),
      dynamicListValue: {
        EnvironmentForm.camposClave: ['denominacion'],
        'redexCampo': '~denominacion~'
      },
      paramsConsultaColeccion: jsonEncode(paramsConsulta),
    );
  }
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
      return Container(
        decoration: _decoracionContenedorFormularioPropietario(context),
        padding: EdgeInsets.symmetric(vertical: 15, horizontal: 15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 5, vertical: 5),
              child: WidgetText(
                titulo: 'Datos propietario',
                colorTextoDark: Colors.white,
                colorTextoLight: Colors.black87,
                isBold: true,
                fontSize: 20,
                minFontSize: 16,
                maxlineas: 2,
                maxFontSize: 24,
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 5),
              child: Column(
                children: [
                  TextfieldWidget.busqueda(
                    valorDefecto: perfilUsuario,
                    labelTitulo: 'Perfil de usuario',
                    lstOpciones: [
                      ItemModel(
                          idItem: PerfilUsuario.productorPrimario.valor,
                          descripcionItem:
                              PerfilUsuario.productorPrimario.descripcion),
                      ItemModel(
                        idItem: PerfilUsuario.prestadorServicio.valor,
                        descripcionItem:
                            PerfilUsuario.prestadorServicio.descripcion,
                      ),
                      ItemModel(
                        idItem: PerfilUsuario.comercializador.valor,
                        descripcionItem:
                            PerfilUsuario.comercializador.descripcion,
                      ),
                    ],
                    onChanged: (p0) {
                      setState(() {
                        widget.onChangedPerfilUsuario(PerfilUsuario.values
                            .firstWhere(
                                (element) => element.valor == p0.idItem));
                        perfilUsuario = p0;
                        campoEsquema.controller?.text = '';
                        paramsConsulta['data.perfilUsuario'] = p0.idItem;
                        campoEsquema = campoEsquema.copyWith(
                            valor: '',
                            paramsConsultaColeccion:
                                jsonEncode(paramsConsulta));
                      });
                    },
                  ),
                  SizedBox(height: 10),
                  AbsorbPointer(
                    absorbing: perfilUsuario?.idItem.isEmpty ?? true,
                    child: FieldSearchWidget(
                      campo: campoEsquema,
                      dataCampo: {EnvForm.label: 'Usuario'},
                      keyData: EnvironmentApiRest.idServer,
                      onChanged: (value) {
                        widget.onChangedUsuario(value!.idItem);
                        campoEsquema =
                            campoEsquema.copyWith(valor: value.idItem);
                      },
                    ),
                  )
                ],
              ),
            ),
          ],
        ),
      );
    });
  }
  BoxDecoration _decoracionContenedorFormularioPropietario(
      BuildContext context) {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(15),
      color: Theme.of(context).colorScheme.onPrimary,
    );
  }
}
class ButtonsBackNextCustom extends StatelessWidget {
  final String? textoBotonVolver;
  final String? textoBotonSiguiente;
  final Function() onPressedVolver;
  final Function() onPressedSiguiente;
  final bool condicionIsWorking;
  final InfoUiAppState stateUi;
  const ButtonsBackNextCustom(
      {super.key,
      required this.onPressedVolver,
      required this.onPressedSiguiente,
      required this.condicionIsWorking,
      this.textoBotonVolver,
      this.textoBotonSiguiente,
      required this.stateUi});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 7),
      child: Row(
        spacing: 15,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          TextButton(
              onPressed: onPressedVolver,
              child: Text(textoBotonVolver ?? 'Volver')),
          CustomButton(
              isWorking: condicionIsWorking,
              anchoBoton: 250,
              textoBoton: textoBotonSiguiente ?? 'Siguiente',
              onPressed: onPressedSiguiente),
        ],
      ),
    );
  }
}
