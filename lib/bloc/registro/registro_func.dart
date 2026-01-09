part of 'registro_bloc.dart';
extension RegistroFunc on RegistroBloc {
  Future<(String fileName, Uint8List fileBytes)> _cargarContratoSocial() async {
    await _verificaPermisos();
    return await _seleccionarArchivo();
  }
  Future<void> _verificaPermisos() async {
    if (kIsWeb || !Platform.isAndroid) return;
    try {
      final int sdk = (await DeviceInfoPlugin().androidInfo).version.sdkInt;
      if (sdk < 23 || sdk >= 30) return;
      final status = await Permission.storage.request();
      if (status.isGranted) return;
      if (status.isPermanentlyDenied) {
        await openAppSettings();
        throw 'Permiso permanente denegado';
      } else {
        throw 'Permiso de almacenamiento denegado';
      }
    } catch (error) {
      throw 'Error al verificar permisos: $error';
    }
  }
  Future<(String fileName, Uint8List fileBytes)> _seleccionarArchivo() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    Uint8List? fileBytes;
    String fileName = '';
    if (result != null) {
      if (kIsWeb) {
        fileBytes = result.files.single.bytes!;
        fileName = result.files.single.name;
      } else {
        if (result.paths.isNotEmpty) {
          fileName = fileName = result.files.single.name;
          File file = File(result.paths.first!);
          fileBytes = file.readAsBytesSync();
        }
      }
    } else {
      throw 'No se selecciono ningun archivo';
    }
    return (fileName, fileBytes!);
  }
  Future<void> _validaDataAcceso(OnCargaFormaAcceso event) async {
    if (state.dataUrlImagenes.isEmpty &&
        state.tipoPersona == TipoPersona.fisica) {
      throw 'Falto adjuntar las imágenes del rostro y documento';
    }
    if (event.correo.isEmpty) {
      throw 'El email no puede estar vacío';
    }
    if (!utils_ui.RegExpUtils.validaEmail(event.correo)) {
      throw 'El email no es válido';
    }
    if (event.password1.isEmpty) {
      throw 'La contraseña no puede estar vacía';
    }
    if (!FlutterUtilsProvider.validaPassword(
        NivelSeguridadPassword.medio, event.password1)) {
      throw 'La contraseña no es segura';
    }
    if (event.password1 != event.password2) {
      throw 'Las contraseñas no son Iguales';
    }
    await _validaCorreoDisponible(event.correo);
  }
  void _validaDataATM(OnCargaActividadProductiva event) {
    if (event.actividadesProductivas.isEmpty &&
        state.actividadesVinculadaATM.isEmpty) {
      throw 'La actividad no puede estar vacía';
    }
  }
  void validaDataInicialPersonaJuridica(OnCargaDataPersonaJuridica event) {
    if (event.cuit.isEmpty) {
      throw 'El Cuit no puede estar vacío';
    }
    if (state.dataPersona.isEmpty) {
      throw 'No se ha inicializado el formulario';
    }
    Map<String, dynamic> dataDocumento = event.responseValdiacionDocumento;
    if (dataDocumento.isNotEmpty && state.tipoPersona == TipoPersona.fisica) {
      Map<String, dynamic> dataFrente = {
        ...obtieneDataPorKey(dataDocumento, 'textoFrente') ?? {}
      };
      Map<String, dynamic> dataDorso = {
        ...obtieneDataPorKey(dataDocumento, 'textoDorso') ?? {}
      };
      if (dataFrente.isEmpty || dataDorso.isEmpty) {
        throw 'No se pudo obtener la información del documento';
      }
      String? numeroDocumento = obtieneDataPorKey(dataFrente, 'Documento');
      String? cuil = obtieneDataPorKey(dataDorso, 'CUIL');
      if (numeroDocumento == null || cuil == null) {
        throw 'No se pudo obtener el número de documento o el CUIL';
      }
      numeroDocumento = numeroDocumento.replaceAll('.', '');
      final numeroDocumentoSoloNumeros =
          numeroDocumento.replaceAll(RegExp(r'\D'), '');
      cuil = cuil.replaceAll('-', '');
      if (!cuil.contains(numeroDocumentoSoloNumeros)) {
        throw 'El CUIL ingresado no contiene el número de documento proporcionado.';
      }
    }
  }
  Future<Map<String, dynamic>> _validaCuit(
      String cuit, TipoConsulta tipo) async {
    Map<String, dynamic> data = {};
    final regex = RegExp(r'\D');
    final resp = await apiRest.cloudDb.rutaGenerica(
        timeout: 45,
        accion: 'POST',
        endPoint: '${apiRest.cloudDb.endpointApi}/api/yerbaMate/contribuyente',
        body:
            jsonEncode({"tipo": tipo.name, 'cuit': cuit.replaceAll(regex, '')}),
        runIsolate: !kIsWeb,
        hashQuery: '',
        coleccion: '');
    if (!resp.containsKey(EnvironmentApiRest.dataOk) &&
        tipo == TipoConsulta.arca) {
      throw 'Error al obtener información del cuit en  ${tipo.name.toUpperCase()}: ${_obtenerErrorValidacion(resp)}';
    }
    if (resp[EnvironmentApiRest.data].isNotEmpty) {
      data = resp[EnvironmentApiRest.data].first;
      if (tipo == TipoConsulta.arca) {
        final situacionArca = obtieneDataPorKey(data, 'situacionIva') ?? '';
        if (situacionArca == null ||
            situacionArca.isEmpty ||
            situacionArca == 'NI-No inscripto') {
          throw 'El cuit $cuit no se encuentra activo en ARCA';
        }
      }
    }
    return data;
  }
  Future<String> _validaDireccionUsuario(Map<String, dynamic> data) async {
    if (data.isEmpty) {
      return 'No se pudo obtener la dirección del usuario';
    }
    String idProvincia = obtieneDataPorKey(data, 'direccion.idProvincia');
    String idDepartamento = obtieneDataPorKey(data, 'direccion.idDepartamento');
    String idLocalidad = obtieneDataPorKey(data, 'direccion.idLocalidad');
    final dataLocalidad = {
      ...await utilsDataApiRest.leerRegistroData(
        value: idLocalidad,
        key: TipoId.idServer.name,
        coleccion: Environment.coleccionLocalidad,
      )
    };
    final idDepartamentoLocalidad =
        obtieneDataPorKey(dataLocalidad, 'data.idDepartamento');
    if (idDepartamentoLocalidad != idDepartamento) {
      return 'La localidad seleccionada no pertenece al departamento';
    }
    final dataDepartamento = {
      ...await utilsDataApiRest.leerRegistroData(
        value: idDepartamento,
        key: TipoId.idServer.name,
        coleccion: Environment.coleccionDepartamento,
      )
    };
    final idProvinciaDepartamento =
        obtieneDataPorKey(dataDepartamento, 'data.idProvincia');
    if (idProvinciaDepartamento != idProvincia) {
      return 'El departamento seleccionado no pertenece a la provincia';
    }
    return '';
  }
  String _obtenerErrorValidacion(Map<String, dynamic> data) {
    String error = data[EnvironmentApiRest.error] ?? '';
    if (data[EnvironmentApiRest.data] != null) {
      final dat = data[EnvironmentApiRest.data];
      if (dat is List && dat.isNotEmpty) {
        final valueInDat = dat.first;
        if (valueInDat is Map && valueInDat.containsKey('errors')) {
          error = '${valueInDat['errors']}';
        }
      }
    }
    return error;
  }
  Map<String, dynamic> _dataImagenes(Map<String, String> dataUrlImagenes) {
    if (dataUrlImagenes.isEmpty) {
      throw 'No se adjunto ninguna imágen';
    }
    Map<String, dynamic> data = FlutterUtilsProvider.generaMapaConCampos(
        state.esquemaValidacionIdentidad, false);
    for (final item in dataUrlImagenes.entries) {
      actualiDataPorKey(data, item.key, jsonEncode({item.key: item.value}));
    }
    return data;
  }
  Future<void> _validaCorreoDisponible(String correo) async {
    final params = {
      'consulta': jsonEncode({'data.email': correo})
    };
    final (:rtaConsultaApi, :lstData) = await utilsDataApiRest.obtenerDataBloc(
      esquema: state.esquema,
      params: params,
      limit: 999,
      skipActual: 0,
      argsLocalBD: [[], [], []],
      coleccion: Environment.coleccionUsuario,
    );
    if (lstData.isNotEmpty) {
      throw 'Ya existe un usuario con el correo $correo';
    }
  }
  Future<void> _validaCuitDisponible(String cuil) async {
    final params = {
      'consulta': jsonEncode({'data.cuit': cuil})
    };
    final (:rtaConsultaApi, :lstData) = await utilsDataApiRest.obtenerDataBloc(
      esquema: state.esquema,
      params: params,
      limit: 999,
      skipActual: 0,
      argsLocalBD: [[], [], []],
      coleccion: Environment.coleccionUsuario,
    );
    if (lstData.isNotEmpty) {
      throw 'Ya existe un usuario con el CUIT/CUIL $cuil';
    }
  }
  static void actualiDataPorKey(
      Map<String, dynamic> data, String clave, dynamic valor,
      [Map<String, dynamic>? campoConDataAdicional]) {
    FlutterUtilsProvider.actualizarValorInData(
        FlutterUtilsProvider.descomponerKey(clave),
        data[EnvironmentApiRest.data],
        valor);
    if (campoConDataAdicional != null) {
      if (campoConDataAdicional.containsKey(clave) &&
          campoConDataAdicional[clave]['campoColeccion'] != null) {
      }
    }
  }
  Future<List<Map<String, dynamic>>> _nuevasActividadesVinculadas(
      List<Map<String, dynamic>> dataActiviades,
      PlataformaOrigen origen) async {
    List<Map<String, dynamic>> lstActividades = [];
    final resp = await _obtieneIdActividadAtm([
      ...dataActiviades
          .where((e) => e['codActividad'] != null)
          .map((e) => '${e['codActividad']}')
    ]);
    for (final actividad in dataActiviades) {
      String idActividad = '';
      bool actividadPrincipal = false;
      if (origen == PlataformaOrigen.atm) {
        String codActividad = '${actividad['codActividad'] ?? ''}';
        idActividad = '${resp[codActividad] ?? ''}';
        if (codActividad.isEmpty && idActividad.isEmpty) {
          continue;
        }
      } else {
        idActividad = actividad['idActividadAtm'] ?? '';
        if (idActividad.isEmpty) {
          continue;
        }
      }
      dynamic dataActividadPrinicipal =
          actividad['actividadPrincipal'] ?? false;
      if (dataActividadPrinicipal is bool) {
        actividadPrincipal = dataActividadPrinicipal;
      } else {
        actividadPrincipal = '$dataActividadPrinicipal'.toLowerCase() == 'si';
      }
      lstActividades.add({
        'idActividadAtm': idActividad,
        'plataformaOrigen': origen.valor,
        "actividadPrincipal": actividadPrincipal,
      });
    }
    return lstActividades;
  }
  Future<Map<String, dynamic>> _obtieneIdActividadAtm(
      List<String> lstCodigoActividades) async {
    if (lstCodigoActividades.isEmpty) {
      return {};
    }
    Map<String, dynamic> params = {
      'consulta': jsonEncode({
        'data.codigoAtm': {'\$in': lstCodigoActividades}
      })
    };
    Map<String, dynamic> data = {};
    final esquema = await apiRest.obtieneEsquema(
      valor: Environment.coleccionActividadATM,
    );
    final (:rtaConsultaApi, :lstData) = await utilsDataApiRest.obtenerDataBloc(
      esquema: esquema,
      params: params,
      limit: 999,
      skipActual: 0,
      argsLocalBD: [[], [], []],
      coleccion: Environment.coleccionActividadATM,
    );
    if (lstData.isEmpty) {
      throw 'No se encontro información de la actividad productiva $lstCodigoActividades';
    }
    for (final item in lstData) {
      String idActividad =
          '${obtieneDataPorKey(item[EnvironmentApiRest.data], 'codigoAtm')}';
      data[idActividad] = item[EnvironmentApiRest.idServer];
    }
    return data;
  }
  static dynamic obtieneDataPorKey(Map<String, dynamic> data, String clave) {
    return FlutterUtilsProvider.determinaValorCampo(
        FlutterUtilsProvider.descomponerKey(clave), data);
  }
  List<Map<String, dynamic>> _parseActividades(Object? raw) {
    if (raw == null) return const [];
    if (raw is List) {
      return raw
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList(growable: false);
    }
    if (raw is Map) {
      return [Map<String, dynamic>.from(raw)];
    }
    throw FormatException(
      'El campo "actividades" debe ser List o Map; se recibió ${raw.runtimeType}.',
    );
  }
  Future<void> _cargarDatosATMyARCA(
      {required Map<String, dynamic> dataARCA,
      required Map<String, dynamic> dataATM,
      required Map<String, dynamic> data,
      Map<String, dynamic> responseValdiacionDocumento =
          const <String, dynamic>{},
      required TipoPersona tipoPersona}) async {
    await _cargarDatosARCA(
        dataARCA: dataARCA,
        data: data,
        tipoPersona: tipoPersona,
        responseValdiacionDocumento: responseValdiacionDocumento);
    if (dataATM.isNotEmpty) {
      _cargarDatosATM(dataATM: dataATM, data: data);
    }
    String email = dataATM['emailRegistrado'] ?? '';
    if (email.isNotEmpty && email != 'Sin registro') {
      actualiDataPorKey(data, 'email', email);
      if (dataATM['email'] != null) {
        await _validaCorreoDisponible(email);
      }
    }
    actualiDataPorKey(data, 'tipoPersona', tipoPersona.valor);
    String cuit = '${dataARCA['cuit'] ?? dataARCA['cuil']}';
    if (cuit.isEmpty) {
      throw 'No se encontro el valor de CUIT/CUIL en los datos obtenido de ARCA';
    }
    await _validaCuitDisponible(cuit);
  }
  Future<void> _cargarDatosARCA(
      {required Map<String, dynamic> dataARCA,
      required Map<String, dynamic> data,
      Map<String, dynamic> responseValdiacionDocumento =
          const <String, dynamic>{},
      required TipoPersona tipoPersona}) async {
    actualiDataPorKey(data, 'cuit', '${obtieneDataPorKey(dataARCA, 'cuit')}');
    actualiDataPorKey(
        data, 'denominacion', obtieneDataPorKey(dataARCA, 'razonSocial'));
    String? nroDocumento = '${obtieneDataPorKey(dataARCA, 'cuit') ?? ''}';
    if (nroDocumento.isNotEmpty) {
      actualiDataPorKey(
          data, 'nroDocumento', obtenerDocumentoDesdeCuit(nroDocumento));
    }
    if (tipoPersona == TipoPersona.juridica) {
      actualiDataPorKey(data, 'personaJuridica.razonSocial',
          obtieneDataPorKey(dataARCA, 'razonSocial'));
    } else {
      List<String> datApyNom =
          obtieneDataPorKey(dataARCA, 'razonSocial')?.split(',') ?? [];
      if (datApyNom.isNotEmpty) {
        actualiDataPorKey(data, 'personaFisica.apellidos', datApyNom.first);
        actualiDataPorKey(data, 'personaFisica.nombres', datApyNom.last);
      }
      String? documento = obtieneDataPorKey(
          responseValdiacionDocumento, 'textoFrente.Documento');
      if (documento != null && documento.isNotEmpty) {
        actualiDataPorKey(data, 'personaFisica.numeroDocumento',
            documento.replaceAll('.', ''));
      }
      String? fechaNacimiento = obtieneDataPorKey(
          responseValdiacionDocumento, 'textoFrente.Fecha de nacimiento');
      if (fechaNacimiento != null && fechaNacimiento.isNotEmpty) {
        fechaNacimiento = convertirFechaDocumento(fechaNacimiento);
        actualiDataPorKey(
            data, 'personaFisica.fechaNacimiento', fechaNacimiento);
      }
      String? fechaEspiracion = obtieneDataPorKey(
          responseValdiacionDocumento, 'textoFrente.Fecha de vencimiento');
      if (fechaEspiracion != null && fechaEspiracion.isNotEmpty) {
        fechaEspiracion = convertirFechaDocumento(fechaEspiracion);
        actualiDataPorKey(
            data, 'personaFisica.fechaExpiracionDNI', fechaEspiracion);
      }
      String? ejemplar = obtieneDataPorKey(
          responseValdiacionDocumento, 'textoFrente.Ejemplar');
      if (ejemplar != null && ejemplar.isNotEmpty) {
        actualiDataPorKey(data, 'personaFisica.ejemplarDNI', ejemplar);
      }
      String? nroTramite = obtieneDataPorKey(
          responseValdiacionDocumento, 'textoFrente.Trámite N');
      if (nroTramite != null && nroTramite.isNotEmpty) {
        actualiDataPorKey(data, 'personaFisica.numeroTramite', nroTramite);
      }
      String? sexo =
          obtieneDataPorKey(responseValdiacionDocumento, 'textoFrente.Sexo');
      if (sexo != null && sexo.isNotEmpty) {
        actualiDataPorKey(data, 'personaFisica.sexo', sexo);
      }
      String? domicilio = obtieneDataPorKey(
          responseValdiacionDocumento, 'textoDorso.DOMICILIO');
      if (domicilio != null && domicilio.isNotEmpty) {
        List<String> dataDomicilio = domicilio.split('-');
        if (dataDomicilio.isNotEmpty) {
          actualiDataPorKey(
              data, 'direccion.domicilioReal', dataDomicilio.first);
          actualiDataPorKey(data, 'direccion.domicilio', dataDomicilio.first);
        }
      }
    }
    String? idTipoIva = obtieneDataPorKey(dataARCA, 'idSituacionIva');
    if (idTipoIva != null && idTipoIva.isNotEmpty) {
      actualiDataPorKey(data, 'idTipoIva', idTipoIva);
    }
    String? idProvincia = obtieneDataPorKey(dataARCA, 'domicilio.idProvincia');
    if (idProvincia != null && idProvincia.isNotEmpty) {
      actualiDataPorKey(data, 'direccion.idProvincia', idProvincia);
    }
    String? idDepartamento =
        obtieneDataPorKey(dataARCA, 'domicilio.idDepartamento');
    if (idDepartamento != null && idDepartamento.isNotEmpty) {
      actualiDataPorKey(data, 'direccion.idDepartamento', idDepartamento);
    }
    String? idLocalidad = obtieneDataPorKey(dataARCA, 'domicilio.idLocalidad');
    if (idLocalidad != null && idLocalidad.isNotEmpty) {
      actualiDataPorKey(data, 'direccion.idLocalidad', idLocalidad);
    }
    final cp = obtieneDataPorKey(dataARCA, 'domicilio.cp');
    if (cp != null) {
      actualiDataPorKey(data, 'direccion.codigoPostal', '$cp');
    }
    final domicilioReal =
        obtieneDataPorKey(dataARCA, 'domicilio.domicilioReal');
    if (domicilioReal != null) {
      actualiDataPorKey(data, 'direccion.domicilioReal', domicilioReal);
    }
    final domicilio = obtieneDataPorKey(dataARCA, 'domicilio.domicilio');
    if (domicilio != null) {
      actualiDataPorKey(data, 'direccion.domicilio', domicilio);
    }
    final numero = obtieneDataPorKey(dataARCA, 'domicilio.numero');
    if (numero != null) {
      actualiDataPorKey(data, 'direccion.numero', numero);
    }
    final calle = obtieneDataPorKey(dataARCA, 'domicilio.calle');
    if (calle != null) {
      actualiDataPorKey(data, 'direccion.calle', calle);
    }
  }
  int obtenerDocumentoDesdeCuit(String cuit) {
    String documento = cuit.replaceAll('-', '');
    if (documento.length == 11) {
      String doc = documento.substring(2, 10);
      return int.tryParse(doc) ?? 0;
    }
    if (documento.length == 10) {
      String doc = documento.substring(2, 9);
      return int.tryParse(doc) ?? 0;
    }
    return 0;
  }
  static String convertirFechaDocumento(String? fecha) {
    if (Environment.fullDateRegex.hasMatch(fecha ?? '')) {
      return fecha!;
    }
    if (fecha == null) {
      return '';
    }
    List<String> numeros = [];
    List<String> palabras = [];
    bool esNumero = false;
    bool esLetra = false;
    String bufferActual = '';
    for (int i = 0; i < fecha.length; i++) {
      String caracter = fecha[i];
      if (RegExp(r'[0-9]').hasMatch(caracter)) {
        if (esLetra) {
          if (bufferActual.isNotEmpty) {
            palabras.add(bufferActual);
            bufferActual = '';
          }
          esLetra = false;
        }
        esNumero = true;
        bufferActual += caracter;
      }
      else if (RegExp(r'[A-Za-z]').hasMatch(caracter)) {
        if (esNumero) {
          if (bufferActual.isNotEmpty) {
            numeros.add(bufferActual);
            bufferActual = '';
          }
          esNumero = false;
        }
        esLetra = true;
        bufferActual += caracter;
      }
      else {
        if (esNumero && bufferActual.isNotEmpty) {
          numeros.add(bufferActual);
          bufferActual = '';
          esNumero = false;
        } else if (esLetra && bufferActual.isNotEmpty) {
          palabras.add(bufferActual);
          bufferActual = '';
          esLetra = false;
        }
      }
    }
    if (esNumero && bufferActual.isNotEmpty) {
      numeros.add(bufferActual);
    } else if (esLetra && bufferActual.isNotEmpty) {
      palabras.add(bufferActual);
    }
    String dia = '01', anio = '1900';
    for (final valor in numeros) {
      final valorNumero = double.tryParse(valor) ?? 0;
      if (valorNumero > 31) {
        anio = valor.toString().padLeft(4, '0');
      }
      if (valorNumero > 0 && valorNumero <= 31) {
        dia = valor.toString().padLeft(2, '0');
      }
    }
    final Map<String, String> meses = {
      'ENE': '01',
      'JAN': '01',
      'FEB': '02',
      'MAR': '03',
      'ABR': '04',
      'APR': '04',
      'MAY': '05',
      'JUN': '06',
      'JUL': '07',
      'AGO': '08',
      'AUG': '08',
      'SEP': '09',
      'OCT': '10',
      'NOV': '11',
      'DIC': '12',
      'DEC': '12',
    };
    String mes = '00';
    for (final item in meses.entries) {
      if (palabras.isNotEmpty && palabras[0].toUpperCase().contains(item.key)) {
        mes = item.value;
        break;
      }
    }
    return "$dia/$mes/$anio";
  }
  void _cargarDatosATM(
      {required Map<String, dynamic> dataATM,
      required Map<String, dynamic> data}) {
    actualiDataPorKey(data, 'email', obtieneDataPorKey(dataATM, 'email'));
  }
  Future<List<String>> _perfilUsuarioSegunActividadProductiva(
      List<String> actividadesProductivas) async {
    List<String> perfiles = [];
    Map<String, dynamic> params = {
      'consulta': jsonEncode({
        EnvironmentApiRest.idColeccion: {
          '\$in': [...actividadesProductivas.map((e) => e)]
        }
      })
    };
    final esquema = await apiRest.obtieneEsquema(
      valor: Environment.coleccionActividadATM,
    );
    final (:rtaConsultaApi, :lstData) = await utilsDataApiRest.obtenerDataBloc(
      esquema: esquema,
      params: params,
      limit: 999,
      skipActual: 0,
      argsLocalBD: [[], [], []],
      coleccion: Environment.coleccionActividadATM,
    );
    if (lstData.isEmpty) {
      throw 'No se encontro información de las actividades productivas';
    }
    for (final dat in lstData) {
      final List<String> perfilesDat = [
        ...dat[EnvironmentApiRest.data]['perfilUsuario']
      ];
      perfiles
          .addAll(perfilesDat.where((element) => !perfiles.contains(element)));
    }
    return perfiles;
  }
  Future<Map<String, dynamic>> _obtenerActividad(String idActividad) async {
    Map<String, dynamic> params = {
      'consulta': jsonEncode({EnvironmentApiRest.idColeccion: idActividad})
    };
    final esquema = await apiRest.obtieneEsquema(
      valor: Environment.coleccionActividadATM,
    );
    final (:rtaConsultaApi, :lstData) = await utilsDataApiRest.obtenerDataBloc(
      esquema: esquema,
      params: params,
      limit: 999,
      skipActual: 0,
      argsLocalBD: [[], [], []],
      coleccion: Environment.coleccionActividadATM,
    );
    if (lstData.isEmpty) {
      throw 'No se encontro información de las actividades productivas';
    }
    return lstData.first;
  }
  static List<String> lstActividadesProductivas(
      List<Map<String, dynamic>> lstActividadesATM) {
    List<String> lstActividadesProductivas = [];
    for (final actividad in lstActividadesATM) {
      String idActividad = actividad['idActividadAtm'] ?? '';
      if (idActividad.isNotEmpty &&
          !lstActividadesProductivas.contains(idActividad)) {
        lstActividadesProductivas.add(idActividad);
      }
    }
    return lstActividadesProductivas;
  }
  Future<Map<String, dynamic>> _guardarData(
      {required Map<String, dynamic> usuario,
      required String password,
      required List<Map<String, dynamic>> lstActividadesVinculadas,
      required Map<String, dynamic> validacionIdentidad}) async {
    try {
      usuario = _preparaParaGuardar(
          data: usuario,
          coleccion: Environment.coleccionUsuario,
          esquema: state.esquema);
      lstActividadesVinculadas = lstActividadesVinculadas
          .map((e) => _preparaParaGuardar(
              data: e,
              coleccion: Environment.coleccionActividadVinculadaATM,
              esquema: state.esquemaActividadVinculadaATM))
          .toList();
      final dataPassword = {
        "coleccion": Environment.coleccionUsuario,
        "_id": "67db27be99d435bf2a724f86",
        "password": password,
      };
      validacionIdentidad = _preparaParaGuardar(
          data: validacionIdentidad,
          coleccion: Environment.coleccionValidacionIdentidad,
          esquema: state.esquemaValidacionIdentidad);
      final resp = await apiRest.cloudDb.rutaGenerica(
          accion: 'POST',
          endPoint: '${apiRest.cloudDb.endpointApi}/api/registro',
          body: jsonEncode({
            "usuario": usuario,
            "password": dataPassword,
            "actividadVinculadaATM": lstActividadesVinculadas,
            "validacionIdentidad": validacionIdentidad
          }),
          runIsolate: !kIsWeb,
          hashQuery: '',
          coleccion: '');
      if (!resp.containsKey(EnvironmentApiRest.dataOk)) {
        throw 'Error al guardar la información del usuario: ${resp[EnvironmentApiRest.error]}';
      }
    } catch (e, stackTrace) {
      await Sentry.captureException(e, stackTrace: stackTrace);
      throw 'Error al guardar la información del usuario: $e';
    }
    await apiRest.cloudDb.dataShpProvider.setKeyLogin(state.keyLogin);
    return {};
  }
  Map<String, dynamic> _preparaParaGuardar(
      {required Map<String, dynamic> data,
      required String coleccion,
      required Map<String, dynamic> esquema}) {
    final decodedKeys =
        FlutterUtilsProvider.obtieneKeysJsonString(mapa: esquema);
    final dataJson = FlutterUtilsProvider.decodeMapJson(data);
    return {
      EnvironmentApiRest.coleccion: coleccion,
      EnvironmentApiRest.versionColeccion: "1",
      EnvironmentApiRest.data:
          FlutterUtilsProvider.encodeMapJson(dataJson, decodedKeys)
    };
  }
}
