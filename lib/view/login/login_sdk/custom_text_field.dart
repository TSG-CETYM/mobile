import 'package:flutter/material.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:yerba_mate_app/global/theme.dart';
class CustomTextField extends StatefulWidget {
  final TextEditingController controller;
  final String hintText;
  final bool isPassword;
  final InfoUiAppState stateInfoUiApp;
  final void Function(String)? onSubmitted;
  final Widget? suffixIcon;
  final double borderRadius;
  final EdgeInsetsGeometry? contentPadding;
  const CustomTextField({
    super.key,
    required this.controller,
    required this.hintText,
    this.isPassword = false,
    required this.stateInfoUiApp,
    this.onSubmitted,
    this.suffixIcon,
    this.borderRadius = 15.0,
    this.contentPadding,
  });
  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}
class _CustomTextFieldState extends State<CustomTextField> {
  late bool _obscureText;
  @override
  void initState() {
    super.initState();
    _obscureText = widget.isPassword;
  }
  Widget? _buildSuffixIcon() {
    if (widget.isPassword) {
      return IconButton(
        icon: Icon(
          _obscureText ? Icons.visibility_off : Icons.visibility,
          color: Colors.black38,
        ),
        onPressed: () {
          setState(() {
            _obscureText = !_obscureText;
          });
        },
      );
    }
    return widget.suffixIcon;
  }
  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controller,
      obscureText: _obscureText,
      onSubmitted: widget.onSubmitted,
      keyboardType: widget.isPassword
          ? TextInputType.visiblePassword
          : TextInputType.emailAddress,
      style: TextStyle(
        color: Colors.black87,
      ),
      cursorColor: ThemeCDM.colorVerdeClaroCeTYM,
      decoration: InputDecoration(
        hoverColor: Colors.grey[200],
        hintText: widget.hintText,
        hintStyle: TextStyle(
          color: Colors.grey[500]!,
        ),
        filled: true,
        fillColor: Colors.grey[200]!.withValues(alpha: 0.6),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(widget.borderRadius),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(widget.borderRadius),
          borderSide: BorderSide(
            color: Colors.black12,
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(widget.borderRadius),
          borderSide: BorderSide(
            color: ThemeCDM.colorVerdeClaroCeTYM,
            width: 2,
          ),
        ),
        contentPadding: widget.contentPadding ??
            const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        suffixIcon: _buildSuffixIcon(),
      ),
    );
  }
}
