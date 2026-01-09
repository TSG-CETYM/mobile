part of 'liquidacion_bloc.dart';
class LiquidacionState extends Equatable {
  final bool isWorking;
  final String error;
  final String msj;
  final String coleccion;
  final String idFuncionBackend;
  final Map<String, dynamic> esquema;
  final List<Map<String, dynamic>> lstTransaccionVenta;
  final Map<String, dynamic> usuarioAuth;
  final List<String> lstIdVendedor;
  final String fDesde;
  final String fHasta;
  final PaginadoModel paginado;
  final String accion;
  final Map<String, bool> isWorkingAccion;
  const LiquidacionState({
    this.isWorking = false,
    this.error = '',
    this.msj = '',
    this.coleccion = '',
    this.idFuncionBackend = '',
    this.esquema = const <String, dynamic>{},
    this.lstTransaccionVenta = const [],
    this.usuarioAuth = const <String, dynamic>{},
    this.lstIdVendedor = const [],
    this.fDesde = '',
    this.fHasta = '',
    this.paginado = const PaginadoModel(
      coleccion: Environment.coleccionTransaccionVenta,
    ),
    this.accion = '',
    this.isWorkingAccion = const {
      LiquidacionBloc.blocOnInitLiquidacion: false,
      LiquidacionBloc.blocOnObtenerTransaccionesVentaSinLiquidar: false,
      LiquidacionBloc.blocOnGenerarLiquidacion: false,
      LiquidacionBloc.blocOnSeleccionarVendedor: false,
      LiquidacionBloc.blocOnExportarLiquidacionesCSV: false,
    },
  });
  LiquidacionState copyWith({
    bool? isWorking,
    String? error,
    String? msj,
    String? coleccion,
    String? idFuncionBackend,
    String? fDesde,
    String? fHasta,
    Map<String, dynamic>? esquema,
    List<Map<String, dynamic>>? lstTransaccionVenta,
    Map<String, dynamic>? usuarioAuth,
    List<String>? lstIdVendedor,
    PaginadoModel? paginado,
    String? accion,
    Map<String, bool>? isWorkingAccion,
  }) {
    return LiquidacionState(
      isWorking: isWorking ?? this.isWorking,
      error: error ?? this.error,
      msj: msj ?? this.msj,
      coleccion: coleccion ?? this.coleccion,
      idFuncionBackend: idFuncionBackend ?? this.idFuncionBackend,
      esquema: esquema ?? this.esquema,
      lstTransaccionVenta: lstTransaccionVenta ?? this.lstTransaccionVenta,
      usuarioAuth: usuarioAuth ?? this.usuarioAuth,
      lstIdVendedor: lstIdVendedor ?? this.lstIdVendedor,
      paginado: paginado ?? this.paginado,
      fDesde: fDesde ?? this.fDesde,
      fHasta: fHasta ?? this.fHasta,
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
    idFuncionBackend,
    esquema,
    lstTransaccionVenta,
    usuarioAuth,
    lstIdVendedor,
    fDesde,
    fHasta,
    paginado,
    accion,
    isWorkingAccion,
  ];
}
