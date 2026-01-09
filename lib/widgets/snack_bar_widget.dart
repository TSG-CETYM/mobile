import 'package:flutter/material.dart';
import 'package:view_ui_flutter/widgets/widgets.dart';
class NotificacionWidgetSnack {
  static void show(BuildContext context,
      {required String mensaje, required String titulo}) {
    final snackBar = SnackBar(
      width: 550,
      backgroundColor: Colors.transparent,
      elevation: 0,
      behavior: SnackBarBehavior.floating,
      content: Container(
        padding: EdgeInsets.all(16),
        decoration: _decoracionContenedorSnackBar(),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(child: _descripcionSnackBar(mensaje)),
            _iconoClose(context),
          ],
        ),
      ),
      duration: Duration(seconds: 5),
    );
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }
  static TextWidget _descripcionSnackBar(String mensaje) {
    return TextWidget.textLarge(
      maxlineas: 2,
      texto: mensaje,
      colorTextoDark: Colors.red.shade300,
      colorTextoLight: Colors.red.shade300,
    );
  }
  static InkWellWidget _iconoClose(BuildContext context) {
    return InkWellWidget(
      onTap: () {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.red.shade400,
          borderRadius: BorderRadius.circular(12),
        ),
        padding: EdgeInsets.all(6),
        child: Icon(Icons.close, color: Colors.white, size: 18),
      ),
    );
  }
  static BoxDecoration _decoracionContenedorSnackBar() {
    return BoxDecoration(
      color: Colors.red.shade50,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: Colors.red.shade300),
    );
  }
}
