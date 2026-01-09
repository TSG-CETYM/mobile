part of 'mis_auditorias_bloc.dart';
class MisAuditoriasState extends Equatable {
  final bool isWorking;
  final String error;
  final String msj;
  final String coleccion;
  final String idFuncionBackend;
  final Map<String, dynamic> esquema;
  final List<Map<String, dynamic>> lstMisAuditorias;
  final Map<String, dynamic> data;
  final Map<String, dynamic> dataUltimoHistorialRegistro;
  final String accion;
  final Map<String, bool> isWorkingAccion;
  const MisAuditoriasState({
    this.isWorking = false,
    this.error = '',
    this.msj = '',
    this.coleccion = '',
    this.idFuncionBackend = '',
    this.esquema = const <String, dynamic>{},
    this.lstMisAuditorias = const [],
    this.data = const <String, dynamic>{},
    this.dataUltimoHistorialRegistro = const <String, dynamic>{},
    this.accion = '',
    this.isWorkingAccion = const {
    },
  });
  MisAuditoriasState copyWith({
    bool? isWorking,
    String? error,
    String? msj,
    String? coleccion,
    String? idFuncionBackend,
    Map<String, dynamic>? esquema,
    List<Map<String, dynamic>>? lstMisAuditorias,
    Map<String, dynamic>? data,
    Map<String, dynamic>? dataUltimoHistorialRegistro,
    String? accion,
    Map<String, bool>? isWorkingAccion,
  }) {
    return MisAuditoriasState(
      isWorking: isWorking ?? this.isWorking,
      error: error ?? this.error,
      msj: msj ?? this.msj,
      coleccion: coleccion ?? this.coleccion,
      idFuncionBackend: idFuncionBackend ?? this.idFuncionBackend,
      esquema: esquema ?? this.esquema,
      lstMisAuditorias: lstMisAuditorias ?? this.lstMisAuditorias,
      data: data ?? this.data,
      dataUltimoHistorialRegistro: dataUltimoHistorialRegistro ?? this.dataUltimoHistorialRegistro,
      accion: accion ?? this.accion,
      isWorkingAccion: isWorkingAccion ?? this.isWorkingAccion,
    );
  }
  @override
  List<Object> get props => [
    isWorking,
    error,
    msj,
    coleccion,
    idFuncionBackend,
    esquema,
    lstMisAuditorias,
    data,
    dataUltimoHistorialRegistro,
    accion,
    isWorkingAccion,
  ];
}
