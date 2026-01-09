part of 'registro_bloc.dart';
class RegistroState extends Equatable {
  final bool isWorking;
  final String error;
  final String msj;
  final String accion;
  final Map<String, bool> isWorkingAccion;
  final Map<String, dynamic> dataPersona;
  final Map<String, dynamic> dataActividadATM;
  final Map<String, dynamic> dataATM;
  final TipoPersona tipoPersona;
  final Map<String, dynamic> esquema;
  final List<Map<String, dynamic>> actividadesVinculadaARCA;
  final List<Map<String, dynamic>> actividadesVinculadaATM;
  final Map<String, dynamic> esquemaActividadVinculadaATM;
  final Map<String, dynamic> esquemaValidacionIdentidad;
  final List<Map<String, dynamic>> actividadesProductivasUsuario;
  final List<Map<String, dynamic>> actividadesProductivasUsuarioAGuardar;
  final Map<String, Uint8List> documentos;
  final UploadSession? uploadSession;
  final bool poseePerfilAtm;
  final bool isConvenioMultilateral;
  final Map<String, String> dataUrlImagenes;
  final bool existeEnArca;
  final String password;
  final String keyLogin;
  final MetodoDeValidacion metodoDeValidacion;
  const RegistroState({
    this.isWorking = false,
    this.error = '',
    this.msj = '',
    this.dataPersona = const <String, dynamic>{},
    this.dataActividadATM = const <String, dynamic>{},
    this.esquema = const <String, dynamic>{},
    this.tipoPersona = TipoPersona.fisica,
    this.accion = '',
    this.poseePerfilAtm = false,
    this.dataATM = const <String, dynamic>{},
    this.actividadesVinculadaARCA = const <Map<String, dynamic>>[],
    this.actividadesVinculadaATM = const <Map<String, dynamic>>[],
    this.actividadesProductivasUsuario = const <Map<String, dynamic>>[],
    this.dataUrlImagenes = const <String, String>{},
    this.actividadesProductivasUsuarioAGuardar = const <Map<String, dynamic>>[],
    this.esquemaActividadVinculadaATM = const <String, dynamic>{},
    this.esquemaValidacionIdentidad = const <String, dynamic>{},
    this.isConvenioMultilateral = false,
    this.existeEnArca = true,
    this.isWorkingAccion = const <String, bool>{
      RegistroBloc.blocOnInitRegistro: false,
      RegistroBloc.blocOnCargaPersonaJuridica: false,
      RegistroBloc.blocOnAdjuntaDocumentacion: false,
      RegistroBloc.blocOnEliminarAdjunto: false,
      RegistroBloc.blocOnCargaFormaAcceso: false,
      RegistroBloc.blocOnCargaActividadProductiva: false,
      RegistroBloc.blocOnAgregaNuevoItemActividadProductiva: false,
      RegistroBloc.blocOnEliminaItemActividadProductiva: false,
      RegistroBloc.blocOnCargaDataAdicional: false,
      RegistroBloc.blocOnCargaUrlImagenes: false,
      RegistroBloc.blocOnRegistrarme: false,
      RegistroBloc.blocOnEstableceMetodoDeValidacion: false,
    },
    this.documentos = const <String, Uint8List>{},
    this.uploadSession,
    this.password = '',
    this.keyLogin = '',
    this.metodoDeValidacion = MetodoDeValidacion.automatica,
  });
  RegistroState copyWith({
    bool? isWorking,
    String? error,
    String? msj,
    Map<String, dynamic>? dataPersona,
    Map<String, dynamic>? dataActividadATM,
    Map<String, dynamic>? dataATM,
    Map<String, dynamic>? esquema,
    List<Map<String, dynamic>>? actividadesVinculadaARCA,
    List<Map<String, dynamic>>? actividadesVinculadaATM,
    List<Map<String, dynamic>>? actividadesProductivasUsuario,
    Map<String, String>? dataUrlImagenes,
    List<Map<String, dynamic>>? actividadesProductivasUsuarioAGuardar,
    Map<String, dynamic>? esquemaActividadVinculadaATM,
    Map<String, dynamic>? esquemaValidacionIdentidad,
    bool? existeEnArca,
    TipoPersona? tipoPersona,
    String? accion,
    Map<String, bool>? isWorkingAccion,
    Map<String, Uint8List>? documentos,
    UploadSession? uploadSession,
    String? password,
    String? keyLogin,
    bool? poseePerfilAtm,
    bool? isConvenioMultilateral,
    MetodoDeValidacion? metodoDeValidacion,
  }) {
    return RegistroState(
      isWorking: isWorking ?? this.isWorking,
      error: error ?? this.error,
      msj: msj ?? this.msj,
      dataPersona: dataPersona ?? this.dataPersona,
      dataActividadATM: dataActividadATM ?? this.dataActividadATM,
      actividadesVinculadaARCA:
          actividadesVinculadaARCA ?? this.actividadesVinculadaARCA,
      actividadesVinculadaATM:
          actividadesVinculadaATM ?? this.actividadesVinculadaATM,
      actividadesProductivasUsuario:
          actividadesProductivasUsuario ?? this.actividadesProductivasUsuario,
      esquemaActividadVinculadaATM:
          esquemaActividadVinculadaATM ?? this.esquemaActividadVinculadaATM,
      esquemaValidacionIdentidad:
          esquemaValidacionIdentidad ?? this.esquemaValidacionIdentidad,
      existeEnArca: existeEnArca ?? this.existeEnArca,
      actividadesProductivasUsuarioAGuardar:
          actividadesProductivasUsuarioAGuardar ??
              this.actividadesProductivasUsuarioAGuardar,
      esquema: esquema ?? this.esquema,
      dataATM: dataATM ?? this.dataATM,
      tipoPersona: tipoPersona ?? this.tipoPersona,
      dataUrlImagenes: dataUrlImagenes ?? this.dataUrlImagenes,
      accion: accion ?? this.accion,
      isWorkingAccion: isWorkingAccion ?? this.isWorkingAccion,
      documentos: documentos ?? this.documentos,
      uploadSession: uploadSession ?? this.uploadSession,
      password: password ?? this.password,
      keyLogin: keyLogin ?? this.keyLogin,
      poseePerfilAtm: poseePerfilAtm ?? this.poseePerfilAtm,
      isConvenioMultilateral:
          isConvenioMultilateral ?? this.isConvenioMultilateral,
      metodoDeValidacion: metodoDeValidacion ?? this.metodoDeValidacion,
    );
  }
  @override
  List<Object> get props => [
        isWorking,
        error,
        msj,
        dataPersona,
        dataActividadATM,
        actividadesVinculadaARCA,
        actividadesVinculadaATM,
        actividadesProductivasUsuario,
        dataUrlImagenes,
        actividadesProductivasUsuarioAGuardar,
        esquemaActividadVinculadaATM,
        existeEnArca,
        esquemaValidacionIdentidad,
        esquema,
        dataATM,
        tipoPersona,
        accion,
        isWorkingAccion,
        documentos,
        uploadSession ?? '',
        password,
        keyLogin,
        poseePerfilAtm,
        isConvenioMultilateral,
        metodoDeValidacion,
      ];
}
