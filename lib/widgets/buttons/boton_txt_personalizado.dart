import 'package:flutter/material.dart';
import 'package:view_ui_flutter/widgets/widgets.dart';
import 'package:yerba_mate_app/global/theme.dart';
import 'package:yerba_mate_app/widgets/custom_text_widget.dart';
class ButtonTxt extends StatefulWidget {
  const ButtonTxt({
    super.key,
    required this.descripcion,
    required this.onPressed,
    this.colorTexto,
    this.fontSize = 18,
    this.textBold,
  });
  final String descripcion;
  final Function() onPressed;
  final Color? colorTexto;
  final double fontSize;
  final bool? textBold;
  @override
  State<ButtonTxt> createState() => _ButtonTxtState();
}
class _ButtonTxtState extends State<ButtonTxt> {
  bool _isHovering = false;
  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      child: InkWellWidget(
        onTap: widget.onPressed,
        child: AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
          style: TextStyle(),
          child: CustomTextWidget(
            widget.descripcion,
            baseFontSize: widget.fontSize,
            minFontSize: widget.fontSize,
            maxFontSize: widget.fontSize,
            color: widget.colorTexto ??
                (_isHovering
                    ? ThemeCDM.colorVerdeOscuroCeTYM
                    : ThemeCDM.colorAzulCeTYM),
            bold: widget.textBold ?? false,
            ignorarEscalado: true,
          ),
        ),
      ),
    );
  }
}
