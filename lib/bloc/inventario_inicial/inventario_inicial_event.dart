part of 'inventario_inicial_bloc.dart';
sealed class InventarioInicialEvent extends Equatable {
  const InventarioInicialEvent();
  @override
  List<Object> get props => [];
}
class OnInitInventarioInicial extends InventarioInicialEvent {
  const OnInitInventarioInicial(this.usuarioAuth);
  final Map<String, dynamic> usuarioAuth;
  @override
  List<Object> get props => [usuarioAuth];
}
class OnNuevaTransaccionInvetarioInicial extends InventarioInicialEvent {
  const OnNuevaTransaccionInvetarioInicial({
    required this.id,
    required this.cantidad,
  });
  final String id;
  final double cantidad;
  @override
  List<Object> get props => [id, cantidad];
}
class OnValidaInvetarioInicial extends InventarioInicialEvent {
  final Map<String, dynamic> data;
  final Map<String, dynamic> streamValue;
  final Map<String, CampoEsquema> streamCampoValue;
  const OnValidaInvetarioInicial({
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
class OnGuardarInvetarioInicial extends InventarioInicialEvent {
  const OnGuardarInvetarioInicial();
  @override
  List<Object> get props => [];
}
