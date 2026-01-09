import 'dart:async';
import 'package:flutter/material.dart';
import 'package:view_ui_flutter/widgets/widgets.dart';
import 'package:yerba_mate_app/global/theme.dart';
class LoadingTextoAnimado extends StatefulWidget {
  const LoadingTextoAnimado({
    super.key,
    required this.mensaje_1,
    required this.mensaje_2,
    this.backgroundColor,
  });
  final String mensaje_1;
  final String mensaje_2;
  final Color? backgroundColor;
  @override
  State<LoadingTextoAnimado> createState() => _LoadingTextoAnimadoState();
}
class _LoadingTextoAnimadoState extends State<LoadingTextoAnimado>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacityAnimation;
  late List<String> mensajes;
  int _indexMensaje = 0;
  Timer? _timer;
  @override
  void initState() {
    super.initState();
    mensajes = [widget.mensaje_1, widget.mensaje_2];
    _controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: 1),
    );
    _opacityAnimation =
        Tween<double>(begin: 0.0, end: 1.0).animate(_controller);
    _iniciarCicloMensajes();
  }
  void _iniciarCicloMensajes() {
    _controller.forward();
    _timer = Timer.periodic(Duration(seconds: 4), (timer) {
      setState(() {
        _indexMensaje = (_indexMensaje + 1) % mensajes.length;
        _controller.reset();
        _controller.forward();
      });
    });
  }
  @override
  void dispose() {
    _controller.dispose();
    _timer?.cancel();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: widget.backgroundColor,
      body: Center(
        child: FadeTransition(
          opacity: _opacityAnimation,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(
                color: ThemeCDM.colorVerdeOscuroCeTYM,
              ),
              SizedBox(height: 15),
              TextWidget.textLarge(
                texto: mensajes[_indexMensaje],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
