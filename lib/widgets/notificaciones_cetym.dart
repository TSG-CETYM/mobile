import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_code_editor/flutter_code_editor.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/socket/socket_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/global/environment.dart'
    as environment_crud;
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/code_pad/code_utils.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter_utils_providers/flutter_utils_providers.dart';
import 'package:highlight/languages/json.dart';
import 'package:view_ui_flutter/bloc/menu/menu_bloc.dart';
import 'package:view_ui_flutter/widgets/inwell_widget.dart';
import 'package:view_ui_flutter/widgets/text/text_widget.dart';
import 'package:yerba_mate_app/global/environment.dart';
import 'package:yerba_mate_app/global/theme.dart';
class NotificacionesCeTYM extends StatefulWidget {
  final bool showFullUI;
  const NotificacionesCeTYM({
    super.key,
    this.showFullUI = true,
  });
  factory NotificacionesCeTYM.web() =>
      const NotificacionesCeTYM(showFullUI: true);
  factory NotificacionesCeTYM.mobile() =>
      const NotificacionesCeTYM(showFullUI: false);
  @override
  State<NotificacionesCeTYM> createState() => _NotificacionesCeTYMState();
}
class _NotificacionesCeTYMState extends State<NotificacionesCeTYM> {
  final controller = MenuController();
  @override
  Widget build(BuildContext context) {
    if (!widget.showFullUI) {
      return _buildMobileView();
    }
    return _buildWebView();
  }
  Widget _buildWebView() {
    return BlocConsumer<SocketBloc, SocketState>(
      listenWhen: (previous, current) => !current.isWorking,
      listener: (context, state) {},
      builder: (context, stateSocket) {
        return InkWellWidget(
          margin: const EdgeInsets.only(right: 12, top: 7),
          onTap: () {
            if (controller.isOpen) {
              controller.close();
            } else {
              controller.open();
              context.read<SocketBloc>().add(const InitSocketEvent());
            }
          },
          child: MenuAnchor(
            alignmentOffset: const Offset(-400, -100),
            style: _decoracionMenuFlotanteNotificaciones(),
            controller: controller,
            menuChildren: [
              const SizedBox(width: 400),
              _tituloMenuFlotanteNotificaciones(),
              const Divider(),
              _buildNotificationsList(stateSocket.lstMensajes),
            ],
            child: _buildNotificationBadge(stateSocket.mensajesSinLeer),
          ),
        );
      },
    );
  }
  Widget _buildMobileView() {
    return BlocBuilder<SocketBloc, SocketState>(
      builder: (context, stateSocket) {
        return _buildNotificationsList(stateSocket.lstMensajes);
      },
    );
  }
  Widget _buildNotificationsList(List<Map<String, dynamic>> mensajes) {
    if (mensajes.isEmpty) {
      return sinNotificacionesView();
    }
    return SingleChildScrollView(
      child: Column(
        children: [
          ...mensajes.map((e) => _ItemMenuFlotanteNotificaciones(dataMap: e)),
        ],
      ),
    );
  }
  Widget _buildNotificationBadge(int mensajesSinLeer) {
    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox.square(
          dimension: 40,
          child: CircleAvatar(
            radius: 20,
            backgroundColor: Colors.transparent,
            child: Icon(
              Icons.notifications,
              size: 30,
              color: ThemeCDM.colorAzulCeTYM,
            ),
          ),
        ),
        if (mensajesSinLeer > 0)
          Positioned(
            top: 2,
            right: 4,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor,
                shape: BoxShape.circle,
              ),
              child: Text(
                '$mensajesSinLeer',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
      ],
    );
  }
  Center sinNotificacionesView() => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SvgPicture.asset('assets/empty.svg', width: 400, height: 250),
        const SizedBox(height: 10),
        TextWidget.textSmall(texto: 'No tienes notificaciones.. nuevas'),
      ],
    ),
  );
  bool buildItemMenuFlotanteNotificacionesWhen(
    List<Map<String, dynamic>> lst,
  ) => lst.isNotEmpty;
  MenuStyle _decoracionMenuFlotanteNotificaciones() {
    return MenuStyle(
      backgroundColor: WidgetStatePropertyAll(
        Theme.of(context).colorScheme.onPrimary,
      ),
      elevation: const WidgetStatePropertyAll(2),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
  Padding _tituloMenuFlotanteNotificaciones() {
    return Padding(
      padding: const EdgeInsets.only(left: 10, top: 5),
      child: TextWidget.titleSmall(texto: 'Notificaciones'),
    );
  }
}
class _ItemMenuFlotanteNotificaciones extends StatefulWidget {
  const _ItemMenuFlotanteNotificaciones({required this.dataMap});
  final Map<String, dynamic> dataMap;
  @override
  State<_ItemMenuFlotanteNotificaciones> createState() =>
      _ItemMenuFlotanteNotificacionesState();
}
class _ItemMenuFlotanteNotificacionesState
    extends State<_ItemMenuFlotanteNotificaciones> {
  bool isHoverItem = false;
  @override
  Widget build(BuildContext context) {
    final firebaseNotification =
        widget.dataMap['socketChannel'] == 'socketChannelFirebase';
    final idNotificacion =
        widget.dataMap[EnvironmentApiRest.idNotificacion] ?? '';
    final fechaNotificacion =
        widget.dataMap[EnvironmentApiRest.fechaNotificacion] ?? '';
    final Map<String, dynamic> data = (firebaseNotification)
        ? {...widget.dataMap}
        : {...widget.dataMap.values.first};
    return MouseRegion(
      onEnter: (_) => setState(() => isHoverItem = true),
      onExit: (_) => setState(() => isHoverItem = false),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 2.0),
        height: 70,
        child: Row(
          children: [
            _barraIndicadorEstadoNotificacion(data),
            Expanded(
              child: _contenidoNotificacion(
                firebaseNotification,
                idNotificacion,
                fechaNotificacion,
                data,
              ),
            ),
          ],
        ),
      ),
    );
  }
  Container _barraIndicadorEstadoNotificacion(Map<String, dynamic> data) {
    return Container(
      width: 10,
      decoration: BoxDecoration(
        color: colorSegunEstado(data[EnvironmentApiRest.estado] ?? ''),
        borderRadius: const BorderRadius.only(
          topRight: Radius.circular(5),
          bottomRight: Radius.circular(5),
        ),
      ),
    );
  }
  Padding _contenidoNotificacion(
    bool firebaseNotification,
    String idNotificacion,
    String fechaNotificacion,
    Map<String, dynamic> data,
  ) {
    final dataFirebase = (firebaseNotification) ? data['notification'] : {};
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: TextWidget.textLarge(
                  texto: (firebaseNotification)
                      ? dataFirebase['title'] ?? 'Notificación'
                      : mensajeSegunEstado(
                          data[EnvironmentApiRest.estado] ?? '',
                        ),
                  tipoFuente: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 8),
              (isHoverItem)
                  ? (buildBotonEliminarWhen(
                              data[EnvironmentApiRest.estado] ?? '',
                            ) ||
                            firebaseNotification)
                        ? _botonEliminar(idNotificacion)
                        : _botonVerError()
                  : Flexible(
                      child: TextWidget.textSmall(
                        texto: _determinaFechaNotificacion(fechaNotificacion),
                      ),
                    ),
            ],
          ),
          TextWidget.textSmall(
            texto: obtieneTituloProcesoActual(firebaseNotification, data),
            tipoFuente: FontWeight.bold,
          ),
        ],
      ),
    );
  }
  String _determinaFechaNotificacion(String fechaNotificacion) {
    if (fechaNotificacion.isEmpty) {
      fechaNotificacion = DateTime.now().toIso8601String();
    }
    return fechaNotificacion.replaceAll(RegExp(r'[a-zA-Z]'), ' ');
  }
  String obtieneTituloProcesoActual(
    bool firebaseNotification,
    Map<String, dynamic> data,
  ) {
    if (firebaseNotification) {
      final dataFirebase = (firebaseNotification) ? data['notification'] : {};
      return dataFirebase['body'] ?? '';
    } else {
      if (data.containsKey('data')) {
        final proceso = ProcesosIndustriales.fromString(
          data['estadoProcesamiento'] ?? '',
        ).descripcion;
        final producto = TipoProducto.fromString(
          data['producto'] ?? '',
        ).descripcion;
        return 'Se ha realizado $proceso -> $producto';
      }
    }
    return '';
  }
  String obtieneMsjError(Map<String, dynamic> data) {
    if (data.containsKey('resultadoOperacion')) {
      Map<String, dynamic> resultadoOperacion = data['resultadoOperacion'];
      if (resultadoOperacion.containsKey('msj')) {
        return resultadoOperacion['msj'];
      }
    }
    return '';
  }
  InkWellWidget _botonEliminar(String idNotificacion) {
    return InkWellWidget(
      onTap: () {
        context.read<SocketBloc>().add(
          OnMarcaComoLeido(idNotificacion: idNotificacion),
        );
      },
      child: const Text('Eliminar', style: TextStyle(color: Colors.blue)),
    );
  }
  InkWellWidget _botonVerError() {
    return InkWellWidget(
      onTap: () {
        showDialog(
          context: context,
          builder: (context) {
            return PopUpParaVisualizarErrorNotificacion(
              clave: widget.dataMap[EnvironmentApiRest.idNotificacion] ?? '',
              dataMap: {...widget.dataMap.values.first},
            );
          },
        );
      },
      child: const Text('Ver', style: TextStyle(color: Colors.blue)),
    );
  }
  bool buildBotonEliminarWhen(String estado) =>
      estado == 'F' || estado == 'W' || estado == 'R';
  Color colorSegunEstado(String estado) {
    switch (estado) {
      case 'W':
        return const Color(0xffFBD148);
      case 'R':
        return const Color(0xffF57328);
      case 'F':
        return const Color(0xff367E18);
      default:
        return const Color(0xffCC3636);
    }
  }
  String mensajeSegunEstado(String estado) {
    switch (estado) {
      case 'W':
        return 'Operación en espera';
      case 'R':
        return 'Operación en proceso';
      case 'F':
        return 'Finalizado con éxito';
      default:
        return 'Error inesperado';
    }
  }
}
class PopUpParaVisualizarErrorNotificacion extends StatelessWidget {
  const PopUpParaVisualizarErrorNotificacion({
    super.key,
    required this.dataMap,
    required this.clave,
  });
  final Map<String, dynamic> dataMap;
  final String clave;
  @override
  Widget build(BuildContext context) {
    Map<String, dynamic> data = FlutterUtilsProvider.decodeMapJson(dataMap);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        return AlertDialog(
          title: TextWidget.titleLarge(
            texto: 'Error',
            tipoFuente: FontWeight.bold,
          ),
          actions: [
            InkWellWidget(
              onTap: () {
                if (Navigator.canPop(context)) Navigator.pop(context);
                context.read<SocketBloc>().add(
                  OnMarcaComoLeido(idNotificacion: clave),
                );
              },
              child: TextWidget.textLarge(texto: 'Cerrar'),
            ),
          ],
          content: errorViewPlaceholder(
            constraints: constraints,
            child: errorViewContainerDecoracion(
              context: context,
              child: ListView(
                padding: const EdgeInsets.all(8.0),
                children: [
                  ...data.entries.where(_wherecondicion).map((e) {
                    if (e.value is String) {
                      return ListTile(
                        title: TextWidget.textLarge(texto: e.key),
                        subtitle: SelectableText(
                          _determinaMsj(e.key, e.value),
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      );
                    } else {
                      return _ItemMap(clave: e.key, valor: e.value);
                    }
                  }),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
  bool _wherecondicion(MapEntry item) {
    if (item.key == EnvironmentApiRest.estado ||
        item.key == EnvironmentApiRest.coleccion ||
        item.key == EnvironmentApiRest.data ||
        item.key == 'resultadoOperacion' ||
        item.key == 'body' ||
        item.key == 'coleccionBody' ||
        item.key == EnvironmentApiRest.creadoEl) {
      return true;
    }
    return false;
  }
  String _determinaMsj(String clave, String msj) {
    if (clave == EnvironmentApiRest.estado) {
      return environment_crud.EstadoProcesoAtomico.fromClave(clave).descripcion;
    }
    if (clave == EnvironmentApiRest.creadoEl) {
      return FlutterUtilsProvider.formateaCreadoEl(
        creadoEl: msj,
      ).substring(0, 16);
    }
    return msj;
  }
  Container errorViewContainerDecoracion({
    required Widget child,
    required BuildContext context,
  }) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(
          strokeAlign: 0.3,
          color: Colors.black.withValues(alpha: 0.3),
        ),
        color: Theme.of(context).colorScheme.onPrimary,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.5),
            offset: const Offset(4, 4),
            blurRadius: 5,
            spreadRadius: -8,
          ),
        ],
        borderRadius: BorderRadius.circular(7),
      ),
      child: child,
    );
  }
  SizedBox errorViewPlaceholder({
    required Widget child,
    required BoxConstraints constraints,
  }) {
    return SizedBox(
      width: constraints.maxWidth * 0.4,
      height: constraints.maxHeight * 0.6,
      child: child,
    );
  }
}
class _ItemMap extends StatefulWidget {
  const _ItemMap({required this.clave, this.valor});
  final String clave;
  final dynamic valor;
  @override
  State<_ItemMap> createState() => _ItemMapState();
}
class _ItemMapState extends State<_ItemMap> {
  bool isExpanded = false;
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MenuBloc, MenuState>(
      builder: (context, state) {
        return ExpansionPanelList(
          elevation: 0,
          expandedHeaderPadding: EdgeInsets.zero,
          expansionCallback: (int index, bool isExpanded) {
            setState(() {
              this.isExpanded = isExpanded;
            });
          },
          children: [
            ExpansionPanel(
              backgroundColor: Theme.of(context).colorScheme.onPrimary,
              canTapOnHeader: true,
              headerBuilder: (BuildContext context, bool isExpanded) {
                return ListTile(
                  title: TextWidget.textLarge(texto: widget.clave),
                );
              },
              body: isExpanded
                  ? CodeTheme(
                      data: CodeThemeData(
                        styles: state.theme == ThemeMode.dark
                            ? environment_crud.Environment.darkTheme
                            : environment_crud.Environment.lightTheme,
                      ),
                      child: CodeField(
                        controller: CodeController()
                          ..text = CodeUtils.formatearDatos(widget.valor)
                          ..language = json,
                        textStyle: const TextStyle(
                          fontFamily: 'Source Code Pro',
                          fontSize: 14,
                        ),
                      ),
                    )
                  : SizedBox(),
              isExpanded: isExpanded,
            ),
          ],
        );
      },
    );
  }
}
