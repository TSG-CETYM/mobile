part of 'presentacion_ddjj_bloc.dart';
class PresentacionDDJJState extends Equatable {
  final bool isWorking;
  final String error;
  final String msj;
  final Map<String, dynamic> data;
  final Map<String, dynamic> dataDocumentoUsuario;
  final Map<String, dynamic> esquemaDDJJ;
  final Map<String, dynamic> esquemaDocumentoUsuario;
  final Map<String, dynamic> dataCertificado;
  final bool poseeDeclaracionDDJJFirmada;
  final String urlCertificadoFirmada;
  final String accion;
  final Map<String, bool> isWorkingAccion;
  final ColeccionObjBox dataAtomica;
  PresentacionDDJJState({
    this.isWorking = false,
    this.error = '',
    this.msj = '',
    this.data = const {},
    this.esquemaDDJJ = const {},
    this.esquemaDocumentoUsuario = const {},
    this.urlCertificadoFirmada = '',
    this.dataCertificado = const {},
    this.dataDocumentoUsuario = const {},
    ColeccionObjBox? dataAtomica,
    this.poseeDeclaracionDDJJFirmada = false,
    this.accion = '',
    this.isWorkingAccion = const {},
  }) : dataAtomica = dataAtomica ?? ColeccionObjBox();
  PresentacionDDJJState copyWith({
    bool? isWorking,
    String? error,
    String? msj,
    Map<String, dynamic>? data,
    Map<String, dynamic>? esquemaDDJJ,
    Map<String, dynamic>? esquemaDocumentoUsuario,
    String? urlCertificadoFirmada,
    Map<String, dynamic>? dataCertificado,
    Map<String, dynamic>? dataDocumentoUsuario,
    bool? poseeDeclaracionDDJJFirmada,
    String? accion,
    ColeccionObjBox? dataAtomica,
    Map<String, bool>? isWorkingAccion,
  }) =>
      PresentacionDDJJState(
        isWorking: isWorking ?? this.isWorking,
        error: error ?? this.error,
        msj: msj ?? this.msj,
        data: data ?? this.data,
        esquemaDDJJ: esquemaDDJJ ?? this.esquemaDDJJ,
        urlCertificadoFirmada: urlCertificadoFirmada ?? this.urlCertificadoFirmada,
        esquemaDocumentoUsuario:
            esquemaDocumentoUsuario ?? this.esquemaDocumentoUsuario,
        dataCertificado: dataCertificado ?? this.dataCertificado,
        dataDocumentoUsuario: dataDocumentoUsuario ?? this.dataDocumentoUsuario,
        poseeDeclaracionDDJJFirmada:
            poseeDeclaracionDDJJFirmada ?? this.poseeDeclaracionDDJJFirmada,
        accion: accion ?? this.accion,
        dataAtomica: dataAtomica ?? this.dataAtomica,
        isWorkingAccion: isWorkingAccion ?? this.isWorkingAccion,
      );
  @override
  List<Object> get props => [
        isWorking,
        error,
        msj,
        data,
        esquemaDDJJ,
        esquemaDocumentoUsuario,
        urlCertificadoFirmada,
        dataCertificado,
        dataDocumentoUsuario,
        poseeDeclaracionDDJJFirmada,
        accion,
        dataAtomica,
        isWorkingAccion,
      ];
}
