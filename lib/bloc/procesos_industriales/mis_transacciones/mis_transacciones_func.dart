part of 'mis_transacciones_bloc.dart';
extension MisTransaccionesFunc on MisTransaccionesBloc {
  PasoActual _determinaPasoActual(
      Map<String, dynamic> filtros, PasoActual pasoEvent) {
    switch (pasoEvent) {
      case PasoActual.general:
        return PasoActual.general;
      case PasoActual.productoProceso:
        String producto = filtros[
                EnvironmentMisTransacciones.misTransaccionesClaveProducto] ??
            '';
        String proceso = filtros[EnvironmentMisTransacciones
                .misTransaccionesClaveProcesoIndustrial] ??
            '';
        if (producto.isNotEmpty && proceso.isNotEmpty) {
          final tipoProceso = ProcesosIndustriales.fromString(producto);
          if (tipoProceso == ProcesosIndustriales.cosecha) {
            return PasoActual.lote;
          } else {
            return PasoActual.deposito;
          }
        }
        return PasoActual.productoProceso;
      case PasoActual.deposito:
        String deposito = filtros[
                EnvironmentMisTransacciones.misTransaccionesClaveDeposito] ??
            '';
        if (deposito.isNotEmpty) {
          return PasoActual.fecha;
        } else {
          return PasoActual.deposito;
        }
      case PasoActual.lote:
        String lote =
            filtros[EnvironmentMisTransacciones.misTransaccionesClaveLote] ??
                '';
        if (lote.isNotEmpty) {
          return PasoActual.fecha;
        } else {
          return PasoActual.lote;
        }
      case PasoActual.fecha:
        String fecha =
            filtros[EnvironmentMisTransacciones.misTransaccionesClaveFecha] ??
                '';
        if (fecha.isNotEmpty) {
          return PasoActual.datosFinales;
        } else {
          return PasoActual.fecha;
        }
      case PasoActual.datosFinales:
        return PasoActual.datosFinales;
    }
  }
  void _limpiaFiltros(Map<String, dynamic> filtros, PasoActual pasoEvent) {
    switch (pasoEvent) {
      case PasoActual.general:
        filtros.clear();
        break;
      case PasoActual.productoProceso:
        filtros.removeWhere((key, value) =>
            key != EnvironmentMisTransacciones.misTransaccionesClaveProducto &&
            key !=
                EnvironmentMisTransacciones
                    .misTransaccionesClaveProcesoIndustrial &&
            key !=
                EnvironmentMisTransacciones.misTransaccionesClaveFechaDesde &&
            key != EnvironmentMisTransacciones.misTransaccionesClaveFechaHasta);
        String producto = filtros[
                EnvironmentMisTransacciones.misTransaccionesClaveProducto] ??
            '';
        if (producto.isEmpty) {
          filtros.removeWhere((key, value) =>
              key ==
                  EnvironmentMisTransacciones
                      .misTransaccionesClaveProcesoIndustrial &&
              key !=
                  EnvironmentMisTransacciones.misTransaccionesClaveFechaDesde &&
              key !=
                  EnvironmentMisTransacciones.misTransaccionesClaveFechaHasta);
        }
        break;
      case PasoActual.deposito:
        filtros.removeWhere((key, value) =>
            key != EnvironmentMisTransacciones.misTransaccionesClaveProducto &&
            key !=
                EnvironmentMisTransacciones
                    .misTransaccionesClaveProcesoIndustrial &&
            key != EnvironmentMisTransacciones.misTransaccionesClaveDeposito &&
            key !=
                EnvironmentMisTransacciones.misTransaccionesClaveFechaDesde &&
            key != EnvironmentMisTransacciones.misTransaccionesClaveFechaHasta);
        break;
      case PasoActual.lote:
        filtros.removeWhere((key, value) =>
            key != EnvironmentMisTransacciones.misTransaccionesClaveProducto &&
            key !=
                EnvironmentMisTransacciones
                    .misTransaccionesClaveProcesoIndustrial &&
            key != EnvironmentMisTransacciones.misTransaccionesClaveLote &&
            key !=
                EnvironmentMisTransacciones.misTransaccionesClaveFechaDesde &&
            key != EnvironmentMisTransacciones.misTransaccionesClaveFechaHasta);
        break;
      case PasoActual.fecha:
      case PasoActual.datosFinales:
    }
  }
  Future<(List<Map<String, dynamic>> lstData, int totalRegistros)>
      _obtenerMisTransacciones(Map<String, dynamic> filtros, PasoActual paso,
          Temporalidad temporalidad) async {
    List<Map<String, dynamic>> transacciones = [];
    int total = 0;
    if (paso == PasoActual.datosFinales) {
      return (state.lstDataGeneral, state.totalRegistros);
    }
    Map<String, dynamic> filtrosPeticion =
        _armarFiltroPeticion(filtros, paso, temporalidad);
    final resp = await _obtenerData(filtrosPeticion);
    transacciones = [...resp.$1];
    total = resp.$2;
    _formatearRespuesta(transacciones, paso);
    return (transacciones, total);
  }
  Map<String, dynamic> _obtenerDataDepositos(
      List<Map<String, dynamic>> lstTransacciones) {
    Map<String, dynamic> depositos = {};
    for (final transaccion in lstTransacciones) {
      final idDeposito = FlutterUtilsProvider.determinaValorCampo(
              ['idDepositoOLoteOrigen'], transaccion) ??
          '';
      final descripcionDeposito = FlutterUtilsProvider.determinaValorCampo(
              ['descripcion'], transaccion) ??
          '';
      if (idDeposito.isNotEmpty && descripcionDeposito.isNotEmpty) {
        depositos[idDeposito] = descripcionDeposito;
      }
    }
    return depositos;
  }
  List<GroupSlice> _obtenerLegend(
    List<Map<String, dynamic>> lstTransacciones,
    PasoActual paso,
    Temporalidad temporalidad,
  ) {
    final List<GroupSlice> lstLegendGeneral = [];
    for (final transaccion in lstTransacciones) {
      switch (paso) {
        case PasoActual.general:
          _formateaData('totalTransaccionesPorProceso', transaccion,
              temporalidad, paso, lstLegendGeneral);
          break;
        case PasoActual.productoProceso:
          break;
        case PasoActual.deposito:
        case PasoActual.fecha:
          _formateaData(
            'totalTransaccionesPor${temporalidad.valorConsulta}',
            transaccion,
            temporalidad,
            paso,
            lstLegendGeneral,
          );
          break;
        case PasoActual.lote:
        case PasoActual.datosFinales:
          break;
      }
    }
    return lstLegendGeneral;
  }
  void _formateaData(
    String key,
    Map<String, dynamic> transaccion,
    Temporalidad temporalidad,
    PasoActual paso,
    List<GroupSlice> lstLegend,
  ) {
    final Map<String, dynamic> totales = {
      ...FlutterUtilsProvider.determinaValorCampo([key], transaccion) ??
          <String, double>{}
    };
    final List<GroupSlice> lstLegendChildren = [];
    for (final item in totales.entries) {
      String descripcion = item.key;
      if (key == 'totalTransaccionesPorProceso') {
        descripcion = ProcesosIndustriales.fromString(item.key).descripcion;
      } else if (key.startsWith('totalTransaccionesPor')) {
        descripcion = tituloGrupo(item.key, temporalidad);
      }
      _agregaDataAdicionalAtransaccion(
        transaccion,
        paso,
        temporalidad,
        item.key,
      );
      final existing = lstLegend.firstWhere(
        (e) => e.label == descripcion,
        orElse: () => GroupSlice(
          label: '',
          color: EnvironmentMisTransacciones.defaultColorsChart.last,
          value: 0,
        ),
      );
      if (existing.label.isNotEmpty) {
        lstLegendChildren.add(existing);
      } else {
        final colorIndex = lstLegend.length %
            EnvironmentMisTransacciones.defaultColorsChart.length;
        final nuevo = GroupSlice(
          label: descripcion,
          color: EnvironmentMisTransacciones.defaultColorsChart[colorIndex],
          value: double.tryParse('${item.value ?? 0.0}') ?? 0.0,
        );
        lstLegendChildren.add(nuevo);
        lstLegend.add(nuevo);
      }
    }
    transaccion['slices'] = lstLegendChildren;
  }
  void _agregaDataAdicionalAtransaccion(Map<String, dynamic> transaccion,
      PasoActual paso, Temporalidad temporalidad, String clave) {
    switch (paso) {
      case PasoActual.general:
        transaccion['clave'] =
            EnvironmentMisTransacciones.misTransaccionesClaveProducto;
        transaccion['valor'] = transaccion['idProducto'];
        break;
      case PasoActual.productoProceso:
        break;
      case PasoActual.deposito:
        transaccion['clave'] =
            EnvironmentMisTransacciones.misTransaccionesClaveDeposito;
        transaccion['valor'] = transaccion["idDepositoOLoteOrigen"];
        break;
      case PasoActual.lote:
        break;
      case PasoActual.fecha:
        transaccion['descripcion'] = tituloGrupo(clave, temporalidad);
        transaccion['clave'] =
            EnvironmentMisTransacciones.misTransaccionesClaveFecha;
        transaccion['valor'] = clave;
        break;
      case PasoActual.datosFinales:
        break;
    }
  }
  String tituloGrupo(String valor, Temporalidad temporalidad) {
    switch (temporalidad) {
      case Temporalidad.anual:
        return 'Año $valor';
      case Temporalidad.mensual:
        final partes = valor.split('-');
        if (partes.length == 2) {
          final anio = partes[0];
          final mes = int.tryParse(partes[1]);
          if (mes != null) {
            final nombreMes = DateFormat.MMMM('es_AR').format(DateTime(0, mes));
            return '$nombreMes de $anio';
          }
        }
        return valor;
      case Temporalidad.semanal:
        final partes = valor.split('-');
        if (partes.length == 3) {
          final fecha = DateTime.tryParse(valor);
          if (fecha != null) {
            final formateado =
                DateFormat("d 'de' MMMM 'de' y", 'es_AR').format(fecha);
            return 'Semana del $formateado';
          }
        }
        return valor;
    }
  }
  Future<(List<Map<String, dynamic>> lstDatos, int total)> _obtenerData(
      Map<String, dynamic> filtros) async {
    final resp = await apiRest.cloudDb.rutaGenerica(
      timeout: 30,
      accion: 'POST',
      endPoint: '${apiRest.cloudDb.endpointApi}/api/transacciones/macro',
      body: jsonEncode(filtros),
      runIsolate: !kIsWeb,
      hashQuery: '',
      coleccion: '',
    );
    if (resp.containsKey('data') &&
        resp['data'] is List &&
        resp['data'].isNotEmpty) {
      final primerItem = resp['data'][0];
      if (primerItem is Map<String, dynamic> && primerItem['datos'] is List) {
        final datos = primerItem['datos'] as List;
        return (
          datos
              .whereType<
                  Map<String,
                      dynamic>>()
              .toList(),
          int.tryParse('${primerItem['total'] ?? '0'}') ?? 0
        );
      }
    }
    return (List<Map<String, dynamic>>.empty(), 0);
  }
  Map<String, dynamic> _armarFiltroPeticion(Map<String, dynamic> filtros,
      PasoActual paso, Temporalidad temporalidad) {
    String fechaDesde =
        filtros[EnvironmentMisTransacciones.misTransaccionesClaveFechaDesde] ??
            '';
    String fechaHasta =
        filtros[EnvironmentMisTransacciones.misTransaccionesClaveFechaHasta] ??
            '';
    int skip =
        filtros[EnvironmentMisTransacciones.misTransaccionesClaveSkip] ?? -1;
    switch (paso) {
      case PasoActual.general:
        return {"grupo": "producto", "match": {}};
      case PasoActual.productoProceso:
        String producto = filtros[
                EnvironmentMisTransacciones.misTransaccionesClaveProducto] ??
            '';
        String proceso = filtros[EnvironmentMisTransacciones
                .misTransaccionesClaveProcesoIndustrial] ??
            '';
        if (proceso.isEmpty) {
          ProcesosIndustriales procesosIndustriales =
              ProcesosIndustriales.ninguno;
          final List<Map<String, dynamic>> lstData = state.lstDataGeneral;
          for (final item in lstData) {
            if (item['idProducto'] == producto) {
              final Map procesos = FlutterUtilsProvider.determinaValorCampo(
                      ["totalTransaccionesPorProceso"], item) ??
                  {};
              if (procesos.isNotEmpty) {
                String claveProceso = procesos.keys.first;
                procesosIndustriales =
                    ProcesosIndustriales.fromString(claveProceso);
                break;
              }
            }
          }
          proceso = procesosIndustriales.clave;
          filtros[EnvironmentMisTransacciones
                  .misTransaccionesClaveProcesoIndustrial] =
              procesosIndustriales.clave;
        }
        return {
          "grupo": "depositoOLoteOrigen",
          "match": {
            "producto": producto,
            "proceso": proceso,
            if (fechaDesde.isNotEmpty) "fechaDesde": fechaDesde,
            if (fechaHasta.isNotEmpty) "fechaHasta": fechaHasta,
            "limit": EnvironmentMisTransacciones.paginado,
            if (skip != -1) ...{
              "skip": skip - 1,
            }
          },
          "unidad": temporalidad.valor
        };
      case PasoActual.deposito:
      case PasoActual.lote:
        return {
          "grupo": "depositoOLoteOrigen",
          "match": {
            "producto": filtros[EnvironmentMisTransacciones
                    .misTransaccionesClaveProducto] ??
                '',
            "proceso": filtros[EnvironmentMisTransacciones
                    .misTransaccionesClaveProcesoIndustrial] ??
                '',
            if (fechaDesde.isNotEmpty) "fechaDesde": fechaDesde,
            if (fechaHasta.isNotEmpty) "fechaHasta": fechaHasta,
            "limit": EnvironmentMisTransacciones.paginado,
            if (skip != -1) ...{
              "skip": skip - 1,
            }
          },
          "unidad": temporalidad.valor
        };
      case PasoActual.fecha:
        return {
          "grupo": "fecha",
          "match": {
            "producto": filtros[EnvironmentMisTransacciones
                    .misTransaccionesClaveProducto] ??
                '',
            "proceso": filtros[EnvironmentMisTransacciones
                    .misTransaccionesClaveProcesoIndustrial] ??
                '',
            "idDepositoOLoteOrigen": filtros[EnvironmentMisTransacciones
                    .misTransaccionesClaveDeposito] ??
                filtros[
                    EnvironmentMisTransacciones.misTransaccionesClaveLote] ??
                '',
            if (fechaDesde.isNotEmpty) "fechaDesde": fechaDesde,
            if (fechaHasta.isNotEmpty) "fechaHasta": fechaHasta,
            "limit": EnvironmentMisTransacciones.paginado,
            if (skip != -1) ...{
              "skip": skip - 1,
            }
          },
          "unidad": temporalidad.valor
        };
      case PasoActual.datosFinales:
        break;
    }
    return {};
  }
  String toIsoByTemporalidad(
    String fechaDdMmYyyy,
    Temporalidad t, {
    Extremo extremo = Extremo.inicio,
  }) {
    if (fechaDdMmYyyy.isEmpty) {
      return '';
    }
    final DateTime fechaBase = DateFormat('dd/MM/yyyy').parseUtc(fechaDdMmYyyy);
    int ultimoDiaDelMes(int year, int month) =>
        DateTime.utc(year, month + 1, 0).day;
    late DateTime resultado;
    switch (t) {
      case Temporalidad.semanal:
        if (extremo == Extremo.inicio) {
          resultado =
              DateTime.utc(fechaBase.year, fechaBase.month, fechaBase.day);
        } else {
          resultado =
              DateTime.utc(fechaBase.year, fechaBase.month, fechaBase.day);
        }
        break;
      case Temporalidad.mensual:
        if (extremo == Extremo.inicio) {
          resultado = DateTime.utc(fechaBase.year, fechaBase.month, 1);
        } else {
          final diaFin = ultimoDiaDelMes(fechaBase.year, fechaBase.month);
          resultado = DateTime.utc(fechaBase.year, fechaBase.month, diaFin);
        }
        break;
      case Temporalidad.anual:
        if (extremo == Extremo.inicio) {
          resultado = DateTime.utc(fechaBase.year, 1, 1);
        } else {
          resultado = DateTime.utc(fechaBase.year, 12, 31);
        }
        break;
    }
    return resultado.toIso8601String();
  }
  List<Map<String, dynamic>> _formatearRespuesta(
      List<Map<String, dynamic>> transacciones, PasoActual pasoActual) {
    List<Map<String, dynamic>> lstData = [];
    switch (pasoActual) {
      case PasoActual.general:
        for (final item in transacciones) {
          item['descripcion'] =
              TipoProducto.fromString(item['idProducto'] ?? '').descripcion;
        }
        lstData = transacciones;
        break;
      case PasoActual.productoProceso:
        lstData = transacciones;
        break;
      case PasoActual.deposito:
        lstData = transacciones;
        break;
      case PasoActual.lote:
        lstData = transacciones;
        break;
      case PasoActual.fecha:
        lstData = transacciones;
        break;
      case PasoActual.datosFinales:
        lstData = transacciones;
        break;
    }
    return lstData;
  }
  static Map<String, dynamic> filtrosToCriterio(
    Map<String, dynamic> filtros,
  ) {
    final configApp = InitConfig();
    Map<String, dynamic> criterio = {};
    String tipoProducto =
        filtros[EnvironmentMisTransacciones.misTransaccionesClaveProducto] ??
            '';
    String proceso = filtros[EnvironmentMisTransacciones
            .misTransaccionesClaveProcesoIndustrial] ??
        '';
    final procesoIndustrial = ProcesosIndustriales.fromString(proceso);
    final processoParaConsulta = ProcesosIndustriales.claveFromProceso(proceso);
    String deposito =
        filtros[EnvironmentMisTransacciones.misTransaccionesClaveDeposito] ??
            '';
    criterio['data.estadoProcesamiento'] = proceso;
    if (procesoIndustrial == ProcesosIndustriales.cosecha ||
        procesoIndustrial == ProcesosIndustriales.pesaje) {
      criterio['data.$processoParaConsulta.idLoteOrigen'] = deposito;
    } else {
      criterio['data.$processoParaConsulta.idDeposito'] = deposito;
    }
    String fDesde =
        filtros[EnvironmentMisTransacciones.misTransaccionesClaveFechaDesde] ??
            '';
    String fHasta =
        filtros[EnvironmentMisTransacciones.misTransaccionesClaveFechaHasta] ??
            '';
    final List<Map<String, dynamic>> filtrosParaConsulta = [
      {EnvironmentApiRest.estado: EstadoRegistro.activo.valor},
      {
        '\$or': [
          {
            'data.idPropietario':
                configApp.apiRest.cloudDb.dataShpProvider.idColeccionAuth
          },
          {
            'data.idAdministrador':
                configApp.apiRest.cloudDb.dataShpProvider.idColeccionAuth
          },
          {
            'data.idPrestadorServicio':
                configApp.apiRest.cloudDb.dataShpProvider.idColeccionAuth,
          },
        ]
      },
      {'data.producto': tipoProducto},
      {'data.estadoProcesamiento': proceso},
      if (procesoIndustrial == ProcesosIndustriales.cosecha &&
          deposito.isNotEmpty)
        {'data.$processoParaConsulta.idLoteOrigen': deposito}
      else if (deposito.isNotEmpty)
        {'data.$processoParaConsulta.idDeposito': deposito},
    ];
    if (fDesde.isNotEmpty && fHasta.isNotEmpty) {
      filtrosParaConsulta.add({
        "data.fechaElaboracion": {
          "\$gte": {"\$date": fDesde},
          "\$lte": {"\$date": fHasta}
        }
      });
    } else if (fDesde.isNotEmpty) {
      filtrosParaConsulta.add({
        "data.fechaElaboracion": {
          "\$gte": {"\$date": fDesde}
        }
      });
    } else if (fHasta.isNotEmpty) {
      filtrosParaConsulta.add({
        "data.fechaElaboracion": {
          "\$lte": {"\$date": fHasta}
        }
      });
    }
    return {
      '\$and': [
        ...filtrosParaConsulta
      ]
    };
  }
  static String fechaISOParaMongo(String valor, Temporalidad temporalidad) {
    final DateFormat formatter = DateFormat('dd/MM/yyyy');
    switch (temporalidad) {
      case Temporalidad.anual:
        final anio = int.tryParse(valor);
        if (anio != null) {
          return formatter.format(DateTime(anio, 1, 1));
        }
        break;
      case Temporalidad.mensual:
        final partes = valor.split('-');
        if (partes.length == 2) {
          final anio = int.tryParse(partes[0]);
          final mes = int.tryParse(partes[1]);
          if (anio != null && mes != null) {
            return formatter.format(DateTime(anio, mes, 1));
          }
        }
        break;
      case Temporalidad.semanal:
        final fecha = DateTime.tryParse(valor);
        if (fecha != null) {
          return formatter.format(fecha);
        }
        break;
    }
    return '';
  }
}
