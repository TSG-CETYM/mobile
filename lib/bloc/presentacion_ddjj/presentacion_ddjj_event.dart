part of 'presentacion_ddjj_bloc.dart';
sealed class PresentacionDDJJEvent extends Equatable {
  const PresentacionDDJJEvent();
  @override
  List<Object> get props => [];
}
class OnInitPresentacionDDJJ extends PresentacionDDJJEvent {
  const OnInitPresentacionDDJJ();
  @override
  List<Object> get props => [];
}
class OnGeneracionCertificado extends PresentacionDDJJEvent {
  final String idDdjjProductorPrimario;
  const OnGeneracionCertificado({
    required this.idDdjjProductorPrimario,
  });
  @override
  List<Object> get props => [];
}
class OnLeeDDJJProduccionPrimaria extends PresentacionDDJJEvent {
  const OnLeeDDJJProduccionPrimaria({required this.idDdjjProductorPrimario});
  final String idDdjjProductorPrimario;
  @override
  List<Object> get props => [];
}
