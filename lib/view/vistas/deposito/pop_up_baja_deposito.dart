import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/init_config.dart';
import 'package:view_ui_flutter/widgets/widgets.dart';
import 'package:yerba_mate_app/bloc/deposito/deposito_bloc.dart';
import 'package:yerba_mate_app/widgets/custom_text_widget.dart';
class PopUpBajaDeposito extends StatefulWidget {
  final String idDeposito;
  const PopUpBajaDeposito({super.key, required this.idDeposito});
  @override
  State<PopUpBajaDeposito> createState() => _PopUpBajaDepositoState();
}
class _PopUpBajaDepositoState extends State<PopUpBajaDeposito> {
  final TextEditingController controller = TextEditingController();
  String textoConfirmacion = '';
  double tamanioDialog = 350;
  final initConfig = InitConfig();
  @override
  Widget build(BuildContext context) {
    return BlocListener<DepositoBloc, DepositoState>(
      listenWhen: (previous, current) => !current.isWorking,
      listener: (context, state) {
        if (state.error.isEmpty) {
          if (state.accion == DepositoBloc.blocOnBajaDeposito) {
            Navigator.pop(context, true);
          }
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
          child: _CabeceraEliminarDeposito(),
        ),
        content: SizedBox(
          width: tamanioDialog,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _CuerpoEliminarDeposito(),
              _CajaTextoEliminarDeposito(
                controller: controller,
                onChanged: (value) {
                  setState(() => textoConfirmacion = value);
                },
              )
            ],
          ),
        ),
        actions: [
          SizedBox(
            width: tamanioDialog,
            child: _BotonesEliminarDeposito(
              textoConfirmacion: textoConfirmacion,
              idDeposito: widget.idDeposito,
              controller: controller,
            ),
          ),
        ],
      ),
    );
  }
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}
class _CajaTextoEliminarDeposito extends StatelessWidget {
  final TextEditingController controller;
  final Function(String) onChanged;
  const _CajaTextoEliminarDeposito({
    required this.controller,
    required this.onChanged,
  });
  @override
  Widget build(BuildContext context) {
    return TextfieldWidget.multilinea(
      controller: controller,
      onChanged: onChanged,
      maxLines: 5,
      minLines: 5,
    );
  }
}
class _BotonesEliminarDeposito extends StatelessWidget {
  const _BotonesEliminarDeposito({
    required this.textoConfirmacion,
    required this.idDeposito,
    required this.controller,
  });
  final String textoConfirmacion;
  final String idDeposito;
  final TextEditingController controller;
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _BotonActionCancelar(
          titulo: 'Cancelar',
        ),
        SizedBox(width: 10),
        _BotonActionEliminar(
          observacion: controller.text,
          idDeposito: idDeposito,
          titulo: 'Bloquear',
          isEnabled: controller.text.trim().isNotEmpty,
        ),
      ],
    );
  }
}
class _CuerpoEliminarDeposito extends StatelessWidget {
  const _CuerpoEliminarDeposito();
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(
          radius: 30,
          backgroundColor: Colors.red.shade100,
          child: const Icon(
            Icons.lock_outline,
            size: 40,
            color: Colors.red,
          ),
        ),
        const SizedBox(height: 10),
        TextWidget.textMedium(
          maxlineas: 5,
          texto: '¿Estás seguro que deseas bloquear el Depósito?',
          textAling: TextAlign.center,
          tipoFuente: FontWeight.bold,
          colorTextoDark: Colors.black,
          colorTextoLight: Colors.black,
        ),
        const SizedBox(height: 10),
        TextWidget.textSmall(
          texto:
              'El depósito pasará al estado BLOQUEADO y no podrá ser utilizado. Los datos no serán eliminados y podrán ser consultados en el futuro.',
          maxlineas: 15,
          textAling: TextAlign.center,
        ),
        const SizedBox(height: 10),
        TextWidget.textSmall(
          texto: 'Ingrese una observación explicando el motivo del bloqueo:',
          maxlineas: 6,
          textAling: TextAlign.left,
          tipoFuente: FontWeight.w500,
        ),
        const SizedBox(height: 10),
      ],
    );
  }
}
class _CabeceraEliminarDeposito extends StatelessWidget {
  const _CabeceraEliminarDeposito();
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        CustomTextWidget(
          'Bloquear registro',
          baseFontSize: 22,
          minFontSize: 22,
          maxFontSize: 22,
          maxLines: 4,
          bold: true,
          textAlign: TextAlign.center,
          color: Colors.black,
        ),
        const SizedBox(height: 4),
        TextWidget.textMedium(
          texto: 'Cambio de estado a BLOQUEADO',
          maxlineas: 3,
          textAling: TextAlign.center,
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
          Navigator.pop(context, false);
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
  final String idDeposito;
  final String observacion;
  final String titulo;
  final bool isEnabled;
  const _BotonActionEliminar({
    required this.titulo,
    required this.isEnabled,
    required this.idDeposito,
    required this.observacion,
  });
  @override
  Widget build(BuildContext context) {
    return Flexible(
      child: InkWell(
        onTap: isEnabled
            ? () {
                context.read<DepositoBloc>().add(
                      OnBajaDeposito(
                        idDeposito: idDeposito,
                        observacion: observacion,
                      ),
                    );
              }
            : null,
        child: Container(
          decoration: BoxDecoration(
            color: isEnabled ? Colors.red : Colors.red.shade100,
            borderRadius: BorderRadius.circular(7),
          ),
          alignment: Alignment.center,
          width: double.infinity,
          padding: EdgeInsets.all(10),
          child: TextWidget.textSmall(
            texto: titulo,
            colorTextoDark: Colors.white,
            colorTextoLight: Colors.white,
            tipoFuente: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
