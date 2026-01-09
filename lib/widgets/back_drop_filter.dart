import 'dart:ui';
import 'package:flutter/material.dart';
class BoxDecorationBackDropFilter extends StatelessWidget {
  const BoxDecorationBackDropFilter({super.key});
  @override
  Widget build(BuildContext context) {
    return _boxDecorationBackDropFilter(context);
  }
  Positioned _boxDecorationBackDropFilter(BuildContext context) {
    return Positioned.fill(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => Navigator.of(context).maybePop(),
        child: AnimatedOpacity(
          opacity: 1,
          duration: const Duration(milliseconds: 180),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Colors.black12.withValues(alpha: 0.1),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
