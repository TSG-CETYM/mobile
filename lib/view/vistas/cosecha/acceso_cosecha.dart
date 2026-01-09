import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:view_ui_flutter/widgets/widgets.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/cosecha_hv/cosecha_hv_bloc.dart';
import 'package:yerba_mate_app/global/environment.dart';
import 'package:yerba_mate_app/widgets/card_acceso_apartados.dart';
class DatosCosecha extends StatelessWidget {
  const DatosCosecha({super.key});
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CosechaHvBloc, CosechaHvState>(
      builder: (context, stateCosecha) {
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            (stateCosecha.isWorking)
                ? Center(
                    child: LoadingWidget(),
                  )
                : Flexible(
                    child: ListView.builder(
                    padding: EdgeInsets.all(15.0),
                    itemCount: stateCosecha.lstOpcionesCosecha.length,
                    itemBuilder: (context, index) {
                      Map<String, dynamic> itemLst =
                          stateCosecha.lstOpcionesCosecha[index];
                      return _buildCardProduccionPrimaria(
                        titulo: itemLst['opcion'],
                        descripcion: itemLst['descripcion'],
                        imagePath: itemLst[EnvironmentApiRest.estado]
                            ? itemLst['imagePathActive']
                            : itemLst['imagePathInactive'],
                        onTap: () {
                          if (itemLst[EnvironmentApiRest.estado]) {
                            if (itemLst['perfilUsuario'] ==
                                PerfilUsuario.productorPrimario.valor) {
                              context
                                  .read<CosechaHvBloc>()
                                  .add(OnNuevaCosechaHvPP());
                            } else if (itemLst['perfilUsuario'] ==
                                PerfilUsuario.secadero.valor) {
                              context
                                  .read<CosechaHvBloc>()
                                  .add(OnNuevaCosechaHvSE());
                            } else if (itemLst['perfilUsuario'] ==
                                PerfilUsuario.prestadorServicio.valor) {
                              context
                                  .read<CosechaHvBloc>()
                                  .add(OnNuevaCosechaHvPS());
                            }
                          }
                        },
                        isPerfilHabilitado: itemLst[EnvironmentApiRest.estado],
                      );
                    },
                  ))
          ],
        );
      },
    );
  }
  PodcastCard _buildCardProduccionPrimaria(
          {required String titulo,
          required String descripcion,
          required String imagePath,
          required Function() onTap,
          required bool isPerfilHabilitado}) =>
      PodcastCard(
        imagePath: imagePath,
        title: titulo,
        subtitle: descripcion,
        isPerfilHabilitado: isPerfilHabilitado,
        onTap: () => onTap(),
      );
}
