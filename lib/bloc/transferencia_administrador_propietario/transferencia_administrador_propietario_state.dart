part of 'transferencia_administrador_propietario_bloc.dart';
class TransferenciaAdministradorState extends Equatable {
  final bool isWorking;
  final String error;
  final String msj;
  final String coleccion;
  final String idFuncionBackend;
  final Map<String, dynamic> esquema;
  final List<Map<String, dynamic>> lstData;
  final List<Map<String, dynamic>> listaIdCantidadParaTransferencia;
  final String idPropietario;
  final String idAdministrador;
  final String producto;
  final String estadoPrcesamiento;
  final double cantidadTotal;
  final String fechaMenosAntigua;
  final String fDesde;
  final String fHasta;
  final Map<String, dynamic> data;
  final List<String> lstOrigen;
  final TipoTransferencia tipoTransferencia;
  final PaginadoModel paginado;
  final String accion;
  final Map<String, bool> isWorkingAccion;
  final ColeccionObjBox dataAtomica;
  final String filtroProcesoSeleccionado;
  final String filtroProductoSeleccionado;
  final Map<String, dynamic> filtrosActivos;
  TransferenciaAdministradorState({
    this.isWorking = false,
    this.error = '',
    this.msj = '',
    this.coleccion = '',
    this.idFuncionBackend = '',
    this.esquema = const {},
    this.lstData = const [],
    this.listaIdCantidadParaTransferencia = const [],
    this.idPropietario = '',
    this.idAdministrador = '',
    this.producto = '',
    this.estadoPrcesamiento = '',
    this.cantidadTotal = 0,
    this.fechaMenosAntigua = '',
    this.fDesde = '',
    this.fHasta = '',
    this.data = const {},
    this.lstOrigen = const [],
    this.paginado =
        const PaginadoModel(coleccion: Environment.coleccionTransaccion),
    this.accion = '',
    this.tipoTransferencia = TipoTransferencia.administrador,
    this.isWorkingAccion = const {
      TransferenciaAdministradorBloc.blocOnInitTransferenciaAdministrador:
          false,
      TransferenciaAdministradorBloc.blocOnNuevaTransaccionTransferencia: false,
      TransferenciaAdministradorBloc.blocOnObtenerTransaccionesDestino: false,
      TransferenciaAdministradorBloc.blocOnEstableceIdsOrigenNuevoAdministrador:
          false,
      TransferenciaAdministradorBloc
          .blocOnValidaTransferenciaAdministradorDestino: false,
      TransferenciaAdministradorBloc.blocOnGuardaTransferenciaAdministrador:
          false,
    },
    this.filtroProcesoSeleccionado = '',
    this.filtroProductoSeleccionado = '',
    this.filtrosActivos = const {},
    ColeccionObjBox? dataAtomica,
  }) : dataAtomica = dataAtomica ?? ColeccionObjBox();
  TransferenciaAdministradorState copyWith({
    bool? isWorking,
    String? error,
    String? msj,
    String? coleccion,
    String? idFuncionBackend,
    Map<String, dynamic>? esquema,
    List<Map<String, dynamic>>? lstData,
    String? fDesde,
    String? fHasta,
    List<Map<String, dynamic>>? listaIdCantidadParaTransferencia,
    String? idPropietario,
    String? idAdministrador,
    String? producto,
    String? estadoPrcesamiento,
    double? cantidadTotal,
    String? fechaMenosAntigua,
    Map<String, dynamic>? data,
    List<String>? lstOrigen,
    PaginadoModel? paginado,
    String? accion,
    Map<String, bool>? isWorkingAccion,
    TipoTransferencia? tipoTransferencia,
    ColeccionObjBox? dataAtomica,
    String? filtroProcesoSeleccionado,
    String? filtroProductoSeleccionado,
    Map<String, dynamic>? filtrosActivos,
  }) {
    return TransferenciaAdministradorState(
      isWorking: isWorking ?? this.isWorking,
      error: error ?? this.error,
      msj: msj ?? this.msj,
      coleccion: coleccion ?? this.coleccion,
      idFuncionBackend: idFuncionBackend ?? this.idFuncionBackend,
      esquema: esquema ?? this.esquema,
      lstData: lstData ?? this.lstData,
      fDesde: fDesde ?? this.fDesde,
      fHasta: fHasta ?? this.fHasta,
      fechaMenosAntigua: fechaMenosAntigua ?? this.fechaMenosAntigua,
      data: data ?? this.data,
      lstOrigen: lstOrigen ?? this.lstOrigen,
      listaIdCantidadParaTransferencia: listaIdCantidadParaTransferencia ??
          this.listaIdCantidadParaTransferencia,
      idPropietario: idPropietario ?? this.idPropietario,
      idAdministrador: idAdministrador ?? this.idAdministrador,
      producto: producto ?? this.producto,
      estadoPrcesamiento: estadoPrcesamiento ?? this.estadoPrcesamiento,
      cantidadTotal: cantidadTotal ?? this.cantidadTotal,
      paginado: paginado ?? this.paginado,
      accion: accion ?? this.accion,
      tipoTransferencia: tipoTransferencia ?? this.tipoTransferencia,
      isWorkingAccion: isWorkingAccion ?? this.isWorkingAccion,
      dataAtomica: dataAtomica ?? this.dataAtomica,
      filtroProcesoSeleccionado:
          filtroProcesoSeleccionado ?? this.filtroProcesoSeleccionado,
      filtroProductoSeleccionado:
          filtroProductoSeleccionado ?? this.filtroProductoSeleccionado,
      filtrosActivos: filtrosActivos ?? this.filtrosActivos,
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
        listaIdCantidadParaTransferencia,
        idPropietario,
        idAdministrador,
        producto,
        estadoPrcesamiento,
        cantidadTotal,
        fechaMenosAntigua,
        data,
        lstOrigen,
        paginado,
        accion,
        isWorkingAccion,
        dataAtomica,
        tipoTransferencia,
        filtroProcesoSeleccionado,
        filtroProductoSeleccionado,
        filtrosActivos,
      ];
}
