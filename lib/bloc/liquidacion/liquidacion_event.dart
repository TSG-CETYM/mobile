part of 'liquidacion_bloc.dart';
sealed class LiquidacionEvent extends Equatable {
  const LiquidacionEvent();
  @override
  List<Object> get props => [];
}
class OnInitLiquidacion extends LiquidacionEvent {
  const OnInitLiquidacion(this.usuarioAuth);
  final Map<String, dynamic> usuarioAuth;
  @override
  List<Object> get props => [usuarioAuth];
}
class OnObtenerTransaccionesVentaSinLiquidar extends LiquidacionEvent {
  final CriterioPeticion criterio;
  final AvanPage avanPage;
  final Map<String, dynamic> params;
  final String fechaDesde;
  final String fechaHasta;
  const OnObtenerTransaccionesVentaSinLiquidar({
    required this.criterio,
    required this.avanPage,
    required this.params,
    this.fechaDesde = '',
    this.fechaHasta = '',
  });
  @override
  List<Object> get props => [
        criterio,
        avanPage,
        params,
        fechaDesde,
        fechaHasta,
      ];
}
class OnGenerarLiquidacion extends LiquidacionEvent {
  final String fechaDesde;
  final String fechaHasta;
  const OnGenerarLiquidacion({
    required this.fechaDesde,
    required this.fechaHasta,
  });
  @override
  List<Object> get props => [
        fechaDesde,
        fechaHasta,
      ];
}
class OnSeleccionarVendedor extends LiquidacionEvent {
  final String idVendedor;
  const OnSeleccionarVendedor({
    required this.idVendedor,
  });
  @override
  List<Object> get props => [
        idVendedor,
      ];
}
class OnLimpiaCacheTransaccionVenta extends LiquidacionEvent {
  const OnLimpiaCacheTransaccionVenta();
  @override
  List<Object> get props => [];
}
class OnRevertirLiquidacion extends LiquidacionEvent {
  final List<String> idsLiquidaciones;
  const OnRevertirLiquidacion({
    required this.idsLiquidaciones,
  });
  @override
  List<Object> get props => [idsLiquidaciones];
}
class OnExportarLiquidacionesCSV extends LiquidacionEvent {
  final Map<String, dynamic>? filtros;
  const OnExportarLiquidacionesCSV({
    this.filtros,
  });
  @override
  List<Object> get props => [
        filtros ?? {},
      ];
}
