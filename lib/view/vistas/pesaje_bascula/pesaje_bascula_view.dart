import 'dart:developer';
import 'package:auth_api_rest_mobile/bloc/auth/auth_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/dynamic_crud/dynamic_crud_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/stream_data/stream_data_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/wizard/wizard_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:view_ui_flutter/bloc/menu/menu_bloc.dart';
import 'package:view_ui_flutter/bloc/notificaciones/notificaciones_bloc.dart';
import 'package:view_ui_flutter/models/notificacion.dart';
import 'package:view_ui_flutter/widgets/widgets.dart';
import 'package:yerba_mate_app/bloc/navegacion/navegacion_bloc.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/pesaje_bascula/pesaje_bascula_bloc.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/pesaje_hv/pesaje_hv_bloc.dart';
import 'package:yerba_mate_app/global/theme.dart';
import 'package:yerba_mate_app/router/go_router.dart';
import 'package:yerba_mate_app/view/vistas/pesaje_bascula/popup_anular_pesaje.dart';
import 'package:yerba_mate_app/view/vistas/pesaje_bascula/restriccion_mobile_view.dart';
import 'package:yerba_mate_app/view/vistas/pesaje_bascula/tabla_pesaje_bascula.dart';
class PesajeBasculaView extends StatefulWidget {
  const PesajeBasculaView({
    super.key,
    required this.coleccion,
    required this.idFuncionBackend,
    required this.paramsConsulta,
    required this.modoBuscador,
  });
  final String coleccion;
  final String idFuncionBackend;
  final Map<String, dynamic> paramsConsulta;
  final bool modoBuscador;
  @override
  State<PesajeBasculaView> createState() => _PesajeBasculaViewState();
}
class _PesajeBasculaViewState extends State<PesajeBasculaView> {
  @override
  Widget build(BuildContext context) {
    return BlocConsumer<InfoUiAppBloc, InfoUiAppState>(
      listenWhen: (previous, current) =>
          previous.screenType != current.screenType &&
          (current.screenType == ScreenType.expanded ||
              current.screenType == ScreenType.medium),
      listener: (context, state) {
        context.read<PesajeBasculaBloc>().add(
          OnInitPesajeBascula(
            idRegistroPesaje: '',
            isObtieneHistorialRegistroPesaje: false,
          ),
        );
      },
      builder: (context, state) {
        if (state.screenType == ScreenType.expanded ||
            state.screenType == ScreenType.medium) {
          return _VistaWeb(widget: widget);
        }
        return PesajeBasculaRestrictionScreen();
      },
    );
  }
}
class _VistaWeb extends StatefulWidget {
  const _VistaWeb({required this.widget});
  final PesajeBasculaView widget;
  @override
  State<_VistaWeb> createState() => _VistaWebState();
}
class _VistaWebState extends State<_VistaWeb> {
  String idRegistroSeleccionado = '';
  @override
  void initState() {
    context.read<DynamicCrudBloc>().add(
      OnEstablecerColeccionDynamicCrud(
        coleccion: widget.widget.coleccion,
        idFuncionBackend: widget.widget.idFuncionBackend,
      ),
    );
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PesajeBasculaBloc, PesajeBasculaState>(
      builder: (context, statePesajeBascula) {
        return MultiBlocListener(
          listeners: [
            BlocListener<PesajeBasculaBloc, PesajeBasculaState>(
              listenWhen: (previous, current) => !current.isWorking,
              listener: (context, state) =>
                  _listenerPesajeBascula(context, state),
            ),
            BlocListener<WizardBloc, WizardState>(
              listenWhen: (previous, current) => !current.isWorking,
              listener: (context, state) => _listenerWizard(context, state),
            ),
            BlocListener<PesajeHvBloc, PesajeHvState>(
              listenWhen: (previous, current) => !current.isWorking,
              listener: (context, statePesajeHv) =>
                  _listenerPesajeHv(context, statePesajeHv),
            ),
          ],
          child: BlocBuilder<WizardBloc, WizardState>(
            builder: (context, wizardState) {
              return BlocBuilder<AuthBloc, AuthState>(
                builder: (context, stateAuth) {
                  return BlocBuilder<DynamicCrudBloc, DynamicCrudState>(
                    builder: (context, stateDynamicCrud) {
                      return Stack(
                        alignment: Alignment.center,
                        fit: StackFit.expand,
                        children: [
                          TablaPesajeBascula(
                            mostrarBotonesAdicionales:
                                idRegistroSeleccionado.isNotEmpty,
                            btnAccionAdicional: _botonesAdicionales(
                              statePesajeBascula,
                              context,
                              idRegistroSeleccionado,
                            ),
                            titulo: 'Báscula',
                            subtitulo: 'Pesaje en báscula',
                            onModificaRegistro: (p0) =>
                                _seleccionaRegistroParaPesajeTara(p0),
                            onAgregaRegistro: () =>
                                _nuevoPesajeBascula(stateAuth),
                          ),
                          if (statePesajeBascula.isWorking ||
                              wizardState.isWorking ||
                              stateDynamicCrud.isWorking)
                            Container(
                              color: Theme.of(
                                context,
                              ).scaffoldBackgroundColor.withValues(alpha: 0.5),
                              child: LoadingWidget(
                                descripcion: 'Cargando aguarde un momento...',
                              ),
                            ),
                        ],
                      );
                    },
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
  void _listenerPesajeHv(BuildContext context, PesajeHvState state) {
    if (state.error.isEmpty) {
      if (state.accion == PesajeHvBloc.blocOnNuevoPesajeHv) {
        context.customGo(Gorouter.seleccionTipoPesaje);
      }
    }
  }
  void _listenerWizard(BuildContext context, WizardState state) async {
    if (state.error.isEmpty) {
      switch (state.accion) {
        case WizardBloc.onModificaFormularioColeccion:
          try {
            final idFormulario =
                state.data[EnvironmentApiRest
                    .idServer];
            if (idFormulario == VistasApp.estableceTara.idFormulario) {
              await context.customPush(
                Gorouter.estableceTara,
                extra: (
                  context.read<DynamicCrudBloc>(),
                  context.read<StreamDataBloc>(),
                ),
              );
            } else if (idFormulario == VistasApp.pesajeBascula.idFormulario) {
              await context.customPush(
                Gorouter.fichaPesajeBascula,
                extra: (
                  context.read<DynamicCrudBloc>(),
                  context.read<StreamDataBloc>(),
                ),
              );
            }
          } catch (e) {
            log('Error en navegación: $e');
          }
      }
    }
  }
  void _listenerPesajeBascula(BuildContext context, PesajeBasculaState state) {
    if (state.error.isEmpty) {
      switch (state.accion) {
        case PesajeBasculaBloc.blocOnNuevoPesajeBascula:
          Gorouter.contextoGoRouter()?.read<WizardBloc>().add(
            OnModificaFormularioColeccion(
              idFormulario: VistasApp.pesajeBascula.idFormulario,
            ),
          );
        case PesajeBasculaBloc.blocOnEstableceTaraPesajeBascula:
          Gorouter.contextoGoRouter()?.read<WizardBloc>().add(
            OnModificaFormularioColeccion(
              idFormulario: VistasApp.estableceTara.idFormulario,
            ),
          );
        case PesajeBasculaBloc.blocOnGuardarPesajeBascula:
          context.read<NotificacionesBloc>().add(
            OnNuevaNotificacionEvent(
              nuevaNotificacion: Notificacion(
                titulo: 'Pesaje guardado con éxito',
                descripcion: state.msj,
                tipoNotificacion: TipoNotificacion.confirmacion,
              ),
            ),
          );
          if (state.establecePesajeHV) {
            try {
              final usuarioAuth = context.read<AuthBloc>().state.usuarioAuth;
              context.read<PesajeHvBloc>().add(
                OnNuevoPesajeHv(
                  usuarioAuth: usuarioAuth,
                  idRegistroPesaje: idRegistroSeleccionado,
                ),
              );
            } catch (e) {
              log('Error al navegar a la ficha de pesaje HV: $e');
            }
          } else {
            context.read<PesajeBasculaBloc>().add(
              const OnObtenerPesajeBascula(
                avanPage: AvanPage.initial,
                params: {},
              ),
            );
            if (Navigator.canPop(context)) {
              context.customPop(Gorouter.adminPesajeBascula);
              context.read<MenuBloc>().add(
                OnSeleccionMenuEvent(rutaActual: Gorouter.adminPesajeBascula),
              );
            }
          }
        case PesajeBasculaBloc.blocOnBloquearRegistroPesajeBascula:
          setState(() {
            idRegistroSeleccionado = '';
          });
          context.read<NotificacionesBloc>().add(
            OnNuevaNotificacionEvent(
              nuevaNotificacion: Notificacion(
                titulo: 'Éxito',
                descripcion: state.msj,
                tipoNotificacion: TipoNotificacion.confirmacion,
              ),
            ),
          );
      }
    }
  }
  void _seleccionaRegistroParaPesajeTara(String p0) {
    setState(() {
      idRegistroSeleccionado = p0;
    });
    context.read<DynamicCrudBloc>().add(
      OnModificarDataDynamicCrud(key: TipoId.idServer.name, value: p0),
    );
  }
  void _nuevoPesajeBascula(AuthState stateAuth) => context
      .read<PesajeBasculaBloc>()
      .add(OnNuevoPesajeBascula(usuarioAuth: stateAuth.usuarioAuth));
  Widget _botonesAdicionales(
    PesajeBasculaState statePesajeBascula,
    BuildContext context,
    String idRegistroSeleccionado,
  ) {
    return WeighingControlButtons(
      isLoading:
          statePesajeBascula.isWorking &&
          statePesajeBascula.accion ==
              PesajeBasculaBloc.blocOnEstableceTaraPesajeBascula,
      onAnularPressed: () => _mostrarDialogoAnulacion(),
      onTaraPressed: () => _onEstableceTara(),
    );
  }
  void _onEstableceTara() => context.read<PesajeBasculaBloc>().add(
    OnEstableceTaraPesajeBascula(id: idRegistroSeleccionado),
  );
  Future<void> _mostrarDialogoAnulacion() async {
    await showDialog(
      context: context,
      builder: (context) =>
          PopUpAnularPesaje(idSeleccionado: idRegistroSeleccionado),
    );
  }
}
class _LoadingIndicator extends StatelessWidget {
  const _LoadingIndicator();
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: ThemeCDM.colorAzulCeTYM.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: ThemeCDM.colorAzulCeTYM.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(
                ThemeCDM.colorAzulCeTYM,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            'Cargando...',
            style: TextStyle(
              color: ThemeCDM.colorAzulCeTYM.withValues(alpha: 0.7),
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
class _AnularButton extends StatefulWidget {
  final VoidCallback? onPressed;
  final Animation<double> scaleAnimation;
  const _AnularButton({this.onPressed, required this.scaleAnimation});
  @override
  State<_AnularButton> createState() => _AnularButtonState();
}
class _AnularButtonState extends State<_AnularButton> {
  bool _isHovered = false;
  bool _isPressed = false;
  void _updateHoverState(bool isHovered) {
    setState(() {
      _isHovered = isHovered;
      if (!isHovered) _isPressed = false;
    });
  }
  @override
  Widget build(BuildContext context) {
    final scaleFactor = _isPressed ? 0.95 : (_isHovered ? 1.05 : 1.0);
    final iconSize = _isHovered ? 22.0 : 20.0;
    final backgroundColor = _isHovered
        ? Colors.red.shade100
        : Colors.red.shade50;
    return Tooltip(
      message: 'Anular registro',
      child: MouseRegion(
        onEnter: (_) => _updateHoverState(true),
        onExit: (_) => _updateHoverState(false),
        child: GestureDetector(
          onTapDown: (_) => setState(() => _isPressed = true),
          onTapUp: (_) {
            setState(() => _isPressed = false);
            widget.onPressed?.call();
          },
          onTapCancel: () => setState(() => _isPressed = false),
          child: AnimatedScale(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            scale: scaleFactor,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 35,
              height: 35,
              decoration: BoxDecoration(
                color: backgroundColor,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.red.shade300.withValues(alpha: 0.5),
                  width: 1,
                ),
              ),
              child: Icon(
                Icons.lock_outline_rounded,
                size: iconSize,
                color: Colors.red.shade700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
class _TaraButton extends StatefulWidget {
  final VoidCallback? onPressed;
  const _TaraButton({this.onPressed});
  @override
  State<_TaraButton> createState() => _TaraButtonState();
}
class _TaraButtonState extends State<_TaraButton> {
  bool isHovered = false;
  bool _isPressed = false;
  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => isHovered = true),
      onExit: (_) => setState(() => isHovered = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) => setState(() => _isPressed = false),
        onTapCancel: () => setState(() => _isPressed = false),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onPressed,
            borderRadius: BorderRadius.circular(20),
            splashColor: ThemeCDM.colorAzulCeTYM.withValues(alpha: 0.1),
            highlightColor: ThemeCDM.colorAzulCeTYM.withValues(alpha: 0.05),
            child: AnimatedScale(
              scale: _isPressed ? 0.98 : 1.0,
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: ThemeCDM.colorAzulCeTYM.withValues(alpha: 0.3),
                    width: 1.5,
                  ),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.scale_outlined,
                      size: 18,
                      color: ThemeCDM.colorAzulCeTYM,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Establecer Tara',
                      style: TextStyle(
                        color: ThemeCDM.colorAzulCeTYM,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.1,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
class WeighingControlButtons extends StatefulWidget {
  final VoidCallback? onTaraPressed;
  final VoidCallback? onAnularPressed;
  final bool isLoading;
  const WeighingControlButtons({
    super.key,
    this.onTaraPressed,
    this.onAnularPressed,
    this.isLoading = false,
  });
  @override
  State<WeighingControlButtons> createState() => _WeighingControlButtonsState();
}
class _WeighingControlButtonsState extends State<WeighingControlButtons>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }
  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: Row(
        children: [
          _AnularButton(
            onPressed: widget.onAnularPressed,
            scaleAnimation: _scaleAnimation,
          ),
          const SizedBox(width: 12),
          widget.isLoading
              ? _LoadingIndicator()
              : _TaraButton(onPressed: widget.onTaraPressed),
        ],
      ),
    );
  }
}
