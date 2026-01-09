part of 'sapeco_secado_canchado_bloc.dart';
sealed class SapecoSecadoCanchadoEvent extends Equatable {
  const SapecoSecadoCanchadoEvent();
  @override
  List<Object> get props => [];
}
class OnInitSapecoSecadoCanchado extends SapecoSecadoCanchadoEvent {
  const OnInitSapecoSecadoCanchado();
  @override
  List<Object> get props => [];
}
class OnNuevaTransaccionYMCSapecoSecadoCanchado
    extends SapecoSecadoCanchadoEvent {
  const OnNuevaTransaccionYMCSapecoSecadoCanchado(this.usuarioAuth);
  final Map<String, dynamic> usuarioAuth;
  @override
  List<Object> get props => [usuarioAuth];
}
class OnEstableceSecaderoSapecoSecadoCanchado
    extends SapecoSecadoCanchadoEvent {
  final String idSecadero;
  final String idDeposito;
  const OnEstableceSecaderoSapecoSecadoCanchado({
    required this.idSecadero,
    required this.idDeposito,
  });
  @override
  List<Object> get props => [idSecadero, idDeposito];
}
class OnObtenerSecaderoSapecoSecadoCanchado extends SapecoSecadoCanchadoEvent {
  final CriterioPeticion criterio;
  final AvanPage avanPage;
  final Map<String, dynamic> params;
  const OnObtenerSecaderoSapecoSecadoCanchado({
    required this.criterio,
    required this.avanPage,
    required this.params,
  });
  @override
  List<Object> get props => [criterio, avanPage, params];
}
class OnFiltrarPorFecha extends SapecoSecadoCanchadoEvent {
  final String fdesde;
  final String fhasta;
  const OnFiltrarPorFecha({required this.fdesde, required this.fhasta});
  @override
  List<Object> get props => [fdesde, fhasta];
}
class OnEstableceIdsOrigenNuevaTransaccionYMCSapecoSecadoCanchado
    extends SapecoSecadoCanchadoEvent {
  final List<Map<String, dynamic>> listaIdCantidadParaPesajeYMC;
  const OnEstableceIdsOrigenNuevaTransaccionYMCSapecoSecadoCanchado({
    required this.listaIdCantidadParaPesajeYMC,
  });
  @override
  List<Object> get props => [listaIdCantidadParaPesajeYMC];
}
class OnValidaSapecoSecadoCanchado extends SapecoSecadoCanchadoEvent {
  final Map<String, dynamic> data;
  final Map<String, dynamic> streamValue;
  final Map<String, CampoEsquema> streamCampoValue;
  const OnValidaSapecoSecadoCanchado({
    required this.data,
    required this.streamValue,
    required this.streamCampoValue,
  });
  @override
  List<Object> get props => [data, streamValue, streamCampoValue];
}
class OnGuardarSapecoSecadoCanchado extends SapecoSecadoCanchadoEvent {
  const OnGuardarSapecoSecadoCanchado();
  @override
  List<Object> get props => [];
}
class OnFinalizaIsWorkingContinuoSecadoCanchado
    extends SapecoSecadoCanchadoEvent {
  const OnFinalizaIsWorkingContinuoSecadoCanchado();
  @override
  List<Object> get props => [];
}
