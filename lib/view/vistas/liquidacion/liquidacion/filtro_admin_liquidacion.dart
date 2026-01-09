import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/dynamic_crud/dynamic_crud_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/environment_form.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/dynamic_list_widget.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/field_search_widget/field_search_widget.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:flutter_models_provider/model/campo_esquema_model.dart';
import 'package:flutter_utils_providers/flutter_utils_providers.dart';
import 'package:intl/intl.dart';
import 'package:view_ui_flutter/bloc/notificaciones/notificaciones_bloc.dart';
import 'package:view_ui_flutter/models/item_model.dart';
import 'package:view_ui_flutter/models/notificacion.dart';
import 'package:yerba_mate_app/bloc/liquidacion/liquidacion_bloc.dart';
import 'package:yerba_mate_app/global/environment.dart';
import 'package:yerba_mate_app/utils/utils_ui.dart';
import 'package:yerba_mate_app/widgets/button_animated.dart';
import 'package:yerba_mate_app/widgets/filtros_widget.dart';
import 'package:yerba_mate_app/widgets/listas_elementos/new_filtro_fecha_widget.dart';

class _Constants {
  static const String fieldVendedor = 'data.idVendedor';
  static const String fieldFecha = 'data.fecha';
  static const String errorVendedorTitle = 'Error al seleccionar vendedor';
  static const String errorVendedorDesc = 'No se pudo seleccionar el vendedor';
}

class FiltroAdminLiquidacion extends StatefulWidget {
  final Function(Map<String, dynamic>)? onCambioFiltros;
  final bool isMostrarFiltros;
  final Function(bool) onFiltrar;
  final AnimationController anim;
  const FiltroAdminLiquidacion({
    super.key,
    required this.onCambioFiltros,
    required this.isMostrarFiltros,
    required this.onFiltrar,
    required this.anim,
  });
  @override
  State<FiltroAdminLiquidacion> createState() => _FiltroAdminLiquidacionState();
}

class _FiltroAdminLiquidacionState extends State<FiltroAdminLiquidacion> {
  void _toggleFiltros() {
    final nuevoValor = !widget.isMostrarFiltros;
    widget.onFiltrar.call(nuevoValor);
    nuevoValor ? widget.anim.forward() : widget.anim.reverse();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [_botonMostrarFiltros(), _panelFiltros()],
    );
  }

  Padding _botonMostrarFiltros() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: FilterButton(
        label: 'Filtros',
        icon: Icons.filter_list,
        onTap: () => _toggleFiltros(),
      ),
    );
  }

  SizeTransition _panelFiltros() {
    return SizeTransition(
      sizeFactor: CurvedAnimation(parent: widget.anim, curve: Curves.easeInOut),
      axisAlignment: -1,
      child: _PanelFiltros(onCambioFiltros: widget.onCambioFiltros),
    );
  }
}

class _PanelFiltros extends StatefulWidget {
  final Function(Map<String, dynamic>)? onCambioFiltros;
  const _PanelFiltros({required this.onCambioFiltros});
  @override
  State<_PanelFiltros> createState() => _PanelFiltrosState();
}

class _PanelFiltrosState extends State<_PanelFiltros> {
  late TextEditingController fechaDesde;
  late TextEditingController fechaHasta;
  late CampoEsquema campoEsquema;
  late BoxDecoration _cachedDecoration;
  @override
  void initState() {
    super.initState();
    _initialization();
  }

  @override
  void dispose() {
    fechaDesde.dispose();
    fechaHasta.dispose();
    campoEsquema.controller?.dispose();
    super.dispose();
  }

