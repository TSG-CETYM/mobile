part of 'transferencia_administrador_propietario_bloc.dart';
sealed class TransferenciaAdministradadorEvent extends Equatable {
  const TransferenciaAdministradadorEvent();
  @override
  List<Object> get props => [];
}
class OnInitTransferenciaAdministrador
    extends TransferenciaAdministradadorEvent {
  const OnInitTransferenciaAdministrador({required this.tipoTransferencia});
  final TipoTransferencia tipoTransferencia;
  @override
  List<Object> get props => [tipoTransferencia];
}
class OnNuevaTransaccionTransferencia
    extends TransferenciaAdministradadorEvent {
  const OnNuevaTransaccionTransferencia();
  @override
  List<Object> get props => [];
}
class OnObtenerTransaccionesDestino extends TransferenciaAdministradadorEvent {
  final CriterioPeticion criterio;
  final AvanPage avanPage;
  final Map<String, dynamic> params;
  const OnObtenerTransaccionesDestino({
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
class OnFiltrarPorFecha extends TransferenciaAdministradadorEvent {
  final String fdesde;
  final String fhasta;
  const OnFiltrarPorFecha({
    required this.fdesde,
    required this.fhasta,
  });
  @override
  List<Object> get props => [fdesde, fhasta];
}
class OnEstableceIdsOrigenNuevoAdministrador
    extends TransferenciaAdministradadorEvent {
  final List<Map<String, dynamic>> listaIdCantidadParaEstacionado;
  const OnEstableceIdsOrigenNuevoAdministrador({
    required this.listaIdCantidadParaEstacionado,
  });
  @override
  List<Object> get props => [
        listaIdCantidadParaEstacionado,
      ];
}
class OnValidaTransferenciaAdministradorDestino
    extends TransferenciaAdministradadorEvent {
  final Map<String, dynamic> data;
  final Map<String, dynamic> streamValue;
  final Map<String, CampoEsquema> streamCampoValue;
  const OnValidaTransferenciaAdministradorDestino({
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
class OnGuardaTransferenciaAdministrador
    extends TransferenciaAdministradadorEvent {
  const OnGuardaTransferenciaAdministrador();
  @override
  List<Object> get props => [];
}
class OnActualizarFiltros extends TransferenciaAdministradadorEvent {
  final String? procesoSeleccionado;
  final String? productoSeleccionado;
  final Map<String, dynamic> filtrosActivos;
  const OnActualizarFiltros({
    this.procesoSeleccionado,
    this.productoSeleccionado,
    required this.filtrosActivos,
  });
  @override
  List<Object> get props => [
        procesoSeleccionado ?? '',
        productoSeleccionado ?? '',
        filtrosActivos,
      ];
}
