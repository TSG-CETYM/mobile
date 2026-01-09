part of 'certificado_tipo_a_bloc.dart';
sealed class CertificadoTipoAEvent extends Equatable {
  const CertificadoTipoAEvent();
  @override
  List<Object> get props => [];
}
class OnInitCertificadoTipoA extends CertificadoTipoAEvent {
  const OnInitCertificadoTipoA();
  @override
  List<Object> get props => [];
}
class OnGeneracionCertificado extends CertificadoTipoAEvent {
  final List<Map<String, dynamic>> lstActividadesVinculadas;
  final String idColeccionAuth;
  const OnGeneracionCertificado({
    required this.lstActividadesVinculadas,
    required this.idColeccionAuth,
  });
  @override
  List<Object> get props => [lstActividadesVinculadas, idColeccionAuth];
}
