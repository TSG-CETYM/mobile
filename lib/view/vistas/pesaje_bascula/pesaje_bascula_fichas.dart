import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/dynamic_crud/dynamic_crud_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/stream_data/stream_data_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/formulario_dinamico_view.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/custom_button.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/pesaje_bascula/pesaje_bascula_bloc.dart';
import 'package:yerba_mate_app/view/vistas/ficha_generica_model.dart';
import 'package:yerba_mate_app/view/vistas/pesaje_bascula/restriccion_mobile_view.dart';
import 'package:yerba_mate_app/widgets/contenedor_responsive_formularios.dart';
class FichaPesajeBascula extends StatelessWidget {
  const FichaPesajeBascula(
      {super.key, required this.dynamicCrudBloc, required this.streamDataBloc});
  final DynamicCrudBloc dynamicCrudBloc;
  final StreamDataBloc streamDataBloc;
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
      builder: (context, stateUi) {
        return FichaGenericaModel(
            dynamicCrudBloc: dynamicCrudBloc,
            streamDataBloc: streamDataBloc,
            vistaWeb: VistaWebFichaBascula(
                infoState: stateUi, streamDataBloc: streamDataBloc),
            vistaMobile: PesajeBasculaRestrictionScreen());
      },
    );
  }
}
class VistaWebFichaBascula extends StatelessWidget {
  const VistaWebFichaBascula({
    super.key,
    required this.streamDataBloc,
    required this.infoState,
  });
  final StreamDataBloc streamDataBloc;
  final InfoUiAppState infoState;
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PesajeBasculaBloc, PesajeBasculaState>(
      builder: (context, statePesajeBascula) {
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
                        data: statePesajeBascula.data,
                        esquema: statePesajeBascula.esquema,
                        screenType: infoState.screenType,
                        modoEdicion: false,
                        ignorarActualizaciones: false,
                        padding: EdgeInsets.zero,
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 7.0, right: 15.0),
                        child: CustomButton(
                          anchoBoton: 250,
                          isWorking: statePesajeBascula.isWorking,
                          textoBoton: 'Guardar',
                          onPressed: () => _guardarRegistro(
                              context, statePesajeBascula, streamDataBloc),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        });
      },
    );
  }
  void _guardarRegistro(
    BuildContext context,
    PesajeBasculaState statePesajeBascula,
    StreamDataBloc streamDataBloc,
  ) =>
      context.read<PesajeBasculaBloc>().add(OnValidaPesajeBascula(
            data: statePesajeBascula.data,
            streamValue: streamDataBloc.state.streamValue,
            streamCampoValue: streamDataBloc.state.streamCampoValue,
          ));
}
