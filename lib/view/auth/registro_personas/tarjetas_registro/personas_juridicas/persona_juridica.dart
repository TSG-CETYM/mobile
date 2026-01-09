import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:go_router/go_router.dart';
import 'package:view_ui_flutter/widgets/widgets.dart';
import 'package:yerba_mate_app/bloc/registro/registro_bloc.dart';
import 'package:yerba_mate_app/router/go_router.dart';
import 'package:yerba_mate_app/utils/utils_ui.dart';
import 'package:yerba_mate_app/view/auth/registro_personas/tarjetas_registro/configuracion_acceso_mobile.dart';
import 'package:yerba_mate_app/view/auth/registro_personas/tarjetas_registro/configuracion_acceso_web.dart';
import 'package:yerba_mate_app/view/auth/registro_personas/tarjetas_registro/personas_juridicas/registro_persona_juridica/datos_basicos_juridica.dart';
import 'package:yerba_mate_app/view/auth/registro_personas/tarjetas_registro/personas_juridicas/registro_persona_juridica/datos_basicos_y_documentacion_web.dart';
import 'package:yerba_mate_app/view/auth/registro_personas/tarjetas_registro/personas_juridicas/registro_persona_juridica/inicio_registro_juridica.dart';
import 'package:yerba_mate_app/widgets/no_posee_registro_arca.dart';
class PersonaJuridica extends StatefulWidget {
  const PersonaJuridica({super.key});
  @override
  State<PersonaJuridica> createState() => _PersonaJuridicaState();
}
class _PersonaJuridicaState extends State<PersonaJuridica> {
  PageController? _pageController;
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
  void _onTapSiguiente() {
    _pageController?.nextPage(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }
  @override
  Widget build(BuildContext context) {
    return BlocConsumer<RegistroBloc, RegistroState>(
        listenWhen: (previous, current) => !current.isWorking,
        listener: (_, stateRegistroListener) =>
            _listenerRegistro(stateRegistroListener),
        builder: (context, state) {
          return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
            builder: (context, state) {
              bool isMobile = state.screenType == ScreenType.compact;
              return LayoutBuilder(builder: (context, constrains) {
                return Column(
                  children: [
                    if (isMobile) _buildAppbarMobile(context),
                    Flexible(
                      child: PageView(
                        onPageChanged: (value) =>
                            FocusScope.of(context).unfocus(),
                        physics: NeverScrollableScrollPhysics(),
                        controller: _pageController,
                        children: [
                          if (isMobile)
                            ..._buildVistasMobile()
                          else
                            ..._buildVistasWeb(),
                        ],
                      ),
                    ),
                  ],
                );
              });
            },
          );
        });
  }
  void _listenerRegistro(RegistroState stateRegistroListener) {
    if (stateRegistroListener.error.isEmpty) {
      if (stateRegistroListener.accion ==
          RegistroBloc.blocOnCargaPersonaJuridica) {
        if (stateRegistroListener.existeEnArca) {
          _pageController?.jumpToPage(3);
        } else {
          _pageController?.jumpToPage(2);
        }
      }
    }
  }
  List<Widget> _buildVistasMobile() {
    return [
      InicioRegistroPersonaJuridica(
        onPressed: _onTapSiguiente,
      ),
      DatosBasicosJuridica(),
      NoPoseeRegistroARCA(
        onTap: () {
          context.customGo(Gorouter.registro);
        },
      ),
      ConfiguracionAccesoMobile(),
    ];
  }
  List<Widget> _buildVistasWeb() {
    return [
      InicioRegistroPersonaJuridica(
        onPressed: _onTapSiguiente,
      ),
      DatosBasicosYDocumentacionWeb(),
      NoPoseeRegistroARCA(
        onTap: () {
          context.customGo(Gorouter.registro);
        },
      ),
      ConfiguracionAccesoWeb()
    ];
  }
  AppBar _buildAppbarMobile(BuildContext context) {
    return AppBar(
      title: TextWidget.titleMedium(texto: 'Sociedad'),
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
