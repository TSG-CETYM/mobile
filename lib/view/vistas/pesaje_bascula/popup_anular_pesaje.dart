import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:view_ui_flutter/widgets/widgets.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/pesaje_bascula/pesaje_bascula_bloc.dart';
class PopUpAnularPesaje extends StatefulWidget {
  final String idSeleccionado;
  const PopUpAnularPesaje({
    super.key,
    required this.idSeleccionado,
  });
  @override
  State<PopUpAnularPesaje> createState() => _PopUpAnularPesajeState();
}
class _PopUpAnularPesajeState extends State<PopUpAnularPesaje> {
  double tamanioDialog = 350;
  @override
  Widget build(BuildContext _) {
    return BlocListener<PesajeBasculaBloc, PesajeBasculaState>(
      listenWhen: (previous, current) => !current.isWorking,
      listener: (context, state) {
        if (state.accion ==
            PesajeBasculaBloc.blocOnBloquearRegistroPesajeBascula) {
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
        actions: [
          SizedBox(
            width: tamanioDialog,
            child: _BotonesEliminarCuenta(
              idSeleccionado: widget.idSeleccionado,
            ),
          ),
        ],
      ),
    );
  }
}
class _BotonesEliminarCuenta extends StatelessWidget {
  const _BotonesEliminarCuenta({
    required this.idSeleccionado,
  });
  final String idSeleccionado;
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _BotonActionCancelar(
          titulo: 'Cancelar',
        ),
        SizedBox(width: 10),
        _BotonActionEliminar(
          titulo: 'Anular Pesaje',
          idSeleccionado: idSeleccionado,
        ),
      ],
    );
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
                        texto: 'Anular Registro de Pesaje',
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
                    'Esta acción anulará el registro de pesaje seleccionado. Esta operación no se puede deshacer.',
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
  final String idSeleccionado;
  const _BotonActionEliminar({
    required this.titulo,
    required this.idSeleccionado,
  });
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PesajeBasculaBloc, PesajeBasculaState>(
      builder: (context, state) {
        return Flexible(
          child: GestureDetector(
            onTap: () => context.read<PesajeBasculaBloc>().add(
                  OnBloquearRegistroPesajeBascula(idRegistro: idSeleccionado),
                ),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(7),
              ),
              alignment: Alignment.center,
              width: double.infinity,
              height: 38,
              padding: EdgeInsets.all(10),
              child: (state.isWorking)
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
