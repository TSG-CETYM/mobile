import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/config_columna/config_columna_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/dynamic_crud/dynamic_crud_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/utils/utils_ui.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/dynamic_list_widget.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/tabla/tabla.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:flutter_utils_providers/flutter_utils_providers.dart';
import 'package:view_ui_flutter/widgets/tabla_2/models/column_tabla.dart';
import 'package:view_ui_flutter/widgets/tabla_2/models/row_tabla.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/pesaje_bascula/pesaje_bascula_bloc.dart';
import 'package:yerba_mate_app/global/environment.dart';
class TablaPesajeBascula extends StatefulWidget {
  const TablaPesajeBascula({
    super.key,
    required this.mostrarBotonesAdicionales,
    required this.btnAccionAdicional,
    required this.onAgregaRegistro,
    required this.onModificaRegistro,
    required this.titulo,
    required this.subtitulo,
  });
  final bool mostrarBotonesAdicionales;
  final Widget btnAccionAdicional;
  final Function onAgregaRegistro;
  final String titulo;
  final String subtitulo;
  final Function(String) onModificaRegistro;
  @override
  State<TablaPesajeBascula> createState() => _TablaPesajeBasculaState();
}
class _TablaPesajeBasculaState extends State<TablaPesajeBascula> {
  List<ColumnTabla> lstColumns = [];
  List<List<RowTabla>> lstRows = [];
  List<Map<String, dynamic>> lstData = [];
  Map<String, dynamic> esquema = {};
  String idItemFoco = '';
  int indiceFoco = 0;
  String idItemSeleccionado = '';
  final focusNode = FocusNode();
  void _guardaConfiguracionColumnasTabla(List<ColumnTabla> lstColumns) {
    setState(() {
      lstColumns = lstColumns;
      lstRows.clear();
      _generaFilasTabla();
      _guardaConfigColumna(lstColumns);
    });
  }
  void configuraColumnas(Map<String, dynamic> esquemaState) {
    setState(() {
      lstColumns.clear();
      esquema = {...esquemaState};
      esquema = UtilsUi.sortMapByOrder(esquema, EnvironmentForm.ordenTabla);
      _generaModeloColumnasTabla(
        context.read<ConfigColumnaBloc>().state.configViasualizacionColumna,
      );
    });
  }
  void _generaModeloColumnasTabla(Map<String, dynamic> configuracionColumna) {
    List<Map<String, dynamic>> configColumnas =
        _configuracionColumnaDesdeEsquema(esquema);
    for (final columna in configColumnas) {
      lstColumns.add(
        ColumnTabla(
          isFiltrar: false,
          titulo: columna[CamposPropiedadEsquema.label.name] ?? '',
          clave: columna[EnvironmentForm.clave] ?? '',
          ancho: _convertirValorDouble(
            '${columna[EnvironmentForm.anchoColumna] ?? 0.0}',
          ),
          ocultar: UtilsUi.obtieneVisibilidadColumna(
            configuracionColumna,
            columna[EnvironmentForm.clave],
            Environment.coleccionRegistroPesaje,
          ),
          tipoDato:
              columna[CamposPropiedadEsquema.tipoDato.name] ?? TipoDato.string,
          ordenTabla: _convertirValorInt(
            '${columna[EnvironmentForm.ordenTabla] ?? 0}',
          ),
          anchoMode: columna[EnvironmentForm.anchoMode],
        ),
      );
    }
    final estado = FlutterUtilsProvider.determinaValorCampo([
      'estado',
    ], esquema);
    if (estado != null && '$estado' == 'true') {
      lstColumns.add(
        ColumnTabla(
          clave: 'estado',
          ancho: 140,
          anchoMode: ColumnAnchoMode.fijo,
          titulo: 'Estado',
        ),
      );
    }
    lstColumns.sort((a, e) => a.ordenTabla.compareTo(e.ordenTabla));
  }
  static double _convertirValorDouble(dynamic valor) {
    return double.tryParse('$valor') ?? 0;
  }
  static int _convertirValorInt(dynamic valor) {
    return int.tryParse(valor) ?? 0;
  }
  List<Map<String, dynamic>> _configuracionColumnaDesdeEsquema(
    Map<String, dynamic> esquema,
  ) {
    if (esquema.isEmpty) return [];
    if (esquema[CamposPropiedadEsquema.properties.name]?.isEmpty ?? true) {
      return [];
    }
    List<Map<String, dynamic>> lstConfiguracionColumna = [];
    Map<String, dynamic> properties = {
      ...esquema[CamposPropiedadEsquema.properties.name],
    };
    properties = {
      ...UtilsUi.sortMapByOrder(properties, EnvironmentForm.ordenTabla),
    };
    for (final property in properties.entries) {
      if (_agregaColumna(property.value)) {
        lstConfiguracionColumna.add({
          EnvironmentForm.clave: property.key,
          ..._propiedadesColumna(property.value, property.key),
        });
      }
    }
    return lstConfiguracionColumna;
  }
  void configuraFilas(List<Map<String, dynamic>> lstDataState) {
    setState(() {
      lstRows.clear();
      lstData = [...lstDataState];
      _generaFilasTabla();
    });
  }
  List<RowTabla> _procesaDataParaTabla(Map<String, dynamic> data) {
    List<RowTabla> lstDataProcesado = [];
    if (data[EnvironmentApiRest.data]?.isEmpty ?? true) {
      return [];
    }
    for (final columna in lstColumns) {
      if (columna.ocultar) continue;
      String valorCampo = _obtieneValorCampo(
        data,
        columna.clave,
        columna.tipoDato,
      );
      final (:tipoId, :id) = DynamicCrudFunc.determinaId(data: data);
      lstDataProcesado.add(
        RowTabla(
          claveColumna: columna.clave,
          id: id,
          tipoId: tipoId,
          valor: _formateaValorCampo(valorCampo, columna),
          alignment: _determinaAlignment(columna.tipoDato),
        ),
      );
    }
    return lstDataProcesado;
  }
  String _formateaValorCampo(String valorCampo, ColumnTabla columna) {
    if (columna.clave == Environment.registroPesajePesoBruto ||
        columna.clave == Environment.registroPesajePesoTara) {
      if (valorCampo.isNotEmpty) {
        try {
          final double peso = double.parse(valorCampo);
          return '${peso.toStringAsFixed(2)} kg';
        } catch (e) {
          return valorCampo;
        }
      }
    }
    return UtilsUi.formateoValorParaUi(
      esquema: esquema,
      tipoDato: columna.tipoDato,
      valor: valorCampo,
      claveEsquema: columna.clave.split('.'),
    );
  }
  void _generaFilasTabla() {
    for (final fila in lstData) {
      List<RowTabla> dataTabla = _procesaDataParaTabla(fila);
      lstRows.add(dataTabla);
    }
  }
  void _guardaConfigColumna(List<ColumnTabla> lstColumns) {
    return context.read<ConfigColumnaBloc>().add(
      OnGuardarConfiguracionColumna(
        configColumna: UtilsUi.obtenerConfiguracionColumna(lstColumns),
        coleccion: Environment.coleccionRegistroPesaje,
      ),
    );
  }
  String _obtieneValorCampo(
    Map<String, dynamic> data,
    String claveCampo,
    TipoDato tipoDato,
  ) {
    String valorCampo = '';
    if (data[EnvironmentApiRest.data].containsKey(
      '$claveCampo${EnvironmentApiRest.dynamicValue}',
    )) {
      valorCampo =
          '${data[EnvironmentApiRest.data]['$claveCampo${EnvironmentApiRest.dynamicValue}']}';
    } else {
      valorCampo =
          '${data[EnvironmentApiRest.data]?[claveCampo] ?? data[claveCampo] ?? ''}';
    }
    switch (tipoDato) {
      case TipoDato.lista:
        final listaAux = FlutterUtilsProvider.convierteStringaLista(valorCampo);
        if (listaAux.isEmpty) {
          valorCampo = '';
        }
        break;
      case TipoDato.decimal ||
          TipoDato.entero ||
          TipoDato.moneda ||
          TipoDato.booleano ||
          TipoDato.string ||
          TipoDato.url ||
          TipoDato.jsonString ||
          TipoDato.fecha ||
          TipoDato.fechaHora ||
          TipoDato.coleccion ||
          TipoDato.unKnown ||
          TipoDato.correo ||
          TipoDato.ubicacion ||
          TipoDato.filePicker ||
          TipoDato.cuit:
        if (valorCampo == '[]') {
          valorCampo = '';
        }
    }
    return valorCampo;
  }
  Alignment _determinaAlignment(TipoDato type) {
    switch (type) {
      case TipoDato.entero || TipoDato.decimal || TipoDato.moneda:
        return Alignment.centerRight;
      default:
        return Alignment.centerLeft;
    }
  }
  bool _agregaColumna(Map<String, dynamic> propiedad) {
    return propiedad[EnvironmentApiRest.mostrarTabla] ?? false;
  }
  Map<String, dynamic> _propiedadesColumna(
    Map<String, dynamic> propiedad,
    String clave,
  ) {
    return {
      CamposPropiedadEsquema.label.name:
          '${propiedad[CamposPropiedadEsquema.label.name] ?? clave}',
      EnvironmentForm.anchoColumna:
          propiedad[EnvironmentForm.anchoColumna] ?? 0.0,
      CamposPropiedadEsquema.tipoDato.name: _obtieneTypeEsquema(
        propiedad[CamposPropiedadEsquema.tipoDato.name],
      ),
      EnvironmentForm.anchoMode: _obtenerModoAjuste(
        propiedad[EnvironmentForm.anchoMode],
      ),
    };
  }
  TipoDato _obtieneTypeEsquema(String? type) => TipoDato.values.firstWhere(
    (element) => element.name == type,
    orElse: () => TipoDato.string,
  );
  ColumnAnchoMode _obtenerModoAjuste(String? modoAjuste) =>
      ColumnAnchoMode.values.firstWhere(
        (element) => element.name == modoAjuste,
        orElse: () => ColumnAnchoMode.expandir,
      );
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constrains) {
        return MultiBlocListener(
          listeners: [
            BlocListener<PesajeBasculaBloc, PesajeBasculaState>(
              listenWhen: (previous, current) =>
                  !current.isWorking && current.error.isEmpty,
              listener: (_, state) => _listenerPesajeBascula(state),
            ),
            BlocListener<DynamicCrudBloc, DynamicCrudState>(
              listenWhen: (previous, current) =>
                  !current.isWorking && current.error.isEmpty,
              listener: (_, state) => _listenerDynamicCrud(state),
            ),
          ],
          child: BlocBuilder<PesajeBasculaBloc, PesajeBasculaState>(
            builder: (context, statePesajeBascula) {
              return SizedBox(
                width: constrains.maxWidth,
                height: constrains.maxHeight,
                child: _buildLstFromSizeScream(context, statePesajeBascula),
              );
            },
          ),
        );
      },
    );
  }
  void _listenerDynamicCrud(DynamicCrudState state) {
    switch (state.accion) {
      case DynamicCrudBloc.blocOnModificarDataDynamicCrud:
        String idServerState = state.data[EnvironmentApiRest.idServer] ?? '';
        bool edicionNuevo =
            (idServerState == idItemSeleccionado) ||
            state.accion == DynamicCrudBloc.blocOnNuevaDataDynamicCrud;
        if (edicionNuevo) {
          if (state.accion == DynamicCrudBloc.blocOnNuevaDataDynamicCrud) {
            idItemSeleccionado = '';
          }
        } else {
          idItemSeleccionado = idServerState;
        }
    }
  }
  void _listenerPesajeBascula(PesajeBasculaState state) {
    if (state.error.isEmpty) {
      switch (state.accion) {
        case PesajeBasculaBloc.blocOnInitPesajeBascula:
          WidgetsBinding.instance.addPostFrameCallback((_) {
            configuraColumnas(state.esquema);
          });
        case PesajeBasculaBloc.blocOnObtenerPesajeBascula:
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (lstColumns.isEmpty) {
              configuraColumnas(state.esquema);
            }
            configuraFilas(state.lstData);
          });
      }
    }
  }
  DynamicTable _buildLstFromSizeScream(
    BuildContext context,
    PesajeBasculaState statePesajeBascula,
  ) {
    final paginado = statePesajeBascula.paginado;
    return DynamicTable(
      onSyncData: () =>
          context.read<PesajeBasculaBloc>().add(const OnSincronizarData()),
      tituloBtnAgregar: 'Nuevo pesaje',
      btnReportes: widget.btnAccionAdicional,
      mostrarBotonReportes: widget.mostrarBotonesAdicionales,
      consultaPersonalizada: {},
      ocultarAgregar: false,
      titulo: widget.titulo,
      subtitulo: widget.subtitulo,
      idSeleccion: idItemSeleccionado,
      onModificaRegistro: widget.onModificaRegistro,
      modoBuscador: false,
      onGuardarConfiguracion: _guardaConfiguracionColumnasTabla,
      onAgregaRegistro: widget.onAgregaRegistro,
      coleccion: Environment.coleccionRegistroPesaje,
      columns: [...lstColumns],
      data: [...lstRows],
      totalItemsActual: paginado.totalItems,
      skipActual: paginado.skip,
      limitActual: paginado.limit,
      paginaAnterior: () => _ejecutaPaginado(avanPage: AvanPage.down),
      paginaFinal: () => _ejecutaPaginado(avanPage: AvanPage.end),
      paginaInicial: () => _ejecutaPaginado(avanPage: AvanPage.initial),
      paginaSiguiente: () => _ejecutaPaginado(avanPage: AvanPage.up),
    );
  }
  void _ejecutaPaginado({required AvanPage avanPage}) {
    context.read<PesajeBasculaBloc>().add(
      OnObtenerPesajeBascula(avanPage: avanPage, params: {}),
    );
  }
}
