part of 'config_app_bloc.dart';
abstract class ConfigAppEvent extends Equatable {}
class OnInitConfigApp extends ConfigAppEvent {
  OnInitConfigApp();
  @override
  List<Object> get props => [];
}
class OnVerificaVersion extends ConfigAppEvent {
  OnVerificaVersion();
  @override
  List<Object> get props => [];
}
class OnNotificaDeActualizacion extends ConfigAppEvent {
  OnNotificaDeActualizacion();
  @override
  List<Object> get props => [];
}
class OnNuevaNotificacion extends ConfigAppEvent {
  OnNuevaNotificacion();
  @override
  List<Object> get props => [];
}
class DialogoEnVisualizacion extends ConfigAppEvent {
  final bool mostrarDialogo;
  DialogoEnVisualizacion({required this.mostrarDialogo});
  @override
  List<Object> get props => [mostrarDialogo];
}
class OnActualizaAplicacion extends ConfigAppEvent {
  OnActualizaAplicacion();
  @override
  List<Object> get props => [];
}
class OnUltimaNotificacion extends ConfigAppEvent {
  OnUltimaNotificacion();
  @override
  List<Object> get props => [];
}
class OnInitPushNotificaciones extends ConfigAppEvent {
  final Map<String, dynamic> usuarioAuth;
  OnInitPushNotificaciones({required this.usuarioAuth});
  @override
  List<Object> get props => [usuarioAuth];
}
class OnNuevaNotificacionFirebase extends ConfigAppEvent {
  final Map<String, dynamic> firebaseNotification;
  OnNuevaNotificacionFirebase({required this.firebaseNotification});
  @override
  List<Object> get props => [firebaseNotification];
}
class OnAnulaTokenFirebase extends ConfigAppEvent {
  OnAnulaTokenFirebase();
  @override
  List<Object> get props => [];
}
