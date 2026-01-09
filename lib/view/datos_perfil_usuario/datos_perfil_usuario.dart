import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/dynamic_crud/dynamic_crud_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/stream_data/stream_data_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/formulario_dinamico_view.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:flutter_utils_providers/flutter_utils_providers.dart';
import 'package:yerba_mate_app/bloc/mis_auditorias/mis_auditorias_bloc.dart';
import 'package:yerba_mate_app/bloc/perfil_operador/perfil_operador_bloc.dart';
import 'package:yerba_mate_app/global/environment.dart';
import 'package:yerba_mate_app/view/vistas/mis_auditorias/mis_auditorias.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/custom_button.dart';
import 'package:yerba_mate_app/widgets/contenedor_responsive_formularios.dart';
import 'package:yerba_mate_app/widgets/estado_fichas/card_estado_fichas.dart';
import 'package:yerba_mate_app/widgets/estado_fichas/estado_auditoria_boton.dart';
class DatosPerfilUsuario extends StatefulWidget {
  const DatosPerfilUsuario({super.key});
  @override
  State<DatosPerfilUsuario> createState() => _DatosPerfilUsuarioState();
}
class _DatosPerfilUsuarioState extends State<DatosPerfilUsuario> {
  @override
  initState() {
    super.initState();
    final bloc = context.read<DynamicCrudBloc>();
    bloc.add(
      OnEstablecerColeccionDynamicCrud(
        coleccion: Environment.coleccionUsuario,
        idFuncionBackend: '',
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    return BlocListener<MisAuditoriasBloc, MisAuditoriasState>(
      listenWhen: (previous, current) => !current.isWorking,
      listener: (context, state) async {
        if (state.error.isEmpty) {
          if (state.accion ==
                  MisAuditoriasBloc.blocOnVerificaSiPoseeAuditoriaActiva &&
              state.data.isNotEmpty) {
            await showDialog(
              context: context,
              builder: (context) => AlertDialog(
                backgroundColor: Colors.transparent,
                insetPadding: EdgeInsets.zero,
                contentPadding: EdgeInsets.zero,
                titlePadding: EdgeInsets.zero,
                actionsPadding: EdgeInsets.zero,
                content: PopUpHistorialAuditoria(
                  cuerpoTarjeta: CardHistorialAuditoria.buildCuerpoTarjeta(
                    context: context,
                    data: state.data,
                  ),
                  auditoria: state.data,
                ),
              ),
            );
          }
        }
      },
      child: BlocListener<PerfilOperadorBloc, PerfilOperadorState>(
        listenWhen: (previous, current) => !current.isWorking,
        listener: (context, state) {
          if (state.error.isEmpty) {
            if (state.accion == PerfilOperadorBloc.blocOnValidaPerfil) {
              context.read<PerfilOperadorBloc>().add(OnGuardaPerfil());
            }
            if (state.accion == PerfilOperadorBloc.blocOnGuardaPerfil) {
              String idRegistro =
                  FlutterUtilsProvider.determinaValorCampo([
                    EnvironmentApiRest.idServer,
                  ], state.data) ??
                  '';
              if (idRegistro.isNotEmpty) {
                context.read<MisAuditoriasBloc>().add(
                  OnVerificaSiPoseeAuditoriaActiva(idRegistro: idRegistro),
                );
              }
            }
          }
        },
        child: BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
          builder: (context, stateUi) {
            if (stateUi.screenType == ScreenType.expanded ||
                stateUi.screenType == ScreenType.medium) {
              return _VistaWeb(infoState: stateUi);
            }
            return _VistaMobile(infoState: stateUi);
          },
        ),
      ),
    );
  }
}
class _VistaWeb extends StatefulWidget {
  const _VistaWeb({required this.infoState});
  final InfoUiAppState infoState;
  @override
  State<_VistaWeb> createState() => _VistaWebState();
}
class _VistaWebState extends State<_VistaWeb> with TickerProviderStateMixin {
  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;
  bool isMostrarEstadoAuditoria = false;
  Map<String, dynamic> dataUsuario = {};
  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 600),
    );
    _slideAnimation =
        Tween<Offset>(
          begin: Offset(-2.0, 0.0),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(parent: _slideController, curve: Curves.easeInOut),
        );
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
    return BlocBuilder<StreamDataBloc, StreamDataState>(
      builder: (context, stateStreamData) {
        return BlocBuilder<PerfilOperadorBloc, PerfilOperadorState>(
          builder: (context, statePerfilOperador) {
            obtieneDataUsuario(statePerfilOperador);
            return LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                return Stack(
                  alignment:
                      widget.infoState.screenType == ScreenType.expanded ||
                          widget.infoState.screenType == ScreenType.medium
                      ? Alignment.center
                      : Alignment.topCenter,
                  children: [
                    ContenedorResponsiveFormularios(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Stack(
                              children: [
                                _buildEstadoUsuarioWidget(
                                  statePerfilOperador,
                                  context,
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(top: 30),
                                  child: FormularioDinamicoView(
                                    data: statePerfilOperador.data,
                                    esquema: statePerfilOperador.esquemaUsuario,
                                    screenType: widget.infoState.screenType,
                                    modoEdicion: false,
                                    ignorarActualizaciones: false,
                                    padding: EdgeInsets.zero,
                                  ),
                                ),
                                isMostrarEstadoAuditoria
                                    ? _bannerConEstadoDelUsuario(
                                        statePerfilOperador,
                                      )
                                    : SizedBox.shrink(),
                              ],
                            ),
                            Padding(
                              padding: EdgeInsets.only(top: 7, right: 15),
                              child: CustomButton(
                                isWorking: statePerfilOperador.isWorking,
                                anchoBoton: 250,
                                textoBoton: 'Guardar',
                                desactivarCampo:
                                    Environment.bloqueaEdicionRegistro(
                                      statePerfilOperador.data,
                                    ) ||
                                    statePerfilOperador.isWorking,
                                onPressed: () =>
                                    context.read<PerfilOperadorBloc>().add(
                                      OnValidaPerfilOperador(
                                        data: statePerfilOperador.data,
                                        streamValue:
                                            stateStreamData.streamValue,
                                        streamCampoValue:
                                            stateStreamData.streamCampoValue,
                                      ),
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }
  SlideTransition _bannerConEstadoDelUsuario(
    PerfilOperadorState statePerfilOperador,
  ) {
    return SlideTransition(
      position: _slideAnimation,
      child: CardEstadoFichas(
        tituloTarjeta: dataUsuario['denominacion'] ?? '',
        onTapCerrar: () {
          _slideController.reverse();
          isMostrarEstadoAuditoria = false;
        },
        data: statePerfilOperador.data,
      ),
    );
  }
  Positioned _buildEstadoUsuarioWidget(
    PerfilOperadorState statePerfilOperador,
    BuildContext context,
  ) {
    return Positioned(
      top: 5,
      right: 15,
      child: EstadoAuditoriaBoton(
        data: statePerfilOperador.data,
        onTap: () {
          context.read<MisAuditoriasBloc>().add(
            OnObtieneUltimoHistorialRegistro(
              idRegistro: statePerfilOperador.data[EnvironmentApiRest.idServer],
            ),
          );
          setState(() {
            isMostrarEstadoAuditoria = !isMostrarEstadoAuditoria;
            if (isMostrarEstadoAuditoria) {
              _slideController.forward();
            }
          });
        },
      ),
    );
  }
}
class _VistaMobile extends StatefulWidget {
  const _VistaMobile({required this.infoState});
  final InfoUiAppState infoState;
  @override
  State<_VistaMobile> createState() => _VistaMobileState();
}
class _VistaMobileState extends State<_VistaMobile>
    with TickerProviderStateMixin {
  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;
  bool isMostrarEstadoAuditoria = false;
  Map<String, dynamic> dataUsuario = {};
  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 600),
    );
    _slideAnimation =
        Tween<Offset>(
          begin: Offset(-2.0, 0.0),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(parent: _slideController, curve: Curves.easeInOut),
        );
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
    return BlocBuilder<StreamDataBloc, StreamDataState>(
      builder: (context, stateStreamData) {
        return BlocBuilder<PerfilOperadorBloc, PerfilOperadorState>(
          builder: (context, statePerfilOperador) {
            obtieneDataUsuario(statePerfilOperador);
            return Stack(
              alignment: Alignment.topCenter,
              children: [
                _buildEstadoUsuarioWidget(statePerfilOperador, context),
                Padding(
                  padding: const EdgeInsets.only(top: 30),
                  child: FormularioDinamicoView(
                    data: statePerfilOperador.data,
                    esquema: statePerfilOperador.esquemaUsuario,
                    screenType: widget.infoState.screenType,
                    modoEdicion: false,
                    ignorarActualizaciones: false,
                  ),
                ),
                isMostrarEstadoAuditoria
                    ? _bannerConEstadoDelUsuario(statePerfilOperador)
                    : SizedBox.shrink(),
                Positioned(
                  bottom: 10,
                  child: CustomButton(
                    isWorking: statePerfilOperador.isWorking,
                    textoBoton: 'Guardar',
                    desactivarCampo: Environment.bloqueaEdicionRegistro(
                      statePerfilOperador.data,
                    ),
                    onPressed: () => context.read<PerfilOperadorBloc>().add(
                      OnValidaPerfilOperador(
                        data: statePerfilOperador.data,
                        streamValue: stateStreamData.streamValue,
                        streamCampoValue: stateStreamData.streamCampoValue,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
  Positioned _buildEstadoUsuarioWidget(
    PerfilOperadorState statePerfilOperador,
    BuildContext context,
  ) {
    return Positioned(
      top: 5,
      right: 15,
      child: EstadoAuditoriaBoton(
        data: statePerfilOperador.data,
        onTap: () {
          context.read<MisAuditoriasBloc>().add(
            OnObtieneUltimoHistorialRegistro(
              idRegistro: statePerfilOperador.data[EnvironmentApiRest.idServer],
            ),
          );
          setState(() {
            isMostrarEstadoAuditoria = !isMostrarEstadoAuditoria;
            if (isMostrarEstadoAuditoria) {
              _slideController.forward();
            }
          });
        },
      ),
    );
  }
  SlideTransition _bannerConEstadoDelUsuario(
    PerfilOperadorState statePerfilOperador,
  ) {
    return SlideTransition(
      position: _slideAnimation,
      child: CardEstadoFichas(
        tituloTarjeta: dataUsuario['denominacion'] ?? '',
        onTapCerrar: () {
          _slideController.reverse();
          isMostrarEstadoAuditoria = false;
        },
        data: statePerfilOperador.data,
      ),
    );
  }
}
