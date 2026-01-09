import 'package:flutter/material.dart';
class TarjetasInformacionRegistroWeb extends StatelessWidget {
  final Widget titulo;
  final Widget subtitulo;
  final Widget imagen;
  final Widget? boton;
  final MainAxisAlignment? posicionBoton;
  const TarjetasInformacionRegistroWeb(
      {super.key,
      required this.titulo,
      required this.subtitulo,
      required this.imagen,
      this.boton,
      this.posicionBoton});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.onPrimary,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.black26,
        ),
      ),
      child: Column(
        children: [
          Flexible(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Flexible(
                  child: Column(
                    spacing: 10,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Flexible(child: titulo),
                      Flexible(child: subtitulo),
                    ],
                  ),
                ),
                Flexible(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(child: imagen),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Row(
            mainAxisAlignment: posicionBoton ?? MainAxisAlignment.end,
            children: [
              boton ?? Container(),
            ],
          ),
        ],
      ),
    );
  }
}
