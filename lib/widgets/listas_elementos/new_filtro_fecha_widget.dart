import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:yerba_mate_app/global/theme.dart';
class DateRangeModel {
  final DateTime startDate;
  final DateTime endDate;
  final int totalDays;
  final int businessDays;
  DateRangeModel({required this.startDate, required this.endDate})
    : totalDays = endDate.difference(startDate).inDays + 1,
      businessDays = _calculateBusinessDays(startDate, endDate);
  static int _calculateBusinessDays(DateTime start, DateTime end) {
    int days = 0;
    DateTime current = start;
    while (current.isBefore(end) || current.isAtSameMomentAs(end)) {
      if (current.weekday != DateTime.saturday &&
          current.weekday != DateTime.sunday) {
        days++;
      }
      current = current.add(const Duration(days: 1));
    }
    return days;
  }
  String get formattedRange {
    final format = DateFormat('dd/MM/yyyy');
    return '${format.format(startDate)} - ${format.format(endDate)}';
  }
}
class DateRangeFilterConfig {
  final String labelDesde;
  final String labelHasta;
  final DateTime? initialStartDate;
  final DateTime? initialEndDate;
  final DateTime firstDate;
  final DateTime lastDate;
  final bool restrictWeekends;
  final bool showQuickRanges;
  final Color? primaryColor;
  final bool mostrarWidgetColumn;
  DateRangeFilterConfig({
    this.labelDesde = 'Desde',
    this.labelHasta = 'Hasta',
    this.initialStartDate,
    this.initialEndDate,
    DateTime? firstDate,
    DateTime? lastDate,
    this.restrictWeekends = false,
    this.showQuickRanges = true,
    this.primaryColor,
    this.mostrarWidgetColumn = false,
  }) : firstDate = firstDate ?? DateTime(2020),
       lastDate = lastDate ?? DateTime(2030);
}
class NewDateRangeFilter extends StatefulWidget {
  final DateRangeFilterConfig config;
  final Function(DateRangeModel?)? onDateRangeChanged;
  final VoidCallback? onClear;
  final bool isWorking;
  const NewDateRangeFilter({
    super.key,
    required this.config,
    this.onDateRangeChanged,
    this.onClear,
    this.isWorking = false,
  });
  @override
  State<NewDateRangeFilter> createState() => _NewDateRangeFilterState();
}
class _NewDateRangeFilterState extends State<NewDateRangeFilter> {
  final TextEditingController _desdeController = TextEditingController();
  final TextEditingController _hastaController = TextEditingController();
  final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');
  DateTime? _selectedStartDate;
  DateTime? _selectedEndDate;
  DateRangeModel? _currentRange;
  String? _selectedQuickRange;
  @override
  void initState() {
    super.initState();
    _initializeDates();
  }
  void _initializeDates() {
    if (widget.config.initialStartDate != null) {
      _selectedStartDate = widget.config.initialStartDate;
      _desdeController.text = _dateFormat.format(_selectedStartDate!);
    }
    if (widget.config.initialEndDate != null) {
      _selectedEndDate = widget.config.initialEndDate;
      _hastaController.text = _dateFormat.format(_selectedEndDate!);
    }
    _updateDateRange();
  }
  @override
  void dispose() {
    _desdeController.dispose();
    _hastaController.dispose();
    super.dispose();
  }
  Future<void> _selectDateRange() async {
    DateTimeRange? initialRange;
    if (_selectedStartDate != null && _selectedEndDate != null) {
      initialRange = DateTimeRange(
        start: _selectedStartDate!,
        end: _selectedEndDate!,
      );
    }
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      initialDateRange: initialRange,
      firstDate: widget.config.firstDate,
      lastDate: widget.config.lastDate,
      currentDate: DateTime.now(),
      initialEntryMode: DatePickerEntryMode.calendar,
      helpText: 'Selecciona el período de estacionamiento',
      cancelText: 'CANCELAR',
      confirmText: 'CONFIRMAR',
      saveText: 'GUARDAR',
      errorFormatText: 'Formato de fecha inválido',
      errorInvalidText: 'Fecha fuera del rango permitido',
      errorInvalidRangeText: 'Rango de fechas inválido',
      fieldStartHintText: 'dd/mm/aaaa',
      fieldEndHintText: 'dd/mm/aaaa',
      fieldStartLabelText: widget.config.labelDesde,
      fieldEndLabelText: widget.config.labelHasta,
      locale: const Locale('es', 'ES'),
      builder: (context, child) {
        final theme = Theme.of(context);
        final primaryColor =
            widget.config.primaryColor ?? theme.colorScheme.primary;
        return Theme(
          data: theme.copyWith(
            colorScheme: theme.colorScheme.copyWith(
              primary: primaryColor,
              onPrimary: Colors.white,
              secondary: primaryColor.withValues(alpha: 0.1),
              onSecondary: primaryColor,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(foregroundColor: primaryColor),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedStartDate = picked.start;
        _selectedEndDate = picked.end;
        _desdeController.text = _dateFormat.format(picked.start);
        _hastaController.text = _dateFormat.format(picked.end);
        _updateDateRange();
      });
    }
  }
  void _updateDateRange() {
    if (_selectedStartDate != null && _selectedEndDate != null) {
      _currentRange = DateRangeModel(
        startDate: _selectedStartDate!,
        endDate: _selectedEndDate!,
      );
      widget.onDateRangeChanged?.call(_currentRange);
    } else {
      _currentRange = null;
      widget.onDateRangeChanged?.call(null);
    }
  }
  void _clearSelection() {
    setState(() {
      _selectedStartDate = null;
      _selectedEndDate = null;
      _desdeController.clear();
      _hastaController.clear();
      _currentRange = null;
      _selectedQuickRange = null;
    });
    widget.onDateRangeChanged?.call(null);
    widget.onClear?.call();
  }
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor =
        widget.config.primaryColor ?? theme.colorScheme.primary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.config.mostrarWidgetColumn) ...[
          Divider(),
          Text(
            'Selecciona el rango de fechas',
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 12),
          _DateField(
            controller: _desdeController,
            label: widget.config.labelDesde,
            onTap: _selectDateRange,
            primaryColor: primaryColor,
          ),
          SizedBox(height: 16),
          _DateField(
            controller: _hastaController,
            label: widget.config.labelHasta,
            onTap: _selectDateRange,
            primaryColor: primaryColor,
            showClear: _currentRange != null,
            onClear: _clearSelection,
          ),
        ] else ...[
          Row(
            children: [
              Expanded(
                child: _DateField(
                  controller: _desdeController,
                  label: widget.config.labelDesde,
                  onTap: _selectDateRange,
                  primaryColor: primaryColor,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _DateField(
                  controller: _hastaController,
                  label: widget.config.labelHasta,
                  onTap: _selectDateRange,
                  primaryColor: primaryColor,
                  showClear: _currentRange != null,
                  onClear: _clearSelection,
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 16),
        _QuickRangeSelector(
          onRangeSelected: (start, end, rangeKey) {
            setState(() {
              _selectedStartDate = start;
              _selectedEndDate = end;
              _desdeController.text = _dateFormat.format(start);
              _hastaController.text = _dateFormat.format(end);
              _selectedQuickRange = rangeKey;
              _updateDateRange();
            });
          },
          primaryColor: primaryColor,
          selectedRange: _selectedQuickRange,
          isWorking: widget.isWorking,
          workingRangeKey: _selectedQuickRange,
        ),
      ],
    );
  }
}
class _DateField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final VoidCallback onTap;
  final Color primaryColor;
  final bool showClear;
  final VoidCallback? onClear;
  const _DateField({
    required this.controller,
    required this.label,
    required this.onTap,
    required this.primaryColor,
    this.showClear = false,
    this.onClear,
  });
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        TextFormField(
          controller: controller,
          readOnly: true,
          onTap: onTap,
          style: theme.textTheme.bodyLarge,
          decoration: InputDecoration(
            hintText: 'dd/mm/aaaa',
            hintStyle: TextStyle(
              color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
            ),
            prefixIcon: Icon(
              Icons.calendar_today,
              size: 20,
              color: controller.text.isEmpty
                  ? theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5)
                  : primaryColor,
            ),
            suffixIcon: showClear
                ? IconButton(
                    icon: Icon(
                      Icons.clear,
                      size: 20,
                      color: theme.colorScheme.error,
                    ),
                    onPressed: onClear,
                    tooltip: 'Limpiar fechas',
                  )
                : null,
            filled: true,
            fillColor: theme.colorScheme.surfaceContainerHighest.withValues(
              alpha: 0.3,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: theme.colorScheme.outline.withValues(alpha: 0.2),
                width: 1,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: primaryColor, width: 2),
            ),
          ),
        ),
      ],
    );
  }
}
class _QuickRangeSelector extends StatefulWidget {
  final Function(DateTime, DateTime, String) onRangeSelected;
  final Color primaryColor;
  final String? selectedRange;
  final bool isWorking;
  final String? workingRangeKey;
  const _QuickRangeSelector({
    required this.onRangeSelected,
    required this.primaryColor,
    this.selectedRange,
    this.isWorking = false,
    this.workingRangeKey,
  });
  @override
  State<_QuickRangeSelector> createState() => _QuickRangeSelectorState();
}
class _QuickRangeSelectorState extends State<_QuickRangeSelector> {
  void _selectRange(String rangeKey, DateTime start, DateTime end) {
    widget.onRangeSelected(start, end, rangeKey);
  }
  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _QuickRangeChip(
          label: 'Hoy',
          onTap: () {
            final today = DateTime.now();
            _selectRange('Hoy', today, today);
          },
          isSelected: widget.selectedRange == 'Hoy',
          isWorking: widget.isWorking && widget.workingRangeKey == 'Hoy',
          primaryColor: widget.primaryColor,
        ),
        _QuickRangeChip(
          label: 'Esta semana',
          onTap: () {
            final now = DateTime.now();
            final monday = now.subtract(Duration(days: now.weekday - 1));
            final sunday = monday.add(const Duration(days: 6));
            _selectRange('Esta semana', monday, sunday);
          },
          isSelected: widget.selectedRange == 'Esta semana',
          isWorking:
              widget.isWorking && widget.workingRangeKey == 'Esta semana',
          primaryColor: widget.primaryColor,
        ),
        _QuickRangeChip(
          label: 'Últimos 30 días',
          onTap: () {
            final end = DateTime.now();
            final start = end.subtract(const Duration(days: 29));
            _selectRange('Últimos 30 días', start, end);
          },
          isSelected: widget.selectedRange == 'Últimos 30 días',
          isWorking:
              widget.isWorking && widget.workingRangeKey == 'Últimos 30 días',
          primaryColor: widget.primaryColor,
        ),
      ],
    );
  }
}
class _QuickRangeChip extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  final Color primaryColor;
  final bool isSelected;
  final bool isWorking;
  const _QuickRangeChip({
    required this.label,
    required this.onTap,
    required this.primaryColor,
    this.isSelected = false,
    this.isWorking = false,
  });
  @override
  State<_QuickRangeChip> createState() => _QuickRangeChipState();
}
class _QuickRangeChipState extends State<_QuickRangeChip> {
  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: widget.isSelected
              ? ThemeCDM.colorVerdeClaroCeTYM.withValues(alpha: 0.8)
              : Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: widget.isSelected
                ? widget.primaryColor
                : widget.primaryColor.withValues(alpha: 0.3),
            width: widget.isSelected ? 1.5 : 1,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.isWorking ? null : widget.onTap,
            borderRadius: BorderRadius.circular(16),
            splashColor: widget.primaryColor.withValues(alpha: 0.3),
            highlightColor: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.isWorking) ...[
                    SizedBox(
                      width: 12,
                      height: 12,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          widget.isSelected
                              ? Colors.white
                              : widget.primaryColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    widget.label,
                    style: TextStyle(
                      color: widget.isSelected
                          ? Colors.white
                          : widget.primaryColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      shadows: widget.isSelected
                          ? [
                              Shadow(
                                color: widget.primaryColor.withValues(
                                  alpha: 0.5,
                                ),
                                blurRadius: 8,
                              ),
                            ]
                          : [],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
