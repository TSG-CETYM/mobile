part of 'pesaje_hv_bloc.dart';
sealed class PesajeHvEvent extends Equatable {
  const PesajeHvEvent();
  @override
  List<Object> get props => [];
}
class OnInitPesajeHv extends PesajeHvEvent {
  const OnInitPesajeHv();
  @override
  List<Object> get props => [];
}
class OnNuevoPesajeHv extends PesajeHvEvent {
  const OnNuevoPesajeHv({
    required this.usuarioAuth,
    this.idRegistroPesaje,
  });
  final Map<String, dynamic> usuarioAuth;
  final String? idRegistroPesaje;
  @override
  List<Object> get props => [
        usuarioAuth,
        idRegistroPesaje ?? '',
      ];
}
class OnObtenerPesajeHv extends PesajeHvEvent {
  final CriterioPeticion criterio;
  final AvanPage avanPage;
  final Map<String, dynamic> params;
  final PerfilUsuario perfilUsuario;
  final String idUsuario;
  const OnObtenerPesajeHv({
    required this.criterio,
    required this.avanPage,
    required this.params,
    required this.perfilUsuario,
    required this.idUsuario,
  });
  @override
  List<Object> get props => [
        criterio,
        avanPage,
        params,
        perfilUsuario,
        idUsuario,
      ];
}
class OnFiltrarPorFecha extends PesajeHvEvent {
  final String fdesde;
  final String fhasta;
  const OnFiltrarPorFecha({
    required this.fdesde,
    required this.fhasta,
  });
  @override
  List<Object> get props => [fdesde, fhasta];
}
class OnEstableceIdsOrigenNuevoPesajeHv extends PesajeHvEvent {
  final List<Map<String, dynamic>> listaIdCantidadParaPesajeHv;
  const OnEstableceIdsOrigenNuevoPesajeHv({
    required this.listaIdCantidadParaPesajeHv,
  });
  @override
  List<Object> get props => [
        listaIdCantidadParaPesajeHv,
      ];
}
class OnValidaPesajeHv extends PesajeHvEvent {
  final Map<String, dynamic> data;
  final Map<String, dynamic> streamValue;
  final Map<String, CampoEsquema> streamCampoValue;
  const OnValidaPesajeHv({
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
class OnGuardarPesajeHv extends PesajeHvEvent {
  const OnGuardarPesajeHv();
  @override
  List<Object> get props => [];
}
class OnAgregaLoteQR extends PesajeHvEvent {
  final String qrCode;
  const OnAgregaLoteQR(this.qrCode);
  @override
  List<Object> get props => [qrCode];
}
