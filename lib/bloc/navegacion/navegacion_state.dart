part of 'navegacion_bloc.dart';
class NavegacionState extends Equatable {
  NavegacionState({
    this.isWorking = false,
    this.error = '',
    this.accion = '',
    this.menu = const [],
    this.isFichaView = false,
    RouteItem? rutaActual,
    RouteGroup? grupo,
    this.usuarioEnATM = false,
  })  : rutaActual = rutaActual ?? RouteItem(),
        grupo = grupo ?? RouteGroup();
  final bool isWorking;
  final String error;
  final String accion;
  final bool isFichaView;
  final List<RouteModel> menu;
  final RouteItem rutaActual;
  final RouteGroup grupo;
  final bool usuarioEnATM;
  NavegacionState copyWith({
    bool? isWorking,
    String? error,
    String? accion,
    List<RouteModel>? menu,
    bool? isFichaView,
    RouteItem? rutaActual,
    RouteGroup? grupo,
    bool? usuarioEnATM,
  }) {
    return NavegacionState(
      isWorking: isWorking ?? this.isWorking,
      error: error ?? this.error,
      accion: accion ?? this.accion,
      menu: menu ?? this.menu,
      isFichaView: isFichaView ?? this.isFichaView,
      rutaActual: rutaActual ?? this.rutaActual,
      grupo: grupo ?? this.grupo,
      usuarioEnATM: usuarioEnATM ?? this.usuarioEnATM,
    );
  }
  @override
  List<Object> get props => [
        isWorking,
        error,
        accion,
        menu,
        rutaActual,
        grupo,
        isFichaView,
        usuarioEnATM
      ];
}
