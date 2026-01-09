import 'package:auth_api_rest_mobile/bloc/auth/auth_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:view_ui_flutter/widgets/widgets.dart';
import 'package:yerba_mate_app/bloc/inventario_inicial/inventario_inicial_bloc.dart';
import 'package:yerba_mate_app/global/environment.dart';
import 'package:yerba_mate_app/global/theme.dart';
import 'package:yerba_mate_app/router/go_router.dart';
import 'package:yerba_mate_app/utils/utils_ui.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/custom_button.dart';
import 'package:yerba_mate_app/widgets/buttons/boton_txt_personalizado.dart';
import 'package:yerba_mate_app/widgets/custom_text_widget.dart';
class AdminInventarioInicial extends StatelessWidget {
  const AdminInventarioInicial({super.key});
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
      builder: (context, stateUi) {
        return BlocBuilder<AuthBloc, AuthState>(
          builder: (context, stateAuth) {
            return BlocBuilder<InventarioInicialBloc, InventarioInicialState>(
              builder: (context, stateInventarioInicial) {
                return SingleChildScrollView(
                  child: Wrap(
                    spacing: 20,
                    runSpacing: 15,
                    alignment: WrapAlignment.center,
                    children: [
                      ...stateInventarioInicial.lstOpcionesHabilitadas
                          .where((element) => UtilsUi.rutaHabilitada(
                              ruta: element['ruta'] ?? '',
                              usuarioAuth: stateAuth.usuarioAuth))
                          .map((opcion) => ItemTarjeta(opcion: opcion))
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}
class ItemTarjeta extends StatefulWidget {
  const ItemTarjeta({super.key, required this.opcion});
  final Map<String, dynamic> opcion;
  @override
  State<ItemTarjeta> createState() => _ItemTarjetaState();
}
class _ItemTarjetaState extends State<ItemTarjeta> {
  bool isSeleccionado = false;
  late TextEditingController _controllerCantidad;
  String idSeleccionado = '';
  @override
  void initState() {
    super.initState();
    _controllerCantidad = TextEditingController(text: '0');
  }
  @override
  void dispose() {
    _controllerCantidad.dispose();
    super.dispose();
  }
  void _listenerInventarioInicial(InventarioInicialState state) {
    if (state.error.isEmpty) {
      if (state.accion ==
          InventarioInicialBloc.blocOnNuevaTransaccionInvetarioInicial) {
        if (idSeleccionado == widget.opcion['_id']) {
          setState(() {
            isSeleccionado = false;
            _controllerCantidad.clear();
            idSeleccionado = '';
          });
          context.customGo(widget.opcion['ruta']);
        }
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    return BlocConsumer<InventarioInicialBloc, InventarioInicialState>(
      listenWhen: (previous, current) => !current.isWorking,
      listener: (_, state) => _listenerInventarioInicial(state),
      builder: (context, state) {
        return LayoutBuilder(builder: (context, constrains) {
          return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
            builder: (context, stateUi) {
              return SizedBox(
                width: determianarTamanioAnchoTarjeta(stateUi, constrains),
                child: Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  elevation: 2,
                  color: Colors.white,
                  child: Column(
                    children: [
                      _buildPlaceholderIconProducto(stateUi, constrains),
                      _buildPlaceholderDatosProducto(context, state),
                    ],
                  ),
                ),
              );
            },
          );
        });
      },
    );
  }
  Container _buildPlaceholderDatosProducto(
      BuildContext context, InventarioInicialState state) {
    return Container(
        padding: const EdgeInsets.all(10),
        child: Column(
          children: [
            _buildNombreTarjeta(),
            _buildSeparador(),
            _buildCampoNumericoTarjeta(),
            _buildSeparador(),
            _buildBotonTarjeta(context: context, isWorking: isWorking(state)),
          ],
        ));
  }
  Container _buildPlaceholderIconProducto(
      InfoUiAppState stateUi, BoxConstraints constrains) {
    return Container(
      width: double.infinity,
      height: determianarTamanioAltoSeccionIcono(stateUi, constrains),
      color: ThemeCDM.colorVerdeOscuroCeTYM.withValues(alpha: 0.09),
      child: Icon(
        determinarIcono(),
        color: ThemeCDM.colorVerdeClaroCeTYM.withValues(alpha: 0.5),
        size: determianarTamanioIcono(stateUi, constrains),
      ),
    );
  }
  IconData determinarIcono() {
    TipoProducto producto = widget.opcion['producto'] ?? TipoProducto.ninguno;
    return producto.icono;
  }
  bool isWorking(InventarioInicialState state) {
    return state.isWorking &&
        state.accion ==
            InventarioInicialBloc.blocOnNuevaTransaccionInvetarioInicial;
  }
  Widget _buildCampoNumericoTarjeta() {
    return isSeleccionado
        ? Row(
            mainAxisAlignment: MainAxisAlignment.end,
            spacing: 10,
            children: [
              Flexible(
                child: TextfieldWidget.numeroReal(
                  controller: _controllerCantidad,
                ),
              ),
              CustomTextWidget(
                'Kg',
                bold: true,
                baseFontSize: 18,
                maxFontSize: 18,
                minFontSize: 15,
              ),
            ],
          )
        : SizedBox.shrink();
  }
  ActionButtons _buildBotonTarjeta(
          {required BuildContext context, required bool isWorking}) =>
      ActionButtons(
        isSeleccionado: isSeleccionado,
        isWorking: isWorking,
        onAccionPrincipal: () => _accionBotonPrincipal(),
        onCancelar: () => _accionBotonCancelar(),
      );
  void _accionBotonPrincipal() => setState(() {
        if (isSeleccionado) {
          double cantidad = double.tryParse(_controllerCantidad.text) ?? 0;
          context.read<InventarioInicialBloc>().add(
              OnNuevaTransaccionInvetarioInicial(
                  id: widget.opcion['_id'], cantidad: cantidad));
        } else {
          idSeleccionado = widget.opcion['_id'];
          isSeleccionado = true;
        }
      });
  void _accionBotonCancelar() => setState(() {
        _controllerCantidad.clear();
        isSeleccionado = false;
        idSeleccionado = '';
      });
  SizedBox _buildSeparador() {
    return SizedBox(
      height: 10,
    );
  }
  Align _buildNombreTarjeta() {
    return Align(
      alignment: Alignment.centerLeft,
      child: TextWidget.textLarge(
        tipoFuente: FontWeight.bold,
        texto: widget.opcion['opcion'] ?? '',
        colorTextoDark: Colors.black,
        colorTextoLight: Colors.black,
        maxlineas: 3,
      ),
    );
  }
  double determianarTamanioAnchoTarjeta(
      InfoUiAppState state, BoxConstraints constrains) {
    switch (state.screenType) {
      case ScreenType.expanded:
        return 350;
      case ScreenType.medium:
        return 270;
      default:
        return constrains.maxWidth * 0.8;
    }
  }
  double determianarTamanioAltoSeccionIcono(
      InfoUiAppState state, BoxConstraints constrains) {
    switch (state.screenType) {
      case ScreenType.expanded:
        return 230;
      case ScreenType.medium:
        return 150;
      default:
        return constrains.maxWidth * 0.50;
    }
  }
  double determianarTamanioIcono(
      InfoUiAppState state, BoxConstraints constrains) {
    switch (state.screenType) {
      case ScreenType.expanded:
        return 130;
      case ScreenType.medium:
        return 100;
      default:
        return 130;
    }
  }
}
class ActionButtons extends StatelessWidget {
  const ActionButtons({
    super.key,
    required this.isSeleccionado,
    required this.isWorking,
    required this.onCancelar,
    required this.onAccionPrincipal,
  });
  final bool isSeleccionado;
  final bool isWorking;
  final Function() onCancelar;
  final Function() onAccionPrincipal;
  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (isSeleccionado) _buildCancelButton(),
          const SizedBox(width: 10),
          _buildPrimaryWidget(),
        ],
      ),
    );
  }
  ButtonTxt _buildCancelButton() => ButtonTxt(
        onPressed: onCancelar,
        descripcion: 'Cancelar',
        colorTexto: ThemeCDM.colorMarron,
      );
  Widget _buildPrimaryWidget() {
    if (isWorking && isSeleccionado) {
      return const SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          color: ThemeCDM.colorVerdeOscuroCeTYM,
        ),
      );
    }
    return CustomButton(
      textoBoton: isSeleccionado ? 'Establecer' : 'Seleccionar',
      onPressed: onAccionPrincipal,
      anchoBoton: 100,
    );
  }
}
