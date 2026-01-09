part of 'mis_auditorias_bloc.dart';
class MisAuditoriasEvent extends Equatable {
  const MisAuditoriasEvent();
  @override
  List<Object> get props => [];
}
class OnInitMisAuditorias extends MisAuditoriasEvent {
  const OnInitMisAuditorias();
  @override
  List<Object> get props => [];
}
class OnVerificaSiPoseeAuditoriaActiva extends MisAuditoriasEvent {
  const OnVerificaSiPoseeAuditoriaActiva({
    required this.idRegistro,
  });
  final String idRegistro;
  @override
  List<Object> get props => [idRegistro];
}
class OnObtenerMisAuditorias extends MisAuditoriasEvent {
  const OnObtenerMisAuditorias();
  @override
  List<Object> get props => [];
}
class OnValidaMiAuditoria extends MisAuditoriasEvent {
  final Map<String, dynamic> data;
  const OnValidaMiAuditoria({required this.data});
  @override
  List<Object> get props => [data];
}
class OnGuardaMiAuditoria extends MisAuditoriasEvent {
  const OnGuardaMiAuditoria();
  @override
  List<Object> get props => [];
}
class OnBorrarCacheMisAuditoria extends MisAuditoriasEvent {
  const OnBorrarCacheMisAuditoria();
  @override
  List<Object> get props => [];
}
class OnObtieneUltimoHistorialRegistro extends MisAuditoriasEvent {
  const OnObtieneUltimoHistorialRegistro({
    required this.idRegistro,
  });
  final String idRegistro;
  @override
  List<Object> get props => [idRegistro];
}
