part of 'partida_inmobiliaria_bloc.dart';
class PartidaInmobiliariaEvent extends Equatable {
  const PartidaInmobiliariaEvent();
  @override
  List<Object> get props => [];
}
class OnBajaPartidaInmobiliaria extends PartidaInmobiliariaEvent {
  final String idPartida;
  final String observacion;
  const OnBajaPartidaInmobiliaria({required this.idPartida, required this.observacion});
  @override
  List<Object> get props => [idPartida, observacion];
}
