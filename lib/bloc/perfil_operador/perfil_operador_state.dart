part of 'perfil_operador_bloc.dart';
class PerfilOperadorState extends Equatable {
  final bool isWorking;
  final String error;
  final String msj;
  final Map<String, dynamic> esquemaUsuario;
  final Map<String, dynamic> data;
  final List<Map<String, dynamic>> perfiles;
  final List<Map<String, dynamic>> dataActividadVinculadasATM;
  final List<Map<String, dynamic>> actividadesVinculadaCETYM;
  final Map<String, dynamic> esquemaDocumentos;
  final Map<String, dynamic> dataDocumentos;
  final TipoImagen tipoImagen;
  final bool permiteCambiarActividadPrincipal;
  final String accion;
  final Map<String, bool> isWorkingAccion;
  final Map<String, dynamic> esquemaActividadesVinculadas;
  final String coleccion;
  final TipoPersona tipoPersona;
  final int contidadEnviosMail;
  final int timeStampEnvio;
  const PerfilOperadorState({
    this.isWorking = false,
    this.error = '',
    this.msj = '',
    this.esquemaUsuario = const {},
    this.data = const {},
    this.perfiles = const [],
    this.accion = '',
    this.dataActividadVinculadasATM = const [],
    this.actividadesVinculadaCETYM = const [],
    this.permiteCambiarActividadPrincipal = false,
    this.esquemaDocumentos = const {},
    this.dataDocumentos = const {},
    this.tipoImagen = TipoImagen.unknown,
    this.isWorkingAccion = const {
      PerfilOperadorBloc.blocOnEstablecePerfil: false,
      PerfilOperadorBloc.blocOnActualizaEstadoPerfil: false,
      PerfilOperadorBloc.blocOnValidaPerfil: false,
      PerfilOperadorBloc.blocOnGuardaPerfil: false,
      PerfilOperadorBloc.blocOnModificaEmailPerfil: false,
      PerfilOperadorBloc.blocOnValidaEmailPerfil: false,
      PerfilOperadorBloc.blocOnCambiaPasswordPerfil: false,
    },
    this.esquemaActividadesVinculadas = const {},
    this.coleccion = '',
    this.tipoPersona = TipoPersona.ninguno,
    this.contidadEnviosMail = 0,
    this.timeStampEnvio = 0,
  });
  PerfilOperadorState copyWith({
    bool? isWorking,
    String? error,
    String? msj,
    Map<String, dynamic>? esquemaUsuario,
    Map<String, dynamic>? data,
    List<Map<String, dynamic>>? perfiles,
    String? accion,
    Map<String, bool>? isWorkingAccion,
    Map<String, dynamic>? esquemaActividadesVinculadas,
    Map<String, dynamic>? dataDocumentos,
    Map<String, dynamic>? esquemaDocumentos,
    TipoImagen? tipoImagen,
    String? coleccion,
    TipoPersona? tipoPersona,
    int? contidadEnviosMail,
    int? timeStampEnvio,
    List<Map<String, dynamic>>? dataActividadVinculadasATM,
    List<Map<String, dynamic>>? actividadesVinculadaCETYM,
    bool? permiteCambiarActividadPrincipal,
  }) =>
      PerfilOperadorState(
        isWorking: isWorking ?? this.isWorking,
        error: error ?? this.error,
        msj: msj ?? this.msj,
        esquemaUsuario: esquemaUsuario ?? this.esquemaUsuario,
        data: data ?? this.data,
        perfiles: perfiles ?? this.perfiles,
        accion: accion ?? this.accion,
        isWorkingAccion: isWorkingAccion ?? this.isWorkingAccion,
        esquemaActividadesVinculadas:
            esquemaActividadesVinculadas ?? this.esquemaActividadesVinculadas,
        dataDocumentos: dataDocumentos ?? this.dataDocumentos,
        tipoImagen: tipoImagen ?? this.tipoImagen,
        esquemaDocumentos: esquemaDocumentos ?? this.esquemaDocumentos,
        coleccion: coleccion ?? this.coleccion,
        tipoPersona: tipoPersona ?? this.tipoPersona,
        contidadEnviosMail: contidadEnviosMail ?? this.contidadEnviosMail,
        timeStampEnvio: timeStampEnvio ?? this.timeStampEnvio,
        dataActividadVinculadasATM:
            dataActividadVinculadasATM ?? this.dataActividadVinculadasATM,
        actividadesVinculadaCETYM:
            actividadesVinculadaCETYM ?? this.actividadesVinculadaCETYM,
        permiteCambiarActividadPrincipal: permiteCambiarActividadPrincipal ??
            this.permiteCambiarActividadPrincipal,
      );
  @override
  List<Object> get props => [
        isWorking,
        error,
        msj,
        esquemaUsuario,
        data,
        perfiles,
        accion,
        isWorkingAccion,
        esquemaActividadesVinculadas,
        dataDocumentos,
        tipoImagen,
        esquemaDocumentos,
        coleccion,
        tipoPersona,
        contidadEnviosMail,
        timeStampEnvio,
        dataActividadVinculadasATM,
        actividadesVinculadaCETYM,
        permiteCambiarActividadPrincipal,
      ];
}
