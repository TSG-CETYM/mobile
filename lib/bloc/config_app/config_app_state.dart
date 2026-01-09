part of 'config_app_bloc.dart';
class ConfigAppState extends Equatable {
  const ConfigAppState({
    this.isWorking = false,
    this.error = '',
    this.accion = '',
    this.data = const {},
    this.esquema = const {},
    this.timerIniciado = false,
    this.requiereActualizacion = false,
    this.tiempoActualizacion = 0,
    this.versionApp = '',
    this.actualizacionObligatoria = false,
    this.dataNotificacion = const {},
    this.lanzarNotificacion = false,
    this.dialogoEnVisualizacion = false,
    this.firebaseNotification = const {},
    this.isWorkingAccion = const {
      ConfigAppBloc.onInitConfigApp: false,
      ConfigAppBloc.onVerificaVersion: false,
      ConfigAppBloc.onNotificaDeActualizacion: false,
      ConfigAppBloc.onNuevaNotificacion: false,
      ConfigAppBloc.onActualizaAplicacion: false,
      ConfigAppBloc.onNuevaNotificacionFirebase: false,
    },
  });
  final bool isWorking;
  final String error;
  final String accion;
  final Map<String, dynamic> esquema;
  final Map<String, dynamic> data;
  final bool timerIniciado;
  final int tiempoActualizacion;
  final bool requiereActualizacion;
  final String versionApp;
  final bool actualizacionObligatoria;
  final Map<String, dynamic> dataNotificacion;
  final bool lanzarNotificacion;
  final bool dialogoEnVisualizacion;
  final Map<String, dynamic> firebaseNotification;
  final Map<String, bool> isWorkingAccion;
  ConfigAppState copyWith({
    bool? isWorking,
    String? error,
    String? accion,
    Map<String, dynamic>? data,
    Map<String, dynamic>? esquema,
    Map<String, bool>? isWorkingAccion,
    bool? requiereActualizacion,
    bool? timerIniciado,
    int? tiempoActualizacion,
    String? versionApp,
    bool? actualizacionObligatoria,
    Map<String, dynamic>? dataNotificacion,
    bool? lanzarNotificacion,
    bool? dialogoEnVisualizacion,
    Map<String, dynamic>? firebaseNotification,
  }) {
    return ConfigAppState(
      isWorking: isWorking ?? this.isWorking,
      error: error ?? this.error,
      accion: accion ?? this.accion,
      data: data ?? this.data,
      esquema: esquema ?? this.esquema,
      isWorkingAccion: isWorkingAccion ?? this.isWorkingAccion,
      requiereActualizacion:
          requiereActualizacion ?? this.requiereActualizacion,
      timerIniciado: timerIniciado ?? this.timerIniciado,
      tiempoActualizacion: tiempoActualizacion ?? this.tiempoActualizacion,
      versionApp: versionApp ?? this.versionApp,
      actualizacionObligatoria:
          actualizacionObligatoria ?? this.actualizacionObligatoria,
      dataNotificacion: dataNotificacion ?? this.dataNotificacion,
      lanzarNotificacion: lanzarNotificacion ?? this.lanzarNotificacion,
      dialogoEnVisualizacion:
          dialogoEnVisualizacion ?? this.dialogoEnVisualizacion,
      firebaseNotification: firebaseNotification ?? this.firebaseNotification,
    );
  }
  @override
  List<Object> get props => [
    isWorking,
    error,
    accion,
    data,
    esquema,
    isWorkingAccion,
    requiereActualizacion,
    timerIniciado,
    tiempoActualizacion,
    versionApp,
    actualizacionObligatoria,
    dialogoEnVisualizacion,
    dataNotificacion,
    lanzarNotificacion,
    firebaseNotification,
  ];
}
