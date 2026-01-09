import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:flutter_utils_providers/flutter_utils_providers.dart';
import 'package:view_ui_flutter/models/item_model.dart';
import 'package:view_ui_flutter/widgets/widgets.dart';
import 'package:yerba_mate_app/bloc/liquidacion/liquidacion_bloc.dart';
import 'package:yerba_mate_app/global/theme.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/custom_button.dart';
import 'package:yerba_mate_app/widgets/custom_text_widget.dart';
part 'transaccion_venta_model.dart';
class TransaccionVenta extends StatefulWidget {
  const TransaccionVenta({
    super.key,
  });
  @override
  State<TransaccionVenta> createState() => _TransaccionVentaState();
}
class _TransaccionVentaState extends State<TransaccionVenta> {
  late TextEditingController controllerDesde;
  late TextEditingController controllerHasta;
  @override
  void initState() {
    super.initState();
    controllerDesde = TextEditingController();
    controllerHasta = TextEditingController();
  }
  @override
  void dispose() {
    controllerDesde.dispose();
    controllerHasta.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
      builder: (context, stateUi) {
        return BlocBuilder<LiquidacionBloc, LiquidacionState>(
          builder: (context, state) {
            return Column(
              children: [
                Flexible(
                  child: LayoutBuilder(builder: (context, constraints) {
                    return Container(
                      height: constraints.maxHeight,
                      width: constraints.maxWidth,
                      padding: stateUi.screenType == ScreenType.compact
                          ? const EdgeInsets.all(10)
                          : const EdgeInsets.all(0),
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              children: [
                                BlocBuilder<LiquidacionBloc, LiquidacionState>(
                                  builder: (context, state) {
                                    return BuildCampos(
                                      controllerDesde: controllerDesde,
                                      controllerHasta: controllerHasta,
                                      state: state,
                                      constraints: constraints,
                                      screenType: stateUi.screenType,
                                    );
                                  },
                                ),
                                SizedBox(
                                  height: 10,
                                ),
                                CardProductoresPrimariosSeleccionados(),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
                Align(
                  alignment: stateUi.screenType == ScreenType.compact
                      ? Alignment.center
                      : Alignment.bottomRight,
                  child: Container(
                    padding: stateUi.screenType == ScreenType.compact
                        ? const EdgeInsets.all(10)
                        : const EdgeInsets.all(0),
                    child: CustomButton(
                        anchoBoton: stateUi.screenType == ScreenType.compact
                            ? null
                            : 100,
                        textoBoton: 'Liquidar',
                        desactivarCampo: controllerDesde.text.isEmpty ||
                            controllerHasta.text.isEmpty ||
                            state.lstTransaccionVenta.isEmpty,
                        onPressed: () {
                          context.read<LiquidacionBloc>().add(
                                OnGenerarLiquidacion(
                                  fechaDesde: controllerDesde.text,
                                  fechaHasta: controllerHasta.text,
                                ),
                              );
                        }),
                  ),
                )
              ],
            );
          },
        );
      },
    );
  }
}
class BuildCampos extends StatelessWidget {
  final TextEditingController controllerDesde;
  final TextEditingController controllerHasta;
  final LiquidacionState state;
  final BoxConstraints constraints;
  final ScreenType screenType;
  const BuildCampos({
    super.key,
    required this.controllerDesde,
    required this.controllerHasta,
    required this.state,
    required this.constraints,
    required this.screenType,
  });
  @override
  Widget build(BuildContext context) {
    switch (screenType) {
      case ScreenType.expanded:
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Row(
              children: [
                _buildFechaField(
                  controller: controllerDesde,
                  labelTitulo: 'Fecha desde a liquidar',
                  width: constraints.maxWidth * 0.30,
                  onSubmitted: (fechaDesde) {
                    context
                        .read<LiquidacionBloc>()
                        .add(OnObtenerTransaccionesVentaSinLiquidar(
                          criterio: CriterioPeticion.like,
                          avanPage: AvanPage.initial,
                          params: state.paginado.params,
                          fechaDesde: fechaDesde,
                          fechaHasta: controllerHasta.text,
                        ));
                  },
                ),
                const SizedBox(width: 15),
                _buildFechaField(
                  controller: controllerHasta,
                  labelTitulo: 'Fecha hasta a liquidar',
                  width: constraints.maxWidth * 0.30,
                  onSubmitted: (fechaHasta) {
                    context
                        .read<LiquidacionBloc>()
                        .add(OnObtenerTransaccionesVentaSinLiquidar(
                          criterio: CriterioPeticion.like,
                          avanPage: AvanPage.initial,
                          params: state.paginado.params,
                          fechaDesde: controllerDesde.text,
                          fechaHasta: fechaHasta,
                        ));
                  },
                ),
              ],
            ),
            DropDownProductores(
              labelTitulo: 'Productor Primario',
              width: constraints.maxWidth * 0.30,
            ),
          ],
        );
      case ScreenType.medium:
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  children: [
                    _buildFechaField(
                      controller: controllerDesde,
                      labelTitulo: 'Fecha desde',
                      width: constraints.maxWidth * 0.49,
                    ),
                    const SizedBox(width: 15),
                    _buildFechaField(
                      controller: controllerHasta,
                      labelTitulo: 'Fecha hasta',
                      width: constraints.maxWidth * 0.50,
                    ),
                  ],
                ),
                DropDownProductores(
                  labelTitulo: 'Productor Primario',
                  width: constraints.maxWidth * 0.50,
                ),
              ],
            ),
          ],
        );
      default:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            _buildFechaField(
              controller: controllerDesde,
              labelTitulo: 'Fecha desde',
            ),
            const SizedBox(height: 10),
            _buildFechaField(
              controller: controllerHasta,
              labelTitulo: 'Fecha hasta',
            ),
            const SizedBox(height: 15),
            DropDownProductores(
              labelTitulo: 'Productor Primario',
            ),
          ],
        );
    }
  }
  Widget _buildFechaField({
    required TextEditingController controller,
    required String labelTitulo,
    double? width,
    Function(String)? onSubmitted,
  }) {
    return SizedBox(
      width: width,
      child: TextfieldWidget.fecha(
        controller: controller,
        almacenaHora: false,
        labelTitulo: labelTitulo,
        tituloNegrita: true,
        onSubmitted: (valor) {
          controller.text = valor;
          onSubmitted?.call(valor);
        },
      ),
    );
  }
}
