part of 'sapeco_secado_canchado_bloc.dart';
class SapecoSecadoCanchadoState extends Equatable {
  final bool isWorking;
  final String error;
  final String msj;
  final String coleccion;
  final String idFuncionBackend;
  final Map<String, dynamic> esquema;
  final List<Map<String, dynamic>> lstData;
  final String fDesde;
  final String fHasta;
  final List<Map<String, dynamic>> listaIdCantidadParaPesajeYMC;
  final double cantidadTotal;
  final String fechaMenosAntigua;
  final Map<String, dynamic> data;
  final List<String> lstOrigen;
  final PaginadoModel paginado;
  final String accion;
  final Map<String, bool> isWorkingAccion;
  final ColeccionObjBox dataAtomica;
  final bool isWorkingContinuo;
  SapecoSecadoCanchadoState({
    this.isWorking = false,
    this.error = '',
    this.msj = '',
    this.coleccion = '',
    this.idFuncionBackend = '',
    this.esquema = const {},
    this.lstData = const [],
    this.fDesde = '',
    this.fHasta = '',
    this.listaIdCantidadParaPesajeYMC = const [],
    this.cantidadTotal = 0,
    this.fechaMenosAntigua = '',
    this.data = const {},
    this.lstOrigen = const [],
    this.paginado = const PaginadoModel(
      coleccion: Environment.coleccionTransaccion,
    ),
    this.accion = '',
    this.isWorkingAccion = const {
      SapecoSecadoCanchadoBloc.blocOnInitSapecoSecadoCanchado: false,
      SapecoSecadoCanchadoBloc.blocOnNuevaTransaccionYMCSapecoSecadoCanchado:
          false,
      SapecoSecadoCanchadoBloc.blocOnEstableceSecaderoSapecoSecadoCanchado:
          false,
      SapecoSecadoCanchadoBloc.blocOnObtenerSecaderoSapecoSecadoCanchado: false,
      SapecoSecadoCanchadoBloc
              .blocOnEstableceIdsOrigenNuevaTransaccionYMCSapecoSecadoCanchado:
          false,
      SapecoSecadoCanchadoBloc.blocOnValidaSapecoSecadoCanchado: false,
      SapecoSecadoCanchadoBloc.blocOnGuardarSapecoSecadoCanchado: false,
      SapecoSecadoCanchadoBloc.blocOnFinalizaIsWorkingContinuoSecadoCanchado:
          false,
    },
    ColeccionObjBox? dataAtomica,
    this.isWorkingContinuo = false,
  }) : dataAtomica = dataAtomica ?? ColeccionObjBox();
  SapecoSecadoCanchadoState copyWith({
    bool? isWorking,
    String? error,
    String? msj,
    String? coleccion,
    String? idFuncionBackend,
    String? fDesde,
    String? fHasta,
    Map<String, dynamic>? esquema,
    List<Map<String, dynamic>>? lstData,
    List<Map<String, dynamic>>? listaIdCantidadParaPesajeYMC,
    double? cantidadTotal,
    String? fechaMenosAntigua,
    Map<String, dynamic>? data,
    List<String>? lstOrigen,
    PaginadoModel? paginado,
    String? accion,
    Map<String, bool>? isWorkingAccion,
    ColeccionObjBox? dataAtomica,
    bool? isWorkingContinuo,
  }) {
    return SapecoSecadoCanchadoState(
      isWorking: isWorking ?? this.isWorking,
      error: error ?? this.error,
      msj: msj ?? this.msj,
      coleccion: coleccion ?? this.coleccion,
      idFuncionBackend: idFuncionBackend ?? this.idFuncionBackend,
      esquema: esquema ?? this.esquema,
      lstData: lstData ?? this.lstData,
      fDesde: fDesde ?? this.fDesde,
      fHasta: fHasta ?? this.fHasta,
      listaIdCantidadParaPesajeYMC:
          listaIdCantidadParaPesajeYMC ?? this.listaIdCantidadParaPesajeYMC,
      cantidadTotal: cantidadTotal ?? this.cantidadTotal,
      fechaMenosAntigua: fechaMenosAntigua ?? this.fechaMenosAntigua,
      data: data ?? this.data,
      lstOrigen: lstOrigen ?? this.lstOrigen,
      paginado: paginado ?? this.paginado,
      accion: accion ?? this.accion,
      isWorkingAccion: isWorkingAccion ?? this.isWorkingAccion,
      dataAtomica: dataAtomica ?? this.dataAtomica,
      isWorkingContinuo: isWorkingContinuo ?? this.isWorkingContinuo,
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
    fDesde,
    fHasta,
    listaIdCantidadParaPesajeYMC,
    cantidadTotal,
    fechaMenosAntigua,
    data,
    lstOrigen,
    paginado,
    accion,
    isWorkingAccion,
    dataAtomica,
    isWorkingContinuo,
  ];
}
