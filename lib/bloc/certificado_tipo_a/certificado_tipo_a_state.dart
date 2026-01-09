part of 'certificado_tipo_a_bloc.dart';
class CertificadoTipoAState extends Equatable {
  final bool isWorking;
  final String error;
  final String detalleError;
  final List<Map<String, dynamic>> lstActividadesVinculadas;
  final Map<String, dynamic> dataCertificado;
  final String accion;
  final Map<String, bool> isWorkingAccion;
  final Map<String, dynamic> esquemaDocumentoVigentes;
  const CertificadoTipoAState({
    this.isWorking = false,
    this.error = '',
    this.detalleError = '',
    this.lstActividadesVinculadas = const [],
    this.dataCertificado = const {},
    this.accion = '',
    this.isWorkingAccion = const {},
    this.esquemaDocumentoVigentes = const {},
  });
  CertificadoTipoAState copyWith({
    bool? isWorking,
    String? error,
    Map<String, dynamic>? dataCertificado,
    List<Map<String, dynamic>>? lstActividadesVinculadas,
    String? accion,
    Map<String, bool>? isWorkingAccion,
    Map<String, dynamic>? esquemaDocumentoVigentes,
    String? detalleError,
  }) =>
      CertificadoTipoAState(
        isWorking: isWorking ?? this.isWorking,
        error: error ?? this.error,
        detalleError: detalleError ?? this.detalleError,
        dataCertificado: dataCertificado ?? this.dataCertificado,
        accion: accion ?? this.accion,
        isWorkingAccion: isWorkingAccion ?? this.isWorkingAccion,
        lstActividadesVinculadas:
            lstActividadesVinculadas ?? this.lstActividadesVinculadas,
        esquemaDocumentoVigentes:
            esquemaDocumentoVigentes ?? this.esquemaDocumentoVigentes,
      );
  @override
  List<Object> get props => [
        isWorking,
        error,
        dataCertificado,
        accion,
        lstActividadesVinculadas,
        isWorkingAccion,
        esquemaDocumentoVigentes,
        detalleError,
      ];
}
