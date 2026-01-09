import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:view_ui_flutter/widgets/textfield/textfield_widget.dart';
import 'package:yerba_mate_app/utils/utils_ui.dart';
class BuildPlaceholderMobile extends StatelessWidget {
  const BuildPlaceholderMobile({super.key, required this.body});
  final Widget body;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(context),
      body: SafeArea(child: body),
    );
  }
  AppBar _buildAppBar(BuildContext context) => AppBar(
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: Icon(UtilsUi.isIOS() ? Icons.arrow_back_ios : Icons.arrow_back),
        ),
      );
}
class BuildPlaceholderWeb extends StatelessWidget {
  const BuildPlaceholderWeb({
    super.key,
    required this.children,
  });
  final List<Widget> children;
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: children,
    );
  }
}
class EmailInputField extends StatelessWidget {
  const EmailInputField({super.key, required this.controller});
  final TextEditingController controller;
  @override
  Widget build(BuildContext context) {
    return TextfieldWidget.email(
      labelTitulo: 'Correo electrónico',
      hintText: 'ejemplo@dominio.com',
      controller: controller,
    );
  }
}
class IconButtonBack extends StatelessWidget {
  const IconButtonBack({super.key});
  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(Icons.arrow_back),
      onPressed: () => context.pop(),
    );
  }
}
