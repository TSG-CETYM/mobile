import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/stream_data/stream_data_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/formulario_dinamico_view.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/cosecha_hv/cosecha_hv_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/custom_button.dart';
import 'package:yerba_mate_app/widgets/contenedor_responsive_formularios.dart';
class FichaProductorMobile extends StatelessWidget {
  const FichaProductorMobile({
    super.key,
    required this.cosechaHvState,
    required this.streamDataState,
    required this.infoState,
  });
  final CosechaHvState cosechaHvState;
  final StreamDataState streamDataState;
  final InfoUiAppState infoState;
  @override
  Widget build(BuildContext context) {
    bool condicionIsWorking = cosechaHvState.isWorking &&
        cosechaHvState.accion == CosechaHvBloc.blocOnValidaCosechaHv;
    return ContenedorResponsiveFormularios(
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          FormularioDinamicoView(
            data: cosechaHvState.data,
            esquema: cosechaHvState.esquema,
            screenType: infoState.screenType,
            modoEdicion: false,
            ignorarActualizaciones: false,
          ),
          Positioned(
            bottom: 10,
            child: CustomButton(
                isWorking: condicionIsWorking,
                textoBoton: 'Guardar',
                onPressed: () {
                  context.read<CosechaHvBloc>().add(OnValidaCosechaHv(
                      data: cosechaHvState.data,
                      streamValue: streamDataState.streamValue,
                      streamCampoValue: streamDataState.streamCampoValue));
                }),
          )
        ],
      ),
    );
  }
}
