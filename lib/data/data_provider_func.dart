part of 'data_provider.dart';
extension DataProviderFunc on DataProvider {
  static List<String> perfilUsuario({required Map<String, dynamic> usuario}) {
    return [usuario[EnvironmentApiRest.data]?['perfilUsuario'] ?? []];
  }
  static String determinaFechaActual() {
    return FlutterUtilsProvider.convertToSaveDate(
            '${DateTime.now().day.toString().padLeft(2, '0')}/'
            '${DateTime.now().month.toString().padLeft(2, '0')}/'
            '${DateTime.now().year}') ??
        '';
  }
  static String generarConsultaMongo({required Map<String, dynamic> params}) {
    final filtroParams = StringBuffer();
    filtroParams.write('{"\$and": [');
    int index = 0;
    params.forEach((keyParams, value) {
      if (value != null && '$value'.trim().isNotEmpty) {
        if (index > 0) filtroParams.write(',');
        final key = FlutterUtilsProvider.agregaPrefijoData(keyParams);
        filtroParams.write(' { "$key" : "$value" }');
        index++;
      }
    });
    filtroParams.write(']}');
    return filtroParams.toString();
  }
  static List<List<String>> generarConsultaDb(
      {required Map<String, dynamic> params}) {
    final List<List<String>> filtroParams = [];
    params.forEach((key, value) {
      if (value != null && '$value'.trim().isNotEmpty) {
        filtroParams.add([key, '=', '$value']);
      }
    });
    return filtroParams;
  }
  static Future<void> establecePlantaProcesamientoPredeterminada({
    required Map<String, dynamic> data,
    required UtilsDataApiRest utilsDataApiRest,
    required String keyPlantaProcesamiento,
    required String keyDeposito,
    required PerfilUsuario perfilUsuario,
    required String idUsuarioVinculado,
  }) async {
    final listaPantaProcesamientos = await DataProvider.otenerRegistros(
      utilsDataApiRest: utilsDataApiRest,
      coleccion: Environment.coleccionPlantaProcesamiento,
      params: {
        Environment.plantaProcesamientoKeyIdUsuario: idUsuarioVinculado,
      },
      analizaEstado: false,
      keyDescripcionMsjAuditoria: Environment.plantaProcesamientoKeyDescripcion,
    );
    String error = '', idPlanta = '';
    for (final planta in listaPantaProcesamientos) {
      if (planta[EnvironmentApiRest.estado] != EstadoRegistro.activo.valor) {
        error =
            'La Planta de Procesamiento No se encuentra Activa ESTADO: ${planta[EnvironmentApiRest.estado]}';
        continue;
      }
      final plantaProduccionOk =
          await DataProvider.determinaSiActividadProductivaEstaOK(
              utilsDataApiRest: utilsDataApiRest,
              plantaProcesamiento: planta,
              perfilUsuario: perfilUsuario);
      if (plantaProduccionOk) {
        idPlanta = planta[EnvironmentApiRest.idServer];
        FlutterUtilsProvider.actualizarValorInData(
          FlutterUtilsProvider.descomponerKey(keyPlantaProcesamiento),
          data[EnvironmentApiRest.data],
          idPlanta,
        );
        error = '';
        break;
      } else {
        error =
            'La Planta de Procesamiento No Posee la Actividad Productiva valida para este Proceso';
      }
    }
    if (idPlanta.isEmpty) {
      throw '(ERRW98) No se ha encontrado una Planta de Procesamiento Activa para el Usuario Vinculado: $error';
    }
    if (idPlanta.isNotEmpty) {
      final listaDepositos = await DataProvider.otenerRegistros(
        utilsDataApiRest: utilsDataApiRest,
        coleccion: Environment.coleccionDeposito,
        params: {
          Environment.depositoKeyIdPlantaProcesamiento: idPlanta,
          Environment.plantaProcesamientoKeyIdUsuario: idUsuarioVinculado
        },
        analizaEstado: false,
        keyDescripcionMsjAuditoria: Environment.depositoKeyDescripcion,
      );
      final deposito = listaDepositos.firstWhere(
        (deposito) =>
            deposito[EnvironmentApiRest.estado] == EstadoRegistro.activo.valor,
        orElse: () => {},
      );
      if (deposito.isEmpty) {
        throw '(ERRW99) No se ha encontrado un Deposito Activo para la Planta de Procesamiento Vinculada al Usuario';
      }
      FlutterUtilsProvider.actualizarValorInData(
        FlutterUtilsProvider.descomponerKey(keyDeposito),
        data[EnvironmentApiRest.data],
        deposito[EnvironmentApiRest.idServer],
      );
    }
  }
  static Future<void> estableceLoteOrigen({
    required Map<String, dynamic> data,
    required UtilsDataApiRest utilsDataApiRest,
    required String keyLoteOrigen,
    required String idUsuarioLogueado,
  }) async {
    final listaLotesOrigen = await DataProvider.otenerRegistros(
      utilsDataApiRest: utilsDataApiRest,
      coleccion: Environment.coleccionPartidaInmobiliaria,
      params: {
        Environment.partidaInmobiliariaKeyidUsuario: idUsuarioLogueado,
      },
      analizaEstado: false,
      keyDescripcionMsjAuditoria: Environment.partidaInmobiliariaKeyDescripcion,
    );
    final lote = listaLotesOrigen.firstWhere(
      (lote) => lote[EnvironmentApiRest.estado] == EstadoRegistro.activo.valor,
      orElse: () => {},
    );
    if (lote.isNotEmpty) {
      FlutterUtilsProvider.actualizarValorInData(
        FlutterUtilsProvider.descomponerKey(keyLoteOrigen),
        data[EnvironmentApiRest.data],
        lote[EnvironmentApiRest.idServer],
      );
    }
  }
  static void validaCantidadPrecio(
      {required Map<String, dynamic> data, bool validarPrecio = false}) {
    final valorCantidad = FlutterUtilsProvider.determinaValorCampo(
          FlutterUtilsProvider.descomponerKey(
            Environment.transaccionKeyCantidad,
          ),
          data[EnvironmentApiRest.data],
        ) ??
        '';
    final cantidad = double.tryParse('$valorCantidad') ?? 0;
    if (cantidad <= 0) {
      throw '(ERRW99) La Cantidad de Kg. debe ser mayor a 0';
    }
    if (validarPrecio) {
      final valorPrecio = FlutterUtilsProvider.determinaValorCampo(
            FlutterUtilsProvider.descomponerKey(
              Environment.transaccionKeyIdPrecioUnitario,
            ),
            data[EnvironmentApiRest.data],
          ) ??
          '';
      final precio = double.tryParse('$valorPrecio') ?? 0;
      if (precio <= 0) {
        throw '(ERRW100) Falta establecer el Precio por Kg.';
      }
    }
  }
}
