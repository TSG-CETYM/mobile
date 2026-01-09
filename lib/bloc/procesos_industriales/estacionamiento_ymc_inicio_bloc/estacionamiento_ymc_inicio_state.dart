part of 'estacionamiento_ymc_inicio_bloc.dart';
class EstacionamientoYmcInicioState extends Equatable {
  final bool isWorking;
  final String error;
  final String msj;
  final String coleccion;
  final String idFuncionBackend;
  final Map<String, dynamic> esquema;
  final List<Map<String, dynamic>> lstData;
  final List<Map<String, dynamic>> listaIdCantidadParaEstacionado;
  final String idPropietario;
  final String fechaMenosAntigua;
  final Map<String, dynamic> data;
  final List<String> lstOrigen;
  final PaginadoModel paginado;
  final String accion;
  final Map<String, bool> isWorkingAccion;
  final ColeccionObjBox dataAtomica;
  final bool isWorkingContinuo;
  final String fDesde;
  final String fHasta;
  EstacionamientoYmcInicioState({
    this.isWorking = false,
    this.error = '',
    this.msj = '',
    this.coleccion = '',
    this.idFuncionBackend = '',
    this.esquema = const {},
    this.lstData = const [],
    this.listaIdCantidadParaEstacionado = const [],
    this.idPropietario = '',
    this.fechaMenosAntigua = '',
    this.data = const {},
    this.lstOrigen = const [],
    this.paginado =
        const PaginadoModel(coleccion: Environment.coleccionTransaccion),
    this.accion = '',
    this.isWorkingAccion = const {
      EstacionamientoYmcInicioBloc.blocOnInitEstacionamientoYmcInicio: false,
      EstacionamientoYmcInicioBloc.blocOnNuevoEstacionamientoYmcInicio: false,
      EstacionamientoYmcInicioBloc.blocOnObtenerEstacionamientoYmcInicio: false,
      EstacionamientoYmcInicioBloc
              .blocOnEstableceIdsOrigenNuevaTransaccionEstacionamientoYmcInicio:
          false,
      EstacionamientoYmcInicioBloc.blocOnValidaEstacionamientoYmcInicio: false,
      EstacionamientoYmcInicioBloc.blocOnGuardarEstacionamientoYmcInicio: false,
      EstacionamientoYmcInicioBloc.blocOnFinalizaIsWorkingContinuoYmcInicio:
          false,
    },
    ColeccionObjBox? dataAtomica,
    this.isWorkingContinuo = false,
    this.fDesde = '',
    this.fHasta = '',
  }) : dataAtomica = dataAtomica ?? ColeccionObjBox();
  EstacionamientoYmcInicioState copyWith({
    bool? isWorking,
    String? error,
    String? msj,
    String? coleccion,
    String? idFuncionBackend,
    Map<String, dynamic>? esquema,
    List<Map<String, dynamic>>? lstData,
    List<Map<String, dynamic>>? listaIdCantidadParaEstacionado,
    String? idPropietario,
    String? fechaMenosAntigua,
    Map<String, dynamic>? data,
    List<String>? lstOrigen,
    PaginadoModel? paginado,
    String? accion,
    Map<String, bool>? isWorkingAccion,
    ColeccionObjBox? dataAtomica,
    bool? isWorkingContinuo,
    String? fDesde,
    String? fHasta,
  }) {
    return EstacionamientoYmcInicioState(
      isWorking: isWorking ?? this.isWorking,
      error: error ?? this.error,
      msj: msj ?? this.msj,
      coleccion: coleccion ?? this.coleccion,
      idFuncionBackend: idFuncionBackend ?? this.idFuncionBackend,
      esquema: esquema ?? this.esquema,
      lstData: lstData ?? this.lstData,
      data: data ?? this.data,
      lstOrigen: lstOrigen ?? this.lstOrigen,
      listaIdCantidadParaEstacionado:
          listaIdCantidadParaEstacionado ?? this.listaIdCantidadParaEstacionado,
      idPropietario: idPropietario ?? this.idPropietario,
      fechaMenosAntigua: fechaMenosAntigua ?? this.fechaMenosAntigua,
      paginado: paginado ?? this.paginado,
      accion: accion ?? this.accion,
      isWorkingAccion: isWorkingAccion ?? this.isWorkingAccion,
      dataAtomica: dataAtomica ?? this.dataAtomica,
      isWorkingContinuo: isWorkingContinuo ?? this.isWorkingContinuo,
      fDesde: fDesde ?? this.fDesde,
      fHasta: fHasta ?? this.fHasta,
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
        lstData,
        listaIdCantidadParaEstacionado,
        idPropietario,
        fechaMenosAntigua,
        data,
        lstOrigen,
        paginado,
        accion,
        isWorkingAccion,
        dataAtomica,
        isWorkingContinuo,
        fDesde,
        fHasta,
      ];
}
