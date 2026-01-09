import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_data_cloud_provider/flutter_data_cloud_provider.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:flutter_utils_providers/flutter_utils_providers.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/trazabiliad/trazabilidad_bloc.dart';
import 'package:yerba_mate_app/global/environment.dart';
import 'package:yerba_mate_app/utils/utils_ui.dart';
import 'package:yerba_mate_app/widgets/contenedor_lote/menu_expandible.dart';
import 'package:yerba_mate_app/widgets/trazabilidad_widget.dart';
class ContenedorLoteWidget extends StatefulWidget {
  const ContenedorLoteWidget({
    super.key,
    required this.idAuth,
    required this.data,
    required this.listaIdCantidadParaTransferenciaAdministradador,
    required this.onTap,
    required this.onElimina,
    required this.onAnulaLoteInServer,
    this.isMobile = false,
    this.maxHeight = 280,
    required this.edicionActivada,
    this.visualizaPrecio = false,
    this.visualizarPlantaIndustrial = false,
    this.permiteFraccionar = false,
    this.isTarjetaMisLiquidaciones = false, 
    this.isMostrarQr = false,
  });
  final String idAuth;
  final Map<String, dynamic> data;
  final List<Map<String, dynamic>>
      listaIdCantidadParaTransferenciaAdministradador;
  final bool edicionActivada;
  final bool visualizaPrecio;
  final bool permiteFraccionar;
  final bool visualizarPlantaIndustrial;
  final Function(Map<String, dynamic> data) onTap;
  final Function(String) onElimina;
  final Function(String)? onAnulaLoteInServer;
  final bool isMobile;
  final double maxHeight;
  final bool isTarjetaMisLiquidaciones;
  final bool isMostrarQr;
  @override
  State<ContenedorLoteWidget> createState() => _ContenedorLoteWidgetState();
}
class _ContenedorLoteWidgetState extends State<ContenedorLoteWidget> {
  final TextEditingController controller = TextEditingController();
  final List<Map<String, dynamic>> _lstIds = [];
  bool mostrarIdCompleto = false;
  late String idServer;
  late bool isSeleccionado;
  late bool soyElPropietario;
  late bool soyElAdministrador;
  late String producto;
  late String fecha;
  late String fechaElaboracion;
  late ProcesosIndustriales procesosIndustrial;
  late double cantidadDisponibleKg;
  late String unidad;
  late int divisor;
  late double cantidadDisponible;
  late double cantidad;
  late String idAdministrador;
  late String administrador;
  late String idPropietario;
  late String propietario;
  late String loteOrigen;
  late String plataIndustrial;
  late String tituloPlanta;
  late String deposito;
  late String precio;
  int cantidadItems = 0;
  @override
  void initState() {
    super.initState();
    _inicializarDatos();
  }
  @override
  void didUpdateWidget(ContenedorLoteWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    final datosActualizados = oldWidget.data != widget.data;
    final seleccionActualizada =
        _lstIds != widget.listaIdCantidadParaTransferenciaAdministradador;
    if (datosActualizados || seleccionActualizada) {
      _inicializarDatos();
    }
  }
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
  void _inicializarDatos() {
    try {
      _lstIds.clear();
      _lstIds.addAll(widget.listaIdCantidadParaTransferenciaAdministradador);
      final transaccion = Map<String, dynamic>.from(widget.data);
      idServer = transaccion[EnvironmentApiRest.idServer] ?? '';
      if (idServer.isEmpty) {
        throw Exception('ID de la Transaccion no disponible');
      }
      final transaccionMap = transaccion[EnvironmentApiRest.data];
      if (transaccionMap == null || transaccionMap is! Map<String, dynamic>) {
        throw Exception('Datos de transacción inválidos');
      }
      _inicializarCamposDescriptivos(transaccionMap);
      _inicializarCamposCantidad(transaccionMap);
      soyElPropietario = (idPropietario == widget.idAuth);
      soyElAdministrador = (idAdministrador == widget.idAuth);
      _verificarSeleccion();
    } catch (e, stackTrace) {
      Sentry.captureException(e, stackTrace: stackTrace);
      CloudDb.logDebug('Error al inicializar datos: $e');
      _establecerValoresPorDefecto();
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
    producto = 'No disponible';
    cantidadDisponibleKg = 0.0;
    unidad = 'Kg';
    divisor = 1;
    cantidadDisponible = 0.0;
    cantidad = 0.0;
    isSeleccionado = false;
    controller.text = '0.0';
    precio = '0.0';
    soyElPropietario = false;
    soyElAdministrador = false;
    idPropietario = '';
    idAdministrador = '';
    tituloPlanta = '';
  }
  void _inicializarCamposDescriptivos(Map<String, dynamic> transaccionMap) {
    idAdministrador = UtilsUi.obtenerValorCampo(
        Environment.transaccionKeyIdAdministrador, transaccionMap,
        valorPorDefecto: 'No disponible');
    administrador = UtilsUi.obtenerValorCampo(
        Environment.transaccionKeyIdAdministradorDynamic, transaccionMap,
        valorPorDefecto: 'No disponible');
    final estadoProcesamiento = UtilsUi.obtenerValorCampo(
        Environment.transaccionKeyEstadoProcesamiento, transaccionMap,
        valorPorDefecto: 'Sin estado');
    procesosIndustrial = ProcesosIndustriales.fromString(estadoProcesamiento);
    idPropietario = UtilsUi.obtenerValorCampo(
        Environment.transaccionKeyIdPropietario, transaccionMap,
        valorPorDefecto: 'No disponible');
    propietario = UtilsUi.obtenerValorCampo(
        Environment.transaccionKeyIdPropietarioDynamic, transaccionMap,
        valorPorDefecto: 'No disponible');
    final valorProducto = UtilsUi.obtenerValorCampo(
        Environment.transaccionKeyProducto, transaccionMap,
        valorPorDefecto: 'No disponible');
    producto = TipoProducto.fromString(valorProducto).descripcion;
    final precioObtenido = UtilsUi.obtenerValorCampo(
        Environment.transaccionKeyIdPrecioUnitario, transaccionMap,
        valorPorDefecto: '0.0');
    precio = double.tryParse(precioObtenido)?.toStringAsFixed(2) ?? '0.0';
    loteOrigen = UtilsUi.obtenerValorCampo(
        Environment.transaccionKeyIdLoteOrigenDynamic, transaccionMap,
        valorPorDefecto: '');
    _obtenerInformacionPlantaIndustrial(transaccionMap);
    final fechaEnTransaccion = UtilsUi.obtenerValorCampo(
        Environment.transaccionKeyFecha, transaccionMap,
        valorPorDefecto: '');
    fecha = FlutterUtilsProvider.convertFromISODateTime(fechaEnTransaccion) ??
        'Fecha no disponible';
    final fechaElaboracionEnTransaccion = UtilsUi.obtenerValorCampo(
        Environment.transaccionKeyFechaElaboracion, transaccionMap,
        valorPorDefecto: '');
    fechaElaboracion = FlutterUtilsProvider.convertFromISODateTime(
            fechaElaboracionEnTransaccion) ??
        'Fecha no disponible';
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
          fuente['planta']!, transaccionMap,
          valorPorDefecto: '');
      if (plantaValor.isNotEmpty) {
        plataIndustrial = plantaValor;
        deposito = UtilsUi.obtenerValorCampo(
            fuente['deposito']!, transaccionMap,
            valorPorDefecto: '');
        tituloPlanta = fuente['titulo']!;
        break;
      }
    }
  }
  void _inicializarCamposCantidad(Map<String, dynamic> dataMap) {
    final cantidadEnTransaccion = UtilsUi.obtenerValorCampo(
        Environment.transaccionKeyCantidad, dataMap,
        valorPorDefecto: '0');
    cantidadDisponibleKg = double.tryParse(cantidadEnTransaccion) ?? 0.0;
    final cantidadUnidad = UtilsUi.obtenerCantidadyUnidad(cantidadDisponibleKg);
    controller.text = cantidadUnidad.$1;
    unidad = cantidadUnidad.$2;
    divisor = cantidadUnidad.$3;
  }
  void _verificarSeleccion() {
    if (idServer.isEmpty) {
      isSeleccionado = false;
      return;
    }
    isSeleccionado = widget.listaIdCantidadParaTransferenciaAdministradador.any(
      (element) => element[Environment.transferenciaIdTransaccion] == idServer,
    );
  }
  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TrazabilidadBloc, TrazabilidadState>(
      listener: (context, state) async {
        if (_determinaSiMuestraTrazabilidad(state)) {
          await TrazabilidadWidget.mostrar(context, state.trazabiliadNew,
              isMobile: widget.isMobile);
        }
      },
      builder: (context, state) {
        return BlocBuilder<TrazabilidadBloc, TrazabilidadState>(
          builder: (context, state) {
            return MenuExpandibleWidget(
              isMostrarQr: widget.isMostrarQr,
              lstIds: _lstIds,
              isTarjetaMisLiquidaciones: widget.isTarjetaMisLiquidaciones,
              onAnulaLoteInServer: widget.onAnulaLoteInServer,
              idAuth: widget.idAuth,
              seleccionado: isSeleccionado,
              onElimina: widget.onElimina,
              onTap: widget.onTap,
              data: widget.data,
              isEdit: widget.edicionActivada,
              permiteFraccionar: widget.permiteFraccionar,
              visualizarPlantaIndustrial: widget.visualizarPlantaIndustrial,
              visualizaPrecio: widget.visualizaPrecio,
            );
          },
        );
      },
    );
  }
  bool _determinaSiMuestraTrazabilidad(TrazabilidadState state) {
    return (!state.isWorking &&
        state.error.isEmpty &&
        state.idTranzaccion == idServer &&
        state.trazabiliad.isNotEmpty &&
        state.accion == TrazabilidadBloc.blocOnObtenerTrazabilidad);
  }
}
