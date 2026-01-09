part of 'mis_documentos_bloc.dart';
class MisDocumentosState extends Equatable {
  final bool isWorking;
  final String error;
  final String msj;
  final Map<String, dynamic> dataArchivoRegistro;
  final List<ArchivoModel> lstArchivos;
  final String idArchivoActualizado;
  final Map<String, dynamic> esquemaDocumentos;
  final Map<String, dynamic> esquemaArchivosRegistro;
  final PaginadoModel paginado;
  final String accion;
  final Map<String, bool> isWorkingAccion;
  const MisDocumentosState({
    this.isWorking = false,
    this.error = '',
    this.msj = '',
    this.lstArchivos = const [],
    this.idArchivoActualizado = '',
    this.esquemaDocumentos = const {},
    this.dataArchivoRegistro = const {},
    this.esquemaArchivosRegistro = const {},
    this.accion = '',
    this.isWorkingAccion = const {},
    this.paginado = const PaginadoModel(coleccion: ''),
  });
  MisDocumentosState copyWith({
    bool? isWorking,
    String? error,
    String? msj,
    Map<String, dynamic>? esquemaDocumentos,
    Map<String, dynamic>? dataArchivoRegistro,
    String? idArchivoActualizado,
    Map<String, dynamic>? esquemaImagenesRegistro,
    PaginadoModel? paginado,
    String? accion,
    Map<String, bool>? isWorkingAccion,
    List<ArchivoModel>? lstArchivos,
    Map<String, dynamic>? esquemaArchivosRegistro,
  }) =>
      MisDocumentosState(
        isWorking: isWorking ?? this.isWorking,
        error: error ?? this.error,
        msj: msj ?? this.msj,
        esquemaDocumentos: esquemaDocumentos ?? this.esquemaDocumentos,
        dataArchivoRegistro: dataArchivoRegistro ?? this.dataArchivoRegistro,
        idArchivoActualizado: idArchivoActualizado ?? this.idArchivoActualizado,
        lstArchivos: lstArchivos ?? this.lstArchivos,
        esquemaArchivosRegistro:
            esquemaImagenesRegistro ?? this.esquemaArchivosRegistro,
        paginado: paginado ?? this.paginado,
        accion: accion ?? this.accion,
        isWorkingAccion: isWorkingAccion ?? this.isWorkingAccion,
      );
  @override
  List<Object> get props => [
        isWorking,
        error,
        msj,
        esquemaDocumentos,
        dataArchivoRegistro,
        idArchivoActualizado,
        lstArchivos,
        esquemaArchivosRegistro,
        paginado,
        accion,
        isWorkingAccion,
      ];
}
