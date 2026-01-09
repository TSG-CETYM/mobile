part of 'perfil_operador_bloc.dart';
sealed class PerfilOperadorEvent extends Equatable {
  const PerfilOperadorEvent();
  @override
  List<Object> get props => [];
}
class OnEstablecePerfil extends PerfilOperadorEvent {
  const OnEstablecePerfil();
}
class OnActualizaEstadoPerfil extends PerfilOperadorEvent {
  final String tipoPerfil;
  const OnActualizaEstadoPerfil({required this.tipoPerfil});
  @override
  List<Object> get props => [tipoPerfil];
}
class OnValidaPerfilOperador extends PerfilOperadorEvent {
  final Map<String, dynamic> data;
  final Map<String, dynamic> streamValue;
  final Map<String, CampoEsquema> streamCampoValue;
  const OnValidaPerfilOperador({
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
class OnGuardaPerfil extends PerfilOperadorEvent {
  const OnGuardaPerfil();
  @override
  List<Object> get props => [];
}
class OnModificaEmailPerfil extends PerfilOperadorEvent {
  final String email;
  const OnModificaEmailPerfil({required this.email});
  @override
  List<Object> get props => [email];
}
class OnValidaEmailPerfil extends PerfilOperadorEvent {
  const OnValidaEmailPerfil();
  @override
  List<Object> get props => [];
}
class OnCambiaPasswordPerfil extends PerfilOperadorEvent {
  final String currentPassword;
  final String newPassword;
  const OnCambiaPasswordPerfil(
      {required this.currentPassword, required this.newPassword});
  @override
  List<Object> get props => [currentPassword, newPassword];
}
class OnObtieneActividadesVinculadas extends PerfilOperadorEvent {
  const OnObtieneActividadesVinculadas();
  @override
  List<Object> get props => [];
}
class OnAgregaNuevoItemActividadProductiva extends PerfilOperadorEvent {
  final String idActividadATM;
  const OnAgregaNuevoItemActividadProductiva({
    required this.idActividadATM,
  });
  @override
  List<Object> get props => [
        idActividadATM,
      ];
}
class OnEliminarItemActividadProductiva extends PerfilOperadorEvent {
  final String idActividadProductiva;
  const OnEliminarItemActividadProductiva(
      {required this.idActividadProductiva});
  @override
  List<Object> get props => [idActividadProductiva];
}
class OnMarcarComoActividadPrincipal extends PerfilOperadorEvent {
  final String idActividadProductiva;
  const OnMarcarComoActividadPrincipal({required this.idActividadProductiva});
  @override
  List<Object> get props => [idActividadProductiva];
}
class OnGuardaActividadesVinculadas extends PerfilOperadorEvent {
  const OnGuardaActividadesVinculadas();
  @override
  List<Object> get props => [];
}
class OnInitCargaImagenValidacion extends PerfilOperadorEvent {
  const OnInitCargaImagenValidacion();
  @override
  List<Object> get props => [];
}
class OnCargarImagenValidacion extends PerfilOperadorEvent {
  final TipoImagen tipo;
  const OnCargarImagenValidacion({required this.tipo});
  @override
  List<Object> get props => [tipo];
}
class OnGuardarImagenValidacion extends PerfilOperadorEvent {
  const OnGuardarImagenValidacion();
  @override
  List<Object> get props => [];
}
class OnEliminarCuentaUsuario extends PerfilOperadorEvent {
  const OnEliminarCuentaUsuario();
  @override
  List<Object> get props => [];
}
