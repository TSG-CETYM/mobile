part of 'cosecha_hv_bloc.dart';
sealed class CosechaHvEvent extends Equatable {
  const CosechaHvEvent();
  @override
  List<Object> get props => [];
}
class OnInitCosechaHv extends CosechaHvEvent {
  const OnInitCosechaHv(this.usuarioAuth);
  final Map<String, dynamic> usuarioAuth;
  @override
  List<Object> get props => [usuarioAuth];
}
class OnObtenerMisTransaccionesHv extends CosechaHvEvent {
  final CriterioPeticion criterio;
  final AvanPage avanPage;
  final Map<String, dynamic> params;
  const OnObtenerMisTransaccionesHv({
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
class OnFiltrarPorFecha extends CosechaHvEvent {
  final String fdesde;
  final String fhasta;
  const OnFiltrarPorFecha({
    required this.fdesde,
    required this.fhasta,
  });
  @override
  List<Object> get props => [fdesde, fhasta];
}
class OnNuevaCosechaHvPP extends CosechaHvEvent {
  const OnNuevaCosechaHvPP();
  @override
  List<Object> get props => [];
}
class OnNuevaCosechaHvPS extends CosechaHvEvent {
  const OnNuevaCosechaHvPS();
  @override
  List<Object> get props => [];
}
class OnNuevaCosechaHvSE extends CosechaHvEvent {
  const OnNuevaCosechaHvSE();
  @override
  List<Object> get props => [];
}
class OnValidaCosechaHv extends CosechaHvEvent {
  final Map<String, dynamic> data;
  final Map<String, dynamic> streamValue;
  final Map<String, CampoEsquema> streamCampoValue;
  const OnValidaCosechaHv({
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
class OnGuardarCosechaHv extends CosechaHvEvent {
  const OnGuardarCosechaHv();
  @override
  List<Object> get props => [];
}
