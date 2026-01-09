part of 'produccion_primaria_bloc.dart';
class ProduccionPrimariaState extends Equatable {
  final bool isWorking;
  final String error;
  final String msj;
  final Map<String, dynamic> data;
  final List<Map<String, dynamic>> lstData;
  final Map<String, dynamic> dataDocumentoUsuario;
  final Map<String, dynamic> esquemaDocumentosVigentes;
  final Map<String, dynamic> esquemaProduccionPrimaria;
  final Map<String, dynamic> esquemaDocumentoUsuario;
  final Map<String, dynamic> dataCertificado;
  final String accion;
  final Map<String, bool> isWorkingAccion;
  final ColeccionObjBox dataAtomica;
  final PaginadoModel paginado;
  final bool poseeCertificadoFirmada;
  final String nombreCertificadoFirmada;
  final String urlCertificadoFirmada;
  ProduccionPrimariaState({
    this.isWorking = false,
    this.error = '',
    this.msj = '',
    this.data = const {},
    this.esquemaDocumentosVigentes = const {},
    this.esquemaProduccionPrimaria = const {},
    this.esquemaDocumentoUsuario = const {},
    this.dataCertificado = const {},
    this.dataDocumentoUsuario = const {},
    ColeccionObjBox? dataAtomica,
    this.lstData = const [],
    this.poseeCertificadoFirmada = false,
    this.accion = '',
    this.isWorkingAccion = const {},
    this.nombreCertificadoFirmada = '',
    this.urlCertificadoFirmada = '',
    this.paginado =
        const PaginadoModel(coleccion: Environment.coleccionProduccionPrimaria),
  }) : dataAtomica = dataAtomica ?? ColeccionObjBox();
  ProduccionPrimariaState copyWith({
    bool? isWorking,
    String? error,
    String? msj,
    Map<String, dynamic>? data,
    List<Map<String, dynamic>>? lstData,
    Map<String, dynamic>? esquemaDocumentosVigentes,
    Map<String, dynamic>? esquemaProduccionPrimaria,
    Map<String, dynamic>? esquemaDocumentoUsuario,
    Map<String, dynamic>? dataCertificado,
    Map<String, dynamic>? dataDocumentoUsuario,
    bool? poseeCertificadoFirmada,
    String? accion,
    ColeccionObjBox? dataAtomica,
    Map<String, bool>? isWorkingAccion,
    PaginadoModel? paginado,
    String? nombreCertificadoFirmada,
    String? urlCertificadoFirmada,
  }) =>
      ProduccionPrimariaState(
        isWorking: isWorking ?? this.isWorking,
        error: error ?? this.error,
        msj: msj ?? this.msj,
        data: data ?? this.data,
        esquemaDocumentosVigentes:
            esquemaDocumentosVigentes ?? this.esquemaDocumentosVigentes,
        esquemaProduccionPrimaria:
            esquemaProduccionPrimaria ?? this.esquemaProduccionPrimaria,
        esquemaDocumentoUsuario:
            esquemaDocumentoUsuario ?? this.esquemaDocumentoUsuario,
        dataCertificado: dataCertificado ?? this.dataCertificado,
        dataDocumentoUsuario: dataDocumentoUsuario ?? this.dataDocumentoUsuario,
        poseeCertificadoFirmada:
            poseeCertificadoFirmada ?? this.poseeCertificadoFirmada,
        accion: accion ?? this.accion,
        dataAtomica: dataAtomica ?? this.dataAtomica,
        lstData: lstData ?? this.lstData,
        isWorkingAccion: isWorkingAccion ?? this.isWorkingAccion,
        paginado: paginado ?? this.paginado,
        nombreCertificadoFirmada:
            nombreCertificadoFirmada ?? this.nombreCertificadoFirmada,
        urlCertificadoFirmada:
            urlCertificadoFirmada ?? this.urlCertificadoFirmada,
      );
  @override
  List<Object> get props => [
        isWorking,
        error,
        msj,
        data,
        esquemaDocumentosVigentes,
        esquemaProduccionPrimaria,
        esquemaDocumentoUsuario,
        dataCertificado,
        dataDocumentoUsuario,
        poseeCertificadoFirmada,
        lstData,
        accion,
        dataAtomica,
        isWorkingAccion,
        paginado,
        nombreCertificadoFirmada,
        urlCertificadoFirmada,
      ];
}
