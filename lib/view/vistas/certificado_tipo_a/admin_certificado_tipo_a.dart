import 'package:auth_api_rest_mobile/bloc/auth/auth_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/tabla/tabla_multi_seleccion.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:view_ui_flutter/widgets/tabla_2/models/column_tabla.dart';
import 'package:view_ui_flutter/widgets/tabla_2/models/row_tabla.dart';
import 'package:view_ui_flutter/widgets/widgets.dart';
import 'package:yerba_mate_app/bloc/certificado_tipo_a/certificado_tipo_a_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/custom_button.dart';
import 'package:yerba_mate_app/widgets/lista_vacia_view.dart';
class AdminCertificadoTipoA extends StatefulWidget {
  const AdminCertificadoTipoA({super.key});
  @override
  State<AdminCertificadoTipoA> createState() => _AdminCertificadoTipoAState();
}
class _AdminCertificadoTipoAState extends State<AdminCertificadoTipoA> {
  List<ColumnTabla> lstColumns = [];
  List<List<RowTabla>> lstRows = [];
  List<Map<String, dynamic>> lstData = [];
  Map<String, dynamic> esquema = {};
  List<String> lstValoresSeleccionados = [];
  bool isInit = false;
  void configuraColumnas() {
    setState(() {
      lstColumns.clear();
      lstColumns.addAll({
        ColumnTabla(
            titulo: 'Partida Inmobiliaria',
            clave: 'descripcionPartida',
            tipoDato: TipoDato.string,
            alineacion: Alignment.center,
            anchoMode: ColumnAnchoMode.ajustarContenido),
        ColumnTabla(
            titulo: 'Actividad',
            clave: 'actividad',
            tipoDato: TipoDato.string,
            anchoMode: ColumnAnchoMode.expandir),
        ColumnTabla(
          titulo: 'Principal',
          clave: 'principal',
          tipoDato: TipoDato.string,
          anchoMode: ColumnAnchoMode.ajustatTitulo,
        ),
      });
    });
  }
  void configuraFilas(List<Map<String, dynamic>> lstDataState) {
    setState(() {
      lstRows.clear();
      lstData = [...lstDataState];
      lstValoresSeleccionados = lstDataState
          .map((e) => e[EnvironmentApiRest.idServer].toString())
          .toList();
      _generaFilasTabla();
    });
  }
  void _generaFilasTabla() {
    for (final fila in lstData) {
      List<RowTabla> dataTabla = _procesaDataParaTabla(fila);
      lstRows.add(dataTabla);
    }
  }
  List<RowTabla> _procesaDataParaTabla(Map<String, dynamic> data) {
    List<RowTabla> lstDataProcesado = [];
    for (final columna in lstColumns) {
      if (columna.ocultar) continue;
      String valorCampo = _obtieneValorCampo(data, columna.clave);
      lstDataProcesado.add(RowTabla(
          claveColumna: columna.clave,
          id: data[EnvironmentApiRest.idServer],
          tipoId: TipoId.idServer,
          valor: valorCampo,
          alignment: Alignment.center));
    }
    return lstDataProcesado;
  }
  String _obtieneValorCampo(Map<String, dynamic> data, String claveCampo) {
    String valorCampo = '';
    valorCampo = '${data[claveCampo] ?? ''}';
    return valorCampo;
  }
  @override
  void initState() {
    context.read<CertificadoTipoABloc>().add(OnInitCertificadoTipoA());
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CertificadoTipoABloc, CertificadoTipoAState>(
      listenWhen: (previous, current) => !current.isWorking,
      listener: (context, state) {
        if (state.accion == CertificadoTipoABloc.blocOnInitCertificadoTipoA) {
          configuraColumnas();
          WidgetsBinding.instance.addPostFrameCallback((_) {
            setState(() {
              configuraFilas(state.lstActividadesVinculadas);
              isInit = true;
            });
          });
        }
      },
      builder: (context, state) {
        return state.isWorking || !isInit
            ? const Center(child: CircularProgressIndicator())
            : state.lstActividadesVinculadas.isEmpty
                ? const Center(child: ListaVaciaView())
                : BlocBuilder<AuthBloc, AuthState>(
                    builder: (context, stateAuth) {
                      return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
                        builder: (context, stateUi) {
                          return Column(
                            crossAxisAlignment:
                                stateUi.screenType != ScreenType.compact
                                    ? CrossAxisAlignment.end
                                    : CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              if (stateUi.screenType == ScreenType.compact)
                                TablaMobile(
                                  onSeleccionaItems: (p0) {
                                    setState(() {
                                      lstValoresSeleccionados = p0;
                                    });
                                  },
                                  lstValoresSeleccionados:
                                      lstValoresSeleccionados,
                                  lstData: lstData,
                                )
                              else
                                TablaWeb(
                                    onSeleccionaItems: (p0) {
                                      setState(() {
                                        lstValoresSeleccionados = p0;
                                      });
                                    },
                                    lstValoresSeleccionados:
                                        lstValoresSeleccionados,
                                    lstColumns: lstColumns,
                                    lstRows: lstRows,
                                    lstData: lstData),
                              _builButtonGeneraCertificado(
                                  context, state, stateUi, stateAuth),
                              const SizedBox(height: 10),
                            ],
                          );
                        },
                      );
                    },
                  );
      },
    );
  }
  CustomButton _builButtonGeneraCertificado(
      BuildContext context,
      CertificadoTipoAState state,
      InfoUiAppState stateUi,
      AuthState stateAuth) {
    return CustomButton(
      anchoBoton: _anchoBoton(stateUi),
      textoBoton: 'Generar Certificado',
      onPressed: () => _generarCertificadoTipoA(state, stateAuth),
      desactivarCampo: lstValoresSeleccionados.isEmpty,
      isWorking: state.isWorking,
    );
  }
  double? _anchoBoton(InfoUiAppState stateUi) =>
      stateUi.screenType != ScreenType.compact ? 150 : null;
  void _generarCertificadoTipoA(
          CertificadoTipoAState state, AuthState stateAuth) =>
      context.read<CertificadoTipoABloc>().add(OnGeneracionCertificado(
            idColeccionAuth: stateAuth.idColeccionAuth,
            lstActividadesVinculadas:
                state.lstActividadesVinculadas.where((element) {
              return lstValoresSeleccionados
                  .contains(element[EnvironmentApiRest.idServer]);
            }).toList(),
          ));
}
class TablaMobile extends StatelessWidget {
  const TablaMobile({
    super.key,
    required this.lstValoresSeleccionados,
    required this.onSeleccionaItems,
    required this.lstData,
  });
  final List<String> lstValoresSeleccionados;
  final Function(List<String>) onSeleccionaItems;
  final List<Map<String, dynamic>> lstData;
  @override
  Widget build(BuildContext context) {
    return Expanded(
        child: ListView.builder(
            itemCount: lstData.length,
            itemBuilder: (context, index) => InkWellWidget(
                  onTap: () {
                    final idServer =
                        lstData[index][EnvironmentApiRest.idServer];
                    if (lstValoresSeleccionados.contains(idServer)) {
                      lstValoresSeleccionados.remove(idServer);
                    } else {
                      lstValoresSeleccionados.add(idServer);
                    }
                    onSeleccionaItems(lstValoresSeleccionados);
                  },
                  child: ItemActivadad(
                    item: lstData[index],
                    isSeleccionado: lstValoresSeleccionados
                        .contains(lstData[index][EnvironmentApiRest.idServer]),
                  ),
                )));
  }
}
class TablaWeb extends StatelessWidget {
  const TablaWeb(
      {super.key,
      required this.lstValoresSeleccionados,
      this.onSeleccionaItems,
      required this.lstColumns,
      required this.lstRows,
      required this.lstData});
  final List<String> lstValoresSeleccionados;
  final Function(List<String>)? onSeleccionaItems;
  final List<ColumnTabla> lstColumns;
  final List<List<RowTabla>> lstRows;
  final List<Map<String, dynamic>> lstData;
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: TablaMultiSeleccion(
        consultaPersonalizada: {},
        lstValoresSeleccionados: [...lstValoresSeleccionados],
        onSeleccionaItems: onSeleccionaItems,
        ocultarCabecera: true,
        ocultarPie: true,
        lstColumns: [...lstColumns],
        lstRows: [...lstRows],
        onGuardarConfiguracion: (p0) {},
        lstData: [...lstData],
        modoBuscador: false,
      ),
    );
  }
}
class ItemActivadad extends StatelessWidget {
  const ItemActivadad({
    super.key,
    required this.item,
    required this.isSeleccionado,
  });
  final Map<String, dynamic> item;
  final bool isSeleccionado;
  @override
  Widget build(BuildContext context) {
    final bool esPrincipal =
        (item["principal"]?.toString().toLowerCase() == 'si');
    final String nombreActividad = item['actividad']?.toString() ?? '';
    final String codigoActividad = item['codigo']?.toString() ?? '';
    final String descripcionPartida =
        item['descripcionPartida']?.toString() ?? '';
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      elevation: 2,
      child: Container(
        decoration: _decoracionContenedorItemActividad(context, esPrincipal),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment
              .start,
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RichText(
                      text: TextSpan(
                    text: 'Código ATM: ',
                    style: Theme.of(context).textTheme.bodySmall,
                    children: [
                      TextSpan(
                        text: codigoActividad,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  )),
                  SizedBox(height: 3),
                  RichText(
                      text: TextSpan(
                    text: descripcionPartida,
                    style: Theme.of(context).textTheme.bodySmall,
                  )),
                  SizedBox(height: 5),
                  RichText(
                      text: TextSpan(
                    text: nombreActividad,
                    style: Theme.of(context).textTheme.bodySmall,
                  )),
                ],
              ),
            ),
            const SizedBox(width: 8),
            _EsActividadPrincipal(
              esPrincipal: esPrincipal,
            ),
          ],
        ),
      ),
    );
  }
  BoxDecoration _decoracionContenedorItemActividad(
      BuildContext context, bool esPrincipal) {
    return BoxDecoration(
      color: isSeleccionado
          ? Theme.of(context).primaryColor.withValues(alpha: .15)
          : Theme.of(context).colorScheme.onPrimary,
      borderRadius:
          BorderRadius.circular(12),
      border: Border.all(
        color: isSeleccionado
            ? Theme.of(context).primaryColor
            : Theme.of(context).dividerColor.withValues(alpha: .6),
        width: .7,
      ),
    );
  }
}
class _EsActividadPrincipal extends StatelessWidget {
  final bool esPrincipal;
  const _EsActividadPrincipal({
    required this.esPrincipal,
  });
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize:
          MainAxisSize.min,
      children: [
        Chip(
          avatar: esPrincipal
              ? Icon(Icons.star,
                  color: Theme.of(context).primaryColor, size: 16)
              : null,
          label: TextWidget.textSmall(
              texto: esPrincipal ? 'Principal' : 'Secundaria',
              colorTextoDark:
                  esPrincipal ? Theme.of(context).primaryColor : null,
              colorTextoLight:
                  esPrincipal ? Theme.of(context).primaryColor : null,
              tipoFuente: FontWeight.w500),
          backgroundColor: esPrincipal
              ? Theme.of(context).primaryColor.withValues(alpha: .3)
              : Theme.of(context).dividerColor.withValues(alpha: .1),
          visualDensity: VisualDensity.compact,
          padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
          side: BorderSide(
              color: esPrincipal
                  ? Theme.of(context).primaryColor
                  : Theme.of(context).dividerColor,
              width: 0.8),
        ),
        const SizedBox(width: 4),
      ],
    );
  }
}
