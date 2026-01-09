import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:view_ui_flutter/bloc/menu/menu_bloc.dart';
import 'package:view_ui_flutter/widgets/widgets.dart';
import 'package:yerba_mate_app/bloc/perfil_operador/perfil_operador_bloc.dart';
import 'package:yerba_mate_app/global/theme.dart';
class PerfilUsuarioScreen extends StatefulWidget {
  const PerfilUsuarioScreen({super.key});
  @override
  PerfilUsuarioScreenState createState() => PerfilUsuarioScreenState();
}
class PerfilUsuarioScreenState extends State<PerfilUsuarioScreen> {
  List<Map<String, dynamic>> perfilesFiltrados = [];
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
      builder: (context, stateInfoUiApp) {
        bool isMobile = stateInfoUiApp.screenType == ScreenType.compact;
        return BlocBuilder<MenuBloc, MenuState>(
          builder: (context, stateMenu) {
            return Container(
              margin: const EdgeInsets.all(15.0),
              decoration: BoxDecoration(
                color: stateMenu.theme == ThemeMode.light
                    ? Colors.white
                    : ThemeCDM.colorAzulCeTYM,
                border: isMobile ? null : Border.all(color: Colors.black26),
                borderRadius: BorderRadius.circular(15),
              ),
              child: BlocBuilder<PerfilOperadorBloc, PerfilOperadorState>(
                builder: (context, statePerfilOperador) {
                  perfilesFiltrados = statePerfilOperador.perfiles
                      .where((element) =>
                          element['descripcionPerfil'] != 'Ninguno')
                      .toList();
                  return Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: ListView.builder(
                        itemCount: perfilesFiltrados.length,
                        itemBuilder: (context, index) {
                          Map<String, dynamic> perfil =
                              statePerfilOperador.perfiles[index];
                          String descripcionPerfil =
                              perfil['descripcionPerfil'];
                          bool estadoPerfil = perfil['estado'];
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 15.0),
                            child: Row(
                              spacing: 10,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: TextWidget.titleMedium(
                                    texto: descripcionPerfil,
                                    maxlineas: 3,
                                  ),
                                ),
                                estadoPerfil
                                    ? contenedorIndicadorEstado(
                                        estado: estadoPerfil,
                                        child: TextWidget.titleSmall(
                                            texto: 'Activo',
                                            colorTextoDark: Colors.white,
                                            colorTextoLight: Colors.white))
                                    : contenedorIndicadorEstado(
                                        estado: estadoPerfil,
                                        child: TextWidget.textLarge(
                                            texto: 'Inactivo',
                                            colorTextoDark: Colors.grey[500],
                                            colorTextoLight: Colors.grey[500]),
                                      )
                              ],
                            ),
                          );
                        },
                      ));
                },
              ),
            );
          },
        );
      },
    );
  }
  Container contenedorIndicadorEstado(
      {required Widget child, required bool estado}) {
    return Container(
      padding: EdgeInsets.all(10.0),
      decoration: BoxDecoration(
        color: estado ? ThemeCDM.colorVerdeClaroCeTYM : Colors.grey[300],
        borderRadius: BorderRadius.circular(50),
      ),
      child: child,
    );
  }
}
