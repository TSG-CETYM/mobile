import 'package:flutter/material.dart';
import 'package:flutter_utils_providers/flutter_utils_providers.dart';
import 'package:yerba_mate_app/global/environment.dart';
import 'package:yerba_mate_app/global/theme.dart' show ThemeCDM;
import 'package:yerba_mate_app/utils/utils_ui.dart';
class TrazabilidadWidget {
  static Future<void> mostrar(
    BuildContext context,
    Map<String, List<Map<String, dynamic>>> mapaData, {
    bool isMobile = false,
  }) async {
    if (isMobile) {
      await showGeneralDialog(
        context: context,
        barrierDismissible: true,
        barrierLabel: MaterialLocalizations.of(
          context,
        ).modalBarrierDismissLabel,
        barrierColor: Colors.black54,
        transitionDuration: const Duration(milliseconds: 300),
        pageBuilder: (_, _, _) => SafeArea(
          child: Scaffold(
            backgroundColor: Colors.white,
            body: TraceabilityStepperPage(data: mapaData),
          ),
        ),
      );
    } else {
      await showDialog(
        context: context,
        builder: (_) => Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: TraceabilityStepperPage(data: mapaData),
        ),
      );
    }
  }
}
class TraceabilityStepperPage extends StatefulWidget {
  const TraceabilityStepperPage({super.key, required this.data});
  final Map<String, List<Map<String, dynamic>>> data;
  @override
  State<TraceabilityStepperPage> createState() =>
      _TraceabilityStepperPageState();
}
class _TraceabilityStepperPageState extends State<TraceabilityStepperPage> {
  late final List<String> _levels;
  int _currentStep = 0;
  @override
  void initState() {
    super.initState();
    _levels = widget.data.keys.toList()
      ..sort((a, b) => int.parse(a).compareTo(int.parse(b)));
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        leading: IconButton(
          icon: const Icon(Icons.close),
          tooltip: 'Cerrar',
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: const Text('Trazabilidad'),
      ),
      body: Stepper(
        type: StepperType.vertical,
        currentStep: _currentStep,
        onStepTapped: (i) => setState(() => _currentStep = i),
        controlsBuilder: (_, _) => const SizedBox.shrink(),
        steps: [
          for (var i = 0; i < _levels.length; i++) _buildStep(i, context),
        ],
      ),
    );
  }
  Step _buildStep(int index, BuildContext context) {
    final levelKey = _levels[index];
    final items = widget.data[levelKey]!;
    final processCode = items.first['data']['estadoProcesamiento'] as String;
    final color = _levelColor(index);
    final isActive = _currentStep == index;
    final isComplete = index < _currentStep;
    return Step(
      title: Row(
        children: [
          _StepIcon(code: processCode, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _processDescription(processCode),
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(color: color),
            ),
          ),
        ],
      ),
      content: _LevelContent(items: items, levelIndex: index),
      isActive: isActive,
      state: isComplete
          ? StepState.complete
          : isActive
          ? StepState.editing
          : StepState.indexed,
    );
  }
  String _processDescription(String code) =>
      ProcesosIndustriales.fromString(code).descripcion;
}
class _StepIcon extends StatelessWidget {
  const _StepIcon({required this.code, required this.color});
  final String code;
  final Color color;
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: color.withAlpha(60),
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Icon(_iconDataFor(code), size: 14, color: color),
    );
  }
  IconData _iconDataFor(String raw) {
    final procesoIndustrial = ProcesosIndustriales.fromString(raw);
    return procesoIndustrial.icono;
  }
}
Color _levelColor(int level) {
  return ThemeCDM.colorVerdeOscuroCeTYM;
}
class _LevelContent extends StatelessWidget {
  const _LevelContent({required this.items, required this.levelIndex});
  final List<Map<String, dynamic>> items;
  final int levelIndex;
  @override
  Widget build(BuildContext context) {
    final color = _levelColor(levelIndex);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final item in items) ...[
          _TraceItem(data: item['data'], badgeColor: color),
          const Divider(),
        ],
      ],
    );
  }
}
class _TraceItem extends StatelessWidget {
  const _TraceItem({required this.data, required this.badgeColor});
  final Map<String, dynamic> data;
  final Color badgeColor;
  @override
  Widget build(BuildContext context) {
    final estado = data['estadoProcesamiento']?.toString() ?? '-';
    final cantidad =
        double.tryParse(data['cantidad']?.toString() ?? '0') ?? 0.0;
    final details = <MapEntry<String, String>>[];
    void addDetail(String k, String? v) => details.add(MapEntry(k, v ?? '-'));
    final fecha = FlutterUtilsProvider.convertFromISODate(
      data['fechaHora']?.toString() ?? '-',
    );
    addDetail('Fecha', fecha);
    if (data.containsKey('envasado')) {
      final e = data['envasado'];
      addDetail('Depósito', e?['idDeposito']?['descripcion']);
    }
    if (data.containsKey('molienda')) {
      final e = data['molienda'];
      addDetail('Depósito', e?['idDeposito']?['descripcion']);
    }
    if (data.containsKey('estacionamientoInicio')) {
      final e = data['estacionamientoInicio'];
      addDetail('Planta', e?['idPlantaEstacionado']?['descripcion']);
      addDetail('Depósito', e?['idDeposito']?['descripcion']);
      addDetail('Humedad ', e?['humedadInicial'].toString());
    }
    if (data.containsKey('estacionamientoFin')) {
      final e = data['estacionamientoFin'];
      addDetail('Tipo estacionado', e?['idTipoEstacionado']?['descripcion']);
      addDetail('Depósito', e?['idDeposito']?['descripcion']);
      addDetail(
        'Meses de Estacionamiento',
        e?['periodoEstacionamiento'].toString(),
      );
      addDetail('Humedad ', e?['humedadAdquirida'].toString());
    }
    if (data.containsKey('sapecadoSecadoCanchado')) {
      final e = data['sapecadoSecadoCanchado'];
      addDetail('Secadero', e?['idSecadero']?['descripcion']);
      addDetail('Humedad ', e?['humedadAlcanzada'].toString());
    }
    if (data.containsKey('pesaje')) {
      final e = data['pesaje'];
      addDetail('Secadero', e?['idSecadero']?['descripcion']);
    }
    if (data.containsKey('cosecha')) {
      final c = data['cosecha'];
      final o = c?['idLoteOrigen'] ?? {};
      addDetail(
        'Origen',
        '${o['descripcion'] ?? '-'} • Sec. ${o['seccion'] ?? '-'} • Lote ${o['lote'] ?? '-'}',
      );
    }
    if (data['idPropietario'] != null) {
      addDetail('Propietario', data['idPropietario']?['denominacion']);
    }
    final keyStyle = Theme.of(
      context,
    ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold);
    final valStyle = Theme.of(context).textTheme.bodyMedium;
    final cantidadUnidad = UtilsUi.obtenerCantidadyUnidad(cantidad);
    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      leading: _EstadoBadge(estado: estado, color: badgeColor),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final e in details)
            RichText(
              text: TextSpan(
                style: valStyle,
                children: [
                  TextSpan(text: '${e.key}: ', style: keyStyle),
                  TextSpan(text: e.value),
                ],
              ),
            ),
        ],
      ),
      trailing: Text(
        '${cantidadUnidad.$1} ${cantidadUnidad.$2}',
        style: Theme.of(
          context,
        ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.bold),
      ),
    );
  }
}
class _EstadoBadge extends StatelessWidget {
  const _EstadoBadge({required this.estado, required this.color});
  final String estado;
  final Color color;
  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: 18,
    backgroundColor: color.withAlpha(38),
    child: Text(
      estado,
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
        color: color,
        fontWeight: FontWeight.bold,
      ),
    ),
  );
}
