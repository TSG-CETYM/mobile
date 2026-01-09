import 'dart:convert';
import 'package:auth_api_rest_mobile/bloc/auth/auth_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/stream_data/stream_data_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/environment_form.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/custom_button.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/field_search_widget/field_search_widget.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:flutter_models_provider/model/campo_esquema_model.dart';
import 'package:go_router/go_router.dart';
import 'package:view_ui_flutter/widgets/text/text_widget.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/envasado/envasado_bloc.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/estacionamiento_ymc_fin_bloc/estacionamiento_ymc_fin_bloc.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/estacionamiento_ymc_inicio_bloc/estacionamiento_ymc_inicio_bloc.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/molienda/molienda_bloc.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/sapeco_secado_canchado_bloc/sapeco_secado_canchado_bloc.dart';
import 'package:yerba_mate_app/global/environment.dart';
enum ProcesoIndustrial {
  sapecoSecadoCanchado('Sapeco, Secado y Canchado'),
  estacionamientoInicio('Estacionamiento Inicio'),
  estacionamientoFin('Estacionamiento Fin'),
  molienda('Molienda'),
  envasado('Envasado');
  final String nombre;
  const ProcesoIndustrial(this.nombre);
}
class FiltroFieldConfig {
  final String key;
  final String label;
  final String campoColeccion;
  final Map<String, dynamic> dynamicListValue;
  final Map<String, dynamic> paramsConsulta;
  final String? dependeDe;
  final String? templateVariable;
  final bool esRequerido;
  final int orden;
  final String? valorInicial;
  const FiltroFieldConfig({
    required this.key,
    required this.label,
    required this.campoColeccion,
    this.dynamicListValue = const {
      'camposClave': ['descripcion'],
    },
    this.paramsConsulta = const {},
    this.dependeDe,
    this.templateVariable,
    this.esRequerido = false,
    this.orden = 0,
    this.valorInicial,
  });
  FiltroFieldConfig copyWith({
    String? key,
    String? label,
    String? campoColeccion,
    Map<String, dynamic>? dynamicListValue,
    Map<String, dynamic>? paramsConsulta,
    String? dependeDe,
    String? templateVariable,
    bool? esRequerido,
    int? orden,
    String? valorInicial,
  }) {
    return FiltroFieldConfig(
      key: key ?? this.key,
      label: label ?? this.label,
      campoColeccion: campoColeccion ?? this.campoColeccion,
      dynamicListValue: dynamicListValue ?? this.dynamicListValue,
      paramsConsulta: paramsConsulta ?? this.paramsConsulta,
      dependeDe: dependeDe ?? this.dependeDe,
      templateVariable: templateVariable ?? this.templateVariable,
      esRequerido: esRequerido ?? this.esRequerido,
      orden: orden ?? this.orden,
      valorInicial: valorInicial ?? this.valorInicial,
    );
  }
}
class ProcesoFiltrosConfig {
  final ProcesoIndustrial proceso;
  final List<FiltroFieldConfig> campos;
  const ProcesoFiltrosConfig({required this.proceso, required this.campos});
  List<FiltroFieldConfig> get camposOrdenados =>
      List.from(campos)..sort((a, b) => a.orden.compareTo(b.orden));
}
class FiltrosConfigRepository {
  static ProcesoFiltrosConfig obtenerConfiguracion(ProcesoIndustrial proceso) {
    switch (proceso) {
      case ProcesoIndustrial.sapecoSecadoCanchado:
        return _configSapecoSecadoCanchado();
      case ProcesoIndustrial.estacionamientoInicio:
        return _configEstacionamientoInicio();
      case ProcesoIndustrial.estacionamientoFin:
        return _configEstacionamientoFin();
      case ProcesoIndustrial.molienda:
        return _configMolienda();
      case ProcesoIndustrial.envasado:
        return _configEnvasado();
    }
  }
  static ProcesoFiltrosConfig _configSapecoSecadoCanchado() {
    return ProcesoFiltrosConfig(
      proceso: ProcesoIndustrial.sapecoSecadoCanchado,
      campos: [
        FiltroFieldConfig(
          key: Environment.transaccionKeyPesajeIdSecadero,
          label: 'Secadero',
          campoColeccion: Environment.coleccionPlantaProcesamiento,
          orden: 1,
          dynamicListValue: {
            'camposClave': ['descripcion'],
          },
        ),
        FiltroFieldConfig(
          key: Environment.transaccionKeyPesajeIdDeposito,
          label: 'Depósito',
          campoColeccion: Environment.coleccionDeposito,
          orden: 2,
          dependeDe: Environment.transaccionKeyPesajeIdSecadero,
          templateVariable: '~${Environment.transaccionKeyPesajeIdSecadero}~',
          dynamicListValue: {
            'camposClave': ['descripcion'],
          },
        ),
      ],
    );
  }
  static ProcesoFiltrosConfig _configEstacionamientoInicio() {
    return ProcesoFiltrosConfig(
      proceso: ProcesoIndustrial.estacionamientoInicio,
      campos: [
        FiltroFieldConfig(
          key: Environment.transaccionKeySapecoIdSecadero,
          label: 'Secadero',
          campoColeccion: Environment.coleccionPlantaProcesamiento,
          orden: 1,
          dynamicListValue: {
            'camposClave': ['descripcion'],
          },
        ),
        FiltroFieldConfig(
          key: Environment.transaccionKeySapecoIdDeposito,
          label: 'Depósito',
          campoColeccion: Environment.coleccionDeposito,
          orden: 2,
          dependeDe: Environment.transaccionKeySapecoIdSecadero,
          templateVariable: '~${Environment.transaccionKeySapecoIdSecadero}~',
          dynamicListValue: {
            'camposClave': ['descripcion'],
          },
        ),
      ],
    );
  }
  static ProcesoFiltrosConfig _configEstacionamientoFin() {
    return ProcesoFiltrosConfig(
      proceso: ProcesoIndustrial.estacionamientoFin,
      campos: [
        FiltroFieldConfig(
          key: Environment
              .transaccionKeyEstacionamientoInicioIdPlantaEstacionado,
          label: 'Planta de estacionamiento',
          campoColeccion: Environment.coleccionPlantaProcesamiento,
          orden: 1,
          dynamicListValue: {
            'camposClave': ['descripcion'],
          },
        ),
        FiltroFieldConfig(
          key: Environment.transaccionKeyEstacionamientoInicioIdDeposito,
          label: 'Depósito de estacionamiento',
          campoColeccion: Environment.coleccionDeposito,
          orden: 2,
          dependeDe: Environment
              .transaccionKeyEstacionamientoInicioIdPlantaEstacionado,
          templateVariable:
              '~${Environment.transaccionKeyEstacionamientoInicioIdPlantaEstacionado}~',
          dynamicListValue: {
            'camposClave': ['descripcion'],
          },
        ),
      ],
    );
  }
  static ProcesoFiltrosConfig _configMolienda() {
    return ProcesoFiltrosConfig(
      proceso: ProcesoIndustrial.molienda,
      campos: [
        FiltroFieldConfig(
          key: Environment.transaccionKeyEstacionamientoFinIdPlantaEstacionado,
          label: 'Planta de estacionamiento',
          campoColeccion: Environment.coleccionPlantaProcesamiento,
          orden: 1,
          dynamicListValue: {
            'camposClave': ['descripcion'],
          },
        ),
        FiltroFieldConfig(
          key: Environment.transaccionKeyEstacionamientoFinIdDeposito,
          label: 'Depósito de estacionamiento',
          campoColeccion: Environment.coleccionDeposito,
          orden: 2,
          dependeDe:
              Environment.transaccionKeyEstacionamientoFinIdPlantaEstacionado,
          templateVariable:
              '~${Environment.transaccionKeyEstacionamientoFinIdPlantaEstacionado}~',
          dynamicListValue: {
            'camposClave': ['descripcion'],
          },
        ),
      ],
    );
  }
  static ProcesoFiltrosConfig _configEnvasado() {
    return ProcesoFiltrosConfig(
      proceso: ProcesoIndustrial.envasado,
      campos: [
        FiltroFieldConfig(
          key: Environment.transaccionKeyMoliendaIdPlantaMolienda,
          label: 'Planta de molienda',
          campoColeccion: Environment.coleccionPlantaProcesamiento,
          orden: 1,
          dynamicListValue: {
            'camposClave': ['descripcion'],
          },
        ),
        FiltroFieldConfig(
          key: Environment.transaccionKeyMoliendaIdDeposito,
          label: 'Depósito de la molienda',
          campoColeccion: Environment.coleccionDeposito,
          orden: 2,
          dependeDe: Environment.transaccionKeyMoliendaIdPlantaMolienda,
          templateVariable:
              '~${Environment.transaccionKeyMoliendaIdPlantaMolienda}~',
          dynamicListValue: {
            'camposClave': ['descripcion'],
          },
        ),
      ],
    );
  }
}
class FiltrosReutilizableWidget extends StatefulWidget {
  final ProcesoIndustrial proceso;
  final bool mostrarBotonLimpiar;
  final Widget? widgetAdicional;
  final String plantaProcesoAnterior;
  final String depositoProcesoAnterior;
  const FiltrosReutilizableWidget({
    super.key,
    required this.proceso,
    this.mostrarBotonLimpiar = true,
    this.widgetAdicional,
    required this.plantaProcesoAnterior,
    required this.depositoProcesoAnterior,
  });
  @override
  State<FiltrosReutilizableWidget> createState() =>
      _FiltrosReutilizableWidgetState();
}
class _FiltrosReutilizableWidgetState extends State<FiltrosReutilizableWidget> {
  late ProcesoFiltrosConfig _config;
  final Map<String, CampoEsquema> _campos = {};
  final Map<String, dynamic> _valoresCampos = {};
  @override
  void initState() {
    super.initState();
    _config = FiltrosConfigRepository.obtenerConfiguracion(widget.proceso);
    _inicializarCampos();
    _cargarFiltrosIniciales();
  }
  void _inicializarCampos() {
    final idAuth = context.read<AuthBloc>().state.idColeccionAuth;
    for (final configCampo in _config.camposOrdenados) {
      Map<String, dynamic> paramsConsulta = Map.from(
        configCampo.paramsConsulta,
      );
      if (configCampo.key == widget.plantaProcesoAnterior) {
        paramsConsulta['data.idUsuario'] = idAuth;
      } else if (configCampo.key == widget.depositoProcesoAnterior) {
        paramsConsulta['estado'] = EstadoRegistro.activo.valor;
        if (configCampo.templateVariable != null) {
          paramsConsulta['data.idPlantaProcesamiento'] =
              configCampo.templateVariable;
        }
      } else if (configCampo.key == Environment.transaccionKeyIdAdministrador) {
        paramsConsulta.addAll({
          'estado': {'\$ne': 'B'},
          'data.tipoUsuario': {'\$ne': 'R'},
          'data.cuit': {
            '\$not': {'\$regex': 'flutteruser', r'$options': 'i'},
          },
        });
      }
      _campos[configCampo.key] = CampoEsquema(
        currentKeyController: configCampo.key,
        key: configCampo.key,
        controller: TextEditingController(),
        campoColeccion: configCampo.campoColeccion,
        dynamicListValue: configCampo.dynamicListValue,
        paramsConsultaColeccion: jsonEncode(paramsConsulta),
      );
    }
  }
  void _cargarFiltrosIniciales() => _cargarDesdeEstado();
  void _cargarDesdeEstado() {
    final dynamic state = _obtenerEstadoProceso();
    if (state == null) return;
    final Map<String, dynamic> paramsFiltro = state.paginado?.params ?? {};
    for (final configCampo in _config.camposOrdenados) {
      final valor = paramsFiltro[configCampo.key] ?? '';
      if (valor.isNotEmpty) {
        _valoresCampos[configCampo.key] = valor;
        _campos[configCampo.key]?.controller?.text = valor;
        context.read<StreamDataBloc>().add(
          OnEmitStreamData(currentKeyController: configCampo.key, value: valor),
        );
      }
    }
  }
  Object? _obtenerEstadoProceso() {
    return switch (widget.proceso) {
      ProcesoIndustrial.sapecoSecadoCanchado =>
        context.read<SapecoSecadoCanchadoBloc>().state,
      ProcesoIndustrial.estacionamientoInicio =>
        context.read<EstacionamientoYmcInicioBloc>().state,
      ProcesoIndustrial.estacionamientoFin =>
        context.read<EstacionamientoYmcFinBloc>().state,
      ProcesoIndustrial.molienda => context.read<MoliendaBloc>().state,
      ProcesoIndustrial.envasado => context.read<EnvasadoBloc>().state,
    };
  }
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StreamDataBloc, StreamDataState>(
      builder: (context, streamState) {
        return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
          builder: (context, uiState) {
            return _construirContenido(streamState, uiState);
          },
        );
      },
    );
  }
  Widget _construirContenido(
    StreamDataState streamState,
    InfoUiAppState uiState,
  ) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _construirEncabezado(),
          const SizedBox(height: 15),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  ..._construirCamposFiltro(streamState),
                  if (widget.widgetAdicional != null) ...[
                    const SizedBox(height: 16),
                    widget.widgetAdicional!,
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          _construirBotones(streamState),
        ],
      ),
    );
  }
  Widget _construirEncabezado() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextWidget.titleLarge(texto: 'Filtros'),
              const SizedBox(height: 4),
              TextWidget.textMedium(
                texto: _config.proceso.nombre,
                colorTextoDark: Theme.of(context).colorScheme.primary,
                colorTextoLight: Theme.of(context).colorScheme.primary,
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: () => context.pop(),
          icon: Icon(
            Icons.close,
            color: Theme.of(context).colorScheme.onSurface,
          ),
          tooltip: 'Cerrar filtros',
        ),
      ],
    );
  }
  List<Widget> _construirCamposFiltro(StreamDataState streamState) {
    final campos = <Widget>[];
    for (final configCampo in _config.camposOrdenados) {
      final campo = _campos[configCampo.key];
      if (campo == null) continue;
      campos.add(_construirCampoSearch(configCampo, campo, streamState));
      campos.add(const SizedBox(height: 16));
    }
    return campos;
  }
  Widget _construirCampoSearch(
    FiltroFieldConfig configCampo,
    CampoEsquema campo,
    StreamDataState streamState,
  ) {
    return FieldSearchWidget(
      campo: campo,
      keyData: EnvironmentApiRest.idServer,
      filtroBusqueda: {'estado': EstadoRegistro.activo.valor},
      dataCampo: <String, dynamic>{EnvForm.label: configCampo.label},
      dataStream: streamState.streamValue,
      onChanged: (item) {
        final valor = item?.idItem ?? '';
        _valoresCampos[configCampo.key] = valor;
        context.read<StreamDataBloc>().add(
          OnEmitStreamData(currentKeyController: configCampo.key, value: valor),
        );
        _limpiarCamposDependientes(configCampo.key);
      },
    );
  }
  void _limpiarCamposDependientes(String keyCampoPadre) {
    for (final configCampo in _config.camposOrdenados) {
      if (configCampo.dependeDe == keyCampoPadre) {
        _valoresCampos.remove(configCampo.key);
        _campos[configCampo.key]?.controller?.clear();
        context.read<StreamDataBloc>().add(
          OnEmitStreamData(currentKeyController: configCampo.key, value: ''),
        );
        _limpiarCamposDependientes(configCampo.key);
      }
    }
  }
  Widget _construirBotones(StreamDataState streamState) {
    return Row(
      children: [
        if (widget.mostrarBotonLimpiar) ...[
          Expanded(
            child: OutlinedButton.icon(
              onPressed: _limpiarFiltros,
              icon: const Icon(Icons.clear_all),
              label: const Text('Limpiar'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                side: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          flex: 2,
          child: CustomButton(
            isWorking: _estaWorking(),
            onPressed: () => _aplicarFiltros(streamState),
            textoBoton: 'Buscar lotes',
          ),
        ),
      ],
    );
  }
  bool _estaWorking() {
    final state = _obtenerEstadoProceso();
    if (state is SapecoSecadoCanchadoState) {
      return state.isWorking;
    } else if (state is EstacionamientoYmcInicioState) {
      return state.isWorking;
    } else if (state is EstacionamientoYmcFinState) {
      return state.isWorking;
    } else if (state is MoliendaState) {
      return state.isWorking;
    } else if (state is EnvasadoState) {
      return state.isWorking;
    }
    return false;
  }
  void _limpiarFiltros() {
    setState(() {
      _valoresCampos.clear();
      for (final campo in _campos.values) {
        campo.controller?.clear();
      }
    });
    for (final key in _campos.keys) {
      context.read<StreamDataBloc>().add(
        OnEmitStreamData(currentKeyController: key, value: ''),
      );
    }
    _dispararEventoBloc({});
    if (!_estaWorking()) context.pop();
  }
  void _aplicarFiltros(StreamDataState streamState) {
    final Map<String, dynamic> params = {};
    streamState.streamValue.forEach((key, value) {
      if (key != 'lastEmmit' && value != null && '$value'.isNotEmpty) {
        params[key] = value;
      }
    });
    _dispararEventoBloc(params);
    if (!_estaWorking()) context.pop();
  }
  void _dispararEventoBloc(Map<String, dynamic> params) {
    switch (widget.proceso) {
      case ProcesoIndustrial.sapecoSecadoCanchado:
        context.read<SapecoSecadoCanchadoBloc>().add(
          OnEstableceSecaderoSapecoSecadoCanchado(
            idSecadero:
                params[Environment.transaccionKeyPesajeIdSecadero] ?? '',
            idDeposito:
                params[Environment.transaccionKeyPesajeIdDeposito] ?? '',
          ),
        );
      case ProcesoIndustrial.estacionamientoInicio:
        context.read<EstacionamientoYmcInicioBloc>().add(
          OnObtenerEstacionamientoYmcInicio(
            avanPage: AvanPage.initial,
            criterio: CriterioPeticion.like,
            params: params,
          ),
        );
      case ProcesoIndustrial.estacionamientoFin:
        context.read<EstacionamientoYmcFinBloc>().add(
          OnObtenerEstacionamientoYmcFin(
            avanPage: AvanPage.initial,
            criterio: CriterioPeticion.like,
            params: params,
          ),
        );
      case ProcesoIndustrial.molienda:
        context.read<MoliendaBloc>().add(
          OnObtenerMolienda(
            avanPage: AvanPage.initial,
            criterio: CriterioPeticion.like,
            params: params,
          ),
        );
      case ProcesoIndustrial.envasado:
        context.read<EnvasadoBloc>().add(
          OnObtenerEnvasado(
            avanPage: AvanPage.initial,
            criterio: CriterioPeticion.like,
            params: params,
          ),
        );
    }
  }
  @override
  void dispose() {
    for (final campo in _campos.values) {
      campo.controller?.dispose();
    }
    super.dispose();
  }
}
class FilterButton extends StatelessWidget {
  final VoidCallback onTap;
  final bool hasActiveFilters;
  final Color activeColor;
  final Color inactiveColor;
  final String label;
  final IconData icon;
  final double iconSize;
  final EdgeInsets padding;
  final BorderRadius borderRadius;
  const FilterButton({
    super.key,
    required this.onTap,
    this.hasActiveFilters = false,
    this.activeColor = const Color(0xFF1C7332),
    this.inactiveColor = const Color(0xFF9CA3AF),
    this.label = 'Filtros',
    this.icon = Icons.filter_list,
    this.iconSize = 16,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    this.borderRadius = const BorderRadius.all(Radius.circular(8)),
  });
  @override
  Widget build(BuildContext context) {
    final displayColor = hasActiveFilters ? activeColor : inactiveColor;
    final backgroundColor = hasActiveFilters
        ? activeColor.withValues(alpha: 0.1)
        : const Color(0xFFF3F4F6);
    return Stack(
      clipBehavior:
          Clip.none,
      children: [
        Material(
          color: backgroundColor,
          borderRadius: borderRadius,
          child: InkWell(
            onTap: onTap,
            borderRadius: borderRadius,
            splashColor: displayColor.withValues(alpha: 0.2),
            highlightColor: Colors.transparent,
            child: Container(
              padding: padding,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: iconSize, color: displayColor),
                  const SizedBox(width: 8),
                  Text(
                    label,
                    style: TextStyle(
                      color: hasActiveFilters
                          ? displayColor
                          : const Color(0xFF374151),
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (hasActiveFilters)
          Positioned(
            top: -6,
            right: -6,
            child: Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: activeColor,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Center(
                child: Icon(Icons.check, color: Colors.white, size: 12),
              ),
            ),
          ),
      ],
    );
  }
}
