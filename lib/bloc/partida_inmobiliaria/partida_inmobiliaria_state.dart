part of 'partida_inmobiliaria_bloc.dart';
class PartidaInmobiliariaState extends Equatable {
   final bool isWorking;
  final String error;
  final String msj;
  final String coleccion;
  final String accion;
  final Map<String, bool> isWorkingAccion;
  const PartidaInmobiliariaState({
    this.isWorking = false,
    this.error = '',
    this.msj = '',
    this.coleccion = '',
    this.accion = '',
    this.isWorkingAccion = const {
      PartidaInmobiliariaBloc.blocOnBajaPartidaInmobiliaria: false,
    },
  });
  PartidaInmobiliariaState copyWith({
    bool? isWorking,
    String? error,
    String? msj,
    String? coleccion,
    String? accion,
    Map<String, bool>? isWorkingAccion,
  }) {
    return PartidaInmobiliariaState(
      isWorking: isWorking ?? this.isWorking,
      error: error ?? this.error,
      msj: msj ?? this.msj,
      coleccion: coleccion ?? this.coleccion,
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
    accion,
    isWorkingAccion,
  ];
}
