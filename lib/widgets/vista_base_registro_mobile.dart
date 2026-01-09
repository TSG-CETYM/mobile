import 'package:flutter/material.dart';
import 'package:view_ui_flutter/widgets/text/text_widget.dart';
class VistaBaseRegistroMobile extends StatelessWidget {
  final List<Widget> children;
  final CrossAxisAlignment? crossAxisAlignment;
  final MainAxisAlignment? mainAxisAlignment;
  final String? titulo;
  final String? subtitulo;
  const VistaBaseRegistroMobile({
    super.key,
    required this.children,
    this.titulo,
    this.subtitulo,
    this.crossAxisAlignment,
    this.mainAxisAlignment,
  });
  @override
  Widget build(BuildContext context) {
    return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          crossAxisAlignment: crossAxisAlignment ?? CrossAxisAlignment.start,
          mainAxisAlignment: mainAxisAlignment ?? MainAxisAlignment.start,
          children: [
            if (titulo != null) ...{
              Text(
                titulo!,
                style: TextStyle(
                    color: Theme.of(context).textTheme.titleMedium?.color,
                    fontWeight: FontWeight.bold,
                    fontSize:
                        Theme.of(context).textTheme.titleMedium?.fontSize),
              ),
              if (subtitulo == null) const SizedBox(height: 15)
            },
            if (subtitulo != null)
              Padding(
                padding: const EdgeInsets.only(top: 10.0, bottom: 15),
                child: TextWidget.textMedium(
                    texto: subtitulo!, tipoFuente: FontWeight.bold),
              ),
            ...children
          ],
        ));
  }
}
