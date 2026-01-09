part of 'cosecha_hv_bloc.dart';
class CosechaHvState extends Equatable {
  final bool isWorking;
  final String error;
  final String msj;
  final String coleccion;
  final String idFuncionBackend;
  final Map<String, dynamic> esquema;
  final List<Map<String, dynamic>> lstOpcionesCosecha;
  final List<Map<String, dynamic>> lstData;
  final String keyData;
  final String valueKeyData;
  final Map<String, dynamic> data;
  final Map<String, dynamic> usuarioAuth;
  final String fDesde;
  final String fHasta;
  final PaginadoModel paginado;
  final String accion;
  final Map<String, bool> isWorkingAccion;
  final ColeccionObjBox dataAtomica;
  CosechaHvState({
    this.isWorking = false,
    this.error = '',
    this.msj = '',
    this.coleccion = '',
    this.idFuncionBackend = '',
    this.fDesde = '',
    this.fHasta = '',
    this.esquema = const {},
    this.lstOpcionesCosecha = const [
      {
        'opcion': 'Como productor',
        'descripcion':
            'Realizar una cosecha de hoja verde como productor primario',
        'imagePathActive': 'assets/productorp.png',
        'imagePathInactive': 'assets/productor_inactive.png',
        'perfilUsuario': 'PP',
        'estado': false,
      },
      {
        'opcion': 'Como secadero',
        'descripcion': 'Realizar una cosecha de hoja verde como secadero',
        'imagePathActive': 'assets/secadero.png',
        'imagePathInactive': 'assets/secadero_inactive.png',
        'perfilUsuario': 'SE',
        'estado': false,
      },
      {
        'opcion': 'Como prestador de servicio',
        'descripcion':
            'Realizar una cosecha de hoja verde como prestador de servicio',
        'imagePathActive': 'assets/prestadorservicio.png',
        'imagePathInactive': 'assets/prestador_inactive.png',
        'perfilUsuario': 'PS',
        'estado': false,
      },
    ],
    this.lstData = const [],
    this.keyData = '',
    this.valueKeyData = '',
    this.data = const {},
    this.usuarioAuth = const {},
    this.paginado =
        const PaginadoModel(coleccion: Environment.coleccionTransaccion),
    this.accion = '',
    this.isWorkingAccion = const {
      CosechaHvBloc.blocOnInitCosechaHv: false,
      CosechaHvBloc.blocOnObtenerMisTransaccionesHv: false,
      CosechaHvBloc.blocOnNuevaCosechaHvPP: false,
      CosechaHvBloc.blocOnNuevaCosechaHvPS: false,
      CosechaHvBloc.blocOnNuevaCosechaHvSE: false,
      CosechaHvBloc.blocOnValidaCosechaHv: false,
      CosechaHvBloc.blocOnGuardarCosechaHv: false,
    },
    ColeccionObjBox? dataAtomica,
  }) : dataAtomica = dataAtomica ?? ColeccionObjBox();
  CosechaHvState copyWith({
    bool? isWorking,
    String? error,
    String? msj,
    String? coleccion,
    String? idFuncionBackend,
    String? fDesde,
    String? fHasta,
    Map<String, dynamic>? esquema,
    List<Map<String, dynamic>>? lstOpcionesCosecha,
    List<Map<String, dynamic>>? lstData,
    String? keyData,
    String? valueKeyData,
    Map<String, dynamic>? data,
    Map<String, dynamic>? usuarioAuth,
    PaginadoModel? paginado,
    String? accion,
    Map<String, bool>? isWorkingAccion,
    ColeccionObjBox? dataAtomica,
  }) {
    return CosechaHvState(
      isWorking: isWorking ?? this.isWorking,
      error: error ?? this.error,
      msj: msj ?? this.msj,
      coleccion: coleccion ?? this.coleccion,
      fDesde: fDesde ?? this.fDesde,
      fHasta: fDesde ?? this.fHasta,
      idFuncionBackend: idFuncionBackend ?? this.idFuncionBackend,
      esquema: esquema ?? this.esquema,
      lstOpcionesCosecha: lstOpcionesCosecha ?? this.lstOpcionesCosecha,
      lstData: lstData ?? this.lstData,
      keyData: keyData ?? this.keyData,
      valueKeyData: valueKeyData ?? this.valueKeyData,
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
        fDesde,
        fHasta,
        lstOpcionesCosecha,
        lstData,
        keyData,
        valueKeyData,
        data,
        usuarioAuth,
        paginado,
        accion,
        isWorkingAccion,
        dataAtomica,
      ];
}
