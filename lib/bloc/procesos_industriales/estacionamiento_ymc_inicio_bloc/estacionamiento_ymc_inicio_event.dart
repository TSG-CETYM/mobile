part of 'estacionamiento_ymc_inicio_bloc.dart';
sealed class EstacionamientoYmcInicioEvent extends Equatable {
  const EstacionamientoYmcInicioEvent();
  @override
  List<Object> get props => [];
}
class OnInitEstacionamientoYmcInicio extends EstacionamientoYmcInicioEvent {
  const OnInitEstacionamientoYmcInicio();
  @override
  List<Object> get props => [];
}
class OnNuevoEstacionamientoYmcInicio extends EstacionamientoYmcInicioEvent {
  const OnNuevoEstacionamientoYmcInicio(this.usuarioAuth);
  final Map<String, dynamic> usuarioAuth;
  @override
  List<Object> get props => [usuarioAuth];
}
class OnObtenerEstacionamientoYmcInicio extends EstacionamientoYmcInicioEvent {
  final CriterioPeticion criterio;
  final AvanPage avanPage;
  final Map<String, dynamic> params;
  const OnObtenerEstacionamientoYmcInicio({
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
class OnEstableceIdsOrigenNuevaTransaccionEstacionamientoYmcInicio
    extends EstacionamientoYmcInicioEvent {
  final List<Map<String, dynamic>> listaIdCantidadParaEstacionado;
  const OnEstableceIdsOrigenNuevaTransaccionEstacionamientoYmcInicio({
    required this.listaIdCantidadParaEstacionado,
  });
  @override
  List<Object> get props => [
        listaIdCantidadParaEstacionado,
      ];
}
class OnValidaEstacionamientoYmcInicio extends EstacionamientoYmcInicioEvent {
  final Map<String, dynamic> data;
  final Map<String, dynamic> streamValue;
  final Map<String, CampoEsquema> streamCampoValue;
  const OnValidaEstacionamientoYmcInicio({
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
class OnGuardarEstacionamientoYmcInicio extends EstacionamientoYmcInicioEvent {
  const OnGuardarEstacionamientoYmcInicio();
  @override
  List<Object> get props => [];
}
class OnFinalizaIsWorkingContinuoYmcInicio
    extends EstacionamientoYmcInicioEvent {
  const OnFinalizaIsWorkingContinuoYmcInicio();
  @override
  List<Object> get props => [];
}
class OnFiltrarPorFecha extends EstacionamientoYmcInicioEvent {
  final String fdesde;
  final String fhasta;
  const OnFiltrarPorFecha({
    required this.fdesde,
    required this.fhasta,
  });
  @override
  List<Object> get props => [fdesde, fhasta];
}
