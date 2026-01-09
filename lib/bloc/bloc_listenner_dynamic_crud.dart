import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/dynamic_crud/dynamic_crud_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/stream_data/stream_data_bloc.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:flutter_utils_providers/flutter_utils_providers.dart';
import 'package:view_ui_flutter/bloc/menu/menu_bloc.dart';
import 'package:view_ui_flutter/bloc/notificaciones/notificaciones_bloc.dart';
import 'package:view_ui_flutter/models/notificacion.dart';
import 'package:yerba_mate_app/bloc/mis_auditorias/mis_auditorias_bloc.dart';
import 'package:yerba_mate_app/router/go_router.dart';
abstract class BlocListennerDynamicCrud {
  static void listennersBlocDynamic({
    required BuildContext context,
    required DynamicCrudState state,
    required Map<String, dynamic> paramsConsulta,
    required String rutaFicha,
    required String rutaLista,
  }) async {
    final dynamicCrudBloc = context.read<DynamicCrudBloc>();
    final streamDataBloc = context.read<StreamDataBloc>();
    final notificacionesBloc = context.read<NotificacionesBloc>();
    if (state.error.isNotEmpty) {
      notificacionesBloc.add(
        OnNuevaNotificacionEvent(
          nuevaNotificacion: Notificacion(
            descripcion: state.error,
            tipoNotificacion: TipoNotificacion.error,
          ),
        ),
      );
      return;
    }
    switch (state.accion) {
      case DynamicCrudBloc.blocOnEstablecerColeccionDynamicCrud:
      case DynamicCrudBloc.blocOnGuardarDataDynamicCrud:
        if (state.accion == DynamicCrudBloc.blocOnGuardarDataDynamicCrud) {
          String idServer =
              FlutterUtilsProvider.determinaValorCampo([
                EnvironmentApiRest.idServer,
              ], state.data) ??
              '';
          if (idServer.isNotEmpty) {
            context.read<MisAuditoriasBloc>().add(
              OnVerificaSiPoseeAuditoriaActiva(idRegistro: idServer),
            );
          }
        }
        dynamicCrudBloc.add(
          OnObtenerDataDynamicCrud(
            operador: OperadorLogicoMongo.and,
            avanPage: AvanPage.none,
            params: {...state.paginado.toJson(), ...paramsConsulta},
          ),
        );
        if (state.accion == DynamicCrudBloc.blocOnGuardarDataDynamicCrud) {
          notificacionesBloc.add(
            OnNuevaNotificacionEvent(
              nuevaNotificacion: Notificacion(
                titulo: 'Guardado',
                descripcion: 'Se guardaron los datos correctamente',
              ),
            ),
          );
          if (Navigator.canPop(context)) context.customPop(rutaLista);
          context.read<MenuBloc>().add(
            OnSeleccionMenuEvent(rutaActual: rutaLista),
          );
        }
        break;
      case DynamicCrudBloc.blocOnNuevaDataDynamicCrud:
      case DynamicCrudBloc.blocOnModificarDataDynamicCrud:
        await context.customPush(
          rutaFicha,
          extra: (dynamicCrudBloc, streamDataBloc),
        );
        if (context.mounted) {
          final ruta = context.read<MenuBloc>().state.rutaActual;
          if (ruta != rutaLista) {
            context.read<MenuBloc>().add(
              OnSeleccionMenuEvent(rutaActual: rutaLista),
            );
          }
        }
        break;
      case DynamicCrudBloc.blocOnValidarDataDynamicCrud:
        dynamicCrudBloc.add(OnGuardarDataDynamicCrud());
        break;
    }
  }
}
