import 'package:flutter/material.dart';
import 'package:view_ui_flutter/widgets/inwell_widget.dart';
class BotonAnularLiquidacion extends StatelessWidget {
  const BotonAnularLiquidacion({
    super.key,
    required this.onAnularLiquidacion,
    required this.cantidadSeleccionada,
    required this.colorScheme,
  });
  final dynamic Function() onAnularLiquidacion;
  final int cantidadSeleccionada;
  final ColorScheme colorScheme;
  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWellWidget(
        onTap: onAnularLiquidacion,
        bordeRadius: 8,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: colorScheme.errorContainer,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.undo_rounded,
                color: colorScheme.onErrorContainer,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Anular liquidación ($cantidadSeleccionada)',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: colorScheme.onErrorContainer,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
