import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:view_ui_flutter/widgets/text/text_widget.dart';
class NoPoseeRegistroARCA extends StatelessWidget {
  const NoPoseeRegistroARCA({super.key, required this.onTap});
  final Function() onTap;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: FittedBox(
              fit: BoxFit.cover,
              child: SvgPicture.asset('assets/usuario_no_existe_arca.svg'),
            ),
          ),
          SizedBox(
            child: TextWidget.titleLarge(
                texto: 'Estado de Registro en ARCA',
                maxlineas: 4,
                textAling: TextAlign.center,
                tipoFuente: FontWeight.bold),
          ),
          SizedBox(
            height: 10,
          ),
          TextWidget.textMedium(
              textAling: TextAlign.center,
              texto:
                  'Estimado usuario se ha detectado que el CUIT ingresado no se encuentra registrado en el sistema de ARCA. Para continuar con el proceso de registro, es requisito indispensable que su información esté debidamente registrada en ARCA.',
              colorTextoDark: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.color
                  ?.withValues(alpha: 0.5),
              colorTextoLight: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.color
                  ?.withValues(alpha: 0.5),
              maxlineas: 10),
          TextButton(onPressed: onTap, child: Text('Regresar'))
        ],
      ),
    );
  }
}
