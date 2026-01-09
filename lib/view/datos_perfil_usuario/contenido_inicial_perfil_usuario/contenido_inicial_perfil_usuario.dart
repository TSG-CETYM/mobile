import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:view_ui_flutter/widgets/widgets.dart';
import 'package:yerba_mate_app/bloc/mis_auditorias/mis_auditorias_bloc.dart';
import 'package:yerba_mate_app/bloc/perfil_operador/perfil_operador_bloc.dart';
import 'package:yerba_mate_app/global/environment.dart';
import 'package:yerba_mate_app/global/theme.dart';
import 'package:yerba_mate_app/router/go_router.dart';
import 'package:yerba_mate_app/utils/utils_ui.dart';
import 'package:yerba_mate_app/widgets/contenedor_responsive_formularios.dart';
import 'package:yerba_mate_app/widgets/custom_text_widget.dart';
import 'package:yerba_mate_app/widgets/estado_fichas/card_estado_fichas.dart';
import 'package:yerba_mate_app/widgets/estado_fichas/estado_auditoria_boton.dart';
part 'contenido_inicial_perfil_usuario_model.dart';
class ContenidoInicialPerfilUsuarioView extends StatelessWidget {
  const ContenidoInicialPerfilUsuarioView({super.key});
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
      builder: (context, stateUi) {
        if (stateUi.screenType == ScreenType.expanded ||
            stateUi.screenType == ScreenType.medium) {
          return _VistaWeb();
        }
        return _VistaMobile();
      },
    );
  }
}
class _VistaWeb extends StatefulWidget {
  const _VistaWeb();
  @override
  State<_VistaWeb> createState() => _VistaWebState();
}
class _VistaWebState extends State<_VistaWeb> with TickerProviderStateMixin {
  Map<String, dynamic> dataUsuario = {};
  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;
  bool isMostrarEstadoAuditoria = false;
  @override
  void initState() {
    super.initState();
    PerfilOperadorState statePerfilOperador =
        context.read<PerfilOperadorBloc>().state;
    obtieneDataUsuario(statePerfilOperador);
    _slideController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 300),
    );
    _slideAnimation = Tween<Offset>(
      begin: Offset(-2.0, 0.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeInOut,
    ));
  }
  @override
  void dispose() {
    _slideController.dispose();
    super.dispose();
  }
  void obtieneDataUsuario(PerfilOperadorState statePerfilOperador) {
    final data = statePerfilOperador.data[EnvironmentApiRest.data] ?? {};
    if (data is Map<String, dynamic>) {
      dataUsuario = data;
    } else {
      dataUsuario = {};
    }
  }
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PerfilOperadorBloc, PerfilOperadorState>(
      builder: (context, statePerfilOperador) {
        obtieneDataUsuario(statePerfilOperador);
        return statePerfilOperador.isWorking
            ? LoadingWidget(
                descripcion: 'Cargando perfil del usuario...',
              )
            : LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                return Stack(
                  alignment: Alignment.topCenter,
                  children: [
                    ContenedorResponsiveFormularios(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Stack(
                              children: [
                                _BuildImagenYCorreoUsuarioWeb(
                                  dataUsuario: dataUsuario,
                                  estadoUsuarioWidget:
                                      _buildEstadoUsuarioWidget(
                                          context, statePerfilOperador),
                                ),
                                if (isMostrarEstadoAuditoria)
                                  _bannerConEstadoDelUsuario(
                                      statePerfilOperador)
                              ],
                            ),
                            SizedBox(
                              height: 25,
                            ),
                            _BuildItemsContenidoInicial(
                              dataUsuario: dataUsuario,
                            ),
                          ],
                        ),
                      ),
                    )
                  ],
                );
              });
      },
    );
  }
  SlideTransition _bannerConEstadoDelUsuario(
      PerfilOperadorState statePerfilOperador) {
    return SlideTransition(
      position: _slideAnimation,
      child: CardEstadoFichas(
          tituloTarjeta: dataUsuario['denominacion'] ?? '',
          data: statePerfilOperador.data,
          onTapCerrar: () {
            isMostrarEstadoAuditoria = !isMostrarEstadoAuditoria;
            _slideController.reverse();
          }),
    );
  }
  EstadoAuditoriaBoton _buildEstadoUsuarioWidget(
      BuildContext context, PerfilOperadorState statePerfilOperador) {
    return EstadoAuditoriaBoton(
      onTap: () {
        context.read<MisAuditoriasBloc>().add(OnObtieneUltimoHistorialRegistro(
            idRegistro: statePerfilOperador.data[EnvironmentApiRest.idServer]));
        setState(() {
          isMostrarEstadoAuditoria = !isMostrarEstadoAuditoria;
          if (isMostrarEstadoAuditoria) {
            _slideController.forward();
          }
        });
      },
      data: statePerfilOperador.data,
    );
  }
}
class _BuildImagenYCorreoUsuarioWeb extends StatefulWidget {
  const _BuildImagenYCorreoUsuarioWeb(
      {required this.dataUsuario, required this.estadoUsuarioWidget});
  final Map<String, dynamic> dataUsuario;
  final Widget estadoUsuarioWidget;
  @override
  State<_BuildImagenYCorreoUsuarioWeb> createState() =>
      _BuildImagenYCorreoUsuarioWebState();
}
class _BuildImagenYCorreoUsuarioWebState
    extends State<_BuildImagenYCorreoUsuarioWeb> {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
      builder: (context, stateInfoUiApp) {
        return _ContenedorPrincipal(
            ocultarSombra: false,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _buildAvatarUser(UtilsUi.obtieneInicialesNombreApellido(
                    widget.dataUsuario['denominacion'] ?? '')),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _nombreApellidoUsuario(
                        widget.dataUsuario['denominacion'] ?? '',
                      ),
                      SizedBox(height: 4),
                      _correoUsuario(
                        widget.dataUsuario['email'] ?? '',
                      ),
                    ],
                  ),
                ),
                widget.estadoUsuarioWidget
              ],
            ));
      },
    );
  }
  TextWidget _correoUsuario(String correo) {
    return TextWidget.textMedium(
      texto: correo,
      tipoFuente: FontWeight.w400,
      colorTextoDark: ThemeCDM.colorAzulCeTYM,
      colorTextoLight: ThemeCDM.colorAzulCeTYM,
      maxlineas: 2,
    );
  }
  TextWidget _nombreApellidoUsuario(String nombreApellido) {
    return TextWidget.titleLarge(
        texto: nombreApellido.toUpperCase(),
        tipoFuente: FontWeight.bold,
        colorTextoDark: ThemeCDM.colorAzulCeTYM,
        colorTextoLight: ThemeCDM.colorAzulCeTYM);
  }
  CircleAvatar _buildAvatarUser(String inicialUsuario) {
    return CircleAvatar(
        radius: 30,
        backgroundColor: ThemeCDM.colorAzulCeTYM
            .withValues(alpha: 0.3),
        child: TextWidget.titleLarge(
          texto: inicialUsuario,
          tipoFuente: FontWeight.bold,
          colorTextoDark: Colors.white,
          colorTextoLight: Colors.white,
        ));
  }
}
class _BuildItemsContenidoInicial extends StatefulWidget {
  const _BuildItemsContenidoInicial({required this.dataUsuario});
  final Map<String, dynamic> dataUsuario;
  @override
  State<_BuildItemsContenidoInicial> createState() =>
      _BuildItemsContenidoInicialState();
}
class _BuildItemsContenidoInicialState
    extends State<_BuildItemsContenidoInicial> {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
      builder: (context, stateUi) {
        return BlocBuilder<PerfilOperadorBloc, PerfilOperadorState>(
          builder: (context, statePerfilOperador) {
            return _ContenedorPrincipal(
              ocultarSombra: true,
              child: Column(children: [
                ...listItems.map(
                  (item) => _buildItemList(
                    iconLeading: item['icon'],
                    title: item['title'],
                    subtitle: item['subtitle'],
                    iconTrailing: Icons.arrow_forward_ios,
                    onTap: () => context.customGo(item['ruta']),
                  ),
                ),
                _buildItemList(
                  iconLeading: Icons.delete_outline_outlined,
                  title: 'Eliminar Cuenta',
                  subtitle: 'Elimina tu cuenta de manera permanente',
                  iconTrailing: Icons.arrow_forward_ios,
                  onTap: () => _mostrarDialogoEliminarCuenta(context,
                      screenType: stateUi.screenType),
                  iconColor: Colors.red,
                  titleColor: const Color.fromARGB(255, 131, 30, 23),
                  subtitleColor: Colors.red,
                ),
              ]),
            );
          },
        );
      },
    );
  }
}
class _ContenedorPrincipal extends StatelessWidget {
  const _ContenedorPrincipal({
    required this.child,
    required this.ocultarSombra,
  });
  final Widget child;
  final bool ocultarSombra;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          if (!ocultarSombra)
            BoxShadow(
              color: ThemeCDM.colorAzulCeTYM.withValues(alpha: 0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
        ],
      ),
      child: child,
    );
  }
}
class _VistaMobile extends StatefulWidget {
  const _VistaMobile();
  @override
  State<_VistaMobile> createState() => _VistaMobileState();
}
class _VistaMobileState extends State<_VistaMobile>
    with TickerProviderStateMixin {
  Map<String, dynamic> dataUsuario = {};
  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;
  bool isMostrarEstadoAuditoria = false;
  @override
  void initState() {
    super.initState();
    PerfilOperadorState statePerfilOperador =
        context.read<PerfilOperadorBloc>().state;
    obtieneDataUsuario(statePerfilOperador);
    _slideController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 300),
    );
    _slideAnimation = Tween<Offset>(
      begin: Offset(-2.0, 0.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeInOut,
    ));
  }
  @override
  void dispose() {
    _slideController.dispose();
    super.dispose();
  }
  void obtieneDataUsuario(PerfilOperadorState statePerfilOperador) {
    final data = statePerfilOperador.data[EnvironmentApiRest.data] ?? {};
    if (data is Map<String, dynamic>) {
      dataUsuario = data;
    } else {
      dataUsuario = {};
    }
  }
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PerfilOperadorBloc, PerfilOperadorState>(
      builder: (context, statePerfilOperador) {
        obtieneDataUsuario(statePerfilOperador);
        return statePerfilOperador.isWorking
            ? LoadingWidget(
                descripcion: 'Cargando perfil del usuario...',
              )
            : _ContenedorPrincipal(
                ocultarSombra: false,
                child: Stack(
                  alignment: Alignment.topCenter,
                  children: [
                    SingleChildScrollView(
                      child: Column(
                        children: [
                          Stack(
                            children: [
                              _BuildImagenYCorreoUsuarioWeb(
                                dataUsuario: dataUsuario,
                                estadoUsuarioWidget: _buildEstadoUsuarioWidget(
                                    context, statePerfilOperador),
                              ),
                              if (isMostrarEstadoAuditoria)
                                _bannerConEstadoDelUsuario(statePerfilOperador)
                            ],
                          ),
                          const SizedBox(height: 25),
                          _BuildItemsContenidoInicial(
                            dataUsuario: dataUsuario,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
      },
    );
  }
  SlideTransition _bannerConEstadoDelUsuario(
      PerfilOperadorState statePerfilOperador) {
    return SlideTransition(
      position: _slideAnimation,
      child: CardEstadoFichas(
          tituloTarjeta: dataUsuario['denominacion'] ?? '',
          data: statePerfilOperador.data,
          onTapCerrar: () {
            isMostrarEstadoAuditoria = !isMostrarEstadoAuditoria;
            _slideController.reverse();
          }),
    );
  }
  EstadoAuditoriaBoton _buildEstadoUsuarioWidget(
      BuildContext context, PerfilOperadorState statePerfilOperador) {
    return EstadoAuditoriaBoton(
      onTap: () {
        context.read<MisAuditoriasBloc>().add(OnObtieneUltimoHistorialRegistro(
            idRegistro: statePerfilOperador.data[EnvironmentApiRest.idServer]));
        setState(() {
          isMostrarEstadoAuditoria = !isMostrarEstadoAuditoria;
          if (isMostrarEstadoAuditoria) {
            _slideController.forward();
          }
        });
      },
      data: statePerfilOperador.data,
    );
  }
}
