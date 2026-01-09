part of 'trazabilidad_bloc.dart';
sealed class TrazabilidadEvent extends Equatable {
  const TrazabilidadEvent();
  @override
  List<Object> get props => [];
}
class OnObtenerTrazabilidad extends TrazabilidadEvent {
  final String idTrazabilidad;
  const OnObtenerTrazabilidad(this.idTrazabilidad);
  @override
  List<Object> get props => [idTrazabilidad];
}
