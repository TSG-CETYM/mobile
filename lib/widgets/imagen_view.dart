import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
class ImagenView extends StatelessWidget {
  final bool isWebView;
  final String imagePath;
  const ImagenView(
      {super.key, required this.isWebView, required this.imagePath});
  @override
  Widget build(BuildContext context) {
    return (isWebView)
        ? FittedBox(
            child: SvgPicture.asset(
            imagePath,
          ))
        : Flexible(
            child: FittedBox(
                child: Center(
              child: SvgPicture.asset(
                imagePath,
                fit: BoxFit.cover,
              ),
            )),
          );
  }
}
