import 'package:flutter/material.dart';
import 'package:yerba_mate_app/widgets/custom_text_widget.dart';
class LineaDescripcionWidget extends StatelessWidget {
  const LineaDescripcionWidget(
      {super.key, required this.titulo, required this.descripcion, this.icono});
  final String titulo;
  final String descripcion;
  final IconData? icono;
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            if (icono != null)
              Padding(
                  padding: const EdgeInsets.only(top: 2, right: 3),
                  child: Icon(
                    icono,
                    size: 15,
                    color: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.color
                        ?.withValues(alpha: 0.7),
                  )),
            Flexible(
              child: CustomTextWidget(
                titulo,
                baseFontSize: 15,
                maxFontSize: 15,
                maxLines: 2,
                color: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.color
                    ?.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
        Text(descripcion,
            maxLines: 10, style: TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }
}
