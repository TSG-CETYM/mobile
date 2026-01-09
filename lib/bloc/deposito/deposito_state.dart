part of 'deposito_bloc.dart';
class DepositoState extends Equatable {
  final bool isWorking;
  final String error;
  final String msj;
  final String coleccion;
  final String accion;
  final Map<String, bool> isWorkingAccion;
  const DepositoState({
    this.isWorking = false,
    this.error = '',
    this.msj = '',
    this.coleccion = '',
    this.accion = '',
    this.isWorkingAccion = const {
      DepositoBloc.blocOnBajaDeposito: false,
    },
  });
  DepositoState copyWith({
    bool? isWorking,
    String? error,
    String? msj,
    String? coleccion,
    String? accion,
    Map<String, bool>? isWorkingAccion,
  }) {
    return DepositoState(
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
