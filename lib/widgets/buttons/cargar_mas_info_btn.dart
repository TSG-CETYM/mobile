import 'package:flutter/material.dart';
class ButtonCargarMasInfo extends StatelessWidget {
  const ButtonCargarMasInfo({super.key, this.cargarMasDatos});
  final Function()? cargarMasDatos;
  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: TextButton(
        onPressed: () => cargarMasDatos?.call(),
        child: Text('Cargar más...', style: TextStyle(fontSize: 18)),
      ),
    );
  }
}
