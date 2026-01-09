import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/custom_text_widget.dart';
import 'package:yerba_mate_app/global/theme.dart';
class ScrollDrivenFab extends StatefulWidget {
  final ScrollController scrollController;
  final VoidCallback onPressed;
  final IconData icon;
  final String label;
  final double transitionStartOffset;
  final double transitionEndOffset;
  const ScrollDrivenFab({
    super.key,
    required this.scrollController,
    required this.onPressed,
    required this.icon,
    required this.label,
    this.transitionStartOffset =
        50.0,
    this.transitionEndOffset = 150.0,
  });
  @override
  State<ScrollDrivenFab> createState() => _ScrollDrivenFabState();
}
class _ScrollDrivenFabState extends State<ScrollDrivenFab> {
  double _progress = 0.0;
  static const double _minExtent =
      56.0;
  static const double _maxExtent =
      130.0;
  @override
  void initState() {
    super.initState();
    widget.scrollController.addListener(_updateFabOnScroll);
    _updateFabOnScroll();
  }
  @override
  void dispose() {
    widget.scrollController.removeListener(_updateFabOnScroll);
    super.dispose();
  }
  void _updateFabOnScroll() {
    if (!widget.scrollController.hasClients) return;
    final offset = widget.scrollController.offset;
    final range = widget.transitionEndOffset - widget.transitionStartOffset;
    double currentProgress = ((widget.transitionEndOffset - offset) / range);
    currentProgress = currentProgress.clamp(0.0, 1.0);
    if (_progress != currentProgress) {
      setState(() {
        _progress = currentProgress;
      });
    }
  }
  @override
  Widget build(BuildContext context) {
    final double currentWidth = lerpDouble(_minExtent, _maxExtent, _progress)!;
    final double currentBorderRadius = lerpDouble(
        20,
        20.0,
        _progress)!;
    final double labelOpacity = _progress.clamp(0.0, 1.0);
    return Material(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(currentBorderRadius),
      ),
      clipBehavior: Clip.antiAlias,
      elevation: 6.0,
      color: ThemeCDM.colorVerdeOscuroCeTYM,
      child: InkWell(
        onTap: widget.onPressed,
        child: Container(
          width: currentWidth,
          height: _minExtent,
          alignment: Alignment.center,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                widget.icon,
                color: Colors.white,
                size: 30,
              ),
              if (currentWidth > _minExtent + 16)
                Flexible(
                  child: Padding(
                    padding:
                        const EdgeInsets.only(left: 8.0),
                    child: Opacity(
                        opacity: labelOpacity,
                        child: CustomTextWidget(
                          'Agregar',
                          baseFontSize: 16,
                          minFontSize: 15,
                          maxFontSize: 16,
                          color: Colors.white,
                        )),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
