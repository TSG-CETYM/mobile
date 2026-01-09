part of 'mis_transacciones_bloc.dart';
class MisTransaccionesState extends Equatable {
  final bool isWorking;
  final String error;
  final String msj;
  final String coleccion;
  final String coleccionLiquidacion;
  final Map<String, dynamic> esquema;
  final List<Map<String, dynamic>> lstData;
  final Map<String, dynamic> esquemaLiquidacion;
  final List<Map<String, dynamic>> liquidaciones;
  final Map<String, dynamic> usuarioAuth;
  final PasoActual pasoActual;
  final List<Map<String, dynamic>> lstDataGeneral;
  final Map<String, dynamic> filtrosActivos;
  final List<GroupSlice> legend;
  final Map<String, dynamic> lstDepositos;
  final List<Map<String, dynamic>> lstLotes;
  final List<Temporalidad> temporalidades;
  final Temporalidad temporalidadSeleccionada;
  final int totalRegistros;
  final PaginadoModel paginado;
  final PaginadoModel paginadoLiquidacion;
  final String fDesde;
  final String fHasta;
  final String accion;
  final Map<String, bool> isWorkingAccion;
  const MisTransaccionesState({
    this.isWorking = false,
    this.error = '',
    this.msj = '',
    this.coleccion = '',
    this.coleccionLiquidacion = '',
    this.fDesde = '',
    this.fHasta = '',
    this.esquema = const {},
    this.esquemaLiquidacion = const {},
    this.lstData = const [],
    this.liquidaciones = const [],
    this.usuarioAuth = const {},
    this.pasoActual = PasoActual.general,
    this.temporalidadSeleccionada = Temporalidad.anual,
    this.temporalidades = const [],
    this.lstDepositos = const {},
    this.lstLotes = const [],
    this.legend = const [],
    this.filtrosActivos = const {},
    this.lstDataGeneral = const [],
    this.totalRegistros = 0,
    this.paginado = const PaginadoModel(
      coleccion: Environment.coleccionTransaccion,
    ),
    this.paginadoLiquidacion = const PaginadoModel(
      coleccion: Environment.coleccionLiquidacion,
    ),
    this.accion = '',
    this.isWorkingAccion = const {
      MisTransaccionesBloc.blocOnInitMisTransacciones: false,
      MisTransaccionesBloc.blocOnObtenerMisTransacciones: false,
      MisTransaccionesBloc.blocOnObtenerMisLiquidaciones: false,
      MisTransaccionesBloc.blocOnEliminarTransaccion: false,
    },
  });
  MisTransaccionesState copyWith({
    bool? isWorking,
    String? error,
    String? msj,
    String? coleccion,
    String? coleccionLiquidacion,
    String? fDesde,
    String? fHasta,
    Map<String, dynamic>? esquema,
    Map<String, dynamic>? esquemaLiquidacion,
    List<Map<String, dynamic>>? lstData,
    List<Map<String, dynamic>>? liquidaciones,
    Map<String, dynamic>? usuarioAuth,
    PaginadoModel? paginado,
    PaginadoModel? paginadoLiquidacion,
    Map<String, dynamic>? lstDepositos,
    List<Map<String, dynamic>>? lstLotes,
    List<GroupSlice>? legend,
    Map<String, dynamic>? filtrosActivos,
    PasoActual? pasoActual,
    List<Temporalidad>? temporalidades,
    Temporalidad? temporalidadSeleccionada,
    int? totalRegistros,
    List<Map<String, dynamic>>? lstDataGeneral,
    String? accion,
    Map<String, bool>? isWorkingAccion,
  }) {
    return MisTransaccionesState(
      isWorking: isWorking ?? this.isWorking,
      error: error ?? this.error,
      msj: msj ?? this.msj,
      coleccion: coleccion ?? this.coleccion,
      coleccionLiquidacion: coleccionLiquidacion ?? this.coleccionLiquidacion,
      fDesde: fDesde ?? this.fDesde,
      fHasta: fHasta ?? this.fHasta,
      esquema: esquema ?? this.esquema,
      esquemaLiquidacion: esquemaLiquidacion ?? this.esquemaLiquidacion,
      lstData: lstData ?? this.lstData,
      liquidaciones: liquidaciones ?? this.liquidaciones,
      usuarioAuth: usuarioAuth ?? this.usuarioAuth,
      paginado: paginado ?? this.paginado,
      paginadoLiquidacion: paginadoLiquidacion ?? this.paginadoLiquidacion,
      accion: accion ?? this.accion,
      lstDepositos: lstDepositos ?? this.lstDepositos,
      lstLotes: lstLotes ?? this.lstLotes,
      legend: legend ?? this.legend,
      filtrosActivos: filtrosActivos ?? this.filtrosActivos,
      pasoActual: pasoActual ?? this.pasoActual,
      totalRegistros: totalRegistros ?? this.totalRegistros,
      lstDataGeneral: lstDataGeneral ?? this.lstDataGeneral,
      isWorkingAccion: isWorkingAccion ?? this.isWorkingAccion,
      temporalidades: temporalidades ?? this.temporalidades,
      temporalidadSeleccionada:
          temporalidadSeleccionada ?? this.temporalidadSeleccionada,
    );
  }
  @override
  List<Object> get props => [
    isWorking,
    error,
    msj,
    coleccion,
    coleccionLiquidacion,
    esquema,
    esquemaLiquidacion,
    lstData,
    lstDepositos,
    lstLotes,
    legend,
    fDesde,
    fHasta,
    filtrosActivos,
    pasoActual,
    totalRegistros,
    temporalidadSeleccionada,
    temporalidades,
    lstDataGeneral,
    liquidaciones,
    usuarioAuth,
    paginado,
    paginadoLiquidacion,
    accion,
    isWorkingAccion,
  ];
}
