part of 'mis_auditorias.dart';
class CardHistorialAuditoria extends StatelessWidget {
  final Map<String, dynamic> auditoria;
  final double? width;
  final bool isDisabled;
  final Function(
          String coleccion, String idServer, VistasApp vistaApp, String ruta)
      onEditItem;
  const CardHistorialAuditoria(
      {super.key,
      required this.auditoria,
      required this.onEditItem,
      this.width,
      required this.isDisabled});
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DynamicCrudBloc, DynamicCrudState>(
      buildWhen: (previous, current) => previous.isWorking != current.isWorking,
      builder: (context, stateDynamic) {
        return AbsorbPointer(
          absorbing: stateDynamic.isWorking,
          child: Card(
            color: ThemeCDM.colorFondoMarron,
            elevation: 3,
            borderOnForeground: true,
            child: Container(
              padding: const EdgeInsets.all(10),
              width: width,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  buildCuerpoTarjeta(data: auditoria, context: context),
                  const SizedBox(height: 8),
                  _filaDetalle(
                      titulo: 'Motivo:',
                      valor: obtenerCampoAuditoria(
                          keyData: 'motivo', data: auditoria)),
                  const SizedBox(height: 15),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      InkWell(
                        onTap: () async {
                          await showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              backgroundColor: Colors.transparent,
                              insetPadding: EdgeInsets.zero,
                              contentPadding: EdgeInsets.zero,
                              titlePadding: EdgeInsets.zero,
                              actionsPadding: EdgeInsets.zero,
                              content: PopUpHistorialAuditoria(
                                cuerpoTarjeta: buildCuerpoTarjeta(
                                    data: auditoria, context: context),
                                auditoria: auditoria,
                              ),
                            ),
                          );
                        },
                        child: TextWidget.textSmall(
                          texto: mostrarBotonRespuesta()
                              ? 'Enviar respuesta'
                              : 'Detalle',
                          tipoFuente: FontWeight.bold,
                          colorTextoDark: Theme.of(context).primaryColor,
                          colorTextoLight: Theme.of(context).primaryColor,
                        ),
                      ),
                      SizedBox(
                        width: 15,
                      ),
                      InkWell(
                        onTap: () async {
                          final idServer = obtenerCampoAuditoria(
                              keyData: 'idRegistro', data: auditoria);
                          final coleccion = obtenerCampoAuditoria(
                              keyData: Environment.keyColeccionAuditoria,
                              data: auditoria);
                          final vistaApp = determinarIdFormularioSegunColeccion(
                              coleccion: coleccion);
                          final ruta = determinarRutaSegunColeccion(
                              coleccion: coleccion);
                          onEditItem(coleccion, idServer, vistaApp, ruta);
                          context.read<DynamicCrudBloc>().add(
                              OnEstablecerColeccionDynamicCrud(
                                  coleccion: obtenerCampoAuditoria(
                                      data: auditoria,
                                      keyData:
                                          Environment.keyColeccionAuditoria),
                                  idFuncionBackend: ''));
                        },
                        child: Row(
                          children: [
                            TextWidget.textSmall(
                              texto: 'Ver Registro',
                              tipoFuente: FontWeight.bold,
                              colorTextoDark: Theme.of(context).primaryColor,
                              colorTextoLight: Theme.of(context).primaryColor,
                            ),
                            SizedBox(width: 5),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
  bool mostrarBotonRespuesta() {
    Map<String, dynamic> dataAuditoria = {...auditoria['data']};
    String respuesta = dataAuditoria['respuestaUsuario'] ?? '';
    final String estadoAuditoria = obtenerEstadoAuditoria(
        keyData: Environment.keyEstadoAuditoria, data: auditoria);
    if (
        estadoAuditoria == EstadoRegistro.suspendido.valor &&
            respuesta.isEmpty) {
      return true;
    } else {
      return false;
    }
  }
  static String obtenerEstadoAuditoria(
      {required String keyData, required Map<String, dynamic> data}) {
    Map<String, dynamic> dataAuditoria = {...data['data']};
    return dataAuditoria[keyData] ?? '';
  }
  VistasApp determinarIdFormularioSegunColeccion({required String coleccion}) {
    switch (coleccion) {
      case Environment.coleccionPartidaInmobiliaria:
        return VistasApp.partidaInmobiliaria;
      case Environment.coleccionPlantaProcesamiento:
        return VistasApp.plantaProcesamiento;
      case Environment.coleccionDeposito:
        return VistasApp.deposito;
      default:
        return VistasApp.partidaInmobiliaria;
    }
  }
  String determinarRutaSegunColeccion({required String coleccion}) {
    switch (coleccion) {
      case Environment.coleccionPartidaInmobiliaria:
        return Gorouter.fichaPartidaInmobiliariaAuditoria;
      case Environment.coleccionPlantaProcesamiento:
        return Gorouter.fichaPlantaProcesamientoAuditoria;
      case Environment.coleccionDeposito:
        return Gorouter.fichaDepositoAuditoria;
      default:
        return Gorouter.fichaAuditoriaUsuario;
    }
  }
  static Row _buildApartadoFechaTarjeta({required Map<String, dynamic> data}) {
    Map<String, dynamic> dataAuditoria = {...data[EnvironmentApiRest.data]};
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: TextWidget.textSmall(
            texto: obtenerCampoAuditoria(
                data: data, keyData: dataAuditoria['coleccionAuditoria']),
            tipoFuente: FontWeight.bold,
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.calendar_today_outlined,
              size: 20,
              color: Colors.black54,
            ),
            TextWidget.textSmall(
                texto: FlutterUtilsProvider.convertFromISODate(
                    obtenerCampoAuditoria(keyData: 'fecha', data: data))!,
                tipoFuente: FontWeight.bold,
                colorTextoDark: Colors.black54,
                colorTextoLight: Colors.black54),
          ],
        )
      ],
    );
  }
  static String _valorEstado(Map<String, dynamic> data) {
    String valorEstado = FlutterUtilsProvider.determinaValorCampo(
            [Environment.keyEstadoAuditoria], data[EnvironmentApiRest.data]) ??
        '';
    return valorEstado;
  }
  static Row _buildBarraTituloTarjeta(
      BuildContext context, Map<String, dynamic> data) {
    final estado = _valorEstado(data);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(
              iconoSegunColeccion(obtenerCampoAuditoria(
                  data: data, keyData: Environment.keyColeccionAuditoria)),
              size: 30,
              color: Theme.of(context).primaryColor,
            ),
            SizedBox(
              child: CustomTextWidget(
                tituloSegunColeccion(obtenerCampoAuditoria(
                    data: data, keyData: Environment.keyColeccionAuditoria)),
                baseFontSize: 18,
                maxFontSize: 18,
                minFontSize: 18,
                maxLines: 4,
                bold: true,
                ignorarEscalado: true,
                color: Theme.of(context).primaryColor,
              ),
            )
          ],
        ),
        Container(
          width: 100,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border.all(
                color: colorSegunEstado(estado).withValues(alpha: 0.3)),
            borderRadius: BorderRadius.circular(20),
            color: colorSegunEstado(estado).withValues(alpha: 0.3),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
          child: TextWidget.textSmall(
            texto: obtenerCampoAuditoria(
                data: data, keyData: Environment.keyEstadoAuditoria),
            colorTextoDark: colorSegunEstado(estado),
            colorTextoLight: colorSegunEstado(estado),
          ),
        )
      ],
    );
  }
  static Color colorSegunEstado(String estado) =>
      UtilsUi.determinaColorSegunEstado(
        estadoRegistro: estado,
      );
  static String tituloSegunColeccion(String coleccion) {
    switch (coleccion) {
      case Environment.coleccionPlantaProcesamiento:
        return 'Planta de Procesamiento';
      case Environment.coleccionDeposito:
        return 'Depósito';
      case Environment.coleccionPartidaInmobiliaria:
        return 'Partida Inmobiliaria';
      default:
        return 'Usuario';
    }
  }
  static IconData iconoSegunColeccion(String coleccion) {
    switch (coleccion) {
      case Environment.coleccionPlantaProcesamiento:
        return Icons.precision_manufacturing_outlined;
      case Environment.coleccionDeposito:
        return Icons.inventory_2_outlined;
      case Environment.coleccionPartidaInmobiliaria:
        return Icons.location_city_outlined;
      default:
        return Icons.person;
    }
  }
  static Column buildCuerpoTarjeta(
      {required Map<String, dynamic> data, required BuildContext context}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildBarraTituloTarjeta(context, data),
        _buildSeparador(),
        _buildApartadoFechaTarjeta(data: data),
        _buildSeparador(alto: 5),
        _filaDetalle(
            titulo: 'Responsable:',
            valor: obtenerCampoAuditoria(keyData: 'responsable', data: data)),
      ],
    );
  }
  static SizedBox _buildSeparador({double? alto}) {
    return SizedBox(
      height: alto ?? 10,
    );
  }
  static String obtenerCampoAuditoria(
      {required String keyData, required Map<String, dynamic> data}) {
    Map<String, dynamic> dataAuditoria = {...data[EnvironmentApiRest.data]};
    if (dataAuditoria.containsKey('${keyData}_dynamicValue')) {
      if ((dataAuditoria['${keyData}_dynamicValue'] is List)) {
        if (dataAuditoria['${keyData}_dynamicValue'].isEmpty) {
          return '';
        }
        return dataAuditoria['${keyData}_dynamicValue'][0];
      }
      return dataAuditoria['${keyData}_dynamicValue'];
    } else if (keyData == 'estadoAuditoria') {
      String estado = dataAuditoria['estadoAuditoria'];
      return EstadoRegistro.fromString(estado).descripcion;
    }
    return dataAuditoria[keyData] ?? '';
  }
  static Widget _filaDetalle({required String titulo, required String valor}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomTextWidget(
          titulo,
          baseFontSize: 12,
          maxFontSize: 12,
          minFontSize: 12,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: TextWidget.textSmall(
            texto: valor,
            tipoFuente: FontWeight.bold,
            maxlineas: 1,
          ),
        ),
      ],
    );
  }
}
class PopUpHistorialAuditoria extends StatefulWidget {
  final Map<String, dynamic> auditoria;
  final double? width;
  final Widget cuerpoTarjeta;
  const PopUpHistorialAuditoria(
      {super.key,
      required this.auditoria,
      this.width,
      required this.cuerpoTarjeta});
  @override
  State<PopUpHistorialAuditoria> createState() =>
      _PopUpHistorialAuditoriaState();
}
class _PopUpHistorialAuditoriaState extends State<PopUpHistorialAuditoria> {
  TextEditingController respuestaTarjeta = TextEditingController();
  bool permitirEdicionRespuesta({required MisAuditoriasState state}) {
    Map<String, dynamic> dataAuditoriaTarjeta = state.lstMisAuditorias
        .firstWhere(
            (element) =>
                element[EnvironmentApiRest.idServer] ==
                widget.auditoria[EnvironmentApiRest.idServer],
            orElse: () => <String, dynamic>{});
    if (!dataAuditoriaTarjeta.containsKey(EnvironmentApiRest.data)) {
      return false;
    }
    final data = dataAuditoriaTarjeta[EnvironmentApiRest.data];
    if (data['respuestaUsuario'] == null || data['respuestaUsuario'].isEmpty) {
      return false;
    }
    return true;
  }
  @override
  Widget build(BuildContext context) {
    return BlocConsumer<MisAuditoriasBloc, MisAuditoriasState>(
      listenWhen: (previous, current) => !current.isWorking,
      listener: (context, state) {
        if (state.error.isEmpty) {
          context.pop();
        }
      },
      builder: (context, state) {
        bool isDisabled = permitirEdicionRespuesta(state: state);
        return Card(
          elevation: 3,
          borderOnForeground: true,
          child: Container(
            padding: const EdgeInsets.all(10),
            width: 500,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  widget.cuerpoTarjeta,
                  const SizedBox(height: 8),
                  _columnaDetalle(
                      titulo: 'Motivo:',
                      valor: obtenerCampoAuditoria(
                          keyData: 'motivo', data: widget.auditoria)),
                  const SizedBox(height: 8),
                  _columnaDetalle(
                      titulo: 'Observaciones:',
                      valor: obtenerCampoAuditoria(
                          keyData: 'observaciones', data: widget.auditoria)),
                  if (mostrarCampoRespuesta()) ...[
                    const SizedBox(height: 8),
                    _columnaEdicion(
                        titulo: 'Respuesta:',
                        isDisabled: isDisabled,
                        data: widget.auditoria),
                  ],
                  const SizedBox(height: 15),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      ButtonWidget.text(
                          titulo: 'Cerrar',
                          onChanged: () {
                            Navigator.of(context).pop();
                          }),
                      if (mostrarCampoRespuesta() && !isDisabled) ...[
                        const SizedBox(width: 10),
                        CustomButton(
                          textoBoton: 'Guardar',
                          onPressed: () {
                            if (respuestaTarjeta.text.trim().isEmpty) {
                              context.read<NotificacionesBloc>().add(
                                    OnNuevaNotificacionEvent(
                                      nuevaNotificacion: Notificacion(
                                        tipoNotificacion:
                                            TipoNotificacion.error,
                                        titulo: 'Error',
                                        descripcion:
                                            'Debe ingresar una respuesta',
                                      ),
                                    ),
                                  );
                            } else {
                              FlutterUtilsProvider.actualizarValorInData(
                                  FlutterUtilsProvider.descomponerKey(
                                      'respuestaUsuario'),
                                  widget.auditoria[EnvironmentApiRest.data],
                                  respuestaTarjeta.text);
                              context.read<MisAuditoriasBloc>().add(
                                  OnValidaMiAuditoria(data: widget.auditoria));
                            }
                          },
                          anchoBoton: 100,
                        ),
                      ]
                    ],
                  )
                ],
              ),
            ),
          ),
        );
      },
    );
  }
  bool mostrarCampoRespuesta() {
    final String estadoAuditoria = obtenerEstadoAuditoria(
        keyData: Environment.keyEstadoAuditoria, data: widget.auditoria);
    if (estadoAuditoria == EstadoRegistro.preAprobado.valor ||
        estadoAuditoria == EstadoRegistro.suspendido.valor) {
      return true;
    } else {
      return false;
    }
  }
  Widget _columnaDetalle({required String titulo, required String valor}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomTextWidget(
          titulo,
          baseFontSize: 12,
          maxFontSize: 12,
          minFontSize: 12,
        ),
        const SizedBox(width: 3),
        TextWidget.textSmall(
          texto: valor,
          tipoFuente: FontWeight.bold,
          maxlineas: 5,
        ),
      ],
    );
  }
  Widget _columnaEdicion(
      {required String titulo,
      required bool isDisabled,
      required Map<String, dynamic> data}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomTextWidget(
          titulo,
          baseFontSize: 12,
          maxFontSize: 12,
          minFontSize: 12,
        ),
        const SizedBox(width: 3),
        TextfieldWidget.multilinea(
          disabled: isDisabled,
          controller: TextEditingController(
            text:
                obtenerCampoAuditoria(keyData: 'respuestaUsuario', data: data),
          ),
          onChanged: (respuesta) {
            respuestaTarjeta.text = respuesta;
          },
          maxLines: 4,
        )
      ],
    );
  }
  static String obtenerCampoAuditoria(
      {required String keyData, required Map<String, dynamic> data}) {
    Map<String, dynamic> dataAuditoria = {...data['data']};
    if (dataAuditoria.containsKey('${keyData}_dynamicValue')) {
      return dataAuditoria['${keyData}_dynamicValue'];
    }
    return dataAuditoria[keyData] ?? '';
  }
  static String obtenerEstadoAuditoria(
      {required String keyData, required Map<String, dynamic> data}) {
    Map<String, dynamic> dataAuditoria = {...data['data']};
    return dataAuditoria[keyData] ?? '';
  }
  @override
  void dispose() {
    respuestaTarjeta.dispose();
    super.dispose();
  }
}
