import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:view_ui_flutter/widgets/widgets.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/cosecha_hv/cosecha_hv_bloc.dart';
import 'package:yerba_mate_app/global/theme.dart';
import 'package:yerba_mate_app/utils/utils_ui.dart';
import 'package:yerba_mate_app/widgets/custom_text_widget.dart';
class PodcastCard extends StatefulWidget {
  final String? imagePath;
  final IconData? iconData;
  final String title;
  final String subtitle;
  final bool? isPerfilHabilitado;
  final Function() onTap;
  const PodcastCard({
    super.key,
    this.imagePath,
    this.iconData,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.isPerfilHabilitado,
  }) : assert(imagePath != null || iconData != null,
            'Debe proveer una imagen o un icono');
  @override
  State<PodcastCard> createState() => _PodcastCardState();
}
class _PodcastCardState extends State<PodcastCard> {
  bool _isHoverItem = false;
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
      builder: (context, stateInfoUiApp) {
        final isWebMediumToExpanded =
            stateInfoUiApp.screenType == ScreenType.medium ||
                stateInfoUiApp.screenType == ScreenType.expanded;
        return AbsorbPointer(
          absorbing: !(widget.isPerfilHabilitado ?? false),
          child: MouseRegion(
            onEnter: (_) => setState(() => _isHoverItem = true),
            onExit: (_) => setState(() => _isHoverItem = false),
            child: InkWellWidget(
              onTap: widget.onTap,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                padding: const EdgeInsets.all(10),
                decoration: _buildDecoration(isWebMediumToExpanded),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildLeadingRow(),
                    const SizedBox(height: 8),
                    _buildTitle(),
                    _buildSubtitle(),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
  BoxDecoration _buildDecoration(bool isWebMediumToExpanded) => BoxDecoration(
        color: widget.isPerfilHabilitado ?? false
            ? isWebMediumToExpanded
                ? Colors.white
                : ThemeCDM.colorFondoMarron
            : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          if (widget.isPerfilHabilitado ?? false)
            const BoxShadow(
              color: Colors.black26,
              blurRadius: 4,
              offset: Offset(0, 2),
            )
        ],
        border: widget.isPerfilHabilitado ?? false
            ? null
            : Border.all(color: Colors.grey.shade200, width: 1),
      );
  Row _buildLeadingRow() => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildLeadingWidget(),
          _buildArrowIcon(),
        ],
      );
  AnimatedContainer _buildArrowIcon() => AnimatedContainer(
        duration: Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        padding: EdgeInsets.all(12),
        decoration: _decoracionAnimatedContainer(),
        child: Icon(
          UtilsUi.isIOS() ? Icons.arrow_forward_ios : Icons.arrow_forward,
          size: 23,
          color: _iconColor(),
        ),
      );
  BoxDecoration _decoracionAnimatedContainer() => BoxDecoration(
        color: ((widget.isPerfilHabilitado ?? false) && _isHoverItem)
            ? ThemeCDM.colorVerdeClaroCeTYM
            : Colors.transparent,
        shape: BoxShape.circle,
      );
  Widget _buildLeadingWidget() {
    if (widget.imagePath != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: Image.asset(
          widget.imagePath!,
          width: 70,
          height: 70,
          fit: BoxFit.cover,
        ),
      );
    } else if (widget.iconData != null) {
      return Icon(
        widget.iconData,
        size: 40,
        color: ThemeCDM.colorVerdeClaroCeTYM.withValues(alpha: 0.7),
      );
    }
    return const SizedBox.shrink();
  }
  TextWidget _buildTitle() => TextWidget.titleMedium(
        texto: widget.title,
        tipoFuente: FontWeight.bold,
        colorTextoDark: _textTitleColor(),
        colorTextoLight: _textTitleColor(),
        maxlineas: 3,
      );
  TextWidget _buildSubtitle() => TextWidget.textMedium(
        texto: widget.subtitle,
        colorTextoDark: _textSubTitleColor(),
        colorTextoLight: _textSubTitleColor(),
        maxlineas: 3,
        textAling: TextAlign.left,
      );
  Color _textTitleColor() =>
      widget.isPerfilHabilitado ?? false ? Colors.black : Colors.grey.shade300;
  Color _textSubTitleColor() => widget.isPerfilHabilitado ?? false
      ? Colors.black38
      : Colors.grey.shade300;
  Color _iconColor() => widget.isPerfilHabilitado ?? false
      ? _isHoverItem
          ? Colors.white
          : Colors.black87
      : Colors.grey.shade300;
}
class CardCosechaProductorPrimario extends StatelessWidget {
  final IconData? iconData;
  final String title;
  final String subtitle;
  const CardCosechaProductorPrimario(
      {super.key, this.iconData, required this.title, required this.subtitle});
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CosechaHvBloc, CosechaHvState>(
      builder: (context, stateCosechaHv) {
        return InkWellWidget(
          onTap: () => context.read<CosechaHvBloc>().add(OnNuevaCosechaHvPP()),
          child: IntrinsicHeight(
            child: _cardContenedorPrincipal(
                child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildArrowIcon(stateCosechaHv.isWorking),
                  _buildLeadingWidget(),
                  _buildTitleAndSubtitle()
                ],
              ),
            )),
          ),
        );
      },
    );
  }
  Column _buildTitleAndSubtitle() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTitle(),
          _buildSubtitle(),
        ],
      );
  CustomTextWidget _buildTitle() => CustomTextWidget(
        title,
        baseFontSize: 34,
        maxFontSize: 34,
        minFontSize: 34,
        bold: true,
        color: Colors.black,
        maxLines: 2,
        ignorarEscalado: true,
      );
  TextWidget _buildSubtitle() => TextWidget.textMedium(
        texto: subtitle,
        colorTextoDark: Colors.black38,
        colorTextoLight: Colors.black38,
        maxlineas: 3,
        textAling: TextAlign.left,
      );
  ClipRRect _buildLeadingWidget() => ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: Image.asset(
          'assets/productorp.png',
          width: 70,
          height: 70,
          fit: BoxFit.cover,
        ),
      );
  Align _buildArrowIcon(bool isWorkingCosechaBloc) => Align(
        alignment: Alignment.topRight,
        child: isWorkingCosechaBloc
            ? SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  color: ThemeCDM.colorVerdeClaroCeTYM,
                  strokeWidth: 1,
                ),
              )
            : Icon(
                Icons.add,
                size: 25,
                color: Colors.black,
              ),
      );
  Card _cardContenedorPrincipal({required Widget child}) {
    return Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        color: ThemeCDM.colorFondoMarron,
        elevation: 1,
        child: child);
  }
}
