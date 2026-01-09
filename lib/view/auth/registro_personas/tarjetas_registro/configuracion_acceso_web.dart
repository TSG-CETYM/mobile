import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/stream_data/stream_data_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/data_widget_model.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/widgets/widget_data.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/dynamic_list_widget.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/field_search_widget/field_search_widget.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:flutter_models_provider/model/campo_esquema_model.dart';
import 'package:flutter_utils_providers/flutter_utils_providers.dart';
import 'package:view_ui_flutter/widgets/widgets.dart';
import 'package:yerba_mate_app/bloc/registro/registro_bloc.dart';
import 'package:yerba_mate_app/global/environment.dart';
import 'package:yerba_mate_app/global/theme.dart';
import 'package:yerba_mate_app/router/go_router.dart';
import 'package:yerba_mate_app/view/auth/registro_personas/tarjetas_registro/personas_juridicas/registro_persona_juridica/registro_persona_juridica_func.dart';
import 'package:yerba_mate_app/view/auth/registro_personas/tarjetas_registro/widgets_formulario/actions_buttons.dart';
class ConfiguracionAccesoWeb extends StatefulWidget {
  const ConfiguracionAccesoWeb({
    super.key,
  });
  @override
  State<ConfiguracionAccesoWeb> createState() => _ConfiguracionAccesoWebState();
}
class _ConfiguracionAccesoWebState extends State<ConfiguracionAccesoWeb> {
  bool isOcultarPassword = true;
  int pagina = 0;
  final controllerCorreo = TextEditingController();
  final controllerContrasena = TextEditingController();
  final controllerRepContrasena = TextEditingController();
  final controllerActividades = TextEditingController();
  void siguientePagina() {
    setState(() {
      pagina++;
    });
  }
  @override
  void initState() {
    super.initState();
    final state = context.read<RegistroBloc>().state.dataPersona;
    controllerCorreo.text =
        state[EnvironmentApiRest.data]?[Environment.registroKeyEmail] ?? '';
  }
  String determinaTituloApartado(bool poseePerfilAtm) {
    if (!poseePerfilAtm) {
      if (pagina == 0) {
        return '';
      } else if (pagina == 1) {
        return 'Configuracion de Acceso';
      } else if (pagina == 2) {
        return 'Datos de Usuario';
      } else if (pagina == 3) {
        return 'Actividades Productivas';
      }
    } else {
      if (pagina == 1 || pagina == 0) {
        return 'Configuracion de Acceso';
      } else if (pagina == 2) {
        return 'Datos de Usuario';
      } else if (pagina == 3) {
        return 'Actividades Productivas';
      }
    }
    return '';
  }
  @override
  Widget build(BuildContext context) {
    return Gorouter.buildMultiBlocProvider((context) {
      return LayoutBuilder(builder: (context, constrains) {
        return BlocConsumer<RegistroBloc, RegistroState>(
          listenWhen: (previous, current) => !current.isWorking,
          listener: (context, state) {
            if (state.error.isEmpty) {
              if (state.accion == RegistroBloc.blocOnCargaDataAdicional) {
                setState(() {
                  pagina = 3;
                });
              }
              if (state.accion == RegistroBloc.blocOnCargaFormaAcceso) {
                setState(() {
                  pagina = 2;
                });
              }
              if (state.accion == RegistroBloc.blocOnCargaActividadProductiva) {
                context.read<RegistroBloc>().add(OnRegistrarme());
              }
            }
          },
          builder: (context, state) {
            return Scaffold(
              body: Builder(builder: (context) {
                return LayoutBuilder(builder: (context, constrains) {
                  return Center(
                    child: SingleChildScrollView(
                      child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            RegistroPersonaJuridicaFunc
                                .tituloRegistroPersonaJuridicaWeb(context,
                                    descripcion: determinaTituloApartado(
                                        state.poseePerfilAtm)),
                            if (!state.poseePerfilAtm && pagina == 0)
                              NoPoseeRegistro(
                                onPressed: () => siguientePagina(),
                              ),
                            if ((!state.poseePerfilAtm && pagina == 1) ||
                                (state.poseePerfilAtm && pagina == 0))
                              _FormularioDatosUsuario(
                                controllerCorreo: controllerCorreo,
                                controllerContrasena: controllerContrasena,
                                controllerRepContrasena:
                                    controllerRepContrasena,
                              ),
                            if (pagina == 2) ...[
                              Container(
                                decoration: BoxDecoration(
                                    color: Colors.white,
                                    border: Border.all(color: Colors.black26),
                                    borderRadius: BorderRadius.circular(20)),
                                height: constrains.maxHeight * 0.82,
                                child: ListView(
                                  padding: EdgeInsets.all(15),
                                  children: [
                                    _tituloApartadoDatosPersonales(),
                                    if (state.esquema.isNotEmpty)
                                      ...state
                                          .esquema[CamposPropiedadEsquema
                                              .properties.name]
                                          ?.entries
                                          .where((e) {
                                        if (e.key == 'personaJuridica' ||
                                            e.key == 'usuarioEnATM' ||
                                            e.key == 'urlImagenFrenteDNI' ||
                                            e.key == 'idUsuarioAuditoria' ||
                                            e.key == 'urlImagenDorsoDNI' ||
                                            e.key == 'shaAuditoria' ||
                                            e.key == 'email' ||
                                            e.key == 'perfilUsuario' ||
                                            e.key == 'fechaAlta') {
                                          return false;
                                        }
                                        if (e.key == 'idTipoDocumento') {
                                          return true;
                                        }
                                        if (e.key == 'personaFisica' &&
                                            state.tipoPersona !=
                                                TipoPersona.fisica) {
                                          return false;
                                        }
                                        final typeEsquema =
                                            TypeEsquema.fromString(e.value[
                                                    EnvironmentApiRest.type] ??
                                                '');
                                        if (typeEsquema == TypeEsquema.object) {
                                          return true;
                                        }
                                        return '${RegistroFunc.obtieneDataPorKey(state.dataPersona[EnvironmentApiRest.data], e.key) ?? ''}'
                                            .isEmpty;
                                      }).map((e) {
                                        return TreeNodeWidget(
                                          data: state.dataPersona,
                                          esquema: e.value,
                                          claveCampo: e.key,
                                          campoNombre: e.key,
                                        );
                                      }),
                                  ],
                                ),
                              )
                            ],
                            if (pagina == 3) ...[
                              SizedBox(
                                height: constrains.maxHeight * 0.82,
                                child: SingleChildScrollView(
                                  child: ActividadProductiva(
                                    controllerActividades:
                                        controllerActividades,
                                  ),
                                ),
                              ),
                            ],
                            SizedBox(height: 10),
                            RegistroFAB(
                              correoCtrl: controllerCorreo,
                              passCtrl: controllerContrasena,
                              pass2Ctrl: controllerRepContrasena,
                              registroState: state,
                              pageIndex: pagina,
                              onSiguientePagina: siguientePagina,
                              anchoBotonCustomButton: 150,
                            )
                          ]),
                    ),
                  );
                });
              }),
            );
          },
        );
      });
    });
  }
  Container _tituloApartadoDatosPersonales() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Colors.black12,
            width: 1,
          ),
        ),
      ),
      child: TextWidget.titleSmall(
        texto: 'Datos Personales',
        tipoFuente: FontWeight.bold,
        maxlineas: 1,
      ),
    );
  }
  String validaDatosAcceso() {
    if (controllerCorreo.text.isEmpty) {
      return 'El correo no puede ser vacío';
    }
    if (controllerContrasena.text.isEmpty) {
      return 'La contraseña no puede ser vacía';
    }
    if (controllerRepContrasena.text.isEmpty) {
      return 'Vuelva a ingresar su contraseña';
    }
    if (controllerContrasena.text != controllerRepContrasena.text) {
      return 'Las contraseñas deben ser iguales';
    }
    return '';
  }
}
class ActividadProductiva extends StatefulWidget {
  const ActividadProductiva({
    super.key,
    required this.controllerActividades,
  });
  final TextEditingController controllerActividades;
  @override
  State<ActividadProductiva> createState() => _ActividadProductivaState();
}
class _ActividadProductivaState extends State<ActividadProductiva> {
  CampoEsquema campo = CampoEsquema(
      key: TipoId.idServer.name,
      currentKeyController: '',
      valor: '',
      campoColeccion: 'actividadATM',
      label: 'Actividad Productiva',
      tipoDato: TipoDato.string,
      dynamicListValue: {
        EnvironmentForm.camposClave: ['descripcionActividadAtm']
      });
  bool soloActividadesYerba = true;
  Map<String, dynamic> subConsulta = {'\$or': []};
  Map<String, dynamic> consultaActividadesArca = {};
  Map<String, dynamic> consultaActividadesYerba = {};
  @override
  void initState() {
    final state = context.read<RegistroBloc>().state;
    final actividades = state.actividadesVinculadaATM
        .map(
          (e) => e['idActividadAtm'],
        )
        .toList();
    widget.controllerActividades.text = '$actividades';
    _cargaConsultaActividades(state.actividadesVinculadaARCA);
    consultaActividadesYerba = {'data.modulo': 'CeTYM'};
    _armarSubConsulta();
    campo = campo.copyWith(
      controller: widget.controllerActividades,
      paramsConsultaColeccion: jsonEncode(subConsulta),
    );
    super.initState();
  }
  void _armarSubConsulta() {
    if (consultaActividadesArca.isEmpty && consultaActividadesYerba.isEmpty) {
      subConsulta = {};
      return;
    }
    subConsulta = {'\$or': []};
    if (consultaActividadesArca.isNotEmpty) {
      subConsulta['\$or']?.add(consultaActividadesArca);
    }
    if (consultaActividadesYerba.isNotEmpty) {
      subConsulta['\$or']?.add(consultaActividadesYerba);
    }
  }
  void _cargaConsultaActividades(List<Map<String, dynamic>> dataArca) {
    List<String> activiades = RegistroFunc.lstActividadesProductivas(dataArca);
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
    return BlocConsumer<RegistroBloc, RegistroState>(
      listenWhen: (previous, current) => !current.isWorking,
      listener: (context, state) {
        if (state.error.isEmpty) {
          if (state.accion ==
              RegistroBloc.blocOnAgregaNuevoItemActividadProductiva) {
            widget.controllerActividades.text = '';
          }
        }
      },
      builder: (context, state) {
        return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
          builder: (context, stateUi) {
            return LayoutBuilder(builder: (context, constrains) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ExpansionTileWidget(
                    titulo: 'Qué actividades busca?',
                    children: [
                      SwitchBusquedaActividadProductiva(
                        descripcion: 'Actividades de la Yerba Mate',
                        valueSwitch: soloActividadesYerba,
                        onChanged: (valor) {
                          setState(() {
                            soloActividadesYerba = valor;
                            consultaActividadesYerba = {};
                            if (soloActividadesYerba) {
                              consultaActividadesYerba = {
                                'data.modulo': 'CeTYM'
                              };
                            }
                            _armarSubConsulta();
                            campo = campo.copyWith(
                              paramsConsultaColeccion: jsonEncode(subConsulta),
                            );
                          });
                        },
                      ),
                    ],
                  ),
                  Container(
                    margin: EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.onPrimary,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: Colors.black26)),
                    padding: EdgeInsets.all(10.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        TextWidget.titleSmall(
                          texto: 'Agregar Actividad Productiva',
                          tipoFuente: FontWeight.bold,
                          maxlineas: 1,
                        ),
                        FieldSearchWidget(
                          dataCampo: {},
                          campo: campo,
                          keyData: TipoId.idServer.name,
                          ignorarActualizaciones: true,
                          onChanged: (item) {
                            setState(() {
                              widget.controllerActividades.clear();
                              if (item?.idItem.isEmpty ?? true) return;
                              context
                                  .read<RegistroBloc>()
                                  .add(OnAgregaNuevoItemActividadProductiva(
                                    idActividadProductiva: item!.idItem,
                                  ));
                            });
                          },
                        ),
                        Wrap(
                            alignment: WrapAlignment.start,
                            crossAxisAlignment: WrapCrossAlignment.start,
                            spacing: constrains.maxWidth * 0.02,
                            children: [
                              ...state.actividadesVinculadaATM.map((e) {
                                return SizedBox(
                                  width:
                                      stateUi.screenType == ScreenType.expanded
                                          ? constrains.maxWidth * 0.47
                                          : constrains.maxWidth,
                                  child: ItemActivadad(
                                    item: e,
                                    origen: PlataformaOrigen.atm,
                                    permiteCambiarActividadPrincipal:
                                        state.actividadesVinculadaATM.isEmpty,
                                  ),
                                );
                              }),
                            ]),
                        Wrap(
                            alignment: WrapAlignment.start,
                            spacing: constrains.maxWidth * 0.02,
                            crossAxisAlignment: WrapCrossAlignment.start,
                            children: [
                              ...state.actividadesProductivasUsuario.map((e) {
                                return SizedBox(
                                  width:
                                      stateUi.screenType == ScreenType.expanded
                                          ? constrains.maxWidth * 0.47
                                          : constrains.maxWidth,
                                  child: ItemActivadad(
                                    item: e,
                                    origen: PlataformaOrigen.cetym,
                                    permiteCambiarActividadPrincipal:
                                        state.actividadesVinculadaATM.isEmpty,
                                  ),
                                );
                              }),
                            ]),
                      ],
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
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      spacing: 5,
      children: [
        TextWidget.textMedium(texto: descripcion),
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
    return Container(
      margin: EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.onPrimary,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.black26)),
      padding: EdgeInsets.all(10.0),
      child: ExpansionTile(
        shape: Border.fromBorderSide(BorderSide.none),
        collapsedShape: Border.fromBorderSide(BorderSide.none),
        expandedCrossAxisAlignment: CrossAxisAlignment.end,
        childrenPadding: EdgeInsets.symmetric(horizontal: 7),
        tilePadding: EdgeInsets.zero,
        title: TextWidget.titleSmall(
          texto: titulo,
          tipoFuente: FontWeight.bold,
          maxlineas: 1,
        ),
        children: [...children],
      ),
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
    final String nombreActividad = item['actividad']?.toString() ??
        item['descripcion']?.toString() ??
        'N/A';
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
          AbsorbPointer(
            absorbing: origen == PlataformaOrigen.atm,
            child: _AccionesCard(
              esPrincipal: esPrincipal,
              onMarcarPrincipal: permiteCambiarActividadPrincipal
                  ? () {
                      context.read<RegistroBloc>().add(
                          OnMarcarComoActividadPrincipal(
                              idActividadProductiva: item['idActividadAtm']));
                    }
                  : null,
              onEliminar: () {
                context.read<RegistroBloc>().add(
                    OnEliminarItemActividadProductiva(
                        idActividadProductiva: item['idActividadAtm']));
              },
            ),
          ),
        ],
      ),
    );
  }
  BoxDecoration _decoracionContenedorItemActividad(
      BuildContext context, bool esPrincipal) {
    return BoxDecoration(
      color: esPrincipal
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
  final VoidCallback? onMarcarPrincipal;
  final VoidCallback? onEliminar;
  const _AccionesCard({
    required this.esPrincipal,
    this.onMarcarPrincipal,
    this.onEliminar,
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
                          texto: 'Marcar',
                        )
                      ],
                    ),
                  ),
                ),
              ),
        const SizedBox(width: 4),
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
class _FormularioDatosUsuario extends StatefulWidget {
  const _FormularioDatosUsuario({
    required this.controllerCorreo,
    required this.controllerContrasena,
    required this.controllerRepContrasena,
  });
  final TextEditingController controllerCorreo;
  final TextEditingController controllerContrasena;
  final TextEditingController controllerRepContrasena;
  @override
  State<_FormularioDatosUsuario> createState() =>
      _FormularioDatosUsuarioState();
}
class _FormularioDatosUsuarioState extends State<_FormularioDatosUsuario> {
  bool isOcultarPassword = true;
  List<String> _passwordErrors = [];
  void _validatePassword() {
    final password = widget.controllerContrasena.text.trim();
    List<String> errors = [];
    if (password.isEmpty) {
      errors.add('La contraseña no puede ser vacía.');
    } else {
      if (password.length < 6) {
        errors.add('La contraseña debe tener al menos 6 caracteres.');
      }
      if (!RegExp(r'[A-Z]').hasMatch(password)) {
        errors.add('Debe contener al menos una letra mayúscula.');
      }
      if (!RegExp(r'[a-z]').hasMatch(password)) {
        errors.add('Debe contener al menos una letra minúscula.');
      }
      if (!RegExp(r'\d').hasMatch(password)) {
        errors.add('Debe contener al menos un número.');
      }
      if (!RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(password)) {
        errors.add('Debe contener al menos un caracter especial.');
      }
    }
    setState(() {
      _passwordErrors = errors;
    });
  }
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RegistroBloc, RegistroState>(
      builder: (context, state) {
        return Container(
          padding: EdgeInsets.all(15.0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(25),
            border: Border.all(
              color: Colors.black26,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: 20),
              TextfieldWidget.email(
                controller: widget.controllerCorreo,
                labelTitulo: 'Correo Electronico',
                hintText: 'ejemplo@gmail.com',
              ),
              SizedBox(height: 30),
              if (_passwordErrors.isNotEmpty) _mensajeValidacionContrasena(),
              const SizedBox(height: 20),
              TextfieldWidget.contrasena(
                habilitarSeleccionInteractiva: false,
                controller: widget.controllerContrasena,
                labelTitulo: 'Contraseña',
                obscureText: isOcultarPassword,
                ontap: () =>
                    setState(() => isOcultarPassword = !isOcultarPassword),
                onChanged: (_) => _validatePassword(),
              ),
              SizedBox(height: 20),
              TextfieldWidget.contrasena(
                habilitarSeleccionInteractiva: false,
                controller: widget.controllerRepContrasena,
                labelTitulo: 'Repetir Contraseña',
                obscureText: isOcultarPassword,
                ontap: () =>
                    setState(() => isOcultarPassword = !isOcultarPassword),
                onChanged: (_) => _validatePassword(),
              ),
            ],
          ),
        );
      },
    );
  }
  Row _mensajeValidacionContrasena() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.center,
      spacing: 5,
      children: [
        const Icon(
          Icons.error_outline,
          color: Colors.red,
        ),
        Flexible(
          child: TextWidget.textSmall(
            maxlineas: 5,
            texto: _passwordErrors.isNotEmpty ? _passwordErrors.join('\n') : '',
            colorTextoDark: Colors.red,
            colorTextoLight: Colors.red,
          ),
        ),
      ],
    );
  }
}
class NoPoseeRegistro extends StatelessWidget {
  const NoPoseeRegistro({super.key, required this.onPressed});
  final Function() onPressed;
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
      builder: (context, state) {
        return LayoutBuilder(builder: (context, constrains) {
          return Container(
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(25),
                border: Border.all(color: Colors.black26)),
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  SizedBox(
                    width: constrains.maxWidth * 0.8,
                    height: 400,
                    child: Image.asset('assets/logo_atm.png'),
                  ),
                  SizedBox(
                    child: TextWidget.headLineMedium(
                        texto: 'Usuario no registrado ATM',
                        tipoFuente: FontWeight.bold),
                  ),
                  TextWidget.titleMedium(
                      textAling: TextAlign.center,
                      texto:
                          'Para continuar debera cargar su correo electronico, contraseña para ingresar a la app y establecer las actividades productivas',
                      colorTextoDark: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.color
                          ?.withValues(alpha: 0.5),
                      colorTextoLight: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.color
                          ?.withValues(alpha: 0.5),
                      maxlineas: 6),
                ],
              ),
            ),
          );
        });
      },
    );
  }
}
class BotonInicioRegistro extends StatelessWidget {
  const BotonInicioRegistro({super.key});
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 10, horizontal: 10),
        padding: EdgeInsets.symmetric(vertical: 10, horizontal: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color:
                  Theme.of(context).colorScheme.outline.withValues(alpha: 0.7),
              width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextWidget.titleSmall(
                texto: 'Registrarme en ATM',
                colorTextoDark: ThemeCDM.colorPrimario,
                colorTextoLight: ThemeCDM.colorPrimario,
                tipoFuente: FontWeight.bold),
            Stack(
              children: [
                Icon(
                  Icons.arrow_forward_ios,
                  color: ThemeCDM.colorPrimario.withValues(alpha: 0.5),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 7),
                  child: Icon(Icons.arrow_forward_ios,
                      color: ThemeCDM.colorPrimario),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
class TreeNodeWidget extends StatefulWidget {
  final Map<String, dynamic> esquema;
  final String campoNombre;
  final String claveCampo;
  final int level;
  final Map<String, dynamic> data;
  const TreeNodeWidget({
    super.key,
    required this.esquema,
    this.level = 0,
    required this.claveCampo,
    required this.campoNombre,
    required this.data,
  });
  @override
  TreeNodeWidgetState createState() => TreeNodeWidgetState();
}
class TreeNodeWidgetState extends State<TreeNodeWidget> {
  late TypeEsquema typeEsquema;
  late TipoDato tipoDato;
  late String titulo;
  bool isObjeto = false;
  late CampoEsquema campoEsquema;
  late DataWidgetModel widgetModel;
  Map<String, dynamic> _getChildren() {
    Map<String, dynamic> campos =
        widget.esquema[CamposPropiedadEsquema.properties.name] ?? {};
    return Map.fromEntries(campos.entries.where((e) {
      if (e.key == 'idValidacion' ||
          e.key == 'usuarioEnATM' ||
          e.key == 'idUsuarioAuditoria' ||
          e.key == 'urlImagenFrenteDNI' ||
          e.key == 'urlImagenDorsoDNI' ||
          e.key == 'shaAuditoria') {
        return false;
      }
      return true;
    }));
  }
  @override
  void initState() {
    super.initState();
    typeEsquema =
        TypeEsquema.fromString(widget.esquema[EnvironmentApiRest.type] ?? '');
    tipoDato = TipoDato.fromString(widget.esquema['tipoDato'] ?? '');
    final dat = context.read<RegistroBloc>().state.dataPersona;
    dynamic valorCampo = FlutterUtilsProvider.determinaValorCampo(
        FlutterUtilsProvider.descomponerKey(widget.claveCampo),
        dat[EnvironmentApiRest.data]);
    dynamic tipoPersona = FlutterUtilsProvider.determinaValorCampo(
        FlutterUtilsProvider.descomponerKey('tipoPersona'),
        dat[EnvironmentApiRest.data]);
    valorCampo = valorCampo ?? '';
    campoEsquema = CampoEsquema.fromJson(
      currentKeyController: widget.claveCampo,
      esquema: widget.esquema,
      context: context,
      valor: valorCampo,
      controller: TextEditingController()..text = '$valorCampo',
      onValueChangedCallback: (p0) {
        if (campoEsquema.tipoDato == TipoDato.booleano) {
          setState(() {});
        }
        dynamic dataToStream = p0;
        if (campoEsquema.type == TypeEsquema.jsonString) {
          dataToStream = jsonDecode(p0);
        }
        campoEsquema.context?.read<StreamDataBloc>().add(OnEmitStreamData(
            currentKeyController: campoEsquema.currentKeyController,
            value: dataToStream));
      },
    );
    campoEsquema.context?.read<StreamDataBloc>().add(OnEmitStreamData(
        currentKeyController: widget.claveCampo, value: '$valorCampo'));
    titulo = _determinaTituloSegunTipoPersona(
        tipoPersona);
    widgetModel = DataWidgetModel(
        clave: widget.claveCampo, responsive: {}, label: titulo);
    final campoStreamValue = context
        .read<StreamDataBloc>()
        .state
        .streamCampoValue[widgetModel.claveEsquema];
    if (campoStreamValue == null) {
      context
          .read<StreamDataBloc>()
          .add(OnEstableceCampoStreamData(campo: campoEsquema));
    }
  }
  Widget _buildChildren() {
    final children = _getChildren();
    if (children.isEmpty) return const SizedBox.shrink();
    return Column(
      children: children.entries.map((child) {
        return TreeNodeWidget(
            data: widget.data,
            esquema: child.value,
            level: widget.level + 1,
            claveCampo: '${widget.claveCampo}.${child.key}',
            campoNombre: child.key);
      }).toList(),
    );
  }
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RegistroBloc, RegistroState>(
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 10),
            if (campoEsquema.key == 'domicilioReal') ...{
              _titutloApartadoDomicilio(),
            },
            SizedBox(height: 10),
            Visibility(
              visible: typeEsquema != TypeEsquema.object,
              child: ConstruirCampoPorType(
                buildItemInArrayObject: false,
                isNuevoItemArrayObject: false,
                campo: campoEsquema,
                buildMode: false,
                claveCampo: widget.campoNombre,
                contexto: campoEsquema.context ?? context,
                data: state.dataPersona,
                esquemaItem: widget.esquema,
                screenType: ScreenType.defaultScreen,
                ignorarActualizaciones: false,
                widgetModel: widgetModel, 
                customWidgetBuilders: {},
              ),
            ),
            _buildChildren(),
          ],
        );
      },
    );
  }
  Container _titutloApartadoDomicilio() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Colors.black12,
            width: 1,
          ),
        ),
      ),
      child: TextWidget.titleSmall(
        texto: 'Domicilio',
        tipoFuente: FontWeight.bold,
        maxlineas: 1,
      ),
    );
  }
  String _determinaTituloSegunTipoPersona(String tipoPersona) {
    if (tipoPersona == TipoPersona.juridica.valor) {
      if (campoEsquema.key == 'domicilio') {
        return 'Dirección fiscal';
      }
    }
    return widget.esquema['label'] ?? '';
  }
}
