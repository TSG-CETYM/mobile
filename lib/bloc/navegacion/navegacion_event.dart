part of 'navegacion_bloc.dart';
abstract class NavegacionEvent extends Equatable {}
class OnInitNavegacion extends NavegacionEvent {
  OnInitNavegacion({required this.usuario});
  final Map<String, dynamic> usuario;
  @override
  List<Object> get props => [usuario];
}
class OnSeleccionaRuta extends NavegacionEvent {
  OnSeleccionaRuta({
    required this.ruta,
    this.isFichaView,
  });
  final RouteItem ruta;
  final bool? isFichaView;
  @override
  List<Object> get props => [];
}
class OnSeleccionaGrupo extends NavegacionEvent {
  OnSeleccionaGrupo({required this.grupo});
  final RouteGroup grupo;
  @override
  List<Object> get props => [];
}
