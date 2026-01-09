part of 'planta_procesamiento_bloc.dart';
class PlantaProcesamientoEvent extends Equatable {
  const PlantaProcesamientoEvent();
  @override
  List<Object> get props => [];
}
class OnBajaPlantaProcesamiento extends PlantaProcesamientoEvent {
  final String idPlanta;
  final String observacion;
  const OnBajaPlantaProcesamiento({
    required this.idPlanta,
    required this.observacion,
  });
  @override
  List<Object> get props => [idPlanta, observacion];
}
