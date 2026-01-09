part of 'pesaje_bascula_bloc.dart';
sealed class PesajeBasculaEvent extends Equatable {
  const PesajeBasculaEvent();
  @override
  List<Object> get props => [];
}
class OnInitPesajeBascula extends PesajeBasculaEvent {
  const OnInitPesajeBascula({
    required this.idRegistroPesaje,
    this.isObtieneHistorialRegistroPesaje,
  });
  final String idRegistroPesaje;
  final bool? isObtieneHistorialRegistroPesaje;
  @override
  List<Object> get props => [
        idRegistroPesaje,
        isObtieneHistorialRegistroPesaje ?? false,
      ];
}
class OnNuevoPesajeBascula extends PesajeBasculaEvent {
  const OnNuevoPesajeBascula({
    required this.usuarioAuth,
  });
  final Map<String, dynamic> usuarioAuth;
  @override
  List<Object> get props => [
        usuarioAuth,
      ];
}
class OnObtenerPesajeBascula extends PesajeBasculaEvent {
  final AvanPage avanPage;
  final Map<String, dynamic> params;
  const OnObtenerPesajeBascula({
    required this.avanPage,
    required this.params,
  });
  @override
  List<Object> get props => [
        avanPage,
        params,
      ];
}
class OnEstableceTaraPesajeBascula extends PesajeBasculaEvent {
  const OnEstableceTaraPesajeBascula({
    required this.id,
  });
  final String id;
  @override
  List<Object> get props => [
        id,
      ];
}
class OnValidaPesajeBascula extends PesajeBasculaEvent {
  final Map<String, dynamic> data;
  final Map<String, dynamic> streamValue;
  final Map<String, CampoEsquema> streamCampoValue;
  const OnValidaPesajeBascula({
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
class OnGuardarPesajeBascula extends PesajeBasculaEvent {
  const OnGuardarPesajeBascula();
  @override
  List<Object> get props => [];
}
class OnSincronizarData extends PesajeBasculaEvent {
  const OnSincronizarData();
  @override
  List<Object> get props => [];
}
class OnObtenerHistorialPesajeBascula extends PesajeBasculaEvent {
  final AvanPage avanPage;
  final Map<String, dynamic> filtros;
  final bool preservarFiltrosExistentes;
  const OnObtenerHistorialPesajeBascula({
    required this.avanPage,
    required this.filtros,
    this.preservarFiltrosExistentes = false,
  });
  @override
  List<Object> get props => [
        avanPage,
        filtros,
        preservarFiltrosExistentes,
      ];
}
class OnExportarHistorialCSV extends PesajeBasculaEvent {
  final Map<String, dynamic>? filtros;
  const OnExportarHistorialCSV({
    this.filtros,
  });
  @override
  List<Object> get props => [
        filtros ?? {},
      ];
}
class OnLimpiarFiltroRegistroHistorial extends PesajeBasculaEvent {
  const OnLimpiarFiltroRegistroHistorial();
  @override
  List<Object> get props => [];
}
class OnBloquearRegistroPesajeBascula extends PesajeBasculaEvent {
  const OnBloquearRegistroPesajeBascula({
    required this.idRegistro,
  });
  final String idRegistro;
  @override
  List<Object> get props => [
        idRegistro,
      ];
}