  void _initialization() {
    fechaDesde = TextEditingController();
    fechaHasta = TextEditingController();
    campoEsquema = CampoEsquema(
      key: TipoId.idServer.name,
      currentKeyController: 'usuario',
      valor: '',
      campoColeccion: Environment.coleccionUsuario,
      controller: TextEditingController(),
      dynamicListValue: {
        EnvironmentForm.camposClave: ['denominacion'],
        'redexCampo': '~denominacion~',
      },
      paramsConsultaColeccion: jsonEncode({
        "estado": {"\$ne": "B"},
        "data.tipoUsuario": {"\$ne": "R"},
        "data.cuit": {
          "\$not": {"\$regex": "flutteruser", r'$options': 'i'},
        },
      }),
    );
    _cachedDecoration = BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0x1A000000), width: 1),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.04),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.02),
          blurRadius: 4,
          offset: const Offset(0, 1),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
      builder: (context, stateUi) {
        return BlocConsumer<DynamicCrudBloc, DynamicCrudState>(
          listenWhen: (previous, current) => !current.isWorking,
          listener: (context, state) {
            if (state.error.isEmpty) {
              if (state.accion ==
                  DynamicCrudBloc.blocOnSincrornizarDataDynamicCrud) {
                fechaDesde.clear();
                fechaHasta.clear();
                if (campoEsquema.controller != null) {
                  campoEsquema.controller!.clear();
                }
              }
            }
          },
          builder: (context, state) {
            return Container(
              width: double.infinity,
              decoration: _cachedDecoration,
              margin: stateUi.screenType == ScreenType.compact
                  ? const EdgeInsets.symmetric(horizontal: 8, vertical: 12)
                  : const EdgeInsets.all(16),
              padding: EdgeInsets.symmetric(
                horizontal: stateUi.screenType == ScreenType.compact ? 16 : 24,
                vertical: stateUi.screenType == ScreenType.compact ? 16 : 20,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  stateUi.screenType == ScreenType.compact
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildDateRangeSection(true, state),
                            const SizedBox(height: 16),
                            _buildProductorSection(
                              params: state.paginado.params,
                              state: state,
                            ),
                          ],
                        )
                      : Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 20,
                          children: [
                            Expanded(
                              flex: 3,
                              child: _buildDateRangeSection(false, state),
                            ),
                            Expanded(
                              flex: 2,
                              child: _buildProductorSection(
                                params: state.paginado.params,
                                state: state,
                              ),
                            ),
                          ],
                        ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget botonDescargarCSV(DynamicCrudState state) {
    return AnimatedCsvButton(
      isEnabled:
          (fechaDesde.text.isNotEmpty &&
          fechaHasta.text.isNotEmpty &&
          state.lstData.isNotEmpty),
      onPressed: () {
        final filtros = UtilsUi.construirFiltrosFecha(
          desde: FlutterUtilsProvider.convertToSaveDateTime(fechaDesde.text),
          hasta: FlutterUtilsProvider.convertToSaveDateTime(fechaHasta.text),
        );
        filtros[Environment.liquidacionIdVendedor] =
            campoEsquema.controller?.text ?? '';
        context.read<LiquidacionBloc>().add(
          OnExportarLiquidacionesCSV(filtros: filtros),
        );
      },
    );
  }

  Widget _buildDateRangeSection(
    bool mostrarColumnWidget,
    DynamicCrudState stateDynamic,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAFA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE8E8E8), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.date_range,
                size: 18,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  'Rango de fechas',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _filtrosRangeWidget(mostrarColumnWidget, stateDynamic),
        ],
      ),
    );
  }

  Widget _buildProductorSection({
    required Map<String, dynamic> params,
    required DynamicCrudState state,
  }) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFFAFAFA),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE8E8E8), width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.person_search,
                    size: 18,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'Productor',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildDropDepartamento(params: params),
            ],
          ),
        ),
        SizedBox(height: 10),
        botonDescargarCSV(state),
      ],
    );
  }

  Builder _filtrosRangeWidget(
    bool mostrarColumnWidget,
    DynamicCrudState stateDynamic,
  ) {
    return Builder(
      builder: (context) {
        final DateFormat dateFormat = DateFormat('dd/MM/yyyy');
        DateTime? initialStart;
        DateTime? initialEnd;
        if (fechaDesde.text.isNotEmpty) {
          try {
            initialStart = dateFormat.parse(fechaDesde.text);
          } catch (e) {
            // Ignore parsing error
          }
        }
        if (fechaHasta.text.isNotEmpty) {
          try {
            initialEnd = dateFormat.parse(fechaHasta.text);
          } catch (e) {
            // Ignore parsing error
          }
        }
        return AbsorbPointer(
          absorbing: false,
          child: Opacity(
            opacity: 1.0,
            child: NewDateRangeFilter(
              isWorking: stateDynamic.isWorking,
              config: DateRangeFilterConfig(
                labelDesde: 'Desde',
                labelHasta: 'Hasta',
                initialStartDate: initialStart,
                initialEndDate: initialEnd,
                firstDate: DateTime(2000),
                lastDate: DateTime(2100),
                restrictWeekends: false,
                showQuickRanges: true,
                mostrarWidgetColumn: mostrarColumnWidget,
                primaryColor: Theme.of(context).colorScheme.primary,
              ),
              onDateRangeChanged: (DateRangeModel? range) {
                if (range != null) {
                  final fDesde = dateFormat.format(range.startDate);
                  final fHasta = dateFormat.format(range.endDate);
                  setState(() {
                    fechaDesde.text = fDesde;
                    fechaHasta.text = fHasta;
                  });
                  final stateCrud = context.read<DynamicCrudBloc>().state;
                  _applyFilters(
                    stateCrud.paginado.params,
                    'Error al aplicar filtro',
                    'No se pudo aplicar el filtro de fechas',
                  );
                }
              },
              onClear: () {
                setState(() {
                  fechaDesde.clear();
                  fechaHasta.clear();
                });
                context.read<DynamicCrudBloc>().add(
                  OnSincrornizarDataDynamicCrud(
                    consultaPersonalizada: {},
                    operador: OperadorLogicoMongo.and,
                  ),
                );
                widget.onCambioFiltros?.call({});
              },
            ),
          ),
        );
      },
    );
  }

  FieldSearchWidget _buildDropDepartamento({
    required Map<String, dynamic> params,
  }) {
    return FieldSearchWidget(
      dataCampo: const <String, dynamic>{EnvForm.label: 'Productor'},
      keyData: EnvironmentApiRest.idServer,
      campo: campoEsquema,
      onChanged: (value) {
        campoEsquema.controller?.text = value?.idItem ?? '';
        _seleccionaVendedorProductor(item: value, paramsDefinidos: params);
      },
    );
  }

  void _seleccionaVendedorProductor({
    ItemModel? item,
    required Map<String, dynamic> paramsDefinidos,
  }) {
    _applyFilters(
      paramsDefinidos,
      _Constants.errorVendedorTitle,
      _Constants.errorVendedorDesc,
    );
  }

  void _applyFilters(
    Map<String, dynamic> paramsDefinidos,
    String errorTitle,
    String errorDesc,
  ) {
    try {
      if (fechaDesde.text.isNotEmpty && fechaHasta.text.isNotEmpty) {
        final dateFormat = DateFormat('dd/MM/yyyy');
        try {
          final desde = dateFormat.parse(fechaDesde.text);
          final hasta = dateFormat.parse(fechaHasta.text);
          if (desde.isAfter(hasta)) {
            _showError(
              'Error en rango de fechas',
              'La fecha desde no puede ser mayor que la fecha hasta',
            );
            return;
          }
        } catch (e) {
          _showError(
            'Error en formato de fecha',
            'Las fechas ingresadas no tienen un formato válido',
          );
          return;
        }
      }
      final query = _buildQuery();
      widget.onCambioFiltros?.call(query);
      context.read<DynamicCrudBloc>().add(
        OnObtenerDataDynamicCrud(
          consultaPersonalizada: query,
          params: paramsDefinidos,
          operador: OperadorLogicoMongo.and,
        ),
      );
    } catch (e) {
      _showError(errorTitle, errorDesc);
    }
  }

  Map<String, dynamic> _buildQuery() {
    final vendedorId = campoEsquema.controller?.text ?? '';
    final baseQuery = vendedorId.isNotEmpty
        ? {_Constants.fieldVendedor: vendedorId}
        : <String, dynamic>{};
    final consulta = Environment.consultaFecha(
      claveCampo: _Constants.fieldFecha,
      fDesde: fechaDesde.text,
      fHasta: fechaHasta.text,
      paramsConsulta: {'consulta': jsonEncode(baseQuery)},
    );
    return jsonDecode(consulta['consulta']);
  }

  void _showError(String title, String description) {
    context.read<NotificacionesBloc>().add(
      OnNuevaNotificacionEvent(
        nuevaNotificacion: Notificacion(
          titulo: title,
          descripcion: description,
        ),
      ),
    );
  }
}
