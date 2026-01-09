import 'package:flutter/material.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/custom_button.dart';
import 'package:yerba_mate_app/widgets/vista_base_registro_mobile.dart';
class TarjetasInformacionRegistroMobile extends StatelessWidget {
  final Function()? onPressed;
  final List<Widget> children;
  final String? tituloBoton;
  final Widget? boton;
  const TarjetasInformacionRegistroMobile(
      {super.key,
      this.onPressed,
      required this.children,
      this.tituloBoton,
      this.boton});
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Stack(
        children: [
          SingleChildScrollView(
            child: VistaBaseRegistroMobile(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: children,
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: boton ??
                    CustomButton(
                        textoBoton: tituloBoton ?? 'Empezar',
                        onPressed: onPressed ?? () {})),
          )
        ],
      ),
    );
  }
}
