import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/custom_text_widget.dart';
import 'package:view_ui_flutter/widgets/widgets.dart';
class ErrorParaCertificadoA extends StatelessWidget {
  const ErrorParaCertificadoA(
      {super.key, required this.error, required this.detalleError});
  final String error;
  final String detalleError;
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constrains) {
      return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
          builder: (context, stateUi) {
        double ancho = constrains.maxWidth * 0.5;
        if (stateUi.screenType == ScreenType.compact) {
          ancho = constrains.maxWidth;
        }
        if (stateUi.screenType == ScreenType.compact) {
          return ErrorParaMobile(
            ancho: ancho,
            errorMessage: error,
            detalleError: detalleError,
          );
        }
        return ErrorParaWeb(
          ancho: ancho,
          detalleError: detalleError,
          errorMessage: error,
        );
      });
    });
  }
}
class ErrorParaWeb extends StatefulWidget {
  final String title;
  final String subtitle;
  final String errorMessage;
  final String detalleError;
  final String buttonText;
  final double ancho;
  const ErrorParaWeb({
    super.key,
    this.title = 'Ocurrio un error',
    this.subtitle = 'Error al generar Certificado en (ATM)',
    required this.errorMessage,
    required this.detalleError,
    this.buttonText = 'Entendido',
    required this.ancho,
  });
  @override
  State<ErrorParaWeb> createState() => _ErrorParaWebState();
}
class _ErrorParaWebState extends State<ErrorParaWeb> {
  bool _isExpanded = false;
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constrains) {
      return AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.red.withValues(alpha: .2),
              ),
              padding: EdgeInsets.all(10),
              child: const Icon(
                Icons.error_outline,
                color: Colors.red,
                size: 40.0,
              ),
            ),
            SizedBox(width: 20),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextWidget.headLineSmall(
                  texto: widget.title,
                  colorTextoDark: Colors.red,
                  colorTextoLight: Colors.red,
                  tipoFuente: FontWeight.bold,
                ),
                TextWidget.titleMedium(
                  texto: widget.subtitle,
                  colorTextoDark: Colors.black.withValues(alpha: .6),
                  colorTextoLight: Colors.white.withValues(alpha: .1),
                ),
              ],
            ),
          ],
        ),
        content: InkWellWidget(
          onTap: () {
            setState(() {
              _isExpanded = !_isExpanded;
            });
          },
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                    margin: EdgeInsets.only(top: 20),
                    width: widget.ancho,
                    child: TextWidget.titleMedium(
                      texto: widget.errorMessage,
                      maxlineas: 8,
                      tipoFuente: FontWeight.bold,
                      textAling: TextAlign.center,
                    )),
                SizedBox(height: 10),
                Row(
                  children: [
                    CustomTextWidget(
                      'Ver Detalles:',
                    ),
                    Spacer(),
                    Icon(
                      _isExpanded ? Icons.expand_less : Icons.expand_more,
                      color: Colors.red,
                    ),
                  ],
                ),
                if (_isExpanded) ...{
                  Divider(),
                  SizedBox(
                    width: widget.ancho,
                    child: CustomTextWidget(
                      widget.detalleError,
                      maxLines: 15,
                      bold: true,
                    ),
                  )
                },
              ],
            ),
          ),
        ),
        actionsAlignment: MainAxisAlignment.end,
        actions: <Widget>[
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4.0),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: Text(widget.buttonText),
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
        ],
      );
    });
  }
}
class ErrorParaMobile extends StatefulWidget {
  final String title;
  final String subtitle;
  final String errorMessage;
  final String detalleError;
  final String buttonText;
  final double ancho;
  const ErrorParaMobile({
    super.key,
    this.title = 'Ocurrio un error',
    this.subtitle = 'Error al generar Certificado en (ATM)',
    required this.errorMessage,
    required this.detalleError,
    this.buttonText = 'Entendido',
    required this.ancho,
  });
  @override
  State<ErrorParaMobile> createState() => _ErrorParaMobileState();
}
class _ErrorParaMobileState extends State<ErrorParaMobile> {
  bool _isExpanded = false;
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      title: FittedBox(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.red.withValues(alpha: .2),
              ),
              padding: EdgeInsets.all(10),
              child: const Icon(
                Icons.error_outline,
                color: Colors.red,
                size: 40.0,
              ),
            ),
            SizedBox(width: 20),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextWidget.headLineSmall(
                  texto: widget.title,
                  colorTextoDark: Colors.red,
                  colorTextoLight: Colors.red,
                  tipoFuente: FontWeight.bold,
                ),
                TextWidget.titleMedium(
                  texto: widget.subtitle,
                  colorTextoDark: Colors.black.withValues(alpha: .6),
                  colorTextoLight: Colors.white.withValues(alpha: .1),
                ),
              ],
            ),
          ],
        ),
      ),
      content: SingleChildScrollView(
        child: InkWellWidget(
          onTap: () {
            setState(() {
              _isExpanded = !_isExpanded;
            });
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Divider(),
              Container(
                  margin: EdgeInsets.symmetric(vertical: 15),
                  width: widget.ancho,
                  child: TextWidget.textLarge(
                    texto: widget.errorMessage,
                    maxlineas: 12,
                    tipoFuente: FontWeight.bold,
                  )),
              Row(
                children: [
                  CustomTextWidget(
                    'Ver Detalles:',
                  ),
                  Spacer(),
                  Icon(
                    _isExpanded ? Icons.expand_less : Icons.expand_more,
                    color: Colors.red,
                  ),
                ],
              ),
              if (_isExpanded) ...{
                Divider(),
                SizedBox(
                  width: widget.ancho,
                  child: CustomTextWidget(
                    widget.detalleError,
                    maxLines: 15,
                    bold: true,
                  ),
                )
              },
              Divider(),
            ],
          ),
        ),
      ),
      actionsAlignment: MainAxisAlignment.end,
      actions: <Widget>[
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4.0),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
          child: Container(
              alignment: Alignment.center,
              width: widget.ancho,
              child: Text(widget.buttonText)),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
      ],
    );
  }
}
