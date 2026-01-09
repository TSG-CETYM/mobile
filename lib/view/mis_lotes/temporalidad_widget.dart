import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:intl/intl.dart';
import 'package:view_ui_flutter/widgets/inwell_widget.dart';
import 'package:yerba_mate_app/global/environment.dart';

class TemporalDatePicker extends StatefulWidget {
  final Temporalidad temporalidad;
  final String fechaRaw;
  final DateTime? firstDateUtc;
  final DateTime? lastDateUtc;
  final ValueChanged<String> onFechaSeleccionada;
  final String? label;
  final Extremo extremo;
  const TemporalDatePicker({
    super.key,
    required this.temporalidad,
    required this.onFechaSeleccionada,
    required this.fechaRaw,
    this.firstDateUtc,
    this.lastDateUtc,
    this.label,
    this.extremo = Extremo.inicio,
  });
  @override
  State<TemporalDatePicker> createState() => TemporalDatePickerState();
}

class TemporalDatePickerState extends State<TemporalDatePicker> {
  late DateTime _selected;
  late TextEditingController _controller;
  bool isHover = false;
  @override
  void initState() {
    super.initState();
    _selected = _clamp(parse(widget.fechaRaw));
    _controller = TextEditingController(text: _display(_selected));
  }

  @override
  void didUpdateWidget(covariant TemporalDatePicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.fechaRaw != widget.fechaRaw ||
        oldWidget.firstDateUtc != widget.firstDateUtc ||
        oldWidget.lastDateUtc != widget.lastDateUtc) {
      _selected = _clamp(parse(widget.fechaRaw));
      _controller.text = _display(_selected);
    }
  }

  static DateTime parse(String raw) {
    if (raw.isEmpty) {
      return DateTime.now();
    }
    return DateFormat('dd/MM/yyyy').parseUtc(raw);
  }

  DateTime _clamp(DateTime dt) {
    final min = (widget.firstDateUtc ?? DateTime(2000)).toUtc();
    final max = (widget.lastDateUtc ?? DateTime(2100)).toUtc();
    if (dt.isBefore(min)) return min;
    if (dt.isAfter(max)) return max;
    return dt;
  }

  String _display(DateTime d) {
    if (widget.fechaRaw.isEmpty) {
      return '';
    }
    switch (widget.temporalidad) {
      case Temporalidad.anual:
        return DateFormat('yyyy').format(d);
      case Temporalidad.mensual:
        return DateFormat('MM/yyyy').format(d);
      case Temporalidad.semanal:
        return DateFormat('dd/MM/yyyy').format(d);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  static String displayString(DateTime dt, Temporalidad temporalidad) {
    switch (temporalidad) {
      case Temporalidad.anual:
        return DateFormat('yyyy').format(dt);
      case Temporalidad.mensual:
        return DateFormat('MM/yyyy').format(dt);
      case Temporalidad.semanal:
        return DateFormat('dd/MM/yyyy').format(dt);
    }
  }

  void _update(DateTime utc) {
    setState(() {
      _selected = utc;
      _controller.text = displayString(_selected, widget.temporalidad);
    });
    final local = DateTime.utc(utc.year, utc.month, utc.day);
    widget.onFechaSeleccionada(DateFormat('dd/MM/yyyy').format(local));
  }

  Future<void> _openPicker() async {
    if (defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS) {
      await _showCupertino();
    } else {
      await _showMaterial();
    }
  }

  void _notify(DateTime utc) {
    final String raw = DateFormat('dd/MM/yyyy').format(utc.toLocal());
    widget.onFechaSeleccionada(raw);
  }

  DateTime _seed(DateTime d, Temporalidad t) {
    switch (t) {
      case Temporalidad.anual:
        return DateTime.utc(d.year, 1, 1);
      case Temporalidad.mensual:
        return DateTime.utc(d.year, d.month, 1);
      case Temporalidad.semanal:
        return d;
    }
  }

  Future<void> _showMaterial() async {
    DateTime aux = _seed(_selected, widget.temporalidad);
    await showDialog<void>(
      context: context,
      builder: (ctx) => LayoutBuilder(
        builder: (context, constraints) {
          return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
            builder: (context, state) {
              double width = 350;
              if (state.screenType == ScreenType.compact) {
                width = constraints.maxWidth * 0.9;
              }
              return Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(
                    width: width,
                    child: Dialog(
                      backgroundColor: Theme.of(
                        ctx,
                      ).dialogTheme.backgroundColor,
                      insetPadding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 32,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Theme(
                          data: Theme.of(ctx).copyWith(
                            datePickerTheme: DatePickerThemeData(
                              dayStyle: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                              dayForegroundColor:
                                  WidgetStateProperty.resolveWith<Color?>((
                                    states,
                                  ) {
                                    if (states.contains(WidgetState.disabled)) {
                                      return null;
                                    }
                                    if (states.contains(WidgetState.selected)) {
                                      return Colors.white;
                                    }
                                    return Theme.of(ctx).primaryColor;
                                  }),
                            ),
                          ),
                          child: CalendarDatePicker(
                            initialDate: aux,
                            firstDate: widget.firstDateUtc ?? DateTime(2000),
                            lastDate: widget.lastDateUtc ?? DateTime(2100),
                            initialCalendarMode:
                                widget.temporalidad == Temporalidad.anual
                                ? DatePickerMode.year
                                : DatePickerMode.day,
                            onDateChanged: (picked) {
                              aux = picked.toUtc();
                              Navigator.of(ctx).pop();
                            },
                            selectableDayPredicate: (day) {
                              switch (widget.temporalidad) {
                                case Temporalidad.anual:
                                  return day.month == 1 && day.day == 1;
                                case Temporalidad.mensual:
                                  return day.day == 1;
                                case Temporalidad.semanal:
                                  return true;
                              }
                            },
                            onDisplayedMonthChanged: (_) {},
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
    if (aux != _selected) {
      setState(() {
        _selected = aux;
        _controller.text = _display(_selected);
      });
      _notify(aux);
    }
  }

  Future<void> _showCupertino() async {
    final selec = await showCupertinoModalPopup<bool>(
      context: context,
      builder: (ctx) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 1, sigmaY: 1),
        child: Container(
          height: 260,
          color: Theme.of(ctx).dialogTheme.backgroundColor,
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  CupertinoButton(
                    onPressed: () => Navigator.of(ctx).pop(false),
                    child: const Text('Cancelar'),
                  ),
                  CupertinoButton(
                    onPressed: () => Navigator.of(ctx).pop(true),
                    child: const Text('Aceptar'),
                  ),
                ],
              ),
              const Divider(height: 1),
              Expanded(
                child: CupertinoDatePicker(
                  mode: (widget.temporalidad == Temporalidad.anual)
                      ? CupertinoDatePickerMode.monthYear
                      : (widget.temporalidad == Temporalidad.mensual)
                      ? CupertinoDatePickerMode.monthYear
                      : CupertinoDatePickerMode.date,
                  initialDateTime: _selected,
                  minimumDate: widget.firstDateUtc ?? DateTime(2000),
                  maximumDate: widget.lastDateUtc ?? DateTime(2100),
                  use24hFormat: true,
                  onDateTimeChanged: (d) => _selected = d.toUtc(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (selec == true) {
      _update(_selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: MouseRegion(
        onEnter: (_) => setState(() => isHover = _controller.text.isNotEmpty),
        onExit: (_) => setState(() => isHover = false),
        cursor: SystemMouseCursors.click,
        child: TextField(
          controller: _controller,
          readOnly: true,
          scrollPadding: const EdgeInsets.only(bottom: 0),
          decoration: InputDecoration(
            contentPadding: EdgeInsets.all(0),
            labelText: widget.label,
            prefixIcon: const Icon(Icons.calendar_month_outlined),
            suffix: isHover
                ? InkWellWidget(
                    padding: EdgeInsets.only(right: 7, top: 3),
                    onTap: () {
                      _controller.clear();
                      widget.onFechaSeleccionada('');
                      setState(() {
                        _selected = _clamp(DateTime.now());
                        _controller.text = _display(_selected);
                      });
                    },
                    child: Icon(
                      Icons.cancel,
                      color: Theme.of(context).primaryColor,
                      size: 17,
                    ),
                  )
                : null,
          ),
          onTap: _openPicker,
        ),
      ),
    );
  }
}
