part of 'molienda_bloc.dart';
sealed class MoliendaEvent extends Equatable {
  const MoliendaEvent();
  @override
  List<Object> get props => [];
}
class OnInitMolienda extends MoliendaEvent {
  const OnInitMolienda();
  @override
  List<Object> get props => [];
}
class OnNuevoMolienda extends MoliendaEvent {
  const OnNuevoMolienda(this.usuarioAuth);
  final Map<String, dynamic> usuarioAuth;
  @override
  List<Object> get props => [usuarioAuth];
}
class OnObtenerMolienda extends MoliendaEvent {
  final CriterioPeticion criterio;
  final AvanPage avanPage;
  final Map<String, dynamic> params;
  const OnObtenerMolienda({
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
class OnEstableceIdsOrigenNuevaTransaccionMolienda extends MoliendaEvent {
  final List<Map<String, dynamic>> listaIdCantidadParaMolinenda;
  const OnEstableceIdsOrigenNuevaTransaccionMolienda({
    required this.listaIdCantidadParaMolinenda,
  });
  @override
  List<Object> get props => [
        listaIdCantidadParaMolinenda,
      ];
}
class OnValidaMolienda extends MoliendaEvent {
  final Map<String, dynamic> data;
  final Map<String, dynamic> streamValue;
  final Map<String, CampoEsquema> streamCampoValue;
  const OnValidaMolienda({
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
class OnGuardarMolienda extends MoliendaEvent {
  const OnGuardarMolienda();
  @override
  List<Object> get props => [];
}
class OnFiltrarPorFecha extends MoliendaEvent {
  final String fdesde;
  final String fhasta;
  const OnFiltrarPorFecha({
    required this.fdesde,
    required this.fhasta,
  });
  @override
  List<Object> get props => [fdesde, fhasta];
}
