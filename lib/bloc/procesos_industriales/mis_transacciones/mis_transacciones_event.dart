part of 'mis_transacciones_bloc.dart';
sealed class MisTransaccionesEvent extends Equatable {
  const MisTransaccionesEvent();
  @override
  List<Object> get props => [];
}
class OnInitMisTransacciones extends MisTransaccionesEvent {
  const OnInitMisTransacciones(this.usuarioAuth);
  final Map<String, dynamic> usuarioAuth;
  @override
  List<Object> get props => [usuarioAuth];
}
class OnObtenerMisTransacciones extends MisTransaccionesEvent {
  final CriterioPeticion criterio;
  final AvanPage avanPage;
  final Map<String, dynamic> params;
  const OnObtenerMisTransacciones({
    required this.criterio,
    required this.avanPage,
    required this.params,
  });
  @override
  List<Object> get props => [criterio, avanPage, params];
}
class OnEliminarTransaccion extends MisTransaccionesEvent {
  final String id;
  const OnEliminarTransaccion({required this.id});
  @override
  List<Object> get props => [id];
}
class OnObtenerMisLiquidaciones extends MisTransaccionesEvent {
  final CriterioPeticion criterio;
  final AvanPage avanPage;
  final Map<String, dynamic> params;
  final String? fechaDesde;
  final String? fechaHasta;
  const OnObtenerMisLiquidaciones({
    required this.criterio,
    required this.avanPage,
    required this.params,
    this.fechaDesde,
    this.fechaHasta,
  });
  @override
  List<Object> get props => [
    criterio,
    avanPage,
    params,
    fechaDesde ?? '',
    fechaHasta ?? '',
  ];
}
class OnFiltrarTransacciones extends MisTransaccionesEvent {
  final PasoActual pasoActual;
  final String clave;
  final String valor;
  final Temporalidad? temporalidadSeleccionada;
  const OnFiltrarTransacciones({
    required this.pasoActual,
    required this.clave,
    required this.valor,
    this.temporalidadSeleccionada,
  });
  @override
  List<Object> get props => [
    pasoActual,
    clave,
    valor,
    temporalidadSeleccionada ?? Temporalidad.anual,
  ];
}
class OnFiltrarPorFecha extends MisTransaccionesEvent {
  final String fdesde;
  final String fhasta;
  const OnFiltrarPorFecha({required this.fdesde, required this.fhasta});
  @override
  List<Object> get props => [fdesde, fhasta];
}
class OnCambiaPagina extends MisTransaccionesEvent {
  final int pagina;
  const OnCambiaPagina({required this.pagina});
  @override
  List<Object> get props => [pagina];
}
