part of 'molienda_bloc.dart';
class MoliendaState extends Equatable {
  final bool isWorking;
  final String error;
  final String msj;
  final String coleccion;
  final String idFuncionBackend;
  final Map<String, dynamic> esquema;
  final List<Map<String, dynamic>> lstData;
  final List<Map<String, dynamic>> listaIdCantidadParaMolienda;
  final double cantidadTotal;
  final String idPropietario;
  final String fechaMenosAntigua;
  final Map<String, dynamic> data;
  final List<String> lstOrigen;
  final PaginadoModel paginado;
  final String accion;
  final Map<String, bool> isWorkingAccion;
  final ColeccionObjBox dataAtomica;
  final String fDesde;
  final String fHasta;
  MoliendaState({
    this.isWorking = false,
    this.error = '',
    this.msj = '',
    this.coleccion = '',
    this.idFuncionBackend = '',
    this.esquema = const {},
    this.lstData = const [],
    this.listaIdCantidadParaMolienda = const [],
    this.cantidadTotal = 0,
    this.idPropietario = '',
    this.fechaMenosAntigua = '',
    this.data = const {},
    this.lstOrigen = const [],
    this.paginado =
        const PaginadoModel(coleccion: Environment.coleccionTransaccion),
    this.accion = '',
    this.isWorkingAccion = const {
      MoliendaBloc.blocOnInitMolienda: false,
      MoliendaBloc.blocOnNuevoMolienda: false,
      MoliendaBloc.blocOnObtenerMolienda: false,
      MoliendaBloc.blocOnEstableceIdsOrigenNuevaTransaccionMolienda: false,
      MoliendaBloc.blocOnValidaMolienda: false,
      MoliendaBloc.blocOnGuardarMolienda: false,
    },
    ColeccionObjBox? dataAtomica,
    String? fDesde,
    String? fHasta,
  })  : dataAtomica = dataAtomica ?? ColeccionObjBox(),
        fDesde = fDesde ?? '',
        fHasta = fHasta ?? '';
  MoliendaState copyWith({
    bool? isWorking,
    String? error,
    String? msj,
    String? coleccion,
    String? idFuncionBackend,
    Map<String, dynamic>? esquema,
    List<Map<String, dynamic>>? lstData,
    List<Map<String, dynamic>>? listaIdCantidadParaMolienda,
    double? cantidadTotal,
    String? idPropietario,
    String? fechaMenosAntigua,
    Map<String, dynamic>? data,
    List<String>? lstOrigen,
    PaginadoModel? paginado,
    String? accion,
    Map<String, bool>? isWorkingAccion,
    ColeccionObjBox? dataAtomica,
    String? fDesde,
    String? fHasta,
  }) {
    return MoliendaState(
      isWorking: isWorking ?? this.isWorking,
      error: error ?? this.error,
      msj: msj ?? this.msj,
      coleccion: coleccion ?? this.coleccion,
      idFuncionBackend: idFuncionBackend ?? this.idFuncionBackend,
      esquema: esquema ?? this.esquema,
      lstData: lstData ?? this.lstData,
      listaIdCantidadParaMolienda:
          listaIdCantidadParaMolienda ?? this.listaIdCantidadParaMolienda,
      cantidadTotal: cantidadTotal ?? this.cantidadTotal,
      idPropietario: idPropietario ?? this.idPropietario,
      fechaMenosAntigua: fechaMenosAntigua ?? this.fechaMenosAntigua,
      data: data ?? this.data,
      lstOrigen: lstOrigen ?? this.lstOrigen,
      paginado: paginado ?? this.paginado,
      accion: accion ?? this.accion,
      isWorkingAccion: isWorkingAccion ?? this.isWorkingAccion,
      dataAtomica: dataAtomica ?? this.dataAtomica,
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
        listaIdCantidadParaMolienda,
        cantidadTotal,
        idPropietario,
        fechaMenosAntigua,
        data,
        lstOrigen,
        paginado,
        accion,
        isWorkingAccion,
        dataAtomica,
        fDesde,
        fHasta,
      ];
}
