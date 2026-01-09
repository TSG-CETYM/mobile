import 'package:flutter/material.dart';
class AnimatedCsvButton extends StatefulWidget {
  final VoidCallback? onPressed;
  final bool isEnabled;
  final String? tituloBoton;
  final IconData? iconBoton;
  const AnimatedCsvButton({
    super.key,
    this.onPressed,
    this.isEnabled = true,
    this.tituloBoton,
    this.iconBoton,
  });
  @override
  State<AnimatedCsvButton> createState() => _AnimatedCsvButtonState();
}
class _AnimatedCsvButtonState extends State<AnimatedCsvButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _widthAnimation;
  late Animation<double> _opacityAnimation;
  bool _isHovered = false;
  static const double _collapsedWidth = 48.0;
  static const double _expandedWidth = 160.0;
  static const double _height = 48.0;
  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _widthAnimation = Tween<double>(
      begin: _collapsedWidth,
      end: _expandedWidth,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    _opacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.5, 1.0, curve: Curves.easeIn),
    ));
  }
  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }
  void _handleHover(bool hovering) {
    if (!widget.isEnabled) return;
    setState(() {
      _isHovered = hovering;
    });
    if (hovering) {
      _animationController.forward();
    } else {
      _animationController.reverse();
    }
  }
  @override
  Widget build(BuildContext context) {
    final Color buttonColor = widget.isEnabled
        ? const Color(0xFF7B1E35)
        : Colors.grey[400]!;
    final Color iconColor = widget.isEnabled ? Colors.white : Colors.grey[600]!;
    return MouseRegion(
      onEnter: (_) => _handleHover(true),
      onExit: (_) => _handleHover(false),
      cursor: widget.isEnabled
          ? SystemMouseCursors.click
          : SystemMouseCursors.forbidden,
      child: AnimatedBuilder(
        animation: _animationController,
        builder: (context, child) {
          return Tooltip(
            message:
                widget.isEnabled ? '' : widget.tituloBoton ?? 'Generar CSV',
            child: Container(
              width: _widthAnimation.value,
              height: _height,
              decoration: BoxDecoration(
                color: buttonColor,
                borderRadius: BorderRadius.circular(_height / 2),
                boxShadow: _isHovered && widget.isEnabled
                    ? [
                        BoxShadow(
                          color: buttonColor.withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : [],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: widget.isEnabled ? widget.onPressed : null,
                  borderRadius: BorderRadius.circular(_height / 2),
                  splashColor: widget.isEnabled
                      ? Colors.white.withValues(alpha: 0.3)
                      : Colors.transparent,
                  highlightColor: widget.isEnabled
                      ? Colors.white.withValues(alpha: 0.1)
                      : Colors.transparent,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12.0),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          widget.iconBoton ?? Icons.download,
                          color: iconColor,
                          size: 20,
                        ),
                        if (_widthAnimation.value > _collapsedWidth + 20)
                          Expanded(
                            child: FadeTransition(
                              opacity: _opacityAnimation,
                              child: Container(
                                margin: const EdgeInsets.only(left: 8),
                                child: Text(
                                  widget.tituloBoton ?? 'Generar CSV',
                                  style: TextStyle(
                                    color: iconColor,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
