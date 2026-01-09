import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/stream_data/stream_data_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/cosecha_hv/cosecha_hv_bloc.dart';
import 'package:yerba_mate_app/view/vistas/cosecha/cosecha_productor/vistas/ficha_productor_mobile.dart';
import 'package:yerba_mate_app/view/vistas/cosecha/cosecha_productor/vistas/ficha_productor_web.dart';
class FichaCosechaProductorView extends StatelessWidget {
  const FichaCosechaProductorView({super.key});
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CosechaHvBloc, CosechaHvState>(
      builder: (context, stateCosechaHv) {
        return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
          builder: (context, stateUi) {
            return BlocBuilder<StreamDataBloc, StreamDataState>(
              builder: (context, stateStreamData) {
                if (stateUi.screenType == ScreenType.expanded ||
                    stateUi.screenType == ScreenType.medium) {
                  return FichaProductorWeb(
                    infoState: stateUi,
                  );
                }
                return FichaProductorMobile(
                  streamDataState: stateStreamData,
                  infoState: stateUi,
                  cosechaHvState: stateCosechaHv,
                );
              },
            );
          },
        );
      },
    );
  }
}
