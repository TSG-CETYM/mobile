import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/dynamic_crud/dynamic_crud_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/wizard/wizard_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:yerba_mate_app/bloc/bloc_listenner_dynamic_crud.dart';
import 'package:yerba_mate_app/bloc/mis_auditorias/mis_auditorias_bloc.dart';
import 'package:yerba_mate_app/view/vistas/mis_auditorias/mis_auditorias.dart';
///     return _VistaWeb();
///     return _VistaMobile();
abstract class BaseAdminView extends StatefulWidget {
  const BaseAdminView({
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
  String get rutaLista;
  String get rutaFicha;
  Widget buildWebView(BuildContext context, WizardState wizardState);
  Widget buildMobileView(BuildContext context, WizardState wizardState);
  Widget buildAdditionalBlocListeners(BuildContext context, Widget child) {
    return child;
  }
  @override
  State<BaseAdminView> createState() => _BaseAdminViewState();
}
class _BaseAdminViewState extends State<BaseAdminView> {
  @override
  void initState() {
    super.initState();
    final bloc = context.read<DynamicCrudBloc>();
    if (widget.modoBuscador ||
        bloc.state.esquema.isEmpty ||
        widget.coleccion != bloc.state.coleccion) {
      bloc.add(
        OnEstablecerColeccionDynamicCrud(
          coleccion: widget.coleccion,
          idFuncionBackend: widget.idFuncionBackend,
        ),
      );
    }
  }
  @override
  void didUpdateWidget(covariant BaseAdminView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.coleccion != widget.coleccion) {
      context.read<DynamicCrudBloc>().add(
            OnEstablecerColeccionDynamicCrud(
              coleccion: widget.coleccion,
              idFuncionBackend: widget.idFuncionBackend,
            ),
          );
    }
  }
  @override
  Widget build(BuildContext context) {
    return BlocListener<MisAuditoriasBloc, MisAuditoriasState>(
      listenWhen: (previous, current) => !current.isWorking,
      listener: _handleAuditoriasListener,
      child: BlocListener<DynamicCrudBloc, DynamicCrudState>(
        listenWhen: (previous, current) => !current.isWorking,
        listener: _handleDynamicCrudListener,
        child: widget.buildAdditionalBlocListeners(
          context,
          _buildResponsiveView(),
        ),
      ),
    );
  }
  void _handleAuditoriasListener(
    BuildContext context,
    MisAuditoriasState state,
  ) async {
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
  }
  void _handleDynamicCrudListener(
    BuildContext context,
    DynamicCrudState state,
  ) {
    BlocListennerDynamicCrud.listennersBlocDynamic(
      rutaLista: widget.rutaLista,
      context: context,
      state: state,
      paramsConsulta: widget.paramsConsulta,
      rutaFicha: widget.rutaFicha,
    );
  }
  Widget _buildResponsiveView() {
    return BlocBuilder<WizardBloc, WizardState>(
      builder: (context, stateWizard) =>
          BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
        builder: (context, state) {
          if (state.screenType == ScreenType.expanded ||
              state.screenType == ScreenType.medium) {
            return widget.buildWebView(context, stateWizard);
          }
          return widget.buildMobileView(context, stateWizard);
        },
      ),
    );
  }
}
