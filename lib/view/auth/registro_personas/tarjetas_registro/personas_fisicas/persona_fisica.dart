import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:flutter_tflite_mobile/bloc/reconocimiento/reconocimiento_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:view_ui_flutter/widgets/inwell_widget.dart';
import 'package:view_ui_flutter/widgets/text/text_widget.dart';
import 'package:yerba_mate_app/bloc/registro/registro_bloc.dart';
import 'package:yerba_mate_app/router/go_router.dart';
import 'package:yerba_mate_app/utils/utils_ui.dart';
import 'package:yerba_mate_app/view/auth/registro_personas/tarjetas_registro/configuracion_acceso_web.dart';
import 'package:yerba_mate_app/view/auth/registro_personas/tarjetas_registro/personas_fisicas/registro_persona_fisica/instrucciones_foto_documento.dart';
import 'package:yerba_mate_app/view/auth/registro_personas/tarjetas_registro/personas_fisicas/registro_persona_fisica/instrucciones_selfie.dart';
import 'package:yerba_mate_app/view/auth/registro_personas/tarjetas_registro/configuracion_acceso_mobile.dart';
import 'package:yerba_mate_app/view/auth/registro_personas/tarjetas_registro/personas_fisicas/registro_persona_fisica/verificacion_datos.dart';
import 'package:yerba_mate_app/widgets/no_posee_registro_arca.dart';
import 'package:yerba_mate_app/widgets/registro_manual_persona_fisica/instrucciones_carga_manual.dart';
class PersonaFisica extends StatefulWidget {
  const PersonaFisica({super.key});
  @override
  State<PersonaFisica> createState() => _PersonaFisicaState();
}
class _PersonaFisicaState extends State<PersonaFisica> {
  PageController? _pageController;
  String cuit = '';
  bool usuarioReintentoValidacion = false;
  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }
  @override
  void dispose() {
    _pageController?.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return BlocConsumer<RegistroBloc, RegistroState>(
        listenWhen: (previous, current) => !current.isWorking,
        listener: (context, stateRegistroListener) {
          if (stateRegistroListener.error.isEmpty) {
            if (stateRegistroListener.accion ==
                RegistroBloc.blocOnCargaPersonaJuridica) {
              if (stateRegistroListener.existeEnArca) {
                _pageController?.jumpToPage(5);
              } else {
                _pageController?.jumpToPage(4);
              }
            }
          }
        },
        builder: (context, stateRegistro) {
          return BlocConsumer<ReconocimientoBloc, ReconocimientoState>(
            listenWhen: (previous, current) => !current.isWorking,
            listener: (context, state) {
              if (state.error.isEmpty) {
                if (state.accion == ReconocimientoBloc.onUploadImageDocumento) {
                  _pageController?.jumpToPage(1);
                }
                if (state.accion == ReconocimientoBloc.onUploadImageSelfie) {
                  _pageController?.jumpToPage(3);
                }
                if (state.intentosRostro > 3 &&
                    state.accion == ReconocimientoBloc.onReiniciaCargaRostro) {
                  Gorouter.contextoGoRouter()!.pop();
                  _pageController?.jumpToPage(2);
                }
              } else {
                _pageController?.jumpToPage(2);
              }
            },
            builder: (context, stateReconocimiento) =>
                BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
              builder: (context, state) {
                bool isMobile = state.screenType == ScreenType.compact;
                return Scaffold(
                  appBar: isMobile ? _buildAppBarMobile(context) : null,
                  body: PageView(
                    onPageChanged: (value) =>
                        FocusScope.of(context).unfocus(),
                    physics: NeverScrollableScrollPhysics(),
                    controller: _pageController,
                    children: [
                      if (isMobile)
                        ..._builVistasMobile(stateReconocimiento, stateRegistro)
                      else
                        ..._buildVistasWeb(),
                    ],
                  ),
                );
              },
            ),
          );
        });
  }
  List<Widget> _buildVistasWeb() {
    return [
      InstruccionesFotoDocumento(
        onPressed: () {
          if (kIsWeb) {
            context.customPush(Gorouter.camaraSKD);
          } else {
            context.customPush(Gorouter.camara);
          }
        },
      ),
      if (!kIsWeb)
        InstrucionesSelfie(
          onPressed: () {
            if (kIsWeb) {
              context.customPush(Gorouter.camaraSKD);
            } else {
              context.customPush(Gorouter.video);
            }
          },
        ),
      ConfiguracionAccesoWeb()
    ];
  }
  List<Widget> _builVistasMobile(
      ReconocimientoState stateReconocimiento, RegistroState stateRegistro) {
    return [
      BlocListener<ReconocimientoBloc, ReconocimientoState>(
        listenWhen: (previous, current) => !current.isWorking,
        listener: (context, state) {
          if (state.error.isNotEmpty && state.intentos > 0) {
            Gorouter.contextoGoRouter()!.pop();
          }
        },
        child: InstruccionesFotoDocumento(
          onPressed: () {
            if (kIsWeb) {
              context.customPush(Gorouter.camaraSKD);
            } else {
              context.customPush(Gorouter.camara);
            }
          },
        ),
      ),
      InstrucionesSelfie(
        onPressed: () {
          if (kIsWeb) {
            context.customPush(Gorouter.camaraSKD);
          } else {
            context.customPush(Gorouter.video);
          }
        },
      ),
      InstruccionesCargaManual(
        onPressedSiguiente: () {
        },
        onPressedReintentarValidacion: () {
          _pageController?.jumpToPage(0);
        },
      ),
      ValidacionDatosObtenidosDNI(
        reconocimientoState: stateReconocimiento,
        mapDatosDNI: stateReconocimiento.responseValdiacionDocumento,
      ),
      NoPoseeRegistroARCA(
        onTap: () {
          context.customGo(Gorouter.registro);
        },
      ),
      ConfiguracionAccesoMobile()
    ];
  }
  AppBar _buildAppBarMobile(BuildContext context) {
    return AppBar(
      title: TextWidget.titleMedium(texto: 'Persona'),
      leading: InkWellWidget(
          onTap: () {
            if (_pageController?.page?.toInt() == 0) {
              context.pop(context);
            } else {
              _pageController?.jumpToPage(0);
            }
          },
          child:
              Icon(UtilsUi.isIOS() ? Icons.arrow_back_ios : Icons.arrow_back)),
    );
  }
}
