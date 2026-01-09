import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/dynamic_crud/dynamic_crud_bloc.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:view_ui_flutter/widgets/text/text_widget.dart';
import 'package:yerba_mate_app/bloc/mis_auditorias/mis_auditorias_bloc.dart';
import 'package:yerba_mate_app/global/theme.dart';
import 'package:yerba_mate_app/widgets/estado_fichas/card_estado_fichas.dart';
import 'package:yerba_mate_app/widgets/estado_fichas/estado_auditoria_boton.dart';
class DismissibleConfig {
  final bool enabled;
  final bool Function(Map<String, dynamic> data)? canDismiss;
  final Future<bool?> Function(BuildContext context, String idServer)?
  showConfirmDialog;
  final Future<void> Function(String idServer)? onDismissConfirmed;
  final Widget Function(BuildContext context)? backgroundBuilder;
  const DismissibleConfig({
    this.enabled = false,
    this.canDismiss,
    this.showConfirmDialog,
    this.onDismissConfirmed,
    this.backgroundBuilder,
  });
  const DismissibleConfig.disabled() : this(enabled: false);
}
abstract class BaseAdminCard extends StatefulWidget {
  const BaseAdminCard({
    super.key,
    required this.record,
    this.dismissibleConfig = const DismissibleConfig.disabled(),
    this.cardMargin = const EdgeInsets.only(bottom: 20),
  });
  final Map<String, dynamic> record;
  final DismissibleConfig dismissibleConfig;
  final EdgeInsets cardMargin;
  String getTitleText(Map<String, dynamic> data);
  List<Widget> buildCardContent(
    BuildContext context,
    Map<String, dynamic> data,
  );
  Map<String, dynamic> extractDataFromRecord(Map<String, dynamic> record);
  @override
  State<BaseAdminCard> createState() => _BaseAdminCardState();
}
class _BaseAdminCardState extends State<BaseAdminCard>
    with TickerProviderStateMixin {
  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;
  bool isMostrarEstadoAuditoria = false;
  late Map<String, dynamic> dataCache;
  @override
  void initState() {
    super.initState();
    dataCache = widget.extractDataFromRecord(widget.record);
    _slideController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 300),
    );
    _slideAnimation =
        Tween<Offset>(
          begin: Offset(-1.0, 0.0),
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
  @override
  Widget build(BuildContext context) {
    dataCache = widget.extractDataFromRecord(widget.record);
    Widget cardWidget = _buildCard(context);
    if (widget.dismissibleConfig.enabled) {
      return _buildDismissibleCard(context, cardWidget);
    }
    return cardWidget;
  }
  Widget _buildDismissibleCard(BuildContext context, Widget card) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Dismissible(
        key: Key(widget.record[EnvironmentApiRest.idServer].toString()),
        direction: DismissDirection.endToStart,
        background:
            widget.dismissibleConfig.backgroundBuilder?.call(context) ??
            _buildDefaultDismissBackground(context),
        confirmDismiss: (direction) async {
          if (widget.dismissibleConfig.canDismiss != null) {
            final canDismiss = widget.dismissibleConfig.canDismiss!(
              widget.record,
            );
            if (!canDismiss) {
              return false;
            }
          }
          if (widget.dismissibleConfig.showConfirmDialog != null) {
            final confirmed = await widget.dismissibleConfig.showConfirmDialog!(
              context,
              widget.record[EnvironmentApiRest.idServer] ?? '',
            );
            return confirmed ?? false;
          }
          return false;
        },
        onDismissed: (direction) async {
          if (widget.dismissibleConfig.onDismissConfirmed != null) {
            await widget.dismissibleConfig.onDismissConfirmed!(
              widget.record[EnvironmentApiRest.idServer] ?? '',
            );
          }
        },
        child: card,
      ),
    );
  }
  Widget _buildDefaultDismissBackground(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: scheme.error.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12.0),
      ),
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 24),
      child: Icon(Icons.delete, size: 28, color: scheme.error),
    );
  }
  Widget _buildCard(BuildContext context) {
    return Stack(
      children: [
        Card(
          margin: widget.cardMargin,
          elevation: 1,
          color: kIsWeb ? ThemeCDM.colorBlanco : ThemeCDM.colorFondoMarron,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 15),
            width: double.infinity,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: TextWidget.titleMedium(
                        texto: widget.getTitleText(dataCache),
                        tipoFuente: FontWeight.bold,
                        maxlineas: 3,
                      ),
                    ),
                    EstadoAuditoriaBoton(
                      data: widget.record,
                      onTap: () {
                        context.read<MisAuditoriasBloc>().add(
                          OnObtieneUltimoHistorialRegistro(
                            idRegistro:
                                widget.record[EnvironmentApiRest.idServer],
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
                  ],
                ),
                ...widget.buildCardContent(context, dataCache),
                Flexible(child: _buildFooterButton()),
              ],
            ),
          ),
        ),
        if (isMostrarEstadoAuditoria)
          SlideTransition(
            position: _slideAnimation,
            child: CardEstadoFichas(
              tituloTarjeta: widget.getTitleText(dataCache),
              data: widget.record,
              onTapCerrar: () {
                setState(() {
                  isMostrarEstadoAuditoria = false;
                });
                _slideController.reverse();
              },
            ),
          ),
      ],
    );
  }
  Widget _buildFooterButton() {
    final isViewOnly = _shouldShowAsViewOnly(widget.record);
    return TextButton.icon(
      onPressed: () {
        context.read<DynamicCrudBloc>().add(
          OnModificarDataDynamicCrud(
            key: TipoId.idServer.name,
            value: widget.record[EnvironmentApiRest.idServer],
          ),
        );
      },
      icon: Icon(
        isViewOnly ? Icons.remove_red_eye_outlined : Icons.edit,
        size: 20,
        color: ThemeCDM.colorVerdeOscuroCeTYM,
      ),
      label: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          isViewOnly ? "Ver" : "Modificar",
          style: TextStyle(fontSize: 18, color: ThemeCDM.colorVerdeOscuroCeTYM),
        ),
      ),
    );
  }
  bool _shouldShowAsViewOnly(Map<String, dynamic> record) {
    final estado = record[EnvironmentApiRest.estado];
    return estado == EstadoRegistro.activo.valor ||
        estado == EstadoRegistro.bloqueado.valor;
  }
}
