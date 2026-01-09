import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:flutter_utils_providers/flutter_utils_providers.dart';
import 'package:view_ui_flutter/widgets/tabla_2/models/column_tabla.dart';
import 'package:view_ui_flutter/widgets/tabla_2/models/row_tabla.dart';
import 'package:view_ui_flutter/widgets/tabla_2/tabla.dart';
import 'package:view_ui_flutter/widgets/widgets.dart';
import 'package:yerba_mate_app/bloc/liquidacion/liquidacion_bloc.dart';
import 'package:yerba_mate_app/global/environment.dart';
import 'package:yerba_mate_app/global/theme.dart';
import 'package:yerba_mate_app/router/go_router.dart';
import 'package:yerba_mate_app/utils/utils_ui.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/custom_button.dart';
import 'package:yerba_mate_app/widgets/appbar_con_sincronizar_mobile.dart';
import 'package:yerba_mate_app/widgets/listas_elementos/lista_de_elementos_mobile.dart';
part 'lista_transaccion_venta_model.dart';
class ListaTransaccionVenta extends StatelessWidget {
  const ListaTransaccionVenta({super.key});
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LiquidacionBloc, LiquidacionState>(
      builder: (context, state) {
        if (state.isWorking &&
            state.accion ==
                LiquidacionBloc.blocOnObtenerTransaccionesVentaSinLiquidar) {
          return Center(child: LoadingWidget());
        } else {
          return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
            builder: (context, stateInfoUiApp) {
              return Column(
                children: [
                  Expanded(
                    child: (stateInfoUiApp.screenType == ScreenType.compact)
                        ? _construirContenidoMobile(state)
                        : _construirContenidoWeb(context, state),
                  ),
                  Column(
                    children: [_construirBotonProcesar(state)],
                  ),
                ],
              );
            },
          );
        }
      },
    );
  }
  BlocBuilder<InfoUiAppBloc, InfoUiAppState> _construirBotonProcesar(
    LiquidacionState state,
  ) {
    return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
      builder: (context, stateUi) {
        return Container(
          alignment: stateUi.screenType == ScreenType.compact
              ? Alignment.center
              : Alignment.centerRight,
          padding: const EdgeInsets.only(bottom: 10, top: 10),
          child: CustomButton(
            anchoBoton: stateUi.screenType == ScreenType.compact ? null : 100,
            textoBoton: 'Procesar',
            desactivarCampo: state.lstTransaccionVenta.isEmpty,
            onPressed: () => context.customGo(Gorouter.transaccionVenta),
          ),
        );
      },
    );
  }
  Widget _construirContenidoMobile(LiquidacionState state) {
    return TablaTransaccionesVentas(state: state);
  }
  CardListaElementos _construirContenidoWeb(
    BuildContext context,
    LiquidacionState state,
  ) {
    return CardListaElementos(
      btnSubtitulo: _buildButtonSync(context),
      crossAxisAlignment: CrossAxisAlignment.end,
      color: Theme.of(context).colorScheme.onPrimary,
      titulo: '',
      deshabilitarScrollInterno: true,
      ocultarFiltroFecha: true,
      contenido: [Expanded(child: TablaTransaccionesVentas(state: state))],
    );
  }
  InkWellWidget _buildButtonSync(BuildContext context) {
    return InkWellWidget(
      onTap: () =>
          context.read<LiquidacionBloc>().add(OnLimpiaCacheTransaccionVenta()),
      child: Icon(
        Icons.sync,
        color: Theme.of(context).primaryColor.withValues(alpha: 0.3),
      ),
    );
  }
}
