part of 'produccion_primaria_bloc.dart';
sealed class ProduccionPrimariaEvent extends Equatable {
  const ProduccionPrimariaEvent();
  @override
  List<Object> get props => [];
}
class OnInitCertificadoProduccionPrimaria extends ProduccionPrimariaEvent {
  const OnInitCertificadoProduccionPrimaria();
  @override
  List<Object> get props => [];
}
class OnGeneracionCertificado extends ProduccionPrimariaEvent {
  final String idProduccionPrimaria;
  final String idColeccionAuth;
  const OnGeneracionCertificado({
    required this.idProduccionPrimaria,
    required this.idColeccionAuth,
  });
  @override
  List<Object> get props => [idProduccionPrimaria, idColeccionAuth];
}
class OnSincrornizarData extends ProduccionPrimariaEvent {
  const OnSincrornizarData();
  @override
  List<Object> get props => [];
}
class OnObtenerLstProduccionPrimaria extends ProduccionPrimariaEvent {
  const OnObtenerLstProduccionPrimaria();
  @override
  List<Object> get props => [];
}
class OnLeeCertificadoProduccionPrimaria extends ProduccionPrimariaEvent {
  const OnLeeCertificadoProduccionPrimaria(
      {required this.idProduccionPrimaria});
  final String idProduccionPrimaria;
  @override
  List<Object> get props => [];
}
