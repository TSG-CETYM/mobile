import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/stream_data/stream_data_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/formulario_dinamico_view.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/cosecha_hv/cosecha_hv_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/custom_button.dart';
import 'package:yerba_mate_app/widgets/contenedor_responsive_formularios.dart';
class FichaProductorWeb extends StatelessWidget {
  const FichaProductorWeb({
    super.key,
    required this.infoState,
  });
  final InfoUiAppState infoState;
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StreamDataBloc, StreamDataState>(
      builder: (context, stateStream) {
        return BlocBuilder<CosechaHvBloc, CosechaHvState>(
          builder: (context, stateCosechaHv) {
            return LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
              return Stack(
                alignment: Alignment.center,
                children: [
                  ContenedorResponsiveFormularios(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          FormularioDinamicoView(
                            data: stateCosechaHv.data,
                            esquema: stateCosechaHv.esquema,
                            screenType: infoState.screenType,
                            modoEdicion: false,
                            ignorarActualizaciones: false,
                            padding: EdgeInsets.zero,
                          ),
                          Padding(
                            padding: EdgeInsets.only(top: 7, right: 15),
                            child: CustomButton(
                                isWorking: stateCosechaHv.isWorking &&
                                    stateCosechaHv.accion ==
                                        CosechaHvBloc.blocOnValidaCosechaHv,
                                anchoBoton: 250,
                                textoBoton: 'Guardar',
                                onPressed: () {
                                  context.read<CosechaHvBloc>().add(
                                      OnValidaCosechaHv(
                                          data: stateCosechaHv.data,
                                          streamValue: stateStream.streamValue,
                                          streamCampoValue:
                                              stateStream.streamCampoValue));
                                }),
                          )
                        ],
                      ),
                    ),
                  ),
                ],
              );
            });
          },
        );
      },
    );
  }
}
