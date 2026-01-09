import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:flutter_utils_providers/flutter_utils_providers.dart';
import 'package:view_ui_flutter/widgets/text/text_widget.dart';
import 'package:yerba_mate_app/bloc/mis_auditorias/mis_auditorias_bloc.dart';
import 'package:yerba_mate_app/utils/utils_ui.dart';
class CardEstadoFichas extends StatefulWidget {
  final Map<String, dynamic> data;
  final String tituloTarjeta;
  final Function()? onTapCerrar;
  const CardEstadoFichas(
      {super.key,
      required this.data,
      this.onTapCerrar,
      required this.tituloTarjeta});
  @override
  State<CardEstadoFichas> createState() => _CardEstadoFichasState();
}
class _CardEstadoFichasState extends State<CardEstadoFichas> {
  Color colorTarjeta = Colors.grey;
  bool _isHover = false;
  @override
  void initState() {
    super.initState();
    colorTarjeta =
        UtilsUi.determinaColorSegunEstado(estadoRegistro: valorEstado());
  }
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MisAuditoriasBloc, MisAuditoriasState>(
      builder: (context, stateAuditoria) {
        return Padding(
          padding: EdgeInsets.all(10),
          child: LayoutBuilder(builder: (context, constraints) {
            return Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Container(
                width: constraints.maxWidth,
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: colorTarjeta.withValues(alpha: 0.1),
                  border: Border.all(
                    color: colorTarjeta.withValues(alpha: 0.5),
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
                  builder: (context, stateUi) {
                    return Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: colorTarjeta.withValues(alpha: 0.1),
                                border: Border.all(
                                  color: Colors.grey.shade400,
                                ),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              padding: EdgeInsets.symmetric(
                                  horizontal: 5, vertical: 1),
                              child: TextWidget.textSmall(
                                  texto: obtenerDescripcionEstado(),
                                  tipoFuente: FontWeight.w500,
                                  colorTextoDark: colorTarjeta,
                                  colorTextoLight: colorTarjeta),
                            ),
                            MouseRegion(
                              onEnter: (_) => setState(() => _isHover = true),
                              onExit: (_) => setState(() => _isHover = false),
                              child: AnimatedScale(
                                duration: const Duration(milliseconds: 200),
                                scale: _isHover ? 1.3 : 1,
                                curve: Curves.easeInOut,
                                child: InkWell(
                                  onTap: widget.onTapCerrar,
                                  child: Icon(Icons.close_rounded,
                                      color: Colors.grey
                                      ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  TextWidget.titleSmall(
                                      maxlineas: 3,
                                      texto: widget.tituloTarjeta,
                                      colorTextoDark: colorTarjeta,
                                      colorTextoLight: colorTarjeta),
                                ],
                              ),
                            ),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (stateAuditoria
                                .dataUltimoHistorialRegistro.isNotEmpty) ...[
                              Icon(
                                Icons.calendar_today_outlined,
                                color: colorTarjeta,
                              ),
                              SizedBox(width: 5),
                              Flexible(
                                child: TextWidget.textSmall(
                                    texto:
                                        'Actualizado: ${determinarFechaHistorial([
                                          EnvironmentApiRest.data,
                                          'fecha'
                                        ], stateAuditoria.dataUltimoHistorialRegistro)}',
                                    colorTextoDark: colorTarjeta,
                                    colorTextoLight: colorTarjeta),
                              ),
                              SizedBox(width: 5),
                            ],
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ),
            );
          }),
        );
      },
    );
  }
  String determinarFechaHistorial(
      List<String>? keys, Map<String, dynamic> dataAuditoria) {
    String valorFecha =
        FlutterUtilsProvider.determinaValorCampo(keys, dataAuditoria) ?? '';
    return FlutterUtilsProvider.convertFromISODate(valorFecha) ?? '--/--/----';
  }
  String valorEstado() {
    String valorEstado = FlutterUtilsProvider.determinaValorCampo(
            [EnvironmentApiRest.estado], widget.data) ??
        '';
    return valorEstado;
  }
  EstadoRegistro _obtenerEstadoRegistro() {
    final raw = valorEstado();
    return EstadoRegistro.fromString(raw);
  }
  String obtenerDescripcionEstado() => _obtenerEstadoRegistro().descripcion;
}
