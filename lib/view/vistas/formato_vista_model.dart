import 'package:flutter/material.dart';
class FormatoVistaModel extends StatelessWidget {
  final List<Widget> children;
  final Widget? footer;
  final FloatingActionButton? floatingActionButton;
  const FormatoVistaModel(
      {super.key,
      required this.children,
      this.footer,
      this.floatingActionButton});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: floatingActionButton,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      body: LayoutBuilder(builder: (context, constraints) {
        return Container(
          height: constraints.maxHeight,
          width: constraints.maxWidth,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(
            children: [
              Flexible(
                child: Column(
                  children: [
                    ...children,
                  ],
                ),
              ),
              footer ?? Container()
            ],
          ),
        );
      }),
    );
  }
}
