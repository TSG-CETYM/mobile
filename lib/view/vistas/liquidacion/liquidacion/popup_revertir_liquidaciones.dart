import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:view_ui_flutter/widgets/widgets.dart';
import 'package:yerba_mate_app/bloc/liquidacion/liquidacion_bloc.dart';
class PopUpRevertirLiquidaciones extends StatefulWidget {
  final List<String> idsSeleccionados;
  final List<Map<String, dynamic>> liquidacionesSeleccionadas;
  const PopUpRevertirLiquidaciones(
      {super.key,
      required this.idsSeleccionados,
      required this.liquidacionesSeleccionadas});
  @override
  State<PopUpRevertirLiquidaciones> createState() =>
      _PopUpRevertirLiquidacionesState();
}
class _PopUpRevertirLiquidacionesState
    extends State<PopUpRevertirLiquidaciones> {
  double tamanioDialog = 350;
  @override
  Widget build(BuildContext _) {
    return BlocListener<LiquidacionBloc, LiquidacionState>(
      listenWhen: (previous, current) => !current.isWorking,
      listener: (context, state) {
        if (state.accion == LiquidacionBloc.blocOnRevertirLiquidacion) {
          Navigator.of(context).pop();
        }
      },
      child: AlertDialog(
        scrollable: true,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        titlePadding:
            const EdgeInsets.only(left: 20, right: 20, top: 20, bottom: 10),
        contentPadding: const EdgeInsets.symmetric(horizontal: 24),
        actionsPadding:
            const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        title: SizedBox(
          width: tamanioDialog,
          child: _CabeceraEliminarCuenta(),
        ),
        content: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            border: Border.all(
              color: Colors.grey.shade300,
              width: 1.0,
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          width: tamanioDialog,
          child: _CuerpoEliminarCuenta(
            idsSeleccionados: widget.idsSeleccionados,
            liquidacionesSeleccionadas: widget.liquidacionesSeleccionadas,
          ),
        ),
        actions: [
          SizedBox(
            width: tamanioDialog,
            child: _BotonesEliminarCuenta(
              idsSeleccionados: widget.idsSeleccionados,
            ),
          ),
        ],
      ),
    );
  }
}
class _BotonesEliminarCuenta extends StatelessWidget {
  const _BotonesEliminarCuenta({
    required this.idsSeleccionados,
  });
  final List<String> idsSeleccionados;
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _BotonActionCancelar(
          titulo: 'Cancelar',
        ),
        SizedBox(width: 10),
        _BotonActionEliminar(
          titulo: 'Revertir Liquidación',
          idsSeleccionados: idsSeleccionados,
        ),
      ],
    );
  }
}
class _CuerpoEliminarCuenta extends StatelessWidget {
  final List<String> idsSeleccionados;
  final List<Map<String, dynamic>> liquidacionesSeleccionadas;
  const _CuerpoEliminarCuenta({
    required this.idsSeleccionados,
    required this.liquidacionesSeleccionadas,
  });
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(),
        DetallesLiquidacionesARevertir(idsLiquidaciones: idsSeleccionados),
        ..._buildLiquidacionItems(),
        const SizedBox(height: 10),
      ],
    );
  }
  Widget _buildHeader() {
    return Row(
      children: [
        const Icon(Icons.warning_amber_rounded, color: Colors.black, size: 15),
        const SizedBox(width: 2),
        TextWidget.textMedium(
          texto: 'Liquidaciones a revertir: ${idsSeleccionados.length}',
          textAling: TextAlign.center,
          tipoFuente: FontWeight.bold,
          colorTextoDark: Colors.black,
          colorTextoLight: Colors.black,
        ),
      ],
    );
  }
  List<Widget> _buildLiquidacionItems() {
    return liquidacionesSeleccionadas.map((liquidacion) {
      final data = liquidacion[EnvironmentApiRest.data] as Map<String, dynamic>;
      final idVendedor = data['idVendedor_dynamicValue']?.toString() ?? '';
      final producto = data['producto_dynamicValue']?.toString() ?? '';
      final importe = data['importeTotal']?.toString() ?? '0';
      return TextWidget.textSmall(
        maxlineas: 3,
        texto: '$idVendedor - $producto - \$$importe',
        textAling: TextAlign.left,
      );
    }).toList();
  }
}
class DetallesLiquidacionesARevertir extends StatefulWidget {
  final List<String> idsLiquidaciones;
  const DetallesLiquidacionesARevertir({
    super.key,
    required this.idsLiquidaciones,
  });
  @override
  State<DetallesLiquidacionesARevertir> createState() =>
      _DetallesLiquidacionesARevertirState();
}
class _DetallesLiquidacionesARevertirState
    extends State<DetallesLiquidacionesARevertir> {
  List<Map<String, dynamic>> liquidacionesSeleccionadas = [];
  @override
  void initState() {
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    return Container();
  }
}
class _CabeceraEliminarCuenta extends StatelessWidget {
  const _CabeceraEliminarCuenta();
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        color: Colors.orange[400],
                      ),
                      const SizedBox(width: 4),
                      TextWidget.titleSmall(
                        texto: 'Revertir Liquidaciones',
                        tipoFuente: FontWeight.bold,
                        colorTextoDark: Colors.black,
                        colorTextoLight: Colors.black,
                      ),
                    ],
                  ),
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    child: Icon(
                      Icons.close,
                      size: 20,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              TextWidget.textSmall(
                texto:
                    'Esta acción revertirá las liquidaciones seleccionadas. Esta operación no se puede deshacer.',
                maxlineas: 5,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
class _BotonActionCancelar extends StatelessWidget {
  final String titulo;
  const _BotonActionCancelar({
    required this.titulo,
  });
  @override
  Widget build(BuildContext context) {
    return Flexible(
      child: InkWell(
        onTap: () {
          Navigator.pop(context);
        },
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.black12),
            borderRadius: BorderRadius.circular(7),
          ),
          alignment: Alignment.center,
          width: double.infinity,
          padding: EdgeInsets.all(10),
          child: TextWidget.textSmall(
            texto: titulo,
            tipoFuente: FontWeight.bold,
            colorTextoDark: Colors.black,
            colorTextoLight: Colors.black,
          ),
        ),
      ),
    );
  }
}
class _BotonActionEliminar extends StatelessWidget {
  final String titulo;
  final List<String> idsSeleccionados;
  const _BotonActionEliminar({
    required this.titulo,
    required this.idsSeleccionados,
  });
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LiquidacionBloc, LiquidacionState>(
      builder: (context, state) {
        return Flexible(
          child: GestureDetector(
            onTap: () {
              context.read<LiquidacionBloc>().add(
                    OnRevertirLiquidacion(idsLiquidaciones: idsSeleccionados),
                  );
            },
            child: Container(
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(7),
              ),
              alignment: Alignment.center,
              width: double.infinity,
              height: 38,
              padding: EdgeInsets.all(10),
              child: (state.isWorking &&
                      state.accion == LiquidacionBloc.blocOnRevertirLiquidacion)
                  ? FittedBox(
                      child: const CircularProgressIndicator(
                        color: Colors.white,
                      ),
                    )
                  : TextWidget.textSmall(
                      texto: titulo,
                      colorTextoDark: Colors.white,
                      colorTextoLight: Colors.white,
                      tipoFuente: FontWeight.bold,
                    ),
            ),
          ),
        );
      },
    );
  }
}
