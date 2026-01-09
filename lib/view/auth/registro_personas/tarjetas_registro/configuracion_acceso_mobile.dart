import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/stream_data/stream_data_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/router/go_router.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/data_widget_model.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/widgets/widget_data.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/dynamic_list_widget.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/field_search_widget/field_search_widget.dart';
import 'package:flutter_data_cloud_provider/flutter_data_cloud_provider.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:flutter_models_provider/model/campo_esquema_model.dart';
import 'package:flutter_utils_providers/flutter_utils_providers.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:view_ui_flutter/widgets/widgets.dart';
import 'package:yerba_mate_app/bloc/registro/registro_bloc.dart';
import 'package:yerba_mate_app/global/environment.dart';
import 'package:yerba_mate_app/view/auth/registro_personas/tarjetas_registro/configuracion_acceso_web.dart';
import 'package:yerba_mate_app/view/auth/registro_personas/tarjetas_registro/widgets_formulario/actions_buttons.dart';
import 'package:yerba_mate_app/widgets/vista_base_registro_mobile.dart';
class ConfiguracionAccesoMobile extends StatefulWidget {
  const ConfiguracionAccesoMobile({
    super.key,
  });
  @override
  State<ConfiguracionAccesoMobile> createState() =>
      _ConfiguracionAccesoMobileState();
}
class _ConfiguracionAccesoMobileState extends State<ConfiguracionAccesoMobile> {
  int pagina = 0;
  final controllerCorreo = TextEditingController();
  final controllerContrasena = TextEditingController();
  final controllerRepContrasena = TextEditingController();
  final controllerActividades = TextEditingController();
  List<TreeNodeWidget> campos = [];
  void siguientePagina() {
    setState(() {
      pagina++;
    });
  }
  @override
  initState() {
    final state = context.read<RegistroBloc>().state;
    controllerCorreo.text = state.dataPersona[EnvironmentApiRest.data]
            ?[Environment.registroKeyEmail] ??
        '';
    _cargarFicha(state);
    super.initState();
  }
  void _cargarFicha(RegistroState state) {
    campos = [
      ...state.esquema[CamposPropiedadEsquema.properties.name]?.entries
          .where((e) {
        if (e.key == 'personaJuridica' ||
            e.key == 'usuarioEnATM' ||
            e.key == 'urlImagenFrenteDNI' ||
            e.key == 'idUsuarioAuditoria' ||
            e.key == 'urlImagenDorsoDNI' ||
            e.key == 'shaAuditoria' ||
            e.key == 'fechaAlta' ||
            e.key == 'perfilUsuario' ||
            e.key == 'email') {
          return false;
        }
        if (e.key == 'idTipoDocumento') {
          return true;
        }
        if (e.key == 'personaFisica' &&
            state.tipoPersona != TipoPersona.fisica) {
          return false;
        }
        final typeEsquema =
            TypeEsquema.fromString(e.value[EnvironmentApiRest.type] ?? '');
        if (typeEsquema == TypeEsquema.object) {
          return true;
        }
        return '${RegistroFunc.obtieneDataPorKey(state.dataPersona[EnvironmentApiRest.data], e.key) ?? ''}'
            .isEmpty;
      }).map((e) {
        return TreeNodeWidget(
          esquema: e.value,
          claveCampo: e.key,
          campoNombre: e.key,
        );
      })
    ];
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
            bool isposeePerfilAtm = state.poseePerfilAtm;
            return Scaffold(
              body: Builder(builder: (context) {
                return LayoutBuilder(builder: (context, constrains) {
                  return SingleChildScrollView(
                    padding:
                        EdgeInsets.only(bottom: constrains.maxHeight * .15),
                    child: VistaBaseRegistroMobile(
                        titulo: determinaTituloApartado(state.poseePerfilAtm),
                        subtitulo: ((!isposeePerfilAtm && pagina == 0 ||
                                isposeePerfilAtm))
                            ? null
                            : 'Paso $pagina de 3',
                        children: [
                          if (!isposeePerfilAtm && pagina == 0)
                            Center(child: NoPoseeRegistro()),
                          if ((!state.poseePerfilAtm && pagina == 1) ||
                              (state.poseePerfilAtm && pagina == 0))
                            _FormularioDatosUsuario(
                              controllerCorreo: controllerCorreo,
                              controllerContrasena: controllerContrasena,
                              controllerRepContrasena: controllerRepContrasena,
                            ),
                          if (pagina == 2) ...[
                            _tituloApartadoDatosPersonales(),
                            if (state.esquema.isNotEmpty) ...campos,
                            SizedBox(height: 70),
                          ],
                          if (pagina == 3) ...[
                            ActividadProductiva(
                              controllerActividades: controllerActividades,
                            ),
                          ]
                        ]),
                  );
                });
              }),
              floatingActionButton: RegistroFAB(
                correoCtrl: controllerCorreo,
                passCtrl: controllerContrasena,
                pass2Ctrl: controllerRepContrasena,
                registroState: state,
                pageIndex: pagina,
                onSiguientePagina: siguientePagina,
              ),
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
  @override
  void dispose() {
    controllerCorreo.dispose();
    controllerContrasena.dispose();
    controllerRepContrasena.dispose();
    controllerActividades.dispose();
    super.dispose();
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
  bool soloActividadesArca = true;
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
                        consultaActividadesYerba = {'data.modulo': 'CeTYM'};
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
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: double.infinity),
              child: TextWidget.titleSmall(
                texto: 'Agregar Actividad Productiva',
                tipoFuente: FontWeight.bold,
                maxlineas: 2,
              ),
            ),
            SizedBox(height: 8),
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
            SizedBox(height: 15),
            Column(
              children: [
                ...state.actividadesVinculadaATM.map((e) {
                  return ItemActivadad(
                    item: e,
                    origen: PlataformaOrigen.atm,
                    permiteCambiarActividadPrincipal:
                        state.actividadesVinculadaATM.isEmpty,
                  );
                }),
                ...state.actividadesProductivasUsuario.map((e) {
                  return ItemActivadad(
                    item: e,
                    origen: PlataformaOrigen.cetym,
                    permiteCambiarActividadPrincipal:
                        state.actividadesVinculadaATM.isEmpty,
                  );
                }),
              ],
            )
          ],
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
      children: [
        Expanded(
          child: TextWidget.textMedium(
            texto: descripcion,
            maxlineas: 2,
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
          maxlineas: 2,
        ),
      ),
      children: [...children],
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
        return Column(
          children: [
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
  const NoPoseeRegistro({super.key});
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
      builder: (context, state) {
        return LayoutBuilder(builder: (context, constrains) {
          return SizedBox(
            width: constrains.maxWidth,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset('assets/logo_atm.png'),
                SizedBox(
                  child: TextWidget.titleLarge(
                      maxlineas: 3,
                      textAling: TextAlign.center,
                      texto: 'Usuario no registrado',
                      tipoFuente: FontWeight.bold),
                ),
                TextWidget.textMedium(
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
          );
        });
      },
    );
  }
}
class TreeNodeWidget extends StatefulWidget {
  final Map<String, dynamic> esquema;
  final String campoNombre;
  final String claveCampo;
  final int level;
  const TreeNodeWidget(
      {super.key,
      required this.esquema,
      this.level = 0,
      required this.claveCampo,
      required this.campoNombre});
  @override
  TreeNodeWidgetState createState() => TreeNodeWidgetState();
}
class TreeNodeWidgetState extends State<TreeNodeWidget> {
  late TypeEsquema typeEsquema;
  late TipoDato tipoDato;
  String titulo = '';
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
          e.key == 'shaAuditoria' ||
          e.key == 'fechaAlta') {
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
      dynamic valorInicial = campoEsquema.valor;
      if (campoEsquema.type == TypeEsquema.jsonString &&
          valorInicial is String &&
          valorInicial.isNotEmpty) {
        try {
          valorInicial = jsonDecode(valorInicial);
        } catch (e, stackTrace) {
          _enviarError(e, stackTrace);
        }
      }
      context.read<StreamDataBloc>().add(OnEmitStreamData(
          currentKeyController: widget.claveCampo,
          value: desestructuraValorEmit(valorInicial)));
    }
  }
  dynamic desestructuraValorEmit(dynamic valor) {
    if (valor is Map) {
      return {...valor};
    } else if (valor is List) {
      return [...valor];
    }
    return valor;
  }
  Future<void> _enviarError(dynamic e, dynamic stackTrace) async {
    await Sentry.captureException(e, stackTrace: stackTrace);
    CloudDb.logDebug('Error al parsear json.: $e');
  }
  Widget _buildChildren() {
    final children = _getChildren();
    if (children.isEmpty) return const SizedBox.shrink();
    List<TreeNodeWidget> mapasUnicos = [];
    List<TreeNodeWidget> childrenWidget = [
      ...children.entries.map((child) {
        return TreeNodeWidget(
            esquema: child.value,
            level: widget.level + 1,
            claveCampo: '${widget.claveCampo}.${child.key}',
            campoNombre: child.key);
      })
    ];
    for (final i in childrenWidget) {
      if (mapasUnicos.any((e) => e.claveCampo == i.claveCampo)) {
        continue;
      }
      mapasUnicos.add(i);
    }
    return Column(
      children: mapasUnicos,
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
