import 'package:flutter/material.dart';
import 'package:view_ui_flutter/widgets/widgets.dart';
import 'package:yerba_mate_app/view/vistas/liquidacion/liquidacion/widget/boton_anular_liquidacion.dart';
class SeleccionarItemsLista extends StatelessWidget {
  final bool isSeleccionItem;
  final Function(bool)? onSeleccionar;
  final List<String> idsSeleccionados;
  final Function() onAnularLiquidacion;
  const SeleccionarItemsLista({
    super.key,
    required this.isSeleccionItem,
    this.onSeleccionar,
    required this.idsSeleccionados,
    required this.onAnularLiquidacion,
  });
  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Wrap(
      spacing: 7,
      runSpacing: 8,
      children: [
        _buildSeleccionChip(context, colorScheme),
        if (idsSeleccionados.isNotEmpty)
          _buildAnularLiquidacion(context, colorScheme),
      ],
    );
  }
  Widget _buildSeleccionChip(BuildContext context, ColorScheme colorScheme) {
    return Material(
      color: Colors.transparent,
      child: InkWellWidget(
        onTap: () => _onSeleccionaItem(),
        bordeRadius: 8,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: isSeleccionItem
                ? colorScheme.secondaryContainer
                : colorScheme.surface,
            border: Border.all(
              color: isSeleccionItem ? colorScheme.secondary : Colors.black12,
              width: isSeleccionItem ? 2 : 1,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Icon(
                  isSeleccionItem
                      ? Icons.check_box
                      : Icons.check_box_outline_blank,
                  key: ValueKey(isSeleccionItem),
                  color: isSeleccionItem
                      ? colorScheme.onSecondaryContainer
                      : colorScheme.onSurfaceVariant,
                  size: 20,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                isSeleccionItem ? 'Ocultar selección' : 'Seleccionar',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: isSeleccionItem
                          ? colorScheme.onSecondaryContainer
                          : colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  void _onSeleccionaItem() {
    final nuevoEstado = !isSeleccionItem;
    onSeleccionar?.call(nuevoEstado);
    if (!nuevoEstado && idsSeleccionados.isNotEmpty) {
      idsSeleccionados.clear();
    }
  }
  Widget _buildAnularLiquidacion(
      BuildContext context, ColorScheme colorScheme) {
    return BotonAnularLiquidacion(
      onAnularLiquidacion: onAnularLiquidacion,
      cantidadSeleccionada: idsSeleccionados.length,
      colorScheme: colorScheme,
    );
  }
}
