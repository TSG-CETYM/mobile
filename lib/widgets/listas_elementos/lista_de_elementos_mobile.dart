import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/dynamic_crud/dynamic_crud_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:intl/intl.dart';
import 'package:view_ui_flutter/widgets/widgets.dart';
import 'package:yerba_mate_app/global/theme.dart';
import 'package:yerba_mate_app/widgets/listas_elementos/fab_button_extended.dart';
import 'package:yerba_mate_app/widgets/listas_elementos/new_filtro_fecha_widget.dart';

class ListaDeElementos extends StatefulWidget {
  const ListaDeElementos({
    super.key,
    this.titulo,
    required this.lstElementos,
    this.botonSiguiente,
    this.botonAtras,
  });
  final Widget? titulo;
  final List<Widget> lstElementos;
  final Widget? botonSiguiente;
  final Widget? botonAtras;
  @override
  State<ListaDeElementos> createState() => _ListaDeElementosState();
}

class _ListaDeElementosState extends State<ListaDeElementos> {
  final ScrollController _scrollController = ScrollController();
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
      builder: (context, stateInfoUiApp) {
        return Scaffold(
          floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
          floatingActionButton: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (widget.botonAtras != null) widget.botonAtras!,
              widget.botonSiguiente ??
                  Align(
                    alignment: Alignment.bottomRight,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 5),
                      child: botonFlotanteNuevoItem(
                        onPressed: () => context.read<DynamicCrudBloc>().add(
                          OnNuevaDataDynamicCrud(),
                        ),
                      ),
                    ),
                  ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10.0),
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    controller: _scrollController,
                    children: [...widget.lstElementos, SizedBox(height: 70)],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  ScrollDrivenFab botonFlotanteNuevoItem({required Function()? onPressed}) {
    return ScrollDrivenFab(
      onPressed: () =>
          context.read<DynamicCrudBloc>().add(OnNuevaDataDynamicCrud()),
      icon: Icons.add,
      label: "Nuevo",
      scrollController: _scrollController,
    );
  }
}

class CardListaElementos extends StatelessWidget {
  const CardListaElementos({
    super.key,
    required this.contenido,
    this.crossAxisAlignment = CrossAxisAlignment.start,
    this.isPieTarjeta,
    this.titulo,
    this.color,
    this.btnSubtitulo,
    this.onTapBotonPieTarjeta,
    this.isVisualizarRegistro,
    this.onBtnReportes,
    this.textoBotonReporte,
    this.fDesde = '',
    this.fHasta = '',
    this.isWorking = false,
    this.ocultarFiltroFecha = false,
    this.onFiltrarPorFecha,
    this.deshabilitarScrollInterno = false,
  });
  final String? titulo;
  final List<Widget> contenido;
  final bool? isPieTarjeta;
  final Function()? onTapBotonPieTarjeta;
  final Color? color;
  final Widget? btnSubtitulo;
  final bool? isVisualizarRegistro;
  final Function()? onBtnReportes;
  final String? textoBotonReporte;
  final String fDesde;
  final String fHasta;
  final bool isWorking;
  final bool ocultarFiltroFecha;
  final Function(String, String)? onFiltrarPorFecha;
  final bool deshabilitarScrollInterno;
  final CrossAxisAlignment crossAxisAlignment;
  @override
  Widget build(BuildContext context) {
    final columnContent = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: crossAxisAlignment,
      children: [
        if (titulo != null) tituloAndBotonSubtitulo(),
        if (!ocultarFiltroFecha) _filtroRangeWidget(isWorking),
        SizedBox(height: 20),
        ...contenido,
        if (isPieTarjeta ?? false) ...[
          const Divider(),
          Align(
            alignment: Alignment.bottomRight,
            child: Row(
              children: [
                if (onBtnReportes != null && textoBotonReporte != null) ...[
                  Flexible(child: botonReporte()),
                  const SizedBox(width: 8),
                ],
                Flexible(child: botonPieTarjeta()),
              ],
            ),
          ),
        ],
      ],
    );
    return AbsorbPointer(
      absorbing: isWorking,
      child: Card(
        margin: EdgeInsets.only(bottom: 20),
        elevation: 0,
        color: color,
        child: Container(
          padding: const EdgeInsets.only(
            top: 12,
            left: 12,
            right: 12,
            bottom: 6,
          ),
          width: double.infinity,
          child: deshabilitarScrollInterno
              ? columnContent
              : SingleChildScrollView(child: columnContent),
        ),
      ),
    );
  }

  Builder _filtroRangeWidget(bool isWorking) {
    return Builder(
      builder: (context) {
        final DateFormat dateFormat = DateFormat('dd/MM/yyyy');
        DateTime? initialStart;
        DateTime? initialEnd;
        if (fDesde.isNotEmpty) {
          try {
            initialStart = dateFormat.parse(fDesde);
          } catch (e) {
            // Ignore parsing error
          }
        }
        if (fHasta.isNotEmpty) {
          try {
            initialEnd = dateFormat.parse(fHasta);
          } catch (e) {
            // Ignore parsing error
          }
        }
        return AbsorbPointer(
          absorbing: isWorking,
          child: Opacity(
            opacity: isWorking ? 0.5 : 1.0,
            child: NewDateRangeFilter(
              isWorking: isWorking,
              config: DateRangeFilterConfig(
                labelDesde: 'Desde',
                labelHasta: 'Hasta',
                initialStartDate: initialStart,
                initialEndDate: initialEnd,
                firstDate: DateTime(2000),
                lastDate: DateTime(2100),
                restrictWeekends: false,
                showQuickRanges: true,
                primaryColor: Theme.of(context).colorScheme.primary,
              ),
              onDateRangeChanged: (DateRangeModel? range) {
                if (range != null && onFiltrarPorFecha != null) {
                  final fechaDesde = dateFormat.format(range.startDate);
                  final fechaHasta = dateFormat.format(range.endDate);
                  onFiltrarPorFecha!(fechaDesde, fechaHasta);
                }
              },
              onClear: () {
                if (onFiltrarPorFecha != null) {
                  onFiltrarPorFecha!('', '');
                }
              },
            ),
          ),
        );
      },
    );
  }

  TextButton botonPieTarjeta() {
    return TextButton.icon(
      onPressed: onTapBotonPieTarjeta ?? () {},
      icon: Icon(
        isVisualizarRegistro ?? false
            ? Icons.remove_red_eye_outlined
            : Icons.edit,
        size: 20,
        color: ThemeCDM.colorVerdeOscuroCeTYM,
      ),
      label: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          isVisualizarRegistro ?? false ? "Ver" : "Modificar",
          style: TextStyle(fontSize: 18, color: ThemeCDM.colorVerdeOscuroCeTYM),
        ),
      ),
    );
  }

  TextButton botonReporte() {
    return TextButton.icon(
      onPressed: onBtnReportes!,
      icon: Icon(
        Icons.picture_as_pdf,
        size: 20,
        color: ThemeCDM.colorVerdeOscuroCeTYM,
      ),
      label: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          textoBotonReporte!,
          style: TextStyle(fontSize: 18, color: ThemeCDM.colorVerdeOscuroCeTYM),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  Row tituloAndBotonSubtitulo() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: TextWidget.titleMedium(
            texto: titulo!,
            tipoFuente: FontWeight.bold,
            maxlineas: 3,
          ),
        ),
        if (btnSubtitulo != null) btnSubtitulo!,
      ],
    );
  }
}
