import 'package:auth_api_rest_mobile/bloc/auth/auth_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:view_ui_flutter/bloc/menu/menu_bloc.dart';
import 'package:view_ui_flutter/widgets/widgets.dart';
import 'package:yerba_mate_app/bloc/navegacion/navegacion_bloc.dart';
import 'package:yerba_mate_app/bloc/perfil_operador/perfil_operador_bloc.dart';
import 'package:yerba_mate_app/env/env.dart';
import 'package:yerba_mate_app/global/environment.dart';
import 'package:yerba_mate_app/global/theme.dart';
import 'package:yerba_mate_app/router/go_router.dart';
import 'package:yerba_mate_app/utils/utils_ui.dart';
import 'package:yerba_mate_app/widgets/card_acceso_apartados.dart';
import 'package:yerba_mate_app/widgets/custom_text_widget.dart';
import 'package:yerba_mate_app/widgets/estado_fichas/estado_auditoria_boton.dart';
import 'package:yerba_mate_app/widgets/notificaciones_cetym.dart';
part 'home_view_model.dart';
class HomeView extends StatelessWidget {
  const HomeView({super.key});
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
      builder: (context, state) {
        if (state.screenType == ScreenType.compact) {
          return HomeViewMobile();
        }
        return _HomeViewWeb();
      },
    );
  }
}
class HomeViewMobile extends StatefulWidget {
  const HomeViewMobile({super.key});
  @override
  State<HomeViewMobile> createState() => _HomeViewMobileState();
}
class _HomeViewMobileState extends State<HomeViewMobile> {
  List<dynamic> perfilesUsuario = [];
  @override
  void initState() {
    super.initState();
    context.read<MenuBloc>().add(
      OnSeleccionMenuEvent(rutaActual: Gorouter.inicio),
    );
  }
  void cargaListaConPerfilesUsuario(Map<String, dynamic> usuarioAuth) {
    final data = usuarioAuth[EnvironmentApiRest.data];
    final dataMap = (data is Map<String, dynamic>) ? data : <String, dynamic>{};
    final perfiles = dataMap['perfilUsuario'];
    if (perfiles is List) {
      perfilesUsuario = perfiles;
    } else {
      perfilesUsuario = [];
    }
  }
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: BlocBuilder<NavegacionBloc, NavegacionState>(
        builder: (context, state) {
          return BlocBuilder<AuthBloc, AuthState>(
            builder: (context, authState) {
              final usuarioAuth = authState.usuarioAuth;
              cargaListaConPerfilesUsuario(usuarioAuth);
              return Container(
                padding: const EdgeInsets.fromLTRB(12, 20, 12, 5),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return ListView(
                      children: [
                        CabeceraCetymMobile(
                          inicialUsuario:
                              UtilsUi.obtieneInicialesNombreApellido(
                                usuarioAuth[EnvironmentApiRest
                                        .data]?[Environment
                                        .usuarioKeyDenominacion] ??
                                    '',
                              ),
                          estadoUsuario:
                              usuarioAuth[EnvironmentApiRest.estado] ?? '',
                        ),
                        if (!Env.environmentProduccion) IndicadorEndpoint(),
                        buildSizedBox(20),
                        SearchBar(),
                        buildSizedBox(15),
                        AccesosRapidosSection(),
                        buildSizedBox(15),
                        if (perfilesUsuario.contains(
                          PerfilUsuario.productorPrimario.valor,
                        ))
                          _cardLotesAndCosecha(context)
                        else
                          CustomCardHomeView(
                            imagePath: 'assets/lote.png',
                            title: 'Mis lotes',
                            description: 'Gestioná tus lotes de yerba',
                            onPressedOutlinedButton: () =>
                                context.customGo(Gorouter.misLotesYerba),
                          ),
                        buildSizedBox(15),
                        if (state.usuarioEnATM)
                          CustomCardHomeView(
                            imagePath: 'assets/liquidacion_mis.png',
                            title: 'Mis liquidaciones',
                            description: 'Gestioná tus liquidaciones',
                            onPressedOutlinedButton: () =>
                                context.customGo(Gorouter.misLiquidaciones),
                          ),
                        buildSizedBox(15),
                        CustomCardHomeView(
                          isVisible: _determinaSiEsVisibleCardInventario(
                            perfilesUsuario,
                          ),
                          imagePath: 'assets/inventario_inicial.png',
                          title: 'Inventario',
                          description: 'Cargá tu inventario inicial',
                          onPressedOutlinedButton: () =>
                              context.customGo(Gorouter.inventarioInicial),
                        ),
                        buildSizedBox(100),
                      ],
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
  bool _determinaSiEsVisibleCardInventario(List<dynamic> perfilesUsuario) {
    for (var element in perfilesUsuario) {
      if (element != PerfilUsuario.productorPrimario.valor) {
        return true;
      }
    }
    return false;
  }
  Row _cardLotesAndCosecha(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: CustomCardHomeView(
            imagePath: 'assets/lote.png',
            title: 'Mis lotes',
            description: 'Gestioná tus lotes de yerba',
            altoContenedor: 220,
            onPressedOutlinedButton: () =>
                context.customGo(Gorouter.misLotesYerba),
          ),
        ),
        SizedBox(width: 5),
        Expanded(
          child: CardCosechaProductorPrimario(
            title: 'Cosecha',
            subtitle: 'Productor Primario',
            iconData: Icons.eco_outlined,
          ),
        ),
      ],
    );
  }
  SizedBox buildSizedBox(double height) => SizedBox(height: height);
}
class _HomeViewWeb extends StatefulWidget {
  const _HomeViewWeb();
  @override
  State<_HomeViewWeb> createState() => _HomeViewWebState();
}
class _HomeViewWebState extends State<_HomeViewWeb> {
  @override
  void initState() {
    context.read<MenuBloc>().add(
      OnSeleccionMenuEvent(rutaActual: Gorouter.inicio),
    );
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, authState) {
        final usuarioAuth = authState.usuarioAuth;
        return SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              HeaderRow(
                nombreApellidoUsuarioLogueado:
                    usuarioAuth[EnvironmentApiRest.data]?[Environment
                        .usuarioKeyDenominacion] ??
                    '',
                usuarioAuth: usuarioAuth,
              ),
              SizedBox(height: 50),
              _BuildContenedorParaApartados(
                descripcionContenedor: 'Perfiles del usuario',
                child: _PerfilesUsuario(),
              ),
              SizedBox(height: 50),
              Flexible(
                child: _BuildContenedorParaApartados(
                  descripcionContenedor: 'Accesos rápidos',
                  child: DashboardScreen(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
