part of 'trazabilidad_bloc.dart';
class TrazabilidadState extends Equatable {
  final bool isWorking;
  final String error;
  final String msj;
  final String idTranzaccion;
  final Map<String, dynamic> trazabiliad;
  final Map<String, List<Map<String, dynamic>>> trazabiliadNew;
  final String accion;
  final Map<String, bool> isWorkingAccion;
  const TrazabilidadState({
    this.isWorking = false,
    this.error = '',
    this.msj = '',
    this.idTranzaccion = '',
    this.trazabiliad = const {},
    this.trazabiliadNew = const {},
    this.accion = '',
    this.isWorkingAccion = const {
      TrazabilidadBloc.blocOnObtenerTrazabilidad: false,
    },
  });
  TrazabilidadState copyWith({
    bool? isWorking,
    String? error,
    String? msj,
    String? idTranzaccion,
    Map<String, dynamic>? trazabiliad,
    Map<String, List<Map<String, dynamic>>>? trazabiliadNew,
    String? accion,
    Map<String, bool>? isWorkingAccion,
  }) {
    return TrazabilidadState(
      isWorking: isWorking ?? this.isWorking,
      error: error ?? this.error,
      msj: msj ?? this.msj,
      idTranzaccion: idTranzaccion ?? this.idTranzaccion,
      trazabiliad: trazabiliad ?? this.trazabiliad,
      trazabiliadNew: trazabiliadNew ?? this.trazabiliadNew,
      accion: accion ?? this.accion,
      isWorkingAccion: isWorkingAccion ?? this.isWorkingAccion,
    );
  }
  @override
  List<Object> get props => [
        isWorking,
        error,
        msj,
        idTranzaccion,
        trazabiliad,
        trazabiliadNew,
        accion,
        isWorkingAccion,
      ];
}
