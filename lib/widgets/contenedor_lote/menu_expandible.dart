import 'package:flutter/material.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:flutter_utils_providers/flutter_utils_providers.dart';
import 'package:view_ui_flutter/widgets/inwell_widget.dart';
import 'package:yerba_mate_app/global/environment.dart';
import 'package:yerba_mate_app/utils/utils_ui.dart';
import 'package:yerba_mate_app/widgets/contenedor_lote/btn_ver_mas_menos_widget.dart';
import 'package:yerba_mate_app/widgets/contenedor_lote/cabera_menu_expandible_widget.dart';
import 'package:yerba_mate_app/widgets/contenedor_lote/cuerpo_menu_expandible_widget.dart';
import 'package:yerba_mate_app/widgets/contenedor_lote/linea_descripcion_widget.dart';
const bordeRedondeadoTarjeta = 10.0;
final colorFondoClaro = const Color(0xFFF3FFF8);
class MenuExpandibleWidget extends StatefulWidget {
  const MenuExpandibleWidget({
    super.key,
    required this.data,
    required this.isEdit,
    required this.visualizarPlantaIndustrial,
    required this.visualizaPrecio,
    required this.onElimina,
    required this.onTap,
    required this.seleccionado,
    required this.idAuth,
    required this.onAnulaLoteInServer,
    required this.permiteFraccionar,
    required this.isTarjetaMisLiquidaciones,
    required this.lstIds, required this.isMostrarQr,
  });
  final Map<String, dynamic> data;
  final String idAuth;
  final bool isEdit;
  final bool permiteFraccionar;
  final bool seleccionado;
  final bool visualizarPlantaIndustrial;
  final bool visualizaPrecio;
  final Function(String) onElimina;
  final Function(Map<String, dynamic>) onTap;
  final Function(String)? onAnulaLoteInServer;
  final bool isTarjetaMisLiquidaciones;
  final bool isMostrarQr;
  final List<Map<String, dynamic>> lstIds;
  @override
  MenuExpandibleWidgetState createState() => MenuExpandibleWidgetState();
}
class MenuExpandibleWidgetState extends State<MenuExpandibleWidget>
    with SingleTickerProviderStateMixin {
  bool _isExpanded = false;
  late String idServer;
  late bool soyElPropietario;
  late bool soyElAdministrador;
  late String fecha;
  late String fechaElaboracion;
  late ProcesosIndustriales procesosIndustrial;
  late String idAdministrador;
  late String administrador;
  late String idPropietario;
  late String propietario;
  late String loteOrigen;
  late String plataIndustrial;
  late String tituloPlanta;
  late String deposito;
  late String precio;
  late String liquidacionEnCtaCte;
  late String factura;
  late String importe;
  late String cantidadVisualizar;
  late String idComprador;
  late String comprador;
  late final AnimationController _controller;
  late final Animation<double> _animation;
  List<Widget> items = [];
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _animation = _controller.drive(CurveTween(curve: Curves.easeInOut));
    _establecerValoresPorDefecto();
    idServer = UtilsUi.obtenerValorCampo('idServer', widget.data,
        valorPorDefecto: 'ID no disponible');
    _inicializarCamposDescriptivos(widget.data);
    _construirListaInformacion();
    if (items.length <= 2) {
      _controller.value = 1;
      _isExpanded = true;
    }
  }
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
  void _construirListaInformacion() {
    items = [];
    if (!widget.isTarjetaMisLiquidaciones) {
      if (widget.visualizaPrecio) {
        items.add(LineaDescripcionWidget(
            titulo: 'Precio', descripcion: '\$ $precio'));
      }
      if (fecha != fechaElaboracion) {
        items.add(LineaDescripcionWidget(
          titulo: 'Fecha',
          descripcion: fecha,
          icono: Icons.calendar_today_outlined,
        ));
      }
      if (loteOrigen.isNotEmpty) {
        items.add(LineaDescripcionWidget(
          titulo: 'Chacra',
          descripcion: loteOrigen,
          icono: Icons.home_outlined,
        ));
      }
      if (!soyElPropietario) {
        items.add(LineaDescripcionWidget(
            titulo: 'Propietario',
            descripcion: propietario,
            icono: Icons.person_outline));
      }
      if (!soyElAdministrador) {
        final tituloAdministrador = switch (procesosIndustrial) {
          ProcesosIndustriales.cosecha ||
          ProcesosIndustriales.pesaje ||
          ProcesosIndustriales.sapecadoSecadoCanchado =>
            'Secadero',
          ProcesosIndustriales.estacionamientoInicio ||
          ProcesosIndustriales.estacionado =>
            'Estacionamiento',
          ProcesosIndustriales.molienda ||
          ProcesosIndustriales.envasado =>
            'Molino',
          _ => 'Administrador'
        };
        items.add(LineaDescripcionWidget(
            titulo: tituloAdministrador,
            descripcion: administrador,
            icono: Icons.person_outline));
      }
      if (plataIndustrial.isNotEmpty && widget.visualizarPlantaIndustrial) {
        items.add(LineaDescripcionWidget(
            titulo: tituloPlanta,
            descripcion: plataIndustrial,
            icono: Icons.factory));
      }
      if (deposito.isNotEmpty && widget.visualizarPlantaIndustrial) {
        items.add(LineaDescripcionWidget(
            titulo: 'Deposito',
            descripcion: deposito,
            icono: Icons.inventory_outlined));
      }
    } else {
      items.add(
          LineaDescripcionWidget(titulo: 'Comprador', descripcion: comprador));
      items.add(LineaDescripcionWidget(
          titulo: 'Cta.Cte', descripcion: liquidacionEnCtaCte));
      items.add(LineaDescripcionWidget(
          titulo: 'Importe Total', descripcion: importe));
      items
          .add(LineaDescripcionWidget(titulo: 'Factura', descripcion: factura));
    }
  }
  void _establecerValoresPorDefecto() {
    idServer = '';
    administrador = 'No disponible';
    plataIndustrial = 'No disponible';
    deposito = 'No disponible';
    loteOrigen = 'No disponible';
    procesosIndustrial = ProcesosIndustriales.ninguno;
    propietario = 'No disponible';
    fecha = 'No disponible';
    fechaElaboracion = 'No disponible';
    precio = '0.0';
    soyElPropietario = false;
    soyElAdministrador = false;
    idPropietario = '';
    idAdministrador = '';
    tituloPlanta = '';
    comprador = 'No disponible';
    liquidacionEnCtaCte = 'No disponible';
    cantidadVisualizar = '0.0';
    factura = 'No disponible';
    importe = '0.0';
  }
  void _inicializarCamposDescriptivos(Map<String, dynamic> transaccionMap) {
    idAdministrador = UtilsUi.obtenerValorCampo(
        'data.${Environment.transaccionKeyIdAdministrador}', transaccionMap,
        valorPorDefecto: 'No disponible');
    idPropietario = UtilsUi.obtenerValorCampo(
        'data.${Environment.transaccionKeyIdPropietario}', transaccionMap,
        valorPorDefecto: 'No disponible');
    administrador = UtilsUi.obtenerValorCampo(
        'data.${Environment.transaccionKeyIdAdministradorDynamic}',
        transaccionMap,
        valorPorDefecto: 'No disponible');
    propietario = UtilsUi.obtenerValorCampo(
        'data.${Environment.transaccionKeyIdPropietarioDynamic}',
        transaccionMap,
        valorPorDefecto: 'No disponible');
    soyElAdministrador = (idAdministrador == widget.idAuth);
    soyElPropietario = (idPropietario == widget.idAuth);
    final estadoProcesamiento = UtilsUi.obtenerValorCampo(
        'data.${Environment.transaccionKeyEstadoProcesamiento}', transaccionMap,
        valorPorDefecto: 'Sin estado');
    procesosIndustrial = ProcesosIndustriales.fromString(estadoProcesamiento);
    final precioObtenido = UtilsUi.obtenerValorCampo(
        'data.${Environment.transaccionKeyIdPrecioUnitario}', transaccionMap,
        valorPorDefecto: '0.0');
    precio = double.tryParse(precioObtenido)?.toStringAsFixed(2) ?? '0.0';
    loteOrigen = UtilsUi.obtenerValorCampo(
        'data.${Environment.transaccionKeyIdLoteOrigenDynamic}', transaccionMap,
        valorPorDefecto: '');
    _obtenerInformacionPlantaIndustrial(transaccionMap);
    final fechaEnTransaccion = UtilsUi.obtenerValorCampo(
        'data.${Environment.transaccionKeyFecha}', transaccionMap,
        valorPorDefecto: '');
    fecha = FlutterUtilsProvider.convertFromISODateTime(fechaEnTransaccion) ??
        'Fecha no disponible';
    fechaElaboracion = UtilsUi.obtenerValorCampo(
        'data.${Environment.transaccionKeyFechaElaboracion}', widget.data,
        valorPorDefecto: '');
    fechaElaboracion =
        FlutterUtilsProvider.convertFromISODateTime(fechaElaboracion) ??
            'Fecha no disponible';
    idComprador = UtilsUi.obtenerValorCampo(
        'data.${Environment.liquidacionIdComprador}', transaccionMap,
        valorPorDefecto: 'No disponible');
    comprador = UtilsUi.obtenerValorCampo(
        'data.${Environment.transaccionKeyIdCompradorDynamic}', transaccionMap,
        valorPorDefecto: 'No disponible');
    final importeObtenido = UtilsUi.obtenerValorCampo(
        'data.${Environment.liquidacionImporte}', transaccionMap,
        valorPorDefecto: '0.0');
    importe =
        FlutterUtilsProvider.formateaImporteMoneda(importe: importeObtenido);
    liquidacionEnCtaCte = UtilsUi.obtenerValorCampo(
        'data.${Environment.liquidacionEnCtaCte}${EnvironmentApiRest.dynamicValue}',
        transaccionMap,
        valorPorDefecto: 'No disponible');
    factura = UtilsUi.obtenerValorCampo(
        'data.${Environment.liquidacionFactura}', transaccionMap,
        valorPorDefecto: 'No disponible');
  }
  void _obtenerInformacionPlantaIndustrial(
      Map<String, dynamic> transaccionMap) {
    plataIndustrial = '';
    deposito = '';
    tituloPlanta = '';
    final plantasFuentes = [
      {
        'planta': Environment.transaccionKeyPesajeIdSecaderoDynamic,
        'deposito': Environment.transaccionKeyPesajeIdDepositoDynamic,
        'titulo': 'Secadero'
      },
      {
        'planta': Environment.transaccionKeySapecoIdSecaderoDynamic,
        'deposito': Environment.transaccionKeySapecoIdDepositoDynamic,
        'titulo': 'Secadero'
      },
      {
        'planta': Environment
            .transaccionKeyEstacionamientoInicioIdPlantaEstacionadoDynamic,
        'deposito':
            Environment.transaccionKeyEstacionamientoInicioIdDepositoDynamic,
        'titulo': 'Planta Estacionamiento'
      },
      {
        'planta': Environment
            .transaccionKeyEstacionamientoFinIdPlantaEstacionadoDynamic,
        'deposito':
            Environment.transaccionKeyEstacionamientoFinIdDepositoDynamic,
        'titulo': 'Planta Estacionamiento'
      },
      {
        'planta': Environment.transaccionKeyMoliendaIdPlantaMoliendaDynamic,
        'deposito': Environment.transaccionKeyMoliendaIdDepositoDynamic,
        'titulo': 'Molino'
      },
      {
        'planta': Environment.transaccionKeyEnvasadoIdPlantaEnvasadoDynamic,
        'deposito': Environment.transaccionKeyEnvasadoIdDepositoDynamic,
        'titulo': 'Molino'
      },
    ];
    for (final fuente in plantasFuentes) {
      final plantaValor = UtilsUi.obtenerValorCampo(
          'data.${fuente['planta']!}', transaccionMap,
          valorPorDefecto: '');
      if (plantaValor.isNotEmpty) {
        plataIndustrial = plantaValor;
        deposito = UtilsUi.obtenerValorCampo(
            'data.${fuente['deposito']!}', transaccionMap,
            valorPorDefecto: '');
        tituloPlanta = fuente['titulo']!;
        break;
      }
    }
  }
  void _toggleExpansion() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    });
  }
  Widget _buildChildren() {
    return SizeTransition(
        sizeFactor: _animation,
        child: CuerpoMenuExpandibleWidget(
          lstItems: [...items],
        ));
  }
  BoxDecoration _decoracionContenedorItemLista() {
    return BoxDecoration(
      color: const Color(0xffF6F4EB),
      borderRadius: BorderRadius.circular(bordeRedondeadoTarjeta),
      border: Border.all(color: Colors.transparent),
    );
  }
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 8),
      decoration: _decoracionContenedorItemLista(),
      child: InkWellWidget(
        onTap: items.length >= 3 ? _toggleExpansion : () {},
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            CabeceraContenedorWidget(
              lstIds: widget.lstIds,
              isTarjetaMisLiquidaciones: widget.isTarjetaMisLiquidaciones,
              permiteFraccionar: widget.permiteFraccionar,
              onAnulaLoteInServer: widget.onAnulaLoteInServer,
              idAuth: widget.idAuth,
              seleccionado: widget.seleccionado,
              onElimina: widget.onElimina,
              onTap: widget.onTap,
              idServer: idServer,
              isEdit: widget.isEdit,
              isMostrarQr: widget.isMostrarQr,
              data: widget.data,
              onConfirmar: (p0) {
                widget.onTap(p0);
              },
            ),
            _buildChildren(),
            if (items.length >= 3)
              BtnVerMasMenosWidget(
                isExpanded: _isExpanded,
                onPressed: () {
                  setState(() {
                    _toggleExpansion();
                  });
                },
              ),
          ],
        ),
      ),
    );
  }
}
