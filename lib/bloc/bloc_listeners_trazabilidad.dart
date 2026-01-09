import 'dart:developer';
import 'package:auth_api_rest_mobile/bloc/auth/auth_bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/socket/socket_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/visualizador/visualizador_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/wizard/wizard_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/provider/eval_provider.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/visualizador/dialogo_visualizacion.dart';
import 'package:flutter_data_shp_provider/flutter_data_shp_provider.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:flutter_tflite_mobile/bloc/reconocimiento/reconocimiento_bloc.dart';
import 'package:flutter_utils_providers/flutter_utils_providers.dart';
import 'package:view_ui_flutter/bloc/menu/menu_bloc.dart';
import 'package:view_ui_flutter/bloc/notificaciones/notificaciones_bloc.dart';
import 'package:view_ui_flutter/global/environment_view.dart';
import 'package:view_ui_flutter/models/notificacion.dart';
import 'package:yerba_mate_app/bloc/partida_inmobiliaria/partida_inmobiliaria_bloc.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/pesaje_bascula/pesaje_bascula_bloc.dart';
import 'package:yerba_mate_app/bloc/produccion_primaria/produccion_primaria_bloc.dart';
import 'package:yerba_mate_app/bloc/certificado_tipo_a/certificado_tipo_a_bloc.dart';
import 'package:yerba_mate_app/bloc/config_app/config_app_bloc.dart';
import 'package:yerba_mate_app/bloc/inventario_inicial/inventario_inicial_bloc.dart';
import 'package:yerba_mate_app/bloc/mis_auditorias/mis_auditorias_bloc.dart';
import 'package:yerba_mate_app/bloc/mis_documentos/mis_documentos_bloc.dart';
import 'package:yerba_mate_app/bloc/presentacion_ddjj/presentacion_ddjj_bloc.dart';
import 'package:yerba_mate_app/bloc/liquidacion/liquidacion_bloc.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/cosecha_hv/cosecha_hv_bloc.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/envasado/envasado_bloc.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/estacionamiento_ymc_fin_bloc/estacionamiento_ymc_fin_bloc.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/estacionamiento_ymc_inicio_bloc/estacionamiento_ymc_inicio_bloc.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/mis_transacciones/mis_transacciones_bloc.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/molienda/molienda_bloc.dart';
import 'package:yerba_mate_app/bloc/navegacion/navegacion_bloc.dart';
import 'package:yerba_mate_app/bloc/perfil_operador/perfil_operador_bloc.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/pesaje_hv/pesaje_hv_bloc.dart';
import 'package:yerba_mate_app/bloc/registro/registro_bloc.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/sapeco_secado_canchado_bloc/sapeco_secado_canchado_bloc.dart';
import 'package:yerba_mate_app/bloc/transferencia_administrador_propietario/transferencia_administrador_propietario_bloc.dart';
import 'package:yerba_mate_app/global/environment.dart';
import 'package:yerba_mate_app/router/go_router.dart';
import 'package:yerba_mate_app/widgets/dialogo_actualizacion_app.dart';
import 'package:yerba_mate_app/widgets/dialogo_notificacion_app.dart';
import 'package:yerba_mate_app/widgets/error_para_certificado_a.dart';
class BlocListenersTrazabilidad extends StatelessWidget {
  const BlocListenersTrazabilidad({super.key});
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
      builder: (context, stateUi) {
        return MultiBlocListener(
          listeners: [
            BlocListener<RegistroBloc, RegistroState>(
              listenWhen: (previous, current) => !current.isWorking,
              listener: (context, state) {
                if (state.error.isNotEmpty) {
                  context.read<NotificacionesBloc>().add(
                    OnNuevaNotificacionEvent(
                      nuevaNotificacion: Notificacion(
                        descripcion: state.error,
                        tipoNotificacion: TipoNotificacion.error,
                      ),
                    ),
                  );
                } else {
                  switch (state.accion) {
                    case RegistroBloc.blocOnInitRegistro:
                      if (state.tipoPersona == TipoPersona.fisica) {
                        Gorouter.contextoGoRouter()?.customPush(
                          Gorouter.registroPersonaFisica,
                        );
                      } else {
                        Gorouter.contextoGoRouter()?.customPush(
                          Gorouter.registroPersonaJuridica,
                        );
                      }
                    case RegistroBloc.blocOnRegistrarme:
                      Gorouter.contextoGoRouter()?.customPush(Gorouter.login);
                      context.read<NotificacionesBloc>().add(
                        OnNuevaNotificacionEvent(
                          nuevaNotificacion: Notificacion(
                            descripcion: 'La cuenta fue creada con exito',
                            titulo: 'Registro',
                            tipoNotificacion: TipoNotificacion.confirmacion,
                          ),
                        ),
                      );
                    case RegistroBloc.blocOnAgregaNuevoItemActividadProductiva:
                      context.read<NotificacionesBloc>().add(
                        OnNuevaNotificacionEvent(
                          nuevaNotificacion: Notificacion(
                            descripcion: 'Actividad productiva agregada',
                            titulo: 'Actividad productiva',
                            tipoNotificacion: TipoNotificacion.confirmacion,
                          ),
                        ),
                      );
                    case RegistroBloc.blocOnCargaActividadProductiva:
                      break;
                    default:
                  }
                  if (state.accion == RegistroBloc.blocOnRegistrarme) {
                    context.read<AuthBloc>().add(
                      OnFinRegistroNuevoAuth(state.keyLogin),
                    );
                    Gorouter.contextoGoRouter()?.customPush(Gorouter.login);
                  }
                }
              },
            ),
            BlocListener<AuthBloc, AuthState>(
              listenWhen: (previous, current) => !current.isWorking,
              listener: (context, state) {
                if (state.error.isEmpty) {
                  if (state.accion == AuthBloc.blocOnLoginAuth) {
                    final estadoUsuario =
                        FlutterUtilsProvider.determinaValorCampo([
                          EnvironmentApiRest.estado,
                        ], state.usuarioAuth);
                    if (estadoUsuario == EstadoRegistro.bloqueado.valor) {
                      context.read<NotificacionesBloc>().add(
                        OnNuevaNotificacionEvent(
                          nuevaNotificacion: Notificacion(
                            descripcion: 'Su cuenta se encuentra bloqueada',
                            tipoNotificacion: TipoNotificacion.error,
                          ),
                        ),
                      );
                      context.read<AuthBloc>().add(OnLogoutAuth());
                      return;
                    }
                    final DataShpProvider shp = DataShpProvider();
                    if (state.isLoggedIn &&
                        !shp.keyLogin.startsWith(
                          EnvironmentApiRest.userFlutter,
                        )) {
                      final evalProvider = EvalProvider();
                      evalProvider.init();
                      Gorouter.contextoGoRouter()?.customGo(Gorouter.inicio);
                      context.read<NavegacionBloc>().add(
                        OnInitNavegacion(usuario: state.usuarioAuth),
                      );
                      context.read<InventarioInicialBloc>().add(
                        OnInitInventarioInicial(state.usuarioAuth),
                      );
                      context.read<PerfilOperadorBloc>().add(
                        OnEstablecePerfil(),
                      );
                      context.read<ConfigAppBloc>().add(OnInitConfigApp());
                      context.read<ConfigAppBloc>().add(
                        OnInitPushNotificaciones(
                          usuarioAuth: state.usuarioAuth,
                        ),
                      );
                    }
                  }
                  if (state.accion == AuthBloc.blocOnLogoutAuth) {
                    context.read<ConfigAppBloc>().add(OnAnulaTokenFirebase());
                  }
                } else {
                  context.read<NotificacionesBloc>().add(
                    OnNuevaNotificacionEvent(
                      nuevaNotificacion: Notificacion(
                        descripcion: state.error,
                        tipoNotificacion: TipoNotificacion.error,
                      ),
                    ),
                  );
                }
              },
            ),
            BlocListener<ConfigAppBloc, ConfigAppState>(
              listenWhen: (previous, current) => !current.isWorking,
              listener: (context, state) async {
                if (state.error.isEmpty) {
                  if (state.accion == ConfigAppBloc.onInitConfigApp) {
                    context.read<ConfigAppBloc>().add(OnVerificaVersion());
                    context.read<SocketBloc>().add(
                      OnIniciaEscuchaColecciones(
                        iniciaTimer: false,
                        idColeccion: Environment.coleccionConfigApp,
                      ),
                    );
                  }
                  if (state.accion == ConfigAppBloc.onNotificaDeActualizacion &&
                      state.requiereActualizacion &&
                      !state.dialogoEnVisualizacion) {
                    context.read<ConfigAppBloc>().add(
                      DialogoEnVisualizacion(mostrarDialogo: true),
                    );
                    await showDialog(
                      context: Gorouter.contextoGoRouter()!,
                      barrierDismissible: false,
                      builder: (_) => ActualizacionDisponible(),
                    );
                  }
                  if (state.accion == ConfigAppBloc.onNuevaNotificacion &&
                      state.lanzarNotificacion &&
                      !state.dialogoEnVisualizacion) {
                    if (context.mounted) {
                      context.read<ConfigAppBloc>().add(
                        DialogoEnVisualizacion(mostrarDialogo: true),
                      );
                    }
                    log('---------- >> ConfigAppBloc.onNuevaNotificacion');
                    await showDialog(
                      context: Gorouter.contextoGoRouter()!,
                      barrierDismissible: false,
                      builder: (_) => DialogoNotificacionApp(),
                    );
                  }
                  if (state.accion ==
                      ConfigAppBloc.onNuevaNotificacionFirebase) {
                    if (context.mounted) {
                      debugPrint(
                        '🔔 Mensaje Firebase emitido al socket : ${state.firebaseNotification}',
                      );
                      context.read<SocketBloc>().add(
                        OnObtieneMensajeSocket(
                          payload: {
                            EnvironmentApiRest.socketChannel:
                                'socketChannelFirebase',
                            ...state.firebaseNotification,
                          },
                        ),
                      );
                    }
                  }
                } else {
                  context.read<NotificacionesBloc>().add(
                    OnNuevaNotificacionEvent(
                      nuevaNotificacion: Notificacion(
                        descripcion: state.error,
                        tipoNotificacion: TipoNotificacion.error,
                      ),
                    ),
                  );
                }
              },
            ),
            BlocListener<SocketBloc, SocketState>(
              listenWhen: (previous, current) => !current.isWorking,
              listener: (context, stateSocket) {
                if (stateSocket.accion ==
                    SocketBloc.blocOnObtieneMensajeSocket) {
                  if (stateSocket.coleccionActualizada ==
                      Environment.coleccionConfigApp) {
                    context.read<ConfigAppBloc>().add(
                      OnNotificaDeActualizacion(),
                    );
                  }
                }
              },
            ),
            BlocListener<MenuBloc, MenuState>(
              listenWhen: (previous, current) => !current.isWorking,
              listener: (context, state) {
                if (state.accion == EnvironmentView.onInitEvent) {
                  Gorouter.contextoGoRouter()?.customGo(Gorouter.loading);
                }
              },
            ),
            BlocListener<PerfilOperadorBloc, PerfilOperadorState>(
              listenWhen: (previous, current) => !current.isWorking,
              listener: (context, statePerfilOperador) {
                if (statePerfilOperador.error.isEmpty) {
                  if (statePerfilOperador.accion ==
                      PerfilOperadorBloc.blocOnGuardaPerfil) {
                    context.read<NotificacionesBloc>().add(
                      OnNuevaNotificacionEvent(
                        nuevaNotificacion: Notificacion(
                          descripcion: statePerfilOperador.msj,
                          tipoNotificacion: TipoNotificacion.confirmacion,
                        ),
                      ),
                    );
                  }
                  if (statePerfilOperador.accion ==
                      PerfilOperadorBloc.blocOnModificaEmailPerfil) {
                    context.read<NotificacionesBloc>().add(
                      OnNuevaNotificacionEvent(
                        nuevaNotificacion: Notificacion(
                          descripcion: statePerfilOperador.msj,
                          tipoNotificacion: TipoNotificacion.confirmacion,
                        ),
                      ),
                    );
                  }
                  if (statePerfilOperador.accion ==
                      PerfilOperadorBloc.blocOnValidaEmailPerfil) {
                    context.read<NotificacionesBloc>().add(
                      OnNuevaNotificacionEvent(
                        nuevaNotificacion: Notificacion(
                          descripcion: statePerfilOperador.msj,
                          tipoNotificacion: TipoNotificacion.confirmacion,
                        ),
                      ),
                    );
                  }
                  if (statePerfilOperador.accion ==
                      PerfilOperadorBloc.blocOnCambiaPasswordPerfil) {
                    context.read<NotificacionesBloc>().add(
                      OnNuevaNotificacionEvent(
                        nuevaNotificacion: Notificacion(
                          descripcion: statePerfilOperador.msj,
                          tipoNotificacion: TipoNotificacion.confirmacion,
                        ),
                      ),
                    );
                  }
                  if (statePerfilOperador.accion ==
                      PerfilOperadorBloc.blocOnEliminarCuentaUsuario) {
                    context.read<NotificacionesBloc>().add(
                      OnNuevaNotificacionEvent(
                        nuevaNotificacion: Notificacion(
                          descripcion: 'Cuenta eliminada con exito',
                          titulo: 'Cuenta eliminada',
                          tipoNotificacion: TipoNotificacion.confirmacion,
                        ),
                      ),
                    );
                    context.read<AuthBloc>().add(OnLogoutAuth());
                  }
                  if (statePerfilOperador.accion ==
                      PerfilOperadorBloc.blocOnGuardarImagenValidacion) {
                    context.read<NotificacionesBloc>().add(
                      OnNuevaNotificacionEvent(
                        nuevaNotificacion: Notificacion(
                          descripcion: statePerfilOperador.msj,
                          tipoNotificacion: TipoNotificacion.confirmacion,
                        ),
                      ),
                    );
                  }
                } else {
                  context.read<NotificacionesBloc>().add(
                    OnNuevaNotificacionEvent(
                      nuevaNotificacion: Notificacion(
                        descripcion: statePerfilOperador.error,
                        tipoNotificacion: TipoNotificacion.error,
                      ),
                    ),
                  );
                }
              },
            ),
            BlocListener<CosechaHvBloc, CosechaHvState>(
              listenWhen: (previous, current) => !current.isWorking,
              listener: (context, stateCosechaHv) {
                if (stateCosechaHv.error.isEmpty) {
                  if (stateCosechaHv.accion ==
                      CosechaHvBloc.blocOnInitCosechaHv) {
                    context.read<CosechaHvBloc>().add(
                      OnObtenerMisTransaccionesHv(
                        criterio: CriterioPeticion.like,
                        avanPage: AvanPage.up,
                        params: <String, dynamic>{},
                      ),
                    );
                  }
                  if (stateCosechaHv.accion ==
                      CosechaHvBloc.blocOnNuevaCosechaHvPP) {
                    Gorouter.contextoGoRouter()?.customGo(
                      Gorouter.fichaCosechaProductor,
                      extra: (VistasApp.cosechaProductor.coleccion, ''),
                    );
                  }
                  if (stateCosechaHv.accion ==
                      CosechaHvBloc.blocOnNuevaCosechaHvPS) {
                    Gorouter.contextoGoRouter()?.customGo(
                      Gorouter.fichaCosechaPrestador,
                      extra: (VistasApp.cosechaPrestador.coleccion, ''),
                    );
                  }
                  if (stateCosechaHv.accion ==
                      CosechaHvBloc.blocOnNuevaCosechaHvSE) {
                    Gorouter.contextoGoRouter()?.customGo(
                      Gorouter.fichaCosechaSecadero,
                      extra: (VistasApp.cosechaSecadero.coleccion, ''),
                    );
                  }
                  if (stateCosechaHv.accion ==
                      CosechaHvBloc.blocOnValidaCosechaHv) {
                    context.read<CosechaHvBloc>().add(OnGuardarCosechaHv());
                  }
                  if (stateCosechaHv.accion ==
                      CosechaHvBloc.blocOnGuardarCosechaHv) {
                    Gorouter.contextoGoRouter()?.customGo(
                      Gorouter.datosCosecha,
                    );
                    context.read<NotificacionesBloc>().add(
                      OnNuevaNotificacionEvent(
                        nuevaNotificacion: Notificacion(
                          descripcion: stateCosechaHv.msj,
                          tipoNotificacion: TipoNotificacion.confirmacion,
                        ),
                      ),
                    );
                  }
                } else {
                  context.read<NotificacionesBloc>().add(
                    OnNuevaNotificacionEvent(
                      nuevaNotificacion: Notificacion(
                        descripcion: stateCosechaHv.error,
                        tipoNotificacion: TipoNotificacion.error,
                      ),
                    ),
                  );
                }
              },
            ),
            BlocListener<SapecoSecadoCanchadoBloc, SapecoSecadoCanchadoState>(
              listenWhen: (previous, current) => !current.isWorking,
              listener: (context, stateSapecoSecadoCanchado) {
                if (stateSapecoSecadoCanchado.error.isEmpty) {
                  switch (stateSapecoSecadoCanchado.accion) {
                    case SapecoSecadoCanchadoBloc
                        .blocOnInitSapecoSecadoCanchado:
                      final usuarioAuth = context
                          .read<AuthBloc>()
                          .state
                          .usuarioAuth;
                      context.read<SapecoSecadoCanchadoBloc>().add(
                        OnNuevaTransaccionYMCSapecoSecadoCanchado(usuarioAuth),
                      );
                      break;
                    case SapecoSecadoCanchadoBloc
                        .blocOnNuevaTransaccionYMCSapecoSecadoCanchado:
                      context.read<SapecoSecadoCanchadoBloc>().add(
                        OnObtenerSecaderoSapecoSecadoCanchado(
                          params: {},
                          avanPage: AvanPage.initial,
                          criterio: CriterioPeticion.like,
                        ),
                      );
                      Gorouter.contextoGoRouter()?.customGo(
                        Gorouter.loteHojaVerdeSapecadoSecadoCanchado,
                      );
                      break;
                    case SapecoSecadoCanchadoBloc
                        .blocOnEstableceSecaderoSapecoSecadoCanchado:
                      context.read<SapecoSecadoCanchadoBloc>().add(
                        OnObtenerSecaderoSapecoSecadoCanchado(
                          avanPage: AvanPage.initial,
                          criterio: CriterioPeticion.like,
                          params: {},
                        ),
                      );
                      break;
                    case SapecoSecadoCanchadoBloc
                        .blocOnValidaSapecoSecadoCanchado:
                      context.read<SapecoSecadoCanchadoBloc>().add(
                        OnGuardarSapecoSecadoCanchado(),
                      );
                      break;
                    case SapecoSecadoCanchadoBloc
                        .blocOnGuardarSapecoSecadoCanchado:
                      Gorouter.contextoGoRouter()?.customGo(
                        Gorouter.loteHojaVerdeSapecadoSecadoCanchado,
                      );
                      context.read<SocketBloc>().add(
                        OnIniciaEscuchaPilaAtomica(
                          procesoAtomico: stateSapecoSecadoCanchado.dataAtomica,
                        ),
                      );
                      context.read<NotificacionesBloc>().add(
                        OnNuevaNotificacionEvent(
                          nuevaNotificacion: Notificacion(
                            descripcion: stateSapecoSecadoCanchado.msj,
                            tipoNotificacion: TipoNotificacion.confirmacion,
                          ),
                        ),
                      );
                      break;
                    case SapecoSecadoCanchadoBloc
                        .blocOnEstableceIdsOrigenNuevaTransaccionYMCSapecoSecadoCanchado:
                      Gorouter.contextoGoRouter()?.customGo(
                        Gorouter.fichaSapecadoHumedadAlcanzada,
                      );
                      break;
                    default:
                  }
                } else {
                  context.read<NotificacionesBloc>().add(
                    OnNuevaNotificacionEvent(
                      nuevaNotificacion: Notificacion(
                        descripcion: stateSapecoSecadoCanchado.error,
                        tipoNotificacion: TipoNotificacion.error,
                      ),
                    ),
                  );
                }
              },
            ),
            BlocListener<PesajeHvBloc, PesajeHvState>(
              listenWhen: (previous, current) => !current.isWorking,
              listener: (context, pesajeHvState) {
                if (pesajeHvState.error.isEmpty) {
                  if (pesajeHvState.accion ==
                      PesajeHvBloc.blocOnObtenerPesajeHv) {
                    Gorouter.contextoGoRouter()?.customPush(
                      Gorouter.listaLotesPesaje,
                    );
                  }
                  if (pesajeHvState.accion ==
                      PesajeHvBloc.blocOnValidaPesajeHv) {
                    context.read<PesajeHvBloc>().add(OnGuardarPesajeHv());
                  }
                  if (pesajeHvState.accion ==
                      PesajeHvBloc.blocOnGuardarPesajeHv) {
                    context.read<SocketBloc>().add(
                      OnIniciaEscuchaPilaAtomica(
                        procesoAtomico: pesajeHvState.dataAtomica,
                      ),
                    );
                    context.read<NotificacionesBloc>().add(
                      OnNuevaNotificacionEvent(
                        nuevaNotificacion: Notificacion(
                          descripcion: pesajeHvState.msj,
                          tipoNotificacion: TipoNotificacion.confirmacion,
                        ),
                      ),
                    );
                    final idRegistroPesaje =
                        FlutterUtilsProvider.determinaValorCampo(
                          FlutterUtilsProvider.descomponerKey(
                            Environment.transaccionKeyPesajeIdRegistroPesaje,
                          ),
                          pesajeHvState.data[EnvironmentApiRest.data],
                        ) ??
                        '';
                    if (idRegistroPesaje.isEmpty) {
                      Gorouter.contextoGoRouter()?.customGo(Gorouter.inicio);
                    } else {
                      Gorouter.contextoGoRouter()?.customGo(
                        Gorouter.adminPesajeBascula,
                        extra: (VistasApp.pesajeBascula.coleccion, ''),
                      );
                      context.read<PesajeBasculaBloc>().add(
                        OnInitPesajeBascula(
                          idRegistroPesaje: idRegistroPesaje,
                          isObtieneHistorialRegistroPesaje: false,
                        ),
                      );
                    }
                  }
                } else {
                  context.read<NotificacionesBloc>().add(
                    OnNuevaNotificacionEvent(
                      nuevaNotificacion: Notificacion(
                        descripcion: pesajeHvState.error,
                        tipoNotificacion: TipoNotificacion.error,
                      ),
                    ),
                  );
                }
              },
            ),
            BlocListener<PesajeBasculaBloc, PesajeBasculaState>(
              listenWhen: (previous, current) => !current.isWorking,
              listener: (context, statePesajeBascula) {
                if (statePesajeBascula.error.isEmpty) {
                  switch (statePesajeBascula.accion) {
                    case PesajeBasculaBloc.blocOnLimpiarFiltroRegistroHistorial:
                      context.read<PesajeBasculaBloc>().add(
                        OnInitPesajeBascula(
                          idRegistroPesaje: '',
                          isObtieneHistorialRegistroPesaje: true,
                        ),
                      );
                    case PesajeBasculaBloc.blocOnInitPesajeBascula:
                      if (statePesajeBascula.isObtieneHistorial) {
                        context.read<PesajeBasculaBloc>().add(
                          OnObtenerHistorialPesajeBascula(
                            avanPage: AvanPage.initial,
                            filtros: {},
                          ),
                        );
                      } else {
                        context.read<PesajeBasculaBloc>().add(
                          OnObtenerPesajeBascula(
                            avanPage: AvanPage.initial,
                            params: {},
                          ),
                        );
                      }
                    case PesajeBasculaBloc.blocOnValidaPesajeBascula:
                      context.read<PesajeBasculaBloc>().add(
                        OnGuardarPesajeBascula(),
                      );
                    case PesajeBasculaBloc.blocOnExportarHistorialCSV:
                      context.read<NotificacionesBloc>().add(
                        OnNuevaNotificacionEvent(
                          nuevaNotificacion: Notificacion(
                            descripcion: 'Exportación finalizada con éxito',
                            titulo: 'Exportación',
                            tipoNotificacion: TipoNotificacion.confirmacion,
                          ),
                        ),
                      );
                  }
                } else {
                  context.read<NotificacionesBloc>().add(
                    OnNuevaNotificacionEvent(
                      nuevaNotificacion: Notificacion(
                        titulo: 'Error',
                        descripcion: statePesajeBascula.error,
                        tipoNotificacion: TipoNotificacion.error,
                      ),
                    ),
                  );
                }
              },
            ),
            BlocListener<
              EstacionamientoYmcInicioBloc,
              EstacionamientoYmcInicioState
            >(
              listenWhen: (previous, current) => !current.isWorking,
              listener: (context, stateEstacionamientoYmcInicio) {
                if (stateEstacionamientoYmcInicio.error.isEmpty) {
                  if (stateEstacionamientoYmcInicio.accion ==
                      EstacionamientoYmcInicioBloc
                          .blocOnInitEstacionamientoYmcInicio) {
                    final usuarioAuth = context
                        .read<AuthBloc>()
                        .state
                        .usuarioAuth;
                    context.read<EstacionamientoYmcInicioBloc>().add(
                      OnNuevoEstacionamientoYmcInicio(usuarioAuth),
                    );
                  }
                  if (stateEstacionamientoYmcInicio.accion ==
                      EstacionamientoYmcInicioBloc
                          .blocOnNuevoEstacionamientoYmcInicio) {
                    context.read<EstacionamientoYmcInicioBloc>().add(
                      OnObtenerEstacionamientoYmcInicio(
                        params: {},
                        avanPage: AvanPage.initial,
                        criterio: CriterioPeticion.like,
                      ),
                    );
                  }
                  if (stateEstacionamientoYmcInicio.accion ==
                      EstacionamientoYmcInicioBloc
                          .blocOnEstableceIdsOrigenNuevaTransaccionEstacionamientoYmcInicio) {
                    Gorouter.contextoGoRouter()?.customPush(
                      Gorouter.datosEstacionamientoInicio,
                    );
                  }
                  if (stateEstacionamientoYmcInicio.accion ==
                      EstacionamientoYmcInicioBloc
                          .blocOnValidaEstacionamientoYmcInicio) {
                    context.read<EstacionamientoYmcInicioBloc>().add(
                      OnGuardarEstacionamientoYmcInicio(),
                    );
                  }
                  if (stateEstacionamientoYmcInicio.accion ==
                      EstacionamientoYmcInicioBloc
                          .blocOnGuardarEstacionamientoYmcInicio) {
                    Gorouter.contextoGoRouter()?.customGo(
                      Gorouter.seleccionLstPesajes,
                    );
                    context.read<SocketBloc>().add(
                      OnIniciaEscuchaPilaAtomica(
                        procesoAtomico:
                            stateEstacionamientoYmcInicio.dataAtomica,
                      ),
                    );
                    context.read<NotificacionesBloc>().add(
                      OnNuevaNotificacionEvent(
                        nuevaNotificacion: Notificacion(
                          descripcion: stateEstacionamientoYmcInicio.msj,
                          tipoNotificacion: TipoNotificacion.confirmacion,
                        ),
                      ),
                    );
                  }
                } else {
                  context.read<NotificacionesBloc>().add(
                    OnNuevaNotificacionEvent(
                      nuevaNotificacion: Notificacion(
                        descripcion: stateEstacionamientoYmcInicio.error,
                        tipoNotificacion: TipoNotificacion.error,
                      ),
                    ),
                  );
                }
              },
            ),
            BlocListener<EstacionamientoYmcFinBloc, EstacionamientoYmcFinState>(
              listenWhen: (previous, current) => !current.isWorking,
              listener: (context, stateEstacionamientoYmcFin) {
                if (stateEstacionamientoYmcFin.error.isEmpty) {
                  if (stateEstacionamientoYmcFin.accion ==
                      EstacionamientoYmcFinBloc
                          .blocOnInitEstacionamientoYmcFin) {
                    final usuarioAuth = context
                        .read<AuthBloc>()
                        .state
                        .usuarioAuth;
                    context.read<EstacionamientoYmcFinBloc>().add(
                      OnNuevoEstacionamientoYmcFin(usuarioAuth),
                    );
                  }
                  if (stateEstacionamientoYmcFin.accion ==
                      EstacionamientoYmcFinBloc
                          .blocOnNuevoEstacionamientoYmcFin) {
                    context.read<EstacionamientoYmcFinBloc>().add(
                      OnObtenerEstacionamientoYmcFin(
                        params: {},
                        avanPage: AvanPage.initial,
                        criterio: CriterioPeticion.like,
                      ),
                    );
                  }
                  if (stateEstacionamientoYmcFin.accion ==
                      EstacionamientoYmcFinBloc
                          .blocOnEstableceIdsOrigenNuevaTransaccionEstacionamientoYmcFin) {
                    Gorouter.contextoGoRouter()?.customPush(
                      Gorouter.datosEstacionamientoFin,
                    );
                  }
                  if (stateEstacionamientoYmcFin.accion ==
                      EstacionamientoYmcFinBloc
                          .blocOnValidaEstacionamientoYmcFin) {
                    context.read<EstacionamientoYmcFinBloc>().add(
                      OnGuardarEstacionamientoYmcFin(),
                    );
                  }
                  if (stateEstacionamientoYmcFin.accion ==
                      EstacionamientoYmcFinBloc
                          .blocOnGuardarEstacionamientoYmcFin) {
                    Gorouter.contextoGoRouter()?.customGo(
                      Gorouter.seleccionEstacionamientoInicio,
                    );
                    context.read<SocketBloc>().add(
                      OnIniciaEscuchaPilaAtomica(
                        procesoAtomico: stateEstacionamientoYmcFin.dataAtomica,
                      ),
                    );
                    context.read<NotificacionesBloc>().add(
                      OnNuevaNotificacionEvent(
                        nuevaNotificacion: Notificacion(
                          descripcion: stateEstacionamientoYmcFin.msj,
                          tipoNotificacion: TipoNotificacion.confirmacion,
                        ),
                      ),
                    );
                  }
                } else {
                  context.read<NotificacionesBloc>().add(
                    OnNuevaNotificacionEvent(
                      nuevaNotificacion: Notificacion(
                        descripcion: stateEstacionamientoYmcFin.error,
                        tipoNotificacion: TipoNotificacion.error,
                      ),
                    ),
                  );
                }
              },
            ),
            BlocListener<
              TransferenciaAdministradorBloc,
              TransferenciaAdministradorState
            >(
              listenWhen: (previous, current) => !current.isWorking,
              listener: (context, state) {
                if (state.error.isEmpty) {
                  if (state.accion ==
                      TransferenciaAdministradorBloc
                          .blocOnInitTransferenciaAdministrador) {
                    context.read<TransferenciaAdministradorBloc>().add(
                      OnNuevaTransaccionTransferencia(),
                    );
                  }
                  if (state.accion ==
                      TransferenciaAdministradorBloc
                          .blocOnNuevaTransaccionTransferencia) {
                    context.read<TransferenciaAdministradorBloc>().add(
                      OnObtenerTransaccionesDestino(
                        params: {},
                        avanPage: AvanPage.initial,
                        criterio: CriterioPeticion.like,
                      ),
                    );
                  }
                  if (state.accion ==
                      TransferenciaAdministradorBloc
                          .blocOnValidaTransferenciaAdministradorDestino) {
                    context.read<TransferenciaAdministradorBloc>().add(
                      OnGuardaTransferenciaAdministrador(),
                    );
                  }
                  if (state.accion ==
                      TransferenciaAdministradorBloc
                          .blocOnGuardaTransferenciaAdministrador) {
                    context.read<SocketBloc>().add(
                      OnIniciaEscuchaPilaAtomica(
                        procesoAtomico: state.dataAtomica,
                      ),
                    );
                    if (state.tipoTransferencia ==
                        TipoTransferencia.administrador) {
                      Gorouter.contextoGoRouter()?.customGo(
                        Gorouter.listaTransaccionesATransferir,
                      );
                    }
                    if (state.tipoTransferencia ==
                        TipoTransferencia.propietario) {
                      Gorouter.contextoGoRouter()?.customGo(
                        Gorouter.listaTransaccionesATransferirPropietario,
                      );
                    }
                    context.read<NotificacionesBloc>().add(
                      OnNuevaNotificacionEvent(
                        nuevaNotificacion: Notificacion(
                          descripcion: state.msj,
                          tipoNotificacion: TipoNotificacion.confirmacion,
                        ),
                      ),
                    );
                  }
                } else {
                  context.read<NotificacionesBloc>().add(
                    OnNuevaNotificacionEvent(
                      nuevaNotificacion: Notificacion(
                        descripcion: state.error,
                        tipoNotificacion: TipoNotificacion.error,
                      ),
                    ),
                  );
                }
              },
            ),
            BlocListener<MoliendaBloc, MoliendaState>(
              listenWhen: (previous, current) => !current.isWorking,
              listener: (context, state) {
                if (state.error.isEmpty) {
                  if (state.accion == MoliendaBloc.blocOnInitMolienda) {
                    final usuarioAuth = context
                        .read<AuthBloc>()
                        .state
                        .usuarioAuth;
                    context.read<MoliendaBloc>().add(
                      OnNuevoMolienda(usuarioAuth),
                    );
                  }
                  if (state.accion == MoliendaBloc.blocOnNuevoMolienda) {
                    context.read<MoliendaBloc>().add(
                      OnObtenerMolienda(
                        params: {},
                        avanPage: AvanPage.initial,
                        criterio: CriterioPeticion.like,
                      ),
                    );
                  }
                  if (state.accion ==
                      MoliendaBloc
                          .blocOnEstableceIdsOrigenNuevaTransaccionMolienda) {
                    Gorouter.contextoGoRouter()?.customPush(
                      Gorouter.datosMolienda,
                    );
                  }
                  if (state.accion == MoliendaBloc.blocOnValidaMolienda) {
                    context.read<MoliendaBloc>().add(OnGuardarMolienda());
                  }
                  if (state.accion == MoliendaBloc.blocOnGuardarMolienda) {
                    Gorouter.contextoGoRouter()?.customGo(
                      Gorouter.filtroParaMolienda,
                    );
                    context.read<SocketBloc>().add(
                      OnIniciaEscuchaPilaAtomica(
                        procesoAtomico: state.dataAtomica,
                      ),
                    );
                    context.read<NotificacionesBloc>().add(
                      OnNuevaNotificacionEvent(
                        nuevaNotificacion: Notificacion(
                          descripcion: state.msj,
                          tipoNotificacion: TipoNotificacion.confirmacion,
                        ),
                      ),
                    );
                  }
                } else {
                  context.read<NotificacionesBloc>().add(
                    OnNuevaNotificacionEvent(
                      nuevaNotificacion: Notificacion(
                        descripcion: state.error,
                        tipoNotificacion: TipoNotificacion.error,
                      ),
                    ),
                  );
                }
              },
            ),
            BlocListener<EnvasadoBloc, EnvasadoState>(
              listenWhen: (previous, current) => !current.isWorking,
              listener: (context, state) {
                if (state.error.isEmpty) {
                  if (state.accion == EnvasadoBloc.blocOnInitEnvasado) {
                    final usuarioAuth = context
                        .read<AuthBloc>()
                        .state
                        .usuarioAuth;
                    context.read<EnvasadoBloc>().add(
                      OnNuevoEnvasado(usuarioAuth),
                    );
                  }
                  if (state.accion == EnvasadoBloc.blocOnNuevoEnvasado) {
                    context.read<EnvasadoBloc>().add(
                      OnObtenerEnvasado(
                        params: {},
                        avanPage: AvanPage.initial,
                        criterio: CriterioPeticion.like,
                      ),
                    );
                  }
                  if (state.accion ==
                      EnvasadoBloc
                          .blocOnEstableceIdsOrigenNuevaTransaccionEnvasado) {
                    Gorouter.contextoGoRouter()?.customPush(
                      Gorouter.datosEnvasado,
                    );
                  }
                  if (state.accion == EnvasadoBloc.blocOnValidaEnvasado) {
                    context.read<EnvasadoBloc>().add(OnGuardarEnvasado());
                  }
                  if (state.accion == EnvasadoBloc.blocOnGuardarEnvasado) {
                    Gorouter.contextoGoRouter()?.customGo(
                      Gorouter.filtroParaEnvasado,
                    );
                    context.read<SocketBloc>().add(
                      OnIniciaEscuchaPilaAtomica(
                        procesoAtomico: state.dataAtomica,
                      ),
                    );
                    context.read<NotificacionesBloc>().add(
                      OnNuevaNotificacionEvent(
                        nuevaNotificacion: Notificacion(
                          descripcion: state.msj,
                          tipoNotificacion: TipoNotificacion.confirmacion,
                        ),
                      ),
                    );
                  }
                } else {
                  context.read<NotificacionesBloc>().add(
                    OnNuevaNotificacionEvent(
                      nuevaNotificacion: Notificacion(
                        descripcion: state.error,
                        tipoNotificacion: TipoNotificacion.error,
                      ),
                    ),
                  );
                }
              },
            ),
            BlocListener<InventarioInicialBloc, InventarioInicialState>(
              listenWhen: (previous, current) => !current.isWorking,
              listener: (context, state) {
                if (state.error.isEmpty) {
                  if (state.accion ==
                      InventarioInicialBloc.blocOnValidaInvetarioInicial) {
                    context.read<InventarioInicialBloc>().add(
                      OnGuardarInvetarioInicial(),
                    );
                  }
                  if (state.accion ==
                      InventarioInicialBloc.blocOnGuardarInvetarioInicial) {
                    Gorouter.contextoGoRouter()?.customGo(
                      Gorouter.inventarioInicial,
                    );
                    context.read<NotificacionesBloc>().add(
                      OnNuevaNotificacionEvent(
                        nuevaNotificacion: Notificacion(
                          descripcion: state.msj,
                          tipoNotificacion: TipoNotificacion.confirmacion,
                        ),
                      ),
                    );
                  }
                } else {
                  context.read<NotificacionesBloc>().add(
                    OnNuevaNotificacionEvent(
                      nuevaNotificacion: Notificacion(
                        descripcion: state.error,
                        tipoNotificacion: TipoNotificacion.error,
                      ),
                    ),
                  );
                }
              },
            ),
            BlocListener<ReconocimientoBloc, ReconocimientoState>(
              listenWhen: (previous, current) => !current.isWorking,
              listener: (context, state) {
                if (state.error.isNotEmpty) {
                  context.read<NotificacionesBloc>().add(
                    OnNuevaNotificacionEvent(
                      nuevaNotificacion: Notificacion(
                        descripcion: state.error,
                        tipoNotificacion: TipoNotificacion.error,
                      ),
                    ),
                  );
                }
              },
            ),
            BlocListener<LiquidacionBloc, LiquidacionState>(
              listenWhen: (previous, current) => !current.isWorking,
              listener: (context, state) {
                if (state.error.isNotEmpty) {
                  context.read<NotificacionesBloc>().add(
                    OnNuevaNotificacionEvent(
                      nuevaNotificacion: Notificacion(
                        descripcion: state.error,
                        tipoNotificacion: TipoNotificacion.error,
                      ),
                    ),
                  );
                } else {
                  if (state.accion ==
                      LiquidacionBloc.blocOnGenerarLiquidacion) {
                    context.read<NotificacionesBloc>().add(
                      OnNuevaNotificacionEvent(
                        nuevaNotificacion: Notificacion(
                          descripcion: 'Liquidación generada con éxito',
                          tipoNotificacion: TipoNotificacion.confirmacion,
                        ),
                      ),
                    );
                  }
                  if (state.accion ==
                      LiquidacionBloc.blocOnRevertirLiquidacion) {
                    context.read<NotificacionesBloc>().add(
                      OnNuevaNotificacionEvent(
                        nuevaNotificacion: Notificacion(
                          descripcion: 'Liquidación revertida con éxito',
                          tipoNotificacion: TipoNotificacion.confirmacion,
                        ),
                      ),
                    );
                  }
                  if (state.accion ==
                      LiquidacionBloc.blocOnExportarLiquidacionesCSV) {
                    context.read<NotificacionesBloc>().add(
                      OnNuevaNotificacionEvent(
                        nuevaNotificacion: Notificacion(
                          descripcion: 'Liquidación exportada con éxito',
                          tipoNotificacion: TipoNotificacion.confirmacion,
                        ),
                      ),
                    );
                  }
                  if (state.accion == LiquidacionBloc.blocOnInitLiquidacion ||
                      state.accion ==
                          LiquidacionBloc.blocOnLimpiaCacheTransaccionVenta) {
                    context.read<LiquidacionBloc>().add(
                      OnObtenerTransaccionesVentaSinLiquidar(
                        criterio: CriterioPeticion.like,
                        avanPage: AvanPage.initial,
                        params: <String, dynamic>{},
                      ),
                    );
                  }
                }
              },
            ),
            BlocListener<PresentacionDDJJBloc, PresentacionDDJJState>(
              listenWhen: (previous, current) => !current.isWorking,
              listener: (context, state) {
                if (state.error.isNotEmpty) {
                  context.read<NotificacionesBloc>().add(
                    OnNuevaNotificacionEvent(
                      nuevaNotificacion: Notificacion(
                        descripcion: state.error,
                        tipoNotificacion: TipoNotificacion.error,
                      ),
                    ),
                  );
                }
              },
            ),
            BlocListener<MisDocumentosBloc, MisDocumentosState>(
              listenWhen: (previous, current) => !current.isWorking,
              listener: (context, stateMisDocumentos) {
                if (stateMisDocumentos.error.isNotEmpty) {
                  context.read<NotificacionesBloc>().add(
                    OnNuevaNotificacionEvent(
                      nuevaNotificacion: Notificacion(
                        descripcion: stateMisDocumentos.error,
                        tipoNotificacion: TipoNotificacion.error,
                      ),
                    ),
                  );
                } else {
                  switch (stateMisDocumentos.accion) {
                    default:
                  }
                }
              },
            ),
            BlocListener<ProduccionPrimariaBloc, ProduccionPrimariaState>(
              listenWhen: (previous, current) => !current.isWorking,
              listener: (context, state) {
                if (state.error.isNotEmpty) {
                  context.read<NotificacionesBloc>().add(
                    OnNuevaNotificacionEvent(
                      nuevaNotificacion: Notificacion(
                        descripcion: state.error,
                        tipoNotificacion: TipoNotificacion.error,
                      ),
                    ),
                  );
                }
              },
            ),
            BlocListener<VisualizadorBloc, VisualizadorState>(
              listenWhen: (previous, current) => !current.isWorking,
              listener: (context, state) {
                if (state.error.isNotEmpty) {
                  context.read<NotificacionesBloc>().add(
                    OnNuevaNotificacionEvent(
                      nuevaNotificacion: Notificacion(
                        descripcion: state.error,
                        tipoNotificacion: TipoNotificacion.error,
                      ),
                    ),
                  );
                } else {
                  if (state.accion == VisualizadorBloc.blocOnCompartir) {
                    if (kIsWeb) {
                      context.read<NotificacionesBloc>().add(
                        OnNuevaNotificacionEvent(
                          nuevaNotificacion: Notificacion(
                            titulo: 'Certificado',
                            descripcion: 'Se copió el link',
                          ),
                        ),
                      );
                    }
                  }
                  if (state.accion == VisualizadorBloc.blocOnIniciaCarga) {
                    Color colorFondo = Theme.of(
                      context,
                    ).scaffoldBackgroundColor;
                    if (stateUi.screenType != ScreenType.compact) {
                      colorFondo = Colors.black.withValues(alpha: 0.7);
                    }
                    showDialog(
                      barrierColor: colorFondo,
                      context: Gorouter.contextoGoRouter()!,
                      builder: (context) => DialogoVisualizacion(),
                    );
                  }
                }
              },
            ),
            BlocListener<CertificadoTipoABloc, CertificadoTipoAState>(
              listenWhen: (previous, current) => !current.isWorking,
              listener: (context, state) {
                if (state.error.isNotEmpty) {
                  showDialog(
                    barrierColor: Colors.black.withValues(alpha: 0.7),
                    context: Gorouter.contextoGoRouter()!,
                    builder: (context) => ErrorParaCertificadoA(
                      error: state.error,
                      detalleError: state.detalleError,
                    ),
                  );
                } else {
                  if (state.accion ==
                      CertificadoTipoABloc.blocOnGeneracionCertificado) {
                    context.read<NotificacionesBloc>().add(
                      OnNuevaNotificacionEvent(
                        nuevaNotificacion: Notificacion(
                          descripcion: 'Se ha generado el certificado',
                          tipoNotificacion: TipoNotificacion.confirmacion,
                        ),
                      ),
                    );
                    Map<String, dynamic> dataPdf = state.dataCertificado;
                    if (dataPdf.isNotEmpty) {
                      context.read<VisualizadorBloc>().add(
                        OnIniciaCarga(
                          urlArchivo: dataPdf.values.first,
                          tituloPdf: dataPdf.keys.first,
                        ),
                      );
                    }
                    context.read<CertificadoTipoABloc>().add(
                      OnInitCertificadoTipoA(),
                    );
                  }
                }
              },
            ),
            BlocListener<MisAuditoriasBloc, MisAuditoriasState>(
              listenWhen: (previous, current) => !current.isWorking,
              listener: (context, state) {
                if (state.error.isEmpty) {
                  if (state.accion ==
                      MisAuditoriasBloc.blocOnInitMisAuditorias) {
                    context.read<MisAuditoriasBloc>().add(
                      OnObtenerMisAuditorias(),
                    );
                  }
                  if (state.accion ==
                      MisAuditoriasBloc.blocOnValidaMiAuditoria) {
                    context.read<MisAuditoriasBloc>().add(
                      OnGuardaMiAuditoria(),
                    );
                  }
                  if (state.accion ==
                      MisAuditoriasBloc.blocOnGuardaMiAuditoria) {
                    context.read<MisAuditoriasBloc>().add(
                      OnInitMisAuditorias(),
                    );
                  }
                  if (state.accion ==
                      MisAuditoriasBloc.blocOnGuardaMiAuditoria) {
                    context.read<NotificacionesBloc>().add(
                      OnNuevaNotificacionEvent(
                        nuevaNotificacion: Notificacion(
                          descripcion: 'Respuesta enviada con exito',
                          tipoNotificacion: TipoNotificacion.confirmacion,
                        ),
                      ),
                    );
                  }
                  if (state.accion ==
                      MisAuditoriasBloc.blocOnBorrarCacheMisAuditoria) {
                    context.read<MisAuditoriasBloc>().add(
                      OnObtenerMisAuditorias(),
                    );
                  }
                } else {
                  context.read<NotificacionesBloc>().add(
                    OnNuevaNotificacionEvent(
                      nuevaNotificacion: Notificacion(
                        descripcion: state.error,
                        tipoNotificacion: TipoNotificacion.error,
                      ),
                    ),
                  );
                }
              },
            ),
            BlocListener<WizardBloc, WizardState>(
              listenWhen: (previous, current) => !current.isWorking,
              listener: (context, state) {
                if (state.accion == WizardBloc.onModificaFormularioColeccion) {
                  context.read<SocketBloc>().add(
                    OnIniciaEscuchaColecciones(
                      idColeccion: Environment.coleccionFormularioDinamicos,
                    ),
                  );
                }
              },
            ),
            BlocListener<MisTransaccionesBloc, MisTransaccionesState>(
              listenWhen: (previous, current) => !current.isWorking,
              listener: (context, state) {
                if (state.error.isNotEmpty) {
                  context.read<NotificacionesBloc>().add(
                    OnNuevaNotificacionEvent(
                      nuevaNotificacion: Notificacion(
                        descripcion: state.error,
                        tipoNotificacion: TipoNotificacion.error,
                      ),
                    ),
                  );
                }
              },
            ),
            BlocListener<PartidaInmobiliariaBloc, PartidaInmobiliariaState>(
              listenWhen: (previous, current) => !current.isWorking,
              listener: (context, state) {
                if (state.error.isEmpty) {
                  if (state.accion ==
                      PartidaInmobiliariaBloc.blocOnBajaPartidaInmobiliaria) {
                    context.read<NotificacionesBloc>().add(
                      OnNuevaNotificacionEvent(
                        nuevaNotificacion: Notificacion(
                          descripcion: 'Baja de Partida inmobiliaria exitosa',
                          tipoNotificacion: TipoNotificacion.confirmacion,
                        ),
                      ),
                    );
                  }
                } else {
                  context.read<NotificacionesBloc>().add(
                    OnNuevaNotificacionEvent(
                      nuevaNotificacion: Notificacion(
                        descripcion: state.error,
                        tipoNotificacion: TipoNotificacion.error,
                      ),
                    ),
                  );
                }
              },
            ),
          ],
          child: SizedBox.shrink(),
        );
      },
    );
  }
}
