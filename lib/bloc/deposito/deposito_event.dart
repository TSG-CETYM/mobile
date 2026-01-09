part of 'deposito_bloc.dart';
class DepositoEvent extends Equatable {
  const DepositoEvent();
  @override
  List<Object> get props => [];
}
class OnBajaDeposito extends DepositoEvent {
  final String idDeposito;
  final String observacion;
  const OnBajaDeposito({
    required this.idDeposito,
    required this.observacion,
  });
  @override
  List<Object> get props => [idDeposito, observacion];
}
