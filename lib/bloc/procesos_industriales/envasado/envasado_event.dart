part of 'envasado_bloc.dart';
sealed class EnvasadoEvent extends Equatable {
  const EnvasadoEvent();
  @override
  List<Object> get props => [];
}
class OnInitEnvasado extends EnvasadoEvent {
  const OnInitEnvasado();
  @override
  List<Object> get props => [];
}
class OnNuevoEnvasado extends EnvasadoEvent {
  const OnNuevoEnvasado(this.usuarioAuth);
  final Map<String, dynamic> usuarioAuth;
  @override
  List<Object> get props => [usuarioAuth];
}
class OnObtenerEnvasado extends EnvasadoEvent {
  final CriterioPeticion criterio;
  final AvanPage avanPage;
  final Map<String, dynamic> params;
  const OnObtenerEnvasado({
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
class OnEstableceIdsOrigenNuevaTransaccionEnvasado extends EnvasadoEvent {
  final List<Map<String, dynamic>> listaIdCantidadParaEnvasar;
  const OnEstableceIdsOrigenNuevaTransaccionEnvasado({
    required this.listaIdCantidadParaEnvasar,
  });
  @override
  List<Object> get props => [
        listaIdCantidadParaEnvasar,
      ];
}
class OnValidaEnvasado extends EnvasadoEvent {
  final Map<String, dynamic> data;
  final Map<String, dynamic> streamValue;
  final Map<String, CampoEsquema> streamCampoValue;
  const OnValidaEnvasado({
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
class OnGuardarEnvasado extends EnvasadoEvent {
  const OnGuardarEnvasado();
  @override
  List<Object> get props => [];
}
class OnFinalizaIsWorkingContinuoEnvasado extends EnvasadoEvent {
  const OnFinalizaIsWorkingContinuoEnvasado();
  @override
  List<Object> get props => [];
}
class OnFiltrarPorFecha extends EnvasadoEvent {
  final String fdesde;
  final String fhasta;
  const OnFiltrarPorFecha({
    required this.fdesde,
    required this.fhasta,
  });
  @override
  List<Object> get props => [fdesde, fhasta];
}
