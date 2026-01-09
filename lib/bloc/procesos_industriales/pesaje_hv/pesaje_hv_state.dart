part of 'pesaje_hv_bloc.dart';
class PesajeHvState extends Equatable {
  final bool isWorking;
  final String error;
  final String msj;
  final String coleccion;
  final String idFuncionBackend;
  final Map<String, dynamic> esquema;
  final List<Map<String, dynamic>> lstData;
  final List<Map<String, dynamic>> listaIdCantidadParaPesajeHv;
  final List<Map<String, dynamic>> listaIdQR;
  final List<String> listaQRLeidos;
  final String fDesde;
  final String fHasta;
  final PerfilUsuario perfilUsuario;
  final String idUsuario;
  final double cantidadTotal;
  final String fechaMenosAntigua;
  final Map<String, dynamic> data;
  final PaginadoModel paginado;
  final String accion;
  final Map<String, bool> isWorkingAccion;
  final ColeccionObjBox dataAtomica;
  PesajeHvState({
    this.isWorking = false,
    this.error = '',
    this.msj = '',
    this.coleccion = '',
    this.idFuncionBackend = '',
    this.esquema = const {},
    this.lstData = const [],
    this.fDesde = '',
    this.fHasta = '',
    this.perfilUsuario = PerfilUsuario.ninguno,
    this.idUsuario = '',
    this.listaIdCantidadParaPesajeHv = const [],
    this.listaIdQR = const [],
    this.listaQRLeidos = const [],
    this.fechaMenosAntigua = '',
    this.cantidadTotal = 0,
    this.data = const {},
    this.paginado =
        const PaginadoModel(coleccion: Environment.coleccionTransaccion),
    this.accion = '',
    this.isWorkingAccion = const {
      PesajeHvBloc.blocOnInitPesajeHv: false,
      PesajeHvBloc.blocOnNuevoPesajeHv: false,
      PesajeHvBloc.blocOnObtenerPesajeHv: false,
      PesajeHvBloc.blocOnEstableceIdsOrigenNuevoPesajeHv: false,
      PesajeHvBloc.blocOnValidaPesajeHv: false,
      PesajeHvBloc.blocOnGuardarPesajeHv: false,
      PesajeHvBloc.blocOnAgregaLoteQR: false,
    },
    ColeccionObjBox? dataAtomica,
  }) : dataAtomica = dataAtomica ?? ColeccionObjBox();
  PesajeHvState copyWith({
    bool? isWorking,
    String? error,
    String? msj,
    String? coleccion,
    String? idFuncionBackend,
    Map<String, dynamic>? esquema,
    List<Map<String, dynamic>>? lstData,
    String? fDesde,
    String? fHasta,
    String? idUsuario,
    PerfilUsuario? perfilUsuario,
    List<Map<String, dynamic>>? listaIdCantidadParaPesajeHv,
    List<Map<String, dynamic>>? listaIdQR,
    List<String>? listaQRLeidos,
    double? cantidadTotal,
    String? fechaMenosAntigua,
    Map<String, dynamic>? data,
    Map<String, dynamic>? secadero,
    Map<String, dynamic>? deposito,
    PaginadoModel? paginado,
    String? accion,
    Map<String, bool>? isWorkingAccion,
    ColeccionObjBox? dataAtomica,
  }) {
    return PesajeHvState(
      isWorking: isWorking ?? this.isWorking,
      error: error ?? this.error,
      msj: msj ?? this.msj,
      coleccion: coleccion ?? this.coleccion,
      idFuncionBackend: idFuncionBackend ?? this.idFuncionBackend,
      esquema: esquema ?? this.esquema,
      lstData: lstData ?? this.lstData,
      fDesde: fDesde ?? this.fDesde,
      fHasta: fHasta ?? this.fHasta,
      idUsuario: idUsuario ?? this.idUsuario,
      perfilUsuario: perfilUsuario ?? this.perfilUsuario,
      listaIdCantidadParaPesajeHv:
          listaIdCantidadParaPesajeHv ?? this.listaIdCantidadParaPesajeHv,
      listaIdQR: listaIdQR ?? this.listaIdQR,
      listaQRLeidos: listaQRLeidos ?? this.listaQRLeidos,
      cantidadTotal: cantidadTotal ?? this.cantidadTotal,
      data: data ?? this.data,
      fechaMenosAntigua: fechaMenosAntigua ?? this.fechaMenosAntigua,
      paginado: paginado ?? this.paginado,
      accion: accion ?? this.accion,
      isWorkingAccion: isWorkingAccion ?? this.isWorkingAccion,
      dataAtomica: dataAtomica ?? this.dataAtomica,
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
        perfilUsuario,
        listaIdCantidadParaPesajeHv,
        listaIdQR,
        listaQRLeidos,
        cantidadTotal,
        fechaMenosAntigua,
        data,
        paginado,
        accion,
        isWorkingAccion,
        dataAtomica,
        idUsuario,
      ];
}
