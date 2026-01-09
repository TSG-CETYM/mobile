part of 'transaccion_venta.dart';
class CardProductoresPrimariosSeleccionados extends StatelessWidget {
  const CardProductoresPrimariosSeleccionados({
    super.key,
  });
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LiquidacionBloc, LiquidacionState>(
      builder: (context, state) {
        return Card(
          child: Container(
            padding: const EdgeInsets.all(10),
            width: double.infinity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomTextWidget(
                  'Productores Seleccionados:',
                  baseFontSize: 22,
                  maxFontSize: 22,
                  minFontSize: 22,
                  bold: true,
                  ignorarEscalado: true,
                ),
                const SizedBox(height: 15),
                Wrap(
                  runSpacing: 5,
                  spacing: 5,
                  children: [
                    if (state.lstIdVendedor.isEmpty)
                      _CardItemSeleccionadoProductor()
                    else
                      ...state.lstIdVendedor.map(
                        (idVendedor) => _CardItemSeleccionadoProductor(
                          transaccionVenta: buscarTransaccionVenta(
                              state: state, idVendedor: idVendedor),
                          onPressed: () {
                            context.read<LiquidacionBloc>().add(
                                  OnSeleccionarVendedor(idVendedor: idVendedor),
                                );
                          },
                        ),
                      ),
                  ],
                )
              ],
            ),
          ),
        );
      },
    );
  }
  Map<String, dynamic> buscarTransaccionVenta(
      {required LiquidacionState state, required String idVendedor}) {
    return state.lstTransaccionVenta.firstWhere(
        (transaccion) => transaccion['data']['idVendedor'] == idVendedor,
        orElse: () => {});
  }
}
class _CardItemSeleccionadoProductor extends StatefulWidget {
  final Map<String, dynamic>? transaccionVenta;
  final Function()? onPressed;
  const _CardItemSeleccionadoProductor({
    this.transaccionVenta,
    this.onPressed,
  });
  @override
  State<_CardItemSeleccionadoProductor> createState() =>
      _CardItemSeleccionadoProductorState();
}
class _CardItemSeleccionadoProductorState
    extends State<_CardItemSeleccionadoProductor> {
  String buscarDenominacion() {
    return widget.transaccionVenta != null
        ? FlutterUtilsProvider.determinaValorCampo(
                [EnvironmentApiRest.data, 'idVendedor_dynamicValue'],
                widget.transaccionVenta!) ??
            ''
        : 'Todos los Productores';
  }
  String buscarCuit() {
    return widget.transaccionVenta != null
        ? FlutterUtilsProvider.determinaValorCampo(
                [EnvironmentApiRest.data, 'cuit_dynamicValue'],
                widget.transaccionVenta!) ??
            ''
        : 'Selección por defecto';
  }
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: decorationCard(),
      padding: EdgeInsets.symmetric(horizontal: 15, vertical: 5),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomTextWidget(
                  buscarDenominacion(),
                  baseFontSize: 28,
                  maxFontSize: 28,
                  minFontSize: 28,
                  bold: true,
                  maxLines: 3,
                  ignorarEscalado: true,
                  color: ThemeCDM.colorVerdeOscuroCeTYM,
                ),
                TextWidget.textSmall(
                  colorTextoDark: ThemeCDM.colorVerde,
                  colorTextoLight: ThemeCDM.colorVerde,
                  maxlineas: 3,
                  texto: buscarCuit(),
                ),
              ],
            ),
          ),
          if (widget.onPressed != null)
            Padding(
              padding: const EdgeInsets.only(left: 50),
              child: InkWell(
                onTap: widget.onPressed,
                child: Icon(
                  Icons.close,
                  color: Colors.red,
                ),
              ),
            ),
        ],
      ),
    );
  }
  BoxDecoration decorationCard() {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(5),
      border: Border.all(
        color: ThemeCDM.colorVerde,
      ),
    );
  }
}
class DropDownProductores extends StatelessWidget {
  final double? width;
  final String labelTitulo;
  const DropDownProductores({super.key, this.width, required this.labelTitulo});
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LiquidacionBloc, LiquidacionState>(
      builder: (context, state) {
        return SizedBox(
          width: width,
          child: TextfieldWidget.busqueda(
            loadingData: state.isWorking,
            lstOpciones: cargarValoresDropdown(state: state),
            labelTitulo: labelTitulo,
            tituloNegrita: true,
            onChanged: (p0) {
              context.read<LiquidacionBloc>().add(
                    OnSeleccionarVendedor(idVendedor: p0.idItem),
                  );
            },
          ),
        );
      },
    );
  }
  List<ItemModel> cargarValoresDropdown({required LiquidacionState state}) {
    List<ItemModel> productoresPrimarios = [];
    Set<String> idsAgregados = {};
    for (var productor in state.lstTransaccionVenta) {
      String? idServer = productor[EnvironmentApiRest.idServer];
      if (!state.lstIdVendedor.contains(idServer)) {
        String idVendedor = FlutterUtilsProvider.determinaValorCampo(
                [EnvironmentApiRest.data, 'idVendedor'], productor) ??
            idServer;
        final descripcion = FlutterUtilsProvider.determinaValorCampo(
                [EnvironmentApiRest.data, 'idVendedor_dynamicValue'],
                productor) ??
            idServer;
        if (descripcion! is List) continue;
        if (!idsAgregados.contains(idVendedor)) {
          productoresPrimarios.add(ItemModel(
            idItem: idVendedor,
            descripcionItem: descripcion,
          ));
          idsAgregados.add(idVendedor);
        }
      }
    }
    return productoresPrimarios;
  }
}
