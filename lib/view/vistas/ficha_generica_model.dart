import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/dynamic_crud/dynamic_crud_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/socket/socket_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/socket_web/w_socket_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/stream_data/stream_data_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/wizard/wizard_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
class FichaGenericaModel extends StatelessWidget {
  const FichaGenericaModel(
      {super.key,
      required this.dynamicCrudBloc,
      required this.streamDataBloc,
      required this.vistaWeb,
      this.vistaMobile});
  final DynamicCrudBloc dynamicCrudBloc;
  final StreamDataBloc streamDataBloc;
  final Widget vistaWeb;
  final Widget? vistaMobile;
  @override
  Widget build(BuildContext context) {
    void inicializaSocket(
        BuildContext context, DynamicCrudState stateDynamicCrud) {
      context.read<SocketBloc>().add(
          OnIniciaEscuchaColecciones(idColeccion: stateDynamicCrud.coleccion));
      final lstSocketOpcionales =
          stateDynamicCrud.esquema['socketEscucha'] ?? [];
      if (lstSocketOpcionales is List && lstSocketOpcionales.isNotEmpty) {
        for (final item in lstSocketOpcionales) {
          if (item is Map) {
            item.forEach((endpointSocket, idChannel) {
              context.read<SocketBloc>().add(
                    OnIniciaEscuchaSocketOpcionales(
                      endpointSocket: endpointSocket,
                      idChannel: idChannel,
                    ),
                  );
            });
          }
        }
      }
      final lstWsocketOpcionales =
          stateDynamicCrud.esquema['wSocketEscucha'] ?? [];
      if (lstWsocketOpcionales is List && lstWsocketOpcionales.isNotEmpty) {
        for (final item in lstWsocketOpcionales) {
          if (item is Map) {
            item.forEach((endpointSocket, idChannel) {
              context.read<WSocketBloc>().add(OnIniciaEscuchaWSocket(
                  endpointSocket: endpointSocket, idChannel: idChannel));
            });
          }
        }
      }
    }
    return BlocProvider.value(
      value: dynamicCrudBloc,
      child: BlocProvider.value(
        value: streamDataBloc,
        child: Builder(builder: (context) {
          return BlocListener<WSocketBloc, WSocketState>(
            listenWhen: (previous, current) => !current.isWorking,
            listener: (context, state) {
              if (state.error.isEmpty) {
                if (state.accion == WSocketBloc.blocOnObtieneMensajeWSocket) {
                  if (state.lstMensajes.isNotEmpty) {
                    if (context.mounted) {
                      streamDataBloc.add(OnEmitStreamData(
                          currentKeyController:
                              state.socketChannelMensajeRecebido,
                          value: state.lstMensajes.last));
                    }
                  }
                }
              }
            },
            child: BlocConsumer<DynamicCrudBloc, DynamicCrudState>(
              listenWhen: (previous, current) => !current.isWorking,
              listener: (context, state) {
                if (state.accion ==
                    DynamicCrudBloc.blocOnInicializaEscuchaSocketDynamicCrud) {
                  inicializaSocket(context, state);
                }
              },
              builder: (context, stateDynamicCrud) {
                if (!stateDynamicCrud.socketInicializados) {
                  dynamicCrudBloc.add(OnInicializaEscuchaSocketDynamicCrud());
                }
                return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
                  builder: (context, stateUi) {
                    return BlocBuilder<StreamDataBloc, StreamDataState>(
                      builder: (context, stateStream) {
                        return BlocBuilder<WizardBloc, WizardState>(
                          builder: (context, stateWizad) {
                            if (stateUi.screenType == ScreenType.expanded ||
                                stateUi.screenType == ScreenType.medium) {
                              return vistaWeb;
                            }
                            return vistaMobile ?? vistaWeb;
                          },
                        );
                      },
                    );
                  },
                );
              },
            ),
          );
        }),
      ),
    );
  }
}
