import 'package:flutter/material.dart';
class BtnVerMasMenosWidget extends StatefulWidget {
  const BtnVerMasMenosWidget({
    super.key,
    required this.isExpanded,
    required this.onPressed,
  });
  final bool isExpanded;
  final VoidCallback onPressed;
  @override
  State<BtnVerMasMenosWidget> createState() => _BtnVerMasMenosWidgetState();
}
class _BtnVerMasMenosWidgetState extends State<BtnVerMasMenosWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _rotation;
  late final Animation<double> _bounce;
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _rotation = Tween<double>(
      begin: 0,
      end: 0.5,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    _bounce = Tween<double>(begin: 0, end: -6).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(.0, .6, curve: Curves.easeOut),
      ),
    );
    if (widget.isExpanded) _controller.value = 1;
  }
  @override
  void didUpdateWidget(covariant BtnVerMasMenosWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isExpanded != oldWidget.isExpanded) {
      widget.isExpanded ? _controller.forward() : _controller.reverse();
    }
  }
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
  Color _darken(Color color, [double amount = .1]) {
    final hsl = HSLColor.fromColor(color);
    final lightness = (hsl.lightness - amount).clamp(0.0, 1.0);
    return hsl.withLightness(lightness).toColor();
  }
  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        IgnorePointer(
          child: Container(
            height: 40,
            decoration: BoxDecoration(
              gradient: widget.isExpanded
                  ? null
                  : LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Theme.of(
                          context,
                        ).colorScheme.secondary.withValues(alpha: 0.0),
                        _darken(
                          Theme.of(context).colorScheme.secondary,
                          .05,
                        ).withValues(alpha: .13),
                      ],
                    ),
            ),
          ),
        ),
        Positioned(
          bottom: widget.isExpanded ? -10 : null,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: widget.onPressed,
            child: AnimatedBuilder(
              animation: _controller,
              builder: (_, _) {
                return Transform.translate(
                  offset: Offset(0, _bounce.value),
                  child: Transform.rotate(
                    angle: _rotation.value * 3.1416 * 2,
                    child: Padding(
                      padding: const EdgeInsets.all(6),
                      child: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 32,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
