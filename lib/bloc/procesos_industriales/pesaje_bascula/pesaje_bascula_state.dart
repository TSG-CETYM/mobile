part of 'pesaje_bascula_bloc.dart';
class PesajeBasculaState extends Equatable {
  final bool isWorking;
  final String error;
  final String msj;
  final String coleccion;
  final String idFuncionBackend;
  final String idRegistroPesaje;
  final Map<String, dynamic> esquema;
  final Map<String, dynamic> esquemaOriginal;
  final Map<String, dynamic> data;
  final List<Map<String, dynamic>> lstData;
  final PerfilUsuario perfilUsuario;
  final String idUsuario;
  final PaginadoModel paginado;
  final String accion;
  final Map<String, bool> isWorkingAccion;
  final ColeccionObjBox dataAtomica;
  final bool establecePesajeHV;
  final List<Map<String, dynamic>> historialData;
  final Map<String, dynamic> filtros;
  final bool isObtieneHistorial;
  final Uint8List? reporteCsvHistorial;
  PesajeBasculaState({
    this.isWorking = false,
    this.error = '',
    this.msj = '',
    this.coleccion = '',
    this.idFuncionBackend = '',
    this.idRegistroPesaje = '',
    this.esquema = const {},
    this.esquemaOriginal = const {},
    this.lstData = const [],
    this.perfilUsuario = PerfilUsuario.ninguno,
    this.idUsuario = '',
    this.data = const {},
    this.paginado =
        const PaginadoModel(coleccion: Environment.coleccionRegistroPesaje),
    this.accion = '',
    this.isWorkingAccion = const {
      PesajeBasculaBloc.blocOnInitPesajeBascula: false,
      PesajeBasculaBloc.blocOnNuevoPesajeBascula: false,
      PesajeBasculaBloc.blocOnObtenerPesajeBascula: false,
      PesajeBasculaBloc.blocOnEstableceTaraPesajeBascula: false,
      PesajeBasculaBloc.blocOnGuardarPesajeBascula: false,
    },
    ColeccionObjBox? dataAtomica,
    this.establecePesajeHV = false,
    this.historialData = const [],
    this.filtros = const {},
    this.isObtieneHistorial = false,
    this.reporteCsvHistorial,
  }) : dataAtomica = dataAtomica ?? ColeccionObjBox();
  PesajeBasculaState copyWith({
    bool? isWorking,
    String? error,
    String? msj,
    String? coleccion,
    String? idFuncionBackend,
    String? idRegistroPesaje,
    Map<String, dynamic>? esquema,
    Map<String, dynamic>? esquemaOriginal,
    List<Map<String, dynamic>>? lstData,
    String? idUsuario,
    PerfilUsuario? perfilUsuario,
    Map<String, dynamic>? data,
    PaginadoModel? paginado,
    String? accion,
    Map<String, bool>? isWorkingAccion,
    ColeccionObjBox? dataAtomica,
    bool? establecePesajeHV,
    List<Map<String, dynamic>>? historialData,
    Map<String, dynamic>? filtros,
    bool? isObtieneHistorial,
    Uint8List? reporteCsvHistorial,
  }) {
    return PesajeBasculaState(
      isWorking: isWorking ?? this.isWorking,
      error: error ?? this.error,
      msj: msj ?? this.msj,
      coleccion: coleccion ?? this.coleccion,
      idFuncionBackend: idFuncionBackend ?? this.idFuncionBackend,
      idRegistroPesaje: idRegistroPesaje ?? this.idRegistroPesaje,
      esquema: esquema ?? this.esquema,
      esquemaOriginal: esquemaOriginal ?? this.esquemaOriginal,
      lstData: lstData ?? this.lstData,
      idUsuario: idUsuario ?? this.idUsuario,
      perfilUsuario: perfilUsuario ?? this.perfilUsuario,
      data: data ?? this.data,
      paginado: paginado ?? this.paginado,
      accion: accion ?? this.accion,
      isWorkingAccion: isWorkingAccion ?? this.isWorkingAccion,
      dataAtomica: dataAtomica ?? this.dataAtomica,
      establecePesajeHV: establecePesajeHV ?? this.establecePesajeHV,
      historialData: historialData ?? this.historialData,
      filtros: filtros ?? this.filtros,
      isObtieneHistorial: isObtieneHistorial ?? this.isObtieneHistorial,
      reporteCsvHistorial: reporteCsvHistorial ?? this.reporteCsvHistorial,
    );
  }
  @override
  List<Object> get props => [
        isWorking,
        error,
        msj,
        coleccion,
        idFuncionBackend,
        idRegistroPesaje,
        esquema,
        esquemaOriginal,
        lstData,
        idUsuario,
        perfilUsuario,
        data,
        paginado,
        accion,
        isWorkingAccion,
        dataAtomica,
        establecePesajeHV,
        historialData,
        filtros,
        isObtieneHistorial,
      ];
}
