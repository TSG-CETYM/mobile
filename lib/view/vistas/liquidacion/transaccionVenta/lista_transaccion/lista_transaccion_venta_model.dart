part of 'lista_transaccion_venta.dart';
class TablaTransaccionesVentas extends StatefulWidget {
  final LiquidacionState state;
  const TablaTransaccionesVentas({super.key, required this.state});
  @override
  State<TablaTransaccionesVentas> createState() =>
      _TablaTransaccionesVentasState();
}
class _TablaTransaccionesVentasState extends State<TablaTransaccionesVentas> {
  List<List<RowTabla>> lstRows = [];
  List<ColumnTabla> lstColumnas = [];
  @override
  void initState() {
    super.initState();
    cargarAncho(anchoTabla: 0);
  }
  List<ColumnTabla> cargarAncho({required double anchoTabla}) {
    lstColumnas = [
      ColumnTabla(
        clave: EnvironmentApiRest.idServer,
        titulo: EnvironmentApiRest.idServer,
        ancho: 0,
        anchoMode: ColumnAnchoMode.fijo,
      ),
      ColumnTabla(
        clave: 'fecha',
        titulo: 'Fecha',
        isFiltrar: false,
        anchoMode: ColumnAnchoMode.expandir,
        agregaPrefijoData: false,
      ),
      ColumnTabla(
        clave: 'idVendedor',
        titulo: 'Vendedor',
        anchoMode: ColumnAnchoMode.expandir,
        agregaPrefijoData: false,
      ),
      ColumnTabla(
        clave: 'producto',
        titulo: 'Producto',
        anchoMode: ColumnAnchoMode.expandir,
        agregaPrefijoData: true,
      ),
      ColumnTabla(
        clave: 'cantidad',
        titulo: 'Cantidad',
        alineacion: Alignment.centerRight,
        anchoMode: ColumnAnchoMode.expandir,
        agregaPrefijoData: true,
      ),
      ColumnTabla(
        clave: 'precioUnitarioEstablecido',
        titulo: 'Precio Unitario',
        alineacion: Alignment.centerRight,
        anchoMode: ColumnAnchoMode.expandir,
        agregaPrefijoData: true,
      ),
    ];
    return lstColumnas;
  }
  List<List<RowTabla>> cargarTabla(LiquidacionState state) {
    lstRows.clear();
    List<Map<String, dynamic>> lstDataUsuarios = state.lstTransaccionVenta;
    if (lstDataUsuarios.isNotEmpty) {
      for (Map<String, dynamic> item in lstDataUsuarios) {
        List<RowTabla> lstRow = [
          ...lstColumnas.map((e) {
            dynamic data;
            Alignment alignment = Alignment.centerLeft;
            switch (e.clave) {
              case 'producto':
                data = TipoProducto.fromString(
                  cargarValorCelda(clave: e.clave, item: item),
                ).descripcion;
                break;
              case 'precioUnitarioEstablecido':
                alignment = Alignment.centerRight;
                data = '\$ ${cargarValorCelda(clave: e.clave, item: item)}   ';
                break;
              case 'cantidad':
                alignment = Alignment.centerRight;
                dynamic valor = FlutterUtilsProvider.determinaValorCampo([
                  'data',
                  'cantidad',
                ], item);
                double cantidad = double.tryParse(valor.toString()) ?? 0.0;
                final cantidadUnidad = UtilsUi.obtenerCantidadyUnidad(cantidad);
                data = '${cantidadUnidad.$1} ${cantidadUnidad.$2}   ';
                break;
              case 'fecha':
                data = FlutterUtilsProvider.convertFromISODateTime(
                  cargarValorCelda(clave: e.clave, item: item),
                );
                break;
              case EnvironmentApiRest.idServer:
                data = item[e.clave] ?? '';
                break;
              default:
                data = cargarValorCelda(clave: e.clave, item: item);
                break;
            }
            return RowTabla(
              id: '',
              tipoId: TipoId.idServer,
              alignment: alignment,
              claveColumna: e.clave,
              valor: data.toString(),
            );
          }),
        ];
        lstRows.add(lstRow);
      }
    }
    return lstRows;
  }
  dynamic cargarValorCelda({
    required String clave,
    required Map<String, dynamic> item,
  }) {
    dynamic data = '';
    if (item[EnvironmentApiRest.data].containsKey(clave)) {
      data = UtilsUi.obtenerValorCampo(
        '${clave}_dynamicValue',
        item[EnvironmentApiRest.data],
        valorPorDefecto: '',
      );
      if (data.isEmpty) {
        return item[EnvironmentApiRest.data][clave];
      }
    }
    return data;
  }
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
          builder: (context, stateUi) {
            return BlocBuilder<LiquidacionBloc, LiquidacionState>(
              builder: (context, state) {
                final rows = cargarTabla(state);
                if (stateUi.screenType == ScreenType.compact) {
                  return _LstMobile(lstRows: rows);
                }
                return Tabla(
                  lstColumns: lstColumnas,
                  lstRows: rows,
                  hoverColor: Theme.of(context).primaryColor.withAlpha(153),
                  isVisiblePaginacion: true,
                  agregaPiePagina: true,
                  subtotalLista: state.paginado.subTotal,
                  totalLista: state.paginado.totalItems,
                  lstFiltros: convertirValoresAMapDeStrings(
                    state.paginado.params,
                  ),
                  lstOpcionesCampo: {
                    'producto': establecerMapaFiltroProducto(),
                  },
                  onFiltrar: (p0) {
                    Map<String, dynamic> params = {};
                    if (p0.isNotEmpty) {
                      p0.forEach((key, value) {
                        if (key == 'idVendedor') {
                          params['idVendedor_dynamicValue.denominacion'] = {
                            r'$regex': value,
                            r'$options': 'i',
                          };
                        } else if (key == 'data.producto') {
                          params['data.producto'] = value;
                        } else {
                          try {
                            params[key] = double.parse(value.toString());
                          } catch (_) {
                            params[key] = value.toString();
                          }
                        }
                      });
                    }
                    context.read<LiquidacionBloc>().add(
                      OnObtenerTransaccionesVentaSinLiquidar(
                        params: params,
                        avanPage: AvanPage.initial,
                        criterio: CriterioPeticion.like,
                      ),
                    );
                  },
                  onInicio: () => context.read<LiquidacionBloc>().add(
                    OnObtenerTransaccionesVentaSinLiquidar(
                      params: state.paginado.params,
                      avanPage: AvanPage.initial,
                      criterio: CriterioPeticion.like,
                    ),
                  ),
                  onAnterior: () => context.read<LiquidacionBloc>().add(
                    OnObtenerTransaccionesVentaSinLiquidar(
                      params: state.paginado.params,
                      avanPage: AvanPage.down,
                      criterio: CriterioPeticion.like,
                    ),
                  ),
                  onPosterior: () => context.read<LiquidacionBloc>().add(
                    OnObtenerTransaccionesVentaSinLiquidar(
                      params: state.paginado.params,
                      avanPage: AvanPage.up,
                      criterio: CriterioPeticion.like,
                    ),
                  ),
                  onFin: () => context.read<LiquidacionBloc>().add(
                    OnObtenerTransaccionesVentaSinLiquidar(
                      params: state.paginado.params,
                      avanPage: AvanPage.end,
                      criterio: CriterioPeticion.like,
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
  Map<String, String> establecerMapaFiltroProducto() {
    final Map<String, String> mapaFiltros = {};
    for (var tipo in TipoProducto.values) {
      mapaFiltros[tipo.valor] = tipo.descripcion;
    }
    return mapaFiltros;
  }
  Map<String, dynamic> convertirValoresAMapDeStrings(
    Map<String, dynamic> mapaOriginal,
  ) {
    final Map<String, dynamic> mapaConvertido = {};
    mapaOriginal.forEach((clave, valor) {
      if (clave == "idVendedor_dynamicValue.denominacion") {
        if (valor is Map && valor.containsKey(r"$regex")) {
          mapaConvertido["idVendedor"] = valor[r"$regex"]?.toString() ?? 'null';
        } else {
          mapaConvertido["idVendedor"] = 'null';
        }
      } else {
        mapaConvertido[clave] = valor?.toString() ?? 'null';
      }
    });
    return mapaConvertido;
  }
}
class _LstMobile extends StatelessWidget {
  const _LstMobile({required this.lstRows});
  final List<List<RowTabla>> lstRows;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBarSyncButton(),
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 5.0),
        itemCount: lstRows.length,
        itemBuilder: (context, index) {
          final row = lstRows[index];
          return _Item(row: row);
        },
      ),
    );
  }
}
class _Item extends StatelessWidget {
  const _Item({required this.row});
  final List<RowTabla> row;
  @override
  Widget build(BuildContext context) {
    String obtenerValorCampo(String clave) {
      return row.firstWhere((cl) => cl.claveColumna == clave).valor;
    }
    Container contenedorItem(Widget child) {
      return Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8.0),
        ),
        padding: EdgeInsets.symmetric(horizontal: 5, vertical: 3),
        child: child,
      );
    }
    return Container(
      margin: EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: ThemeCDM.colorFondoMarron,
        border: Border.all(color: Theme.of(context).dividerColor),
        borderRadius: BorderRadius.circular(8.0),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
            blurRadius: 4.0,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                contenedorItem(
                  Text(
                    obtenerValorCampo('producto'),
                    style: TextStyle(
                      color: Theme.of(context).primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  obtenerValorCampo('precioUnitarioEstablecido'),
                  style: TextStyle(
                    color: Theme.of(context).primaryColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            SizedBox(height: 5),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text('Fecha:'),
                Expanded(
                  child: Text(
                    obtenerValorCampo('fecha'),
                    maxLines: 4,
                    textAlign: TextAlign.end,
                  ),
                ),
              ],
            ),
            SizedBox(height: 5),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text('Vendedor:'),
                Expanded(
                  child: Text(
                    obtenerValorCampo('idVendedor'),
                    maxLines: 4,
                    textAlign: TextAlign.end,
                  ),
                ),
              ],
            ),
            SizedBox(height: 5),
            Row(
              children: [
                Text('Cantidad:'),
                const Spacer(),
                Text(
                  obtenerValorCampo('cantidad'),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
