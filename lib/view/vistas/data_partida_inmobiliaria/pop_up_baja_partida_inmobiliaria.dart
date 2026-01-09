import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/init_config.dart';
import 'package:view_ui_flutter/widgets/widgets.dart';
import 'package:yerba_mate_app/bloc/partida_inmobiliaria/partida_inmobiliaria_bloc.dart';
import 'package:yerba_mate_app/widgets/custom_text_widget.dart';
class PopUpBajaPartidaInmobiliaria extends StatefulWidget {
  final String idPartida;
  const PopUpBajaPartidaInmobiliaria({super.key, required this.idPartida});
  @override
  State<PopUpBajaPartidaInmobiliaria> createState() =>
      _PopUpBajaPartidaInmobiliariaState();
}
class _PopUpBajaPartidaInmobiliariaState
    extends State<PopUpBajaPartidaInmobiliaria> {
  final TextEditingController controller = TextEditingController();
  String textoConfirmacion = '';
  double tamanioDialog = 350;
  final initConfig = InitConfig();
  @override
  Widget build(BuildContext context) {
    return BlocListener<PartidaInmobiliariaBloc, PartidaInmobiliariaState>(
      listenWhen: (previous, current) => !current.isWorking,
      listener: (context, state) {
        if (state.error.isEmpty) {
          if (state.accion ==
              PartidaInmobiliariaBloc.blocOnBajaPartidaInmobiliaria) {
            Navigator.pop(context);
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
          child: _CabeceraEliminarCuenta(),
        ),
        content: SizedBox(
          width: tamanioDialog,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _CuerpoEliminarCuenta(),
              _CajaTextoEliminarCuenta(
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
            child: _BotonesEliminarCuenta(
              textoConfirmacion: textoConfirmacion,
              idPartida: widget.idPartida,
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
class _CajaTextoEliminarCuenta extends StatelessWidget {
  final TextEditingController controller;
  final Function(String) onChanged;
  const _CajaTextoEliminarCuenta(
      {required this.controller, required this.onChanged});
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
class _BotonesEliminarCuenta extends StatelessWidget {
  const _BotonesEliminarCuenta({
    required this.textoConfirmacion,
    required this.idPartida,
    required this.controller,
  });
  final String textoConfirmacion;
  final String idPartida;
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
          idPartida: idPartida,
          titulo: 'Bloquear',
          isEnabled: controller.text.trim().isNotEmpty,
        ),
      ],
    );
  }
}
class _CuerpoEliminarCuenta extends StatelessWidget {
  const _CuerpoEliminarCuenta();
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
            )),
        const SizedBox(height: 10),
        TextWidget.textMedium(
          maxlineas: 5,
          texto: '¿Estás seguro que deseas bloquear la Partida Inmobiliaria?',
          textAling: TextAlign.center,
          tipoFuente: FontWeight.bold,
          colorTextoDark: Colors.black,
          colorTextoLight: Colors.black,
        ),
        const SizedBox(height: 10),
        TextWidget.textSmall(
          texto:
              'La partida inmobiliaria pasará al estado BLOQUEADO y no podrá ser utilizada. Los datos no serán eliminados y podrán ser consultados en el futuro.',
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
class _CabeceraEliminarCuenta extends StatelessWidget {
  const _CabeceraEliminarCuenta();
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
  final String idPartida;
  final String observacion;
  final String titulo;
  final bool isEnabled;
  const _BotonActionEliminar({
    required this.titulo,
    required this.isEnabled,
    required this.idPartida,
    required this.observacion,
  });
  @override
  Widget build(BuildContext context) {
    return Flexible(
      child: InkWell(
        onTap: isEnabled
            ? () {
                context.read<PartidaInmobiliariaBloc>().add(
                      OnBajaPartidaInmobiliaria(
                        idPartida: idPartida,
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
