part of 'mis_documentos_bloc.dart';
sealed class MisDocumentosEvent extends Equatable {
  const MisDocumentosEvent();
  @override
  List<Object> get props => [];
}
class OnInitMisDocumentos extends MisDocumentosEvent {
  const OnInitMisDocumentos();
  @override
  List<Object> get props => [];
}
class OnObtienerMisDocumentos extends MisDocumentosEvent {
  final Map<String, dynamic> params;
  final Map<String, dynamic> consultaPersonalizada;
  final CriterioPeticion criterio;
  final AvanPage avanPage;
  final OperadorLogicoMongo operador;
  const OnObtienerMisDocumentos({
    required this.params,
    this.consultaPersonalizada = const {},
    this.criterio = CriterioPeticion.like,
    required this.operador,
    this.avanPage = AvanPage.initial,
  });
  @override
  List<Object> get props => [params, criterio, avanPage, operador];
}
class OnObtenerArchivosRegistro extends MisDocumentosEvent {
  final Map<String, dynamic> params;
  final Map<String, dynamic> consultaPersonalizada;
  final CriterioPeticion criterio;
  final AvanPage avanPage;
  final OperadorLogicoMongo operador;
  const OnObtenerArchivosRegistro({
    required this.params,
    this.consultaPersonalizada = const {},
    this.criterio = CriterioPeticion.like,
    required this.operador,
    this.avanPage = AvanPage.initial,
  });
  @override
  List<Object> get props => [params, criterio, avanPage, operador];
}
class OnActualizaInformacionArchivoModel extends MisDocumentosEvent {
  const OnActualizaInformacionArchivoModel({required this.archivo});
  final ArchivoModel archivo;
  @override
  List<Object> get props => [archivo];
}
