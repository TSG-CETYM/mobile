import 'package:flutter/material.dart';
import 'package:yerba_mate_app/global/theme.dart';
class BtnSiguiente extends StatelessWidget {
  final Function()? onPressed;
  final double? anchoBoton;
  final double? borderRadius;
  final bool? isWorking;
  const BtnSiguiente(
      {super.key,
      this.onPressed,
      this.anchoBoton,
      this.borderRadius,
      this.isWorking});
  @override
  Widget build(BuildContext context) {
    double anchoFijoBoton = MediaQuery.sizeOf(context).width * 0.9;
    return SafeArea(
      child: FilledButton(
        style: styleButtonFilled(anchoFijoBoton),
        onPressed: onPressed,
        child: isWorking ?? false
            ? CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 3,
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 2,
                children: [
                  Text(
                    'Siguiente',
                    style: TextStyle(
                      fontSize: 18,
                    ),
                  ),
                  SizedBox(width: 5),
                  Icon(
                    Icons.arrow_forward_outlined,
                    color: ThemeCDM.colorBlanco,
                  ),
                ],
              ),
      ),
    );
  }
  ButtonStyle styleButtonFilled(double anchoFijoBoton) => ButtonStyle(
        backgroundColor: WidgetStatePropertyAll(ThemeCDM.colorPrimario),
        elevation: WidgetStatePropertyAll(2),
        minimumSize:
            WidgetStatePropertyAll(Size(anchoBoton ?? anchoFijoBoton, 50)),
        shape: WidgetStatePropertyAll(RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius ?? 20))),
      );
}
