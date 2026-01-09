import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:flutter_utils_providers/flutter_utils_providers.dart';
import 'package:view_ui_flutter/widgets/widgets.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/pesaje_bascula/pesaje_bascula_bloc.dart';
import 'package:yerba_mate_app/global/theme.dart';
import 'package:yerba_mate_app/utils/utils_ui.dart';
import 'package:yerba_mate_app/widgets/button_animated.dart';
part 'filtros_view_func.dart';
class DateRangeFilter extends StatefulWidget {
  const DateRangeFilter({
    super.key,
  });
  @override
  State<DateRangeFilter> createState() => _DateRangeFilterState();
}
class _DateRangeFilterState extends State<DateRangeFilter> {
  late TextEditingController _fechaDesdeController;
  late TextEditingController _fechaHastaController;
  bool _isExpanded = false;
  @override
  void initState() {
    super.initState();
    _controllersInitialization();
  }
  void _clearFilters() =>
      context.read<PesajeBasculaBloc>().add(OnLimpiarFiltroRegistroHistorial());
  void _aplicarFiltros() {
    final filtros = UtilsUi.construirFiltrosFecha(
      desde: _fechaDesdeController.text.isNotEmpty
          ? FlutterUtilsProvider.convertToSaveDateTime(
              _fechaDesdeController.text)
          : null,
      hasta: _fechaHastaController.text.isNotEmpty
          ? FlutterUtilsProvider.convertToSaveDateTime(
              _fechaHastaController.text)
          : null,
    );
    context.read<PesajeBasculaBloc>().add(
          OnObtenerHistorialPesajeBascula(
            avanPage: AvanPage.initial,
            filtros: filtros,
          ),
        );
  }
  @override
  void dispose() {
    _controllersDisposes();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PesajeBasculaBloc, PesajeBasculaState>(
        listenWhen: (previous, current) =>
            previous.filtros != current.filtros ||
            previous.accion ==
                PesajeBasculaBloc.blocOnLimpiarFiltroRegistroHistorial,
        listener: (context, state) {
          if (state.error.isEmpty) {
            if (state.accion ==
                PesajeBasculaBloc.blocOnLimpiarFiltroRegistroHistorial) {
              setState(() {
                _fechaDesdeController.text = '';
                _fechaHastaController.text = '';
                _isExpanded = false;
              });
            }
          }
        },
        builder: (context, state) {
          return Container(
            margin: EdgeInsets.symmetric(horizontal: 15.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      InkWellWidget(
                        onTap: () {
                          setState(() {
                            _isExpanded = !_isExpanded;
                          });
                        },
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _buildTitle(),
                            SizedBox(width: 10),
                            _buildStatusChip(),
                          ],
                        ),
                      ),
                      const Spacer(),
                      AnimatedCsvButton(
                          isEnabled: (_fechaDesdeController.text.isNotEmpty &&
                              _fechaHastaController.text.isNotEmpty &&
                              state.historialData.isNotEmpty),
                          onPressed: () {
                            final filtros = UtilsUi.construirFiltrosFecha(
                              desde: FlutterUtilsProvider.convertToSaveDateTime(
                                  _fechaDesdeController.text),
                              hasta: FlutterUtilsProvider.convertToSaveDateTime(
                                  _fechaHastaController.text),
                            );
                            context
                                .read<PesajeBasculaBloc>()
                                .add(OnExportarHistorialCSV(filtros: filtros));
                          }),
                    ],
                  ),
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  height: _isExpanded ? null : 0,
                  child: _isExpanded
                      ? Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Divider(height: 1),
                              const SizedBox(height: 16),
                              _fechasFilter(),
                            ],
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          );
        });
  }
  Padding _fechasFilter() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: _buildDateField(
                titulo: 'Fecha Desde',
                controller: _fechaDesdeController,
                onSubmitted: (value) {
                  setState(() {
                    _fechaDesdeController.text = value;
                  });
                }),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 16, right: 16, top: 15),
            child: Container(
              width: 20,
              height: 4,
              color: Colors.grey[300],
            ),
          ),
          Expanded(
            child: _buildDateField(
              titulo: 'Fecha Hasta',
              controller: _fechaHastaController,
              onSubmitted: (value) {
                setState(() {
                  _fechaHastaController.text = value;
                });
                _aplicarFiltros();
              },
            ),
          ),
        ],
      ),
    );
  }
}
