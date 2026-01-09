part of 'estacionamiento_ymc_fin_bloc.dart';
sealed class EstacionamientoYmcFinEvent extends Equatable {
  const EstacionamientoYmcFinEvent();
  @override
  List<Object> get props => [];
}
class OnInitEstacionamientoYmcFin extends EstacionamientoYmcFinEvent {
  const OnInitEstacionamientoYmcFin();
  @override
  List<Object> get props => [];
}
class OnNuevoEstacionamientoYmcFin extends EstacionamientoYmcFinEvent {
  const OnNuevoEstacionamientoYmcFin(this.usuarioAuth);
  final Map<String, dynamic> usuarioAuth;
  @override
  List<Object> get props => [usuarioAuth];
}
class OnObtenerEstacionamientoYmcFin extends EstacionamientoYmcFinEvent {
  final CriterioPeticion criterio;
  final AvanPage avanPage;
  final Map<String, dynamic> params;
  const OnObtenerEstacionamientoYmcFin({
    required this.criterio,
    required this.avanPage,
    required this.params,
  });
  @override
  List<Object> get props => [
        criterio,
        avanPage,
        params,
      ];
}
class OnEstableceIdsOrigenNuevaTransaccionEstacionamientoYmcFin
    extends EstacionamientoYmcFinEvent {
  final List<Map<String, dynamic>> listaIdCantidadParaFinalizarEstacionamiento;
  const OnEstableceIdsOrigenNuevaTransaccionEstacionamientoYmcFin({
    required this.listaIdCantidadParaFinalizarEstacionamiento,
  });
  @override
  List<Object> get props => [
        listaIdCantidadParaFinalizarEstacionamiento,
      ];
}
class OnValidaEstacionamientoYmcFin extends EstacionamientoYmcFinEvent {
  final Map<String, dynamic> data;
  final Map<String, dynamic> streamValue;
  final Map<String, CampoEsquema> streamCampoValue;
  const OnValidaEstacionamientoYmcFin({
    required this.data,
    required this.streamValue,
    required this.streamCampoValue,
  });
  @override
  List<Object> get props => [
        data,
        streamValue,
        streamCampoValue,
      ];
}
class OnGuardarEstacionamientoYmcFin extends EstacionamientoYmcFinEvent {
  const OnGuardarEstacionamientoYmcFin();
  @override
  List<Object> get props => [];
}
class OnFinalizaIsWorkingContinuoYmcFin extends EstacionamientoYmcFinEvent {
  const OnFinalizaIsWorkingContinuoYmcFin();
  @override
  List<Object> get props => [];
}
class OnFiltrarPorFecha extends EstacionamientoYmcFinEvent {
  final String fdesde;
  final String fhasta;
  const OnFiltrarPorFecha({
    required this.fdesde,
    required this.fhasta,
  });
  @override
  List<Object> get props => [fdesde, fhasta];
}
