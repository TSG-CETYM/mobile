import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/dynamic_list_widget.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/field_search_widget/field_search_widget.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:flutter_models_provider/model/campo_esquema_model.dart';
import 'package:view_ui_flutter/bloc/menu/menu_bloc.dart';
import 'package:view_ui_flutter/bloc/notificaciones/notificaciones_bloc.dart';
import 'package:view_ui_flutter/models/notificacion.dart';
import 'package:view_ui_flutter/widgets/swich/swich_widget.dart';
import 'package:view_ui_flutter/widgets/text/text_widget.dart';
import 'package:yerba_mate_app/bloc/perfil_operador/perfil_operador_bloc.dart';
import 'package:yerba_mate_app/global/environment.dart';
import 'package:yerba_mate_app/global/theme.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/custom_button.dart';
class ActividadProductiva extends StatefulWidget {
  const ActividadProductiva({
    super.key,
  });
  @override
  State<ActividadProductiva> createState() => _ActividadProductivaState();
}
class _ActividadProductivaState extends State<ActividadProductiva> {
  late TextEditingController controllerActividades;
  CampoEsquema campo = CampoEsquema(
      key: TipoId.idServer.name,
      currentKeyController: '',
      valor: '',
      campoColeccion: 'actividadATM',
      label: 'Actividad Productiva',
      tipoDato: TipoDato.coleccion,
      dynamicListValue: {
        EnvironmentForm.camposClave: ['descripcionActividadAtm']
      });
  bool soloActividadesArca = true;
  bool soloActividadesYerba = true;
  Map<String, dynamic> subConsulta = {};
  Map<String, dynamic> consultaActividadesArca = {};
  Map<String, dynamic> consultaActividadesYerba = {};
  @override
  void initState() {
    super.initState();
    controllerActividades = TextEditingController();
    final stateOperador = context.read<PerfilOperadorBloc>().state;
    consultaActividadesYerba = {'data.modulo': 'CeTYM'};
    _cargaData(stateOperador, true);
  }
  @override
  void dispose() {
    controllerActividades.dispose();
    super.dispose();
  }
  void _cargaData(PerfilOperadorState state, bool isInit) {
    final actividades = state.actividadesVinculadaCETYM
        .map(
          (e) => e['idActividadAtm'],
        )
        .toList();
    controllerActividades.text = '$actividades';
    _cargaConsultaActividades(state.actividadesVinculadaCETYM);
    campo = campo.copyWith(
      controller: controllerActividades,
      paramsConsultaColeccion:
          isInit ? jsonEncode(consultaActividadesYerba) : null,
    );
  }
  void _cargaConsultaActividades(List<Map<String, dynamic>> dataArca) {
    List<String> activiades =
        PerfilOperadorFunc.lstActividadesProductivas(dataArca);
    if (activiades.isNotEmpty) {
      consultaActividadesArca = {
        EnvironmentApiRest.idColeccion: {
          '\$in': [...activiades.map((e) => e)]
        }
      };
    }
  }
  @override
  Widget build(BuildContext context) {
    return ListaDeDatosPerfil(
      children: [
        BlocConsumer<PerfilOperadorBloc, PerfilOperadorState>(
          listenWhen: (previous, current) => !current.isWorking,
          listener: (context, state) => listenerOperador(
            context: context,
            stateOperador: state,
          ),
          builder: (context, state) {
            return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
              builder: (context, stateUi) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    if (state.isWorking &&
                        (state.accion ==
                                PerfilOperadorBloc
                                    .blocOnObtenerActividadesVinculadas ||
                            state.accion ==
                                PerfilOperadorBloc
                                    .blocOnGuardaActividadesVinculadas)) ...{
                      CircularProgressIndicator()
                    } else ...{
                      ExpansionTileWidget(
                        titulo: 'Qué actividades busca?',
                        children: [
                          _switchActividadesYerbaMate(),
                        ],
                      ),
                      SizedBox(height: 15),
                      _busquedaActividades(context),
                      SizedBox(height: 15),
                      _actividades(state, stateUi, context)
                    }
                  ],
                );
              },
            );
          },
        ),
      ],
    );
  }
  void listenerOperador({
    required BuildContext context,
    required PerfilOperadorState stateOperador,
  }) {
    if (stateOperador.accion ==
        PerfilOperadorBloc.blocOnAgregaNuevoItemActividadProductiva) {
      setState(() {
        campo.controller?.text = '';
        campo = campo.copyWith(
          valor: '',
        );
      });
    }
    if (stateOperador.error.isEmpty) {
      if (stateOperador.accion ==
          PerfilOperadorBloc.blocOnObtenerActividadesVinculadas) {
        setState(() {
          _cargaData(stateOperador, false);
        });
      }
      if (stateOperador.accion ==
          PerfilOperadorBloc.blocOnAgregaNuevoItemActividadProductiva) {
        context.read<NotificacionesBloc>().add(OnNuevaNotificacionEvent(
            nuevaNotificacion: Notificacion(
                descripcion: 'Se ha agregado una nueva actividad',
                tipoNotificacion: TipoNotificacion.notificacion)));
      }
      if (stateOperador.accion ==
          PerfilOperadorBloc.blocOnGuardaActividadesVinculadas) {
        context.read<NotificacionesBloc>().add(OnNuevaNotificacionEvent(
            nuevaNotificacion: Notificacion(
                descripcion: 'Se han guardado las actividades',
                tipoNotificacion: TipoNotificacion.notificacion)));
        context.read<PerfilOperadorBloc>().add(OnEstablecePerfil());
      }
      if (stateOperador.accion == PerfilOperadorBloc.blocOnEstablecePerfil) {
        context
            .read<PerfilOperadorBloc>()
            .add(OnObtieneActividadesVinculadas());
      }
    }
  }
  SwitchBusquedaActividadProductiva _switchActividadesYerbaMate() {
    return SwitchBusquedaActividadProductiva(
      descripcion: 'Actividades de la Yerba Mate',
      valueSwitch: soloActividadesYerba,
      onChanged: (valor) {
        setState(() {
          soloActividadesYerba = valor;
          if (soloActividadesYerba) {
            subConsulta = {'data.modulo': 'CeTYM'};
          } else {
            subConsulta = {};
          }
          campo = campo.copyWith(
            paramsConsultaColeccion: jsonEncode(subConsulta),
          );
        });
      },
    );
  }
  FieldSearchWidget _busquedaActividades(BuildContext context) {
    return FieldSearchWidget(
      dataCampo: {},
      campo: campo,
      keyData: TipoId.idServer.name,
      ignorarActualizaciones: true,
      onChanged: (item) {
        setState(() {
          controllerActividades.clear();
          if (item?.idItem.isEmpty ?? true) return;
          if (item?.idItem.isNotEmpty ?? false) {
            context
                .read<PerfilOperadorBloc>()
                .add(OnAgregaNuevoItemActividadProductiva(
                  idActividadATM: item!.idItem,
                ));
          }
        });
      },
    );
  }
  Column _actividades(
      PerfilOperadorState state, InfoUiAppState stateUi, BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        ...state.actividadesVinculadaCETYM.map((e) {
          return ItemActivadad(
            item: e,
            origen: PlataformaOrigen.cetym,
            permiteCambiarActividadPrincipal:
                state.permiteCambiarActividadPrincipal,
          );
        }),
        ...state.dataActividadVinculadasATM.map((e) {
          return ItemActivadad(
            item: e,
            origen: PlataformaOrigen.atm,
            permiteCambiarActividadPrincipal:
                state.permiteCambiarActividadPrincipal,
          );
        }),
        CustomButton(
            anchoBoton: stateUi.screenType != ScreenType.compact ? 250 : null,
            textoBoton: 'Guardar',
            onPressed: () {
              context
                  .read<PerfilOperadorBloc>()
                  .add(OnGuardaActividadesVinculadas());
            })
      ],
    );
  }
}
class SwitchBusquedaActividadProductiva extends StatelessWidget {
  const SwitchBusquedaActividadProductiva(
      {super.key,
      required this.descripcion,
      required this.valueSwitch,
      required this.onChanged});
  final String descripcion;
  final bool valueSwitch;
  final Function(bool) onChanged;
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextWidget.textMedium(
            texto: descripcion,
            maxlineas: 3,
          ),
        ),
        SizedBox(width: 12),
        SwichWidget(value: valueSwitch, onChanged: onChanged),
      ],
    );
  }
}
class ExpansionTileWidget extends StatelessWidget {
  const ExpansionTileWidget(
      {super.key, required this.titulo, required this.children});
  final String titulo;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      expandedCrossAxisAlignment: CrossAxisAlignment.end,
      childrenPadding: EdgeInsets.symmetric(horizontal: 7),
      tilePadding: EdgeInsets.zero,
      title: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: double.infinity),
        child: TextWidget.titleSmall(
          texto: titulo,
          tipoFuente: FontWeight.bold,
          maxlineas: 5,
        ),
      ),
      children: [...children],
    );
  }
}
class ItemActivadad extends StatelessWidget {
  const ItemActivadad({
    super.key,
    required this.item,
    required this.origen,
    required this.permiteCambiarActividadPrincipal,
  });
  final Map<String, dynamic> item;
  final PlataformaOrigen origen;
  final bool
      permiteCambiarActividadPrincipal;
  @override
  Widget build(BuildContext context) {
    final bool esPrincipal = (item['actividadPrincipal'] == true ||
        item['actividadPrincipal']?.toString().toLowerCase() == 'si');
    String nombreActividad = 'N/A';
    final dataActividadAtm = item["idActividadAtm_dynamicValue"];
    if (dataActividadAtm is List && dataActividadAtm.isNotEmpty) {
      nombreActividad = dataActividadAtm[0]['descripcionActividadAtm'] ?? 'N/A';
    }
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: _decoracionContenedorItemActividad(context, esPrincipal),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment
            .start,
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Tooltip(
                  message: nombreActividad,
                  child: TextWidget.textMedium(
                    texto: nombreActividad,
                    maxlineas: 10,
                  ),
                ),
                const SizedBox(height: 6),
                _PlataformaChip(texto: origen.descripcion),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _AccionesCard(
            permiteCambiarActividadPrincipal: permiteCambiarActividadPrincipal,
            esPrincipal: esPrincipal,
            onMarcarPrincipal: permiteCambiarActividadPrincipal
                ? () {
                    context.read<PerfilOperadorBloc>().add(
                        OnMarcarComoActividadPrincipal(
                            idActividadProductiva: item['idActividadAtm']));
                  }
                : null,
            onEliminar: item[EnvironmentApiRest.estado] == null
                ? () {
                    context.read<PerfilOperadorBloc>().add(
                        OnEliminarItemActividadProductiva(
                            idActividadProductiva: item['idActividadAtm']));
                  }
                : null,
          ),
        ],
      ),
    );
  }
  BoxDecoration _decoracionContenedorItemActividad(
      BuildContext context, bool esPrincipal) {
    return BoxDecoration(
      color: item[EnvironmentApiRest.estado] == null
          ? Theme.of(context).primaryColor.withValues(alpha: .15)
          : Theme.of(context).colorScheme.onPrimary,
      borderRadius:
          BorderRadius.circular(12),
      border: Border.all(
        color: esPrincipal
            ? Theme.of(context).primaryColor
            : Theme.of(context).dividerColor.withValues(alpha: .6),
        width: .7,
      ),
    );
  }
}
class _PlataformaChip extends StatelessWidget {
  final String texto;
  const _PlataformaChip({required this.texto});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
              color: Colors.grey.shade300, width: 0.5)
          ),
      child: RichText(
        text: TextSpan(
          text: 'Plataforma: ',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.color
                    ?.withValues(alpha: .7),
              ),
          children: [
            TextSpan(
                text: texto,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).textTheme.titleMedium?.color,
                      fontWeight: FontWeight.bold,
                    )),
          ],
        ),
      ),
    );
  }
}
class _AccionesCard extends StatelessWidget {
  final bool esPrincipal;
  final bool permiteCambiarActividadPrincipal;
  final VoidCallback? onMarcarPrincipal;
  final VoidCallback? onEliminar;
  const _AccionesCard({
    required this.esPrincipal,
    this.onMarcarPrincipal,
    this.onEliminar,
    this.permiteCambiarActividadPrincipal = false,
  });
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize:
          MainAxisSize.min,
      children: [
        esPrincipal
            ? Chip(
                avatar: Icon(Icons.star,
                    color: Theme.of(context).primaryColor, size: 16),
                label: TextWidget.textSmall(
                    texto: 'Principal',
                    colorTextoDark: Theme.of(context).primaryColor,
                    colorTextoLight: Theme.of(context).primaryColor,
                    tipoFuente: FontWeight.w500),
                backgroundColor:
                    Theme.of(context).primaryColor.withValues(alpha: .3),
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 0),
                side: BorderSide(
                    color: Theme.of(context).primaryColor,
                    width: 0.8),
              )
            : Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onMarcarPrincipal,
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.star_border_outlined,
                            size: 18,
                            color:
                                Theme.of(context).textTheme.titleSmall?.color),
                        const SizedBox(width: 4),
                        TextWidget.textSmall(
                          texto: permiteCambiarActividadPrincipal
                              ? 'Cambiar'
                              : 'Secundaria',
                        )
                      ],
                    ),
                  ),
                ),
              ),
        const SizedBox(width: 4),
        if (onEliminar != null)
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onEliminar,
              borderRadius: BorderRadius.circular(20),
              child: Padding(
                padding: const EdgeInsets.all(4.0),
                child: Icon(
                  Icons.close,
                  size: 18,
                  color: Theme.of(context).primaryColor,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
class ListaDeDatosPerfil extends StatelessWidget {
  const ListaDeDatosPerfil({super.key, required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
      builder: (context, stateInfoUiApp) {
        bool isMobile = stateInfoUiApp.screenType == ScreenType.compact;
        return BlocBuilder<MenuBloc, MenuState>(
          builder: (context, stateMenu) {
            return Container(
              margin: const EdgeInsets.all(15),
              decoration: _decoracionContenedor(stateMenu, isMobile),
              child: ListView(
                padding: const EdgeInsets.all(15),
                children: children,
              ),
            );
          },
        );
      },
    );
  }
  BoxDecoration _decoracionContenedor(MenuState stateMenu, bool isMobile) {
    return BoxDecoration(
      color: stateMenu.theme == ThemeMode.light
          ? Colors.white
          : ThemeCDM.colorAzulCeTYM,
      border: isMobile ? null : Border.all(color: Colors.black26),
      borderRadius: BorderRadius.circular(15),
    );
  }
}
