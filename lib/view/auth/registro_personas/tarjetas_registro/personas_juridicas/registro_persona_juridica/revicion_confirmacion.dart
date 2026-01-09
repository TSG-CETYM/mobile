import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:view_ui_flutter/widgets/widgets.dart';
import 'package:yerba_mate_app/bloc/registro/registro_bloc.dart';
import 'package:yerba_mate_app/global/theme.dart';
import 'package:yerba_mate_app/view/auth/registro_personas/tarjetas_registro/personas_juridicas/registro_persona_juridica/registro_persona_juridica_func.dart';
import 'package:yerba_mate_app/widgets/buttons/btn_siguiente.dart';
import 'package:yerba_mate_app/widgets/vista_base_registro_mobile.dart';
class RevicionConfirmacion extends StatelessWidget {
  final Function(int) onPressedEdicion;
  final Function() onPressed;
  const RevicionConfirmacion({
    super.key,
    required this.onPressedEdicion,
    required this.onPressed,
  });
  String _cargaNombreArchivo({required Map<String, dynamic> documento}) {
    String nombreArchivo = '';
    if (documento.isNotEmpty) {
      List<String> keyDocumento = documento.keys.last.split('/');
      nombreArchivo = keyDocumento.last;
    }
    return nombreArchivo;
  }
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constrains) {
      return SizedBox(
        height: constrains.maxHeight,
        child: BlocBuilder<RegistroBloc, RegistroState>(
          builder: (context, stateRegistro) {
            return VistaBaseRegistroMobile(
                titulo: 'Paso 3°: Revición y Confirmación',
                children: [
                  TarjetaData(
                    onTap: () => onPressedEdicion(1),
                    titulo: 'Documentación',
                    children: [
                      _InformacionTarjeta(
                        titulo: 'Archivo',
                        data: _cargaNombreArchivo(
                            documento: stateRegistro.documentos),
                      ),
                    ],
                  ),
                  Flexible(
                    child: SingleChildScrollView(
                      child: TarjetaData(
                        onTap: () => onPressedEdicion(1),
                        titulo: 'Datos básicos',
                        children: [
                          if (stateRegistro.esquema.isNotEmpty)
                            ...stateRegistro
                                .esquema[CamposPropiedadEsquema.properties.name]
                                ?.entries
                                .where((e) => e.value['required'] == true)
                                .map((e) {
                              return TreeNodeWidget(
                                data: stateRegistro.dataPersona,
                                esquema: e.value,
                                claveCampo: e.key,
                                campoNombre: e.key,
                              );
                            })
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10, top: 10),
                    child: Align(
                        alignment: Alignment.bottomRight,
                        child: BtnSiguiente(
                          onPressed: onPressed,
                          anchoBoton: 150,
                          borderRadius: 15,
                          isWorking: stateRegistro.isWorking,
                        )),
                  ),
                ]);
          },
        ),
      );
    });
  }
}
class TarjetaData extends StatelessWidget {
  final Function()? onTap;
  final String titulo;
  final List<Widget> children;
  final int? pagina;
  final bool? isBorderContainer;
  const TarjetaData({
    super.key,
    required this.titulo,
    required this.children,
    this.onTap,
    this.pagina,
    this.isBorderContainer,
  });
  @override
  Widget build(BuildContext context) {
    return Container(
        margin: const EdgeInsets.symmetric(vertical: 5.0),
        padding: const EdgeInsets.all(12.0),
        decoration: BoxDecoration(
          color: kIsWeb ? Colors.white : ThemeCDM.colorFondoMarron,
          borderRadius: BorderRadius.circular(20),
          border: isBorderContainer ?? false
              ? Border.all(
                  color: Colors.black26,
                )
              : null,
        ),
        child: Column(
          spacing: 5,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: Colors.black12,
                    width: 1,
                  ),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                      child: TextWidget.titleSmall(
                    texto: titulo,
                    tipoFuente: FontWeight.bold,
                    maxlineas: 1,
                  )),
                  if (onTap != null)
                    InkWellWidget(onTap: onTap!, child: Icon(Icons.edit))
                ],
              ),
            ),
            ...children
          ],
        ));
  }
}
class _InformacionTarjeta extends StatelessWidget {
  final String titulo;
  final String data;
  const _InformacionTarjeta({
    required this.titulo,
    required this.data,
  });
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        spacing: 2,
        children: [
          TextWidget.textSmall(
            texto: '$titulo:',
            tipoFuente: FontWeight.bold,
          ),
          Flexible(
              child: TextWidget.textMedium(
            texto: data,
          )),
        ],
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
  Map<String, dynamic> _getChildren() {
    Map<String, dynamic> campos =
        widget.esquema[CamposPropiedadEsquema.properties.name] ?? {};
    return Map.fromEntries(
        campos.entries.where((e) => e.value['required'] == true));
  }
  @override
  void initState() {
    super.initState();
    typeEsquema =
        TypeEsquema.fromString(widget.esquema[EnvironmentApiRest.type] ?? '');
    tipoDato = TipoDato.fromString(widget.esquema['tipoDato'] ?? '');
    titulo = widget.esquema['label'] ?? '';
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
        return Padding(
          padding: EdgeInsets.only(left: 16.0 * widget.level),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                margin: const EdgeInsets.only(bottom: 5),
                child: _InformacionTarjeta(
                  titulo: titulo,
                  data: typeEsquema == TypeEsquema.object
                      ? ''
                      : '${RegistroFunc.obtieneDataPorKey(state.dataPersona[EnvironmentApiRest.data], widget.claveCampo)}',
                ),
              ),
              _buildChildren(),
            ],
          ),
        );
      },
    );
  }
}
class RevicionConfirmacionWeb extends StatefulWidget {
  final Function(int) onPressedEdicion;
  final Function() onPressed;
  const RevicionConfirmacionWeb({
    super.key,
    required this.onPressedEdicion,
    required this.onPressed,
  });
  @override
  State<RevicionConfirmacionWeb> createState() =>
      _RevicionConfirmacionWebState();
}
class _RevicionConfirmacionWebState extends State<RevicionConfirmacionWeb> {
  String _cargaNombreArchivo({required Map<String, dynamic> documento}) {
    String nombreArchivo = '';
    if (documento.isNotEmpty) {
      List<String> keyDocumento = documento.keys.last.split('/');
      nombreArchivo = keyDocumento.last;
    }
    return nombreArchivo;
  }
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constrains) {
      return BlocBuilder<RegistroBloc, RegistroState>(
        builder: (context, stateRegistro) {
          return Column(
            children: [
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RegistroPersonaJuridicaFunc
                          .tituloRegistroPersonaJuridicaWeb(context,
                              descripcion: 'Paso 3°: Revición y Confirmación'),
                      TarjetaData(
                        isBorderContainer: true,
                        onTap: () => widget.onPressedEdicion(1),
                        titulo: 'Documentación',
                        children: [
                          _InformacionTarjeta(
                            titulo: 'Archivo',
                            data: _cargaNombreArchivo(
                                documento: stateRegistro.documentos),
                          ),
                        ],
                      ),
                      Container(
                        decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(color: Colors.black26),
                            borderRadius: BorderRadius.circular(20)),
                        height: constrains.maxHeight * 0.65,
                        child: ListView(
                          padding: EdgeInsets.all(15),
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(
                                    color: Colors.black12,
                                    width: 1,
                                  ),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Flexible(
                                      child: TextWidget.titleSmall(
                                    texto: 'Datos personales',
                                    tipoFuente: FontWeight.bold,
                                    maxlineas: 1,
                                  )),
                                  InkWellWidget(
                                      onTap: () => widget.onPressedEdicion(1),
                                      child: Icon(Icons.edit))
                                ],
                              ),
                            ),
                            if (stateRegistro.esquema.isNotEmpty)
                              ...stateRegistro
                                  .esquema[CamposPropiedadEsquema.properties.name]
                                  ?.entries
                                  .where((e) => e.value['required'] == true)
                                  .map((e) {
                                return TreeNodeWidget(
                                  data: stateRegistro.dataPersona,
                                  esquema: e.value,
                                  claveCampo: e.key,
                                  campoNombre: e.key,
                                );
                              })
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 10, top: 10),
                child: Align(
                    alignment: Alignment.bottomRight,
                    child: BtnSiguiente(
                      onPressed: widget.onPressed,
                      anchoBoton: 150,
                      borderRadius: 15,
                      isWorking: stateRegistro.isWorking,
                    )),
              ),
            ],
          );
        },
      );
    });
  }
}
