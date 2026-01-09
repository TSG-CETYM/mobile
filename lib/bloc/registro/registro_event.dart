part of 'registro_bloc.dart';
sealed class RegistroEvent extends Equatable {
  const RegistroEvent();
  @override
  List<Object> get props => [];
}
class OnInitRegistro extends RegistroEvent {
  final TipoPersona tipoRegistro;
  const OnInitRegistro({required this.tipoRegistro});
  @override
  List<Object> get props => [tipoRegistro];
}
class OnCargaDataPersonaJuridica extends RegistroEvent {
  final String cuit;
  final Map<String, dynamic> responseValdiacionDocumento;
  final Map<String, String> dataUrlImagenes;
  const OnCargaDataPersonaJuridica(
      {required this.cuit,
      this.responseValdiacionDocumento = const <String, dynamic>{},
      this.dataUrlImagenes = const <String, String>{}});
  @override
  List<Object> get props =>
      [cuit, responseValdiacionDocumento, dataUrlImagenes];
}
class OnCargaUrlImagenes extends RegistroEvent {
  final Map<String, String> dataUrlImagenes;
  const OnCargaUrlImagenes({this.dataUrlImagenes = const <String, String>{}});
  @override
  List<Object> get props => [dataUrlImagenes];
}
class OnAdjuntaDocumentacion extends RegistroEvent {
  const OnAdjuntaDocumentacion();
  @override
  List<Object> get props => [];
}
class OnEliminarAdjunto extends RegistroEvent {
  const OnEliminarAdjunto();
  @override
  List<Object> get props => [];
}
class OnCargaFormaAcceso extends RegistroEvent {
  final String correo;
  final String password1;
  final String password2;
  const OnCargaFormaAcceso(
      {required this.correo, required this.password1, required this.password2});
  @override
  List<Object> get props => [correo, password1, password2];
}
class OnCargaActividadProductiva extends RegistroEvent {
  final List<Map<String, dynamic>> actividadesProductivas;
  const OnCargaActividadProductiva({required this.actividadesProductivas});
  @override
  List<Object> get props => [actividadesProductivas];
}
class OnAgregaNuevoItemActividadProductiva extends RegistroEvent {
  final String idActividadProductiva;
  const OnAgregaNuevoItemActividadProductiva({
    required this.idActividadProductiva,
  });
  @override
  List<Object> get props => [
        idActividadProductiva,
      ];
}
class OnEliminarItemActividadProductiva extends RegistroEvent {
  final String idActividadProductiva;
  const OnEliminarItemActividadProductiva(
      {required this.idActividadProductiva});
  @override
  List<Object> get props => [idActividadProductiva];
}
class OnMarcarComoActividadPrincipal extends RegistroEvent {
  final String idActividadProductiva;
  const OnMarcarComoActividadPrincipal({required this.idActividadProductiva});
  @override
  List<Object> get props => [idActividadProductiva];
}
class OnCargaDataAdicional extends RegistroEvent {
  final Map<String, dynamic> data;
  final Map<String, dynamic> streamValue;
  final Map<String, CampoEsquema> streamCampoValue;
  const OnCargaDataAdicional({
    required this.data,
    required this.streamValue,
    required this.streamCampoValue,
  });
  @override
  List<Object> get props => [
        data,
        streamValue,
        streamCampoValue,
      ];
}
class OnRegistrarme extends RegistroEvent {
  const OnRegistrarme();
}
class OnEstableceMetodoDeValidacion extends RegistroEvent {
  final MetodoDeValidacion metodoDeValidacion;
  const OnEstableceMetodoDeValidacion({required this.metodoDeValidacion});
  @override
  List<Object> get props => [metodoDeValidacion];
}
