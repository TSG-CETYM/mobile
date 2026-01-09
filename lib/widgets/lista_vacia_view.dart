import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:view_ui_flutter/widgets/text/text_widget.dart';
class ListaVaciaView extends StatelessWidget {
  const ListaVaciaView({
    super.key,
    this.msj,
  });
  final String? msj;
  @override
  Widget build(BuildContext context) {
    return FittedBox(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SvgPicture.asset(
                    'assets/empty.svg',
                  ),
          TextWidget.titleLarge(
            texto: msj ?? 'No se encontraron datos...',
            textAling: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
