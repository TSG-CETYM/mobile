part of 'inventario_inicial_bloc.dart';
class InventarioInicialState extends Equatable {
  final bool isWorking;
  final String error;
  final String msj;
  final String coleccion;
  final String idFuncionBackend;
  final Map<String, dynamic> esquema;
  final List<Map<String, dynamic>> lstOpcionesHabilitadas;
  final String idOpcionSeleccionada;
  final Map<String, dynamic> data;
  final Map<String, dynamic> usuarioAuth;
  final PaginadoModel paginado;
  final String accion;
  final Map<String, bool> isWorkingAccion;
  final ColeccionObjBox dataAtomica;
  InventarioInicialState({
    this.isWorking = false,
    this.error = '',
    this.msj = '',
    this.coleccion = '',
    this.idFuncionBackend = '',
    this.esquema = const <String, dynamic>{},
    this.lstOpcionesHabilitadas = const [
      {
        '_id': '1',
        'opcion': 'Yerba Mate Canchada',
        'producto': TipoProducto.yerbaMateCanchada,
        'estadoProcesamiento': ProcesosIndustriales.sapecadoSecadoCanchado,
        'keyProceso': Environment.transaccionKeySapecadoSecadoCanchado,
        'ruta': Gorouter.fichaYMCInicial,
        'estado': false,
      },
      {
        '_id': '2',
        'opcion': 'Yerba Mate Canchada en Proceso de Estacionado',
        'producto': TipoProducto.yerbaMateCanchada,
        'estadoProcesamiento': ProcesosIndustriales.estacionamientoInicio,
        'keyProceso': Environment.transaccionKeyEstacionamientoInicio,
        'ruta': Gorouter.fichaYMCPEInicial,
        'estado': false,
      },
      {
        '_id': '3',
        'opcion': 'Yerba Mate Estacionada',
        'producto': TipoProducto.yerbaMateEstacionada,
        'estadoProcesamiento': ProcesosIndustriales.estacionado,
        'keyProceso': Environment.transaccionKeyEstacionamientoFin,
        'ruta': Gorouter.fichaYMEInicial,
        'estado': false,
      },
      {
        '_id': '4',
        'opcion': 'Yerba Mate Molida',
        'producto': TipoProducto.yerbaMateMolida,
        'estadoProcesamiento': ProcesosIndustriales.molienda,
        'keyProceso': Environment.transaccionKeyMolienda,
        'ruta': Gorouter.fichaYMMInicial,
        'estado': false,
      },
      {
        '_id': '5',
        'opcion': 'Yerba Mate Fraccionada',
        'producto': TipoProducto.yerbaMateFraccionada,
        'estadoProcesamiento': ProcesosIndustriales.envasado,
        'keyProceso': Environment.transaccionKeyEnvasado,
        'ruta': Gorouter.fichaYMFInicial,
        'estado': false,
      },
    ],
    this.idOpcionSeleccionada = '',
    this.data = const <String, dynamic>{},
    this.usuarioAuth = const <String, dynamic>{},
    this.paginado =
        const PaginadoModel(coleccion: Environment.coleccionTransaccion),
    this.accion = '',
    this.isWorkingAccion = const {
      InventarioInicialBloc.blocOnInitInventarioInicial: false,
      InventarioInicialBloc.blocOnNuevaTransaccionInvetarioInicial: false,
      InventarioInicialBloc.blocOnValidaInvetarioInicial: false,
      InventarioInicialBloc.blocOnGuardarInvetarioInicial: false,
    },
    ColeccionObjBox? dataAtomica,
  }) : dataAtomica = dataAtomica ?? ColeccionObjBox();
  InventarioInicialState copyWith({
    bool? isWorking,
    String? error,
    String? msj,
    String? coleccion,
    String? idFuncionBackend,
    Map<String, dynamic>? esquema,
    List<Map<String, dynamic>>? lstOpcionesHabilitadas,
    String? idOpcionSeleccionada,
    Map<String, dynamic>? data,
    Map<String, dynamic>? usuarioAuth,
    PaginadoModel? paginado,
    String? accion,
    Map<String, bool>? isWorkingAccion,
    ColeccionObjBox? dataAtomica,
  }) {
    return InventarioInicialState(
      isWorking: isWorking ?? this.isWorking,
      error: error ?? this.error,
      msj: msj ?? this.msj,
      coleccion: coleccion ?? this.coleccion,
      idFuncionBackend: idFuncionBackend ?? this.idFuncionBackend,
      esquema: esquema ?? this.esquema,
      lstOpcionesHabilitadas:
          lstOpcionesHabilitadas ?? this.lstOpcionesHabilitadas,
      idOpcionSeleccionada: idOpcionSeleccionada ?? this.idOpcionSeleccionada,
      data: data ?? this.data,
      usuarioAuth: usuarioAuth ?? this.usuarioAuth,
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
        lstOpcionesHabilitadas,
        idOpcionSeleccionada,
        data,
        usuarioAuth,
        paginado,
        accion,
        isWorkingAccion,
        dataAtomica,
      ];
}
