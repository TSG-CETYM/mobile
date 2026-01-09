part of 'home_view.dart';
class FechaActual extends StatefulWidget {
  const FechaActual({super.key});
  @override
  State<FechaActual> createState() => _FechaActualState();
}
class _FechaActualState extends State<FechaActual> {
  bool _isInitialized = false;
  @override
  void initState() {
    super.initState();
    initializeDateFormatting('es', null).then((_) {
      setState(() {
        _isInitialized = true;
      });
    });
  }
  String formatDate(DateTime date) {
    return DateFormat('EEEE, d \'de\' MMMM \'de\' y', 'es_ES').format(date);
  }
  @override
  Widget build(BuildContext context) {
    return (!_isInitialized)
        ? SizedBox.shrink()
        : TextWidget.titleSmall(texto: formatDate(DateTime.now()));
  }
}
class CabeceraCetymMobile extends StatelessWidget {
  const CabeceraCetymMobile({
    super.key,
    required this.inicialUsuario,
    required this.estadoUsuario,
  });
  final String inicialUsuario;
  final String estadoUsuario;
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(flex: 2, child: _buildImageCeTYM()),
        Flexible(flex: 1, child: _buildAvatarUser(context)),
      ],
    );
  }
  Widget _buildImageCeTYM() {
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: 50, maxWidth: 120),
      child: FittedBox(
        fit: BoxFit.contain,
        child: Image.asset('assets/cetym_logo.png'),
      ),
    );
  }
  InkWellWidget _buildAvatarUser(BuildContext context) {
    return InkWellWidget(
      onTap: () => context.customGo(Gorouter.contenidoInicialPerfilUsuario),
      child: CircleAvatar(
        radius: 30,
        backgroundColor: determinarColorEstado(
          estado: estadoUsuario,
        ).withValues(alpha: .8),
        child: TextWidget.titleLarge(
          texto: inicialUsuario,
          tipoFuente: FontWeight.bold,
          colorTextoDark: Colors.white,
          colorTextoLight: Colors.white,
        ),
      ),
    );
  }
  Color determinarColorEstado({required String estado}) =>
      UtilsUi.determinaColorSegunEstado(estadoRegistro: estado);
}
class CustomCardHomeView extends StatelessWidget {
  const CustomCardHomeView({
    super.key,
    required this.imagePath,
    required this.title,
    required this.description,
    required this.onPressedOutlinedButton,
    this.altoContenedor,
    this.isVisible,
  });
  final String imagePath;
  final String title;
  final String description;
  final bool? isVisible;
  final double? altoContenedor;
  final Function() onPressedOutlinedButton;
  @override
  Widget build(BuildContext context) {
    return Visibility(
      visible: isVisible ?? true,
      child: InkWellWidget(
        onTap: onPressedOutlinedButton,
        bordeRadius: 15,
        child: IntrinsicHeight(
          child: _cardContenedor(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _contenedorImagenCard(imagePath: imagePath),
                _contenedorTituloDescripcion(),
              ],
            ),
          ),
        ),
      ),
    );
  }
  Padding _contenedorTituloDescripcion() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(7.0, 7.0, 7.0, 10.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [_tituloCard(), _descripcionCard()],
      ),
    );
  }
  CustomTextWidget _tituloCard() => CustomTextWidget(
    title,
    baseFontSize: 34,
    maxFontSize: 34,
    minFontSize: 34,
    bold: true,
    color: Colors.black,
    maxLines: 2,
    ignorarEscalado: true,
  );
  TextWidget _descripcionCard() {
    return TextWidget.textMedium(
      texto: description,
      colorTextoDark: Colors.black38,
      colorTextoLight: Colors.black38,
      maxlineas: 2,
    );
  }
  Container _contenedorImagenCard({required String imagePath}) {
    return Container(
      constraints: BoxConstraints(minHeight: 70, maxHeight: 100),
      padding: EdgeInsets.all(5.0),
      width: double.infinity,
      decoration: BoxDecoration(
        color: ThemeCDM.colorVerdeClaroCeTYM.withValues(alpha: 0.2),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(15),
          topRight: Radius.circular(15),
        ),
      ),
      child: Image.asset(imagePath, fit: BoxFit.cover),
    );
  }
  Card _cardContenedor({required Widget child}) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      color: ThemeCDM.colorFondoMarron,
      elevation: 1,
      child: child,
    );
  }
}
class SearchBar extends StatefulWidget {
  final ValueChanged<String>? onChanged;
  final TextEditingController? controller;
  const SearchBar({super.key, this.onChanged, this.controller});
  @override
  State<SearchBar> createState() => _SearchBarState();
}
class _SearchBarState extends State<SearchBar> {
  @override
  Widget build(BuildContext context) {
    return InkWellWidget(
      onTap: () => context.customPush(Gorouter.searchBarMobile),
      child: Container(
        constraints: BoxConstraints(minHeight: 50),
        padding: EdgeInsets.symmetric(horizontal: 20.0),
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          spacing: 7,
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextWidget.textMedium(
              texto: 'Buscar apartado',
              tipoFuente: FontWeight.bold,
              colorTextoDark: ThemeCDM.colorAzulCeTYM,
              colorTextoLight: ThemeCDM.colorAzulCeTYM,
            ),
            Icon(Icons.search, color: ThemeCDM.colorAzulCeTYM, size: 30),
          ],
        ),
      ),
    );
  }
}
class AccesoRapidoItem {
  final IconData icon;
  final String titulo;
  final Color backgroundColor;
  final Color iconColor;
  final Color textColor;
  final bool habilitado;
  final Function() onTap;
  const AccesoRapidoItem({
    required this.icon,
    required this.titulo,
    required this.backgroundColor,
    required this.iconColor,
    required this.habilitado,
    required this.onTap,
    required this.textColor,
  });
}
class AccesosRapidosRow extends StatelessWidget {
  const AccesosRapidosRow({super.key});
  @override
  Widget build(BuildContext context) {
    final usuarioAuth = context.read<AuthBloc>().state.usuarioAuth;
    AccesoRapidoItem buildAccesoItem({
      required IconData icon,
      required String titulo,
      required String ruta,
    }) {
      final bool isHabilitado = UtilsUi.rutaHabilitada(
        ruta: ruta,
        usuarioAuth: usuarioAuth,
      );
      return AccesoRapidoItem(
        icon: icon,
        titulo: titulo,
        backgroundColor: isHabilitado
            ? ThemeCDM.colorFondoMarron
            : Colors.grey[100]!,
        iconColor: isHabilitado
            ? ThemeCDM.colorVerdeOscuroCeTYM
            : Colors.black26,
        textColor: isHabilitado ? Colors.black87 : Colors.black12,
        habilitado: isHabilitado,
        onTap: () => context.customPush(ruta),
      );
    }
    final List<AccesoRapidoItem> items = [
      buildAccesoItem(
        icon: Icons.agriculture,
        titulo: 'Productor\nPrimario',
        ruta: Gorouter.datosProductorPrimario,
      ),
      buildAccesoItem(
        icon: Icons.assignment_ind_outlined,
        titulo: 'Datos\nOperador',
        ruta: Gorouter.datosOperador,
      ),
    ];
    return IntrinsicHeight(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: List.generate(items.length, (index) {
          final item = items[index];
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                right: index < items.length - 1 ? 10.0 : 0.0,
              ),
              child: _AccesoRapidoCard(
                item: item,
                onTapCard: () => item.onTap(),
              ),
            ),
          );
        }),
      ),
    );
  }
  Color estableceColorSiEsHabilitado(
    bool habilitado, {
    required Color colorHabilitado,
    required Color colorDeshabilitado,
  }) {
    return habilitado ? colorHabilitado : colorDeshabilitado;
  }
}
class _AccesoRapidoCard extends StatelessWidget {
  final AccesoRapidoItem item;
  final Function() onTapCard;
  const _AccesoRapidoCard({required this.item, required this.onTapCard});
  @override
  Widget build(BuildContext context) {
    return AbsorbPointer(
      absorbing: !item.habilitado,
      child: InkWellWidget(
        bordeRadius: 20,
        onTap: () => onTapCard(),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 7.0, vertical: 12.0),
          decoration: decoracionContenedorCardAccesoRapido(),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              _builIconCardAccesoRapido(),
              _buildTituloCardAccesoRapido(),
            ],
          ),
        ),
      ),
    );
  }
  BoxDecoration decoracionContenedorCardAccesoRapido() {
    return BoxDecoration(
      color: item.backgroundColor,
      borderRadius: BorderRadius.circular(20),
      boxShadow: [
        if (item.habilitado)
          BoxShadow(color: Colors.black12, blurRadius: 5, offset: Offset(1, 1)),
      ],
    );
  }
  CustomTextWidget _buildTituloCardAccesoRapido() {
    return CustomTextWidget(
      item.titulo,
      bold: true,
      maxLines: 5,
      minFontSize: 18,
      maxFontSize: 18,
      baseFontSize: 18,
      ignorarEscalado: true,
    );
  }
  Icon _builIconCardAccesoRapido() {
    return Icon(item.icon, color: item.iconColor);
  }
}
class AccesosRapidosSection extends StatelessWidget {
  const AccesosRapidosSection({super.key});
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 7,
      children: [
        CustomTextWidget(
          'Accesos rápidos',
          baseFontSize: 32,
          minFontSize: 32,
          maxFontSize: 32,
          ignorarEscalado: true,
          bold: true,
          color: Colors.black.withValues(alpha: 0.8),
        ),
        AccesosRapidosRow(),
      ],
    );
  }
}
class UserProfileCard extends StatefulWidget {
  const UserProfileCard({
    super.key,
    required this.nombreApellidoUsuarioLogueado,
    required this.usuarioAuth,
  });
  final String nombreApellidoUsuarioLogueado;
  final Map<String, dynamic> usuarioAuth;
  @override
  State<UserProfileCard> createState() => _UserProfileCardState();
}
class _UserProfileCardState extends State<UserProfileCard> {
  bool isDown = false;
  final menuController = MenuController();
  final parentKey = GlobalKey();
  final menuKey = GlobalKey();
  double? anchoMenu;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final RenderBox? renderBox =
          parentKey.currentContext?.findRenderObject() as RenderBox?;
      final RenderBox? renderBoxMenu =
          menuKey.currentContext?.findRenderObject() as RenderBox?;
      if (renderBox != null && renderBoxMenu != null) {
        setState(() {
          anchoMenu = renderBoxMenu.size.width;
          if (anchoMenu! < renderBox.size.width) {
            anchoMenu = renderBox.size.width;
          }
        });
      }
    });
  }
  Widget _buildMenuItem(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).primaryColor),
      title: Text(title),
      onTap: onTap,
    );
  }
  @override
  Widget build(BuildContext context) {
    return InkWellWidget(
      onTap: () {
        menuController.open();
      },
      child: MenuAnchor(
        alignmentOffset: Offset(0, 5),
        style: estiloMenuAnchor(),
        key: menuKey,
        controller: menuController,
        menuChildren: [
          SizedBox(width: anchoMenu),
          _buildMenuItem(Icons.account_box_outlined, 'Mi perfil', () {
            context.customGo(Gorouter.contenidoInicialPerfilUsuario);
          }),
          _buildMenuItem(
            Icons.edit_document,
            'Términos y condiciones',
            () => _openUrl(context),
          ),
          _buildMenuItem(Icons.logout, 'Cerrar sesión', () {
            context.read<AuthBloc>().add(const OnLogoutAuth());
          }),
        ],
        child: Container(
          key: parentKey,
          padding: const EdgeInsets.all(12),
          decoration: decoracionContenedorUserProfile(),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            mainAxisSize: MainAxisSize.min,
            children: [
              EstadoAuditoriaBoton(data: widget.usuarioAuth),
              const SizedBox(width: 12),
              _buildNombreApellidoUser(),
            ],
          ),
        ),
      ),
    );
  }
  Future<void> _openUrl(BuildContext context) async {
    final ok = await launchUrl(
      Uri.parse(Environment.urlTerminosCondiciones),
      mode: LaunchMode.externalApplication,
    );
    if (!ok && context.mounted) _showError(context);
  }
  void _showError(BuildContext context) =>
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No pudimos abrir los Términos y Condiciones'),
        ),
      );
  Flexible _buildNombreApellidoUser() {
    return Flexible(
      child: TextWidget.textLarge(
        texto: widget.nombreApellidoUsuarioLogueado,
        tipoFuente: FontWeight.bold,
      ),
    );
  }
  MenuStyle estiloMenuAnchor() {
    return MenuStyle(
      backgroundColor: WidgetStatePropertyAll<Color>(Colors.white),
      shape: WidgetStatePropertyAll<RoundedRectangleBorder>(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(10),
            topRight: Radius.circular(10),
            bottomLeft: Radius.circular(15),
            bottomRight: Radius.circular(15),
          ),
        ),
      ),
    );
  }
  BoxDecoration decoracionContenedorUserProfile() {
    return BoxDecoration(
      color: Theme.of(context).colorScheme.onPrimary,
      borderRadius: BorderRadius.circular(20),
      boxShadow: [
        BoxShadow(color: Colors.black12, blurRadius: 5, offset: Offset(1, 2)),
      ],
    );
  }
}
class _PerfilesUsuario extends StatefulWidget {
  const _PerfilesUsuario();
  @override
  State<_PerfilesUsuario> createState() => _PerfilesUsuarioState();
}
class _PerfilesUsuarioState extends State<_PerfilesUsuario> {
  List<Map<String, dynamic>> perfilesFiltrados = [];
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PerfilOperadorBloc, PerfilOperadorState>(
      builder: (context, statePerfilOperador) {
        perfilesFiltrados = statePerfilOperador.perfiles
            .where(
              (element) =>
                  element['descripcionPerfil'] != 'Ninguno' &&
                  element[EnvironmentApiRest.estado],
            )
            .toList();
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 5),
          child: SizedBox(
            height: 120,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: perfilesFiltrados.length,
              itemBuilder: (context, index) {
                Map<String, dynamic> perfil = perfilesFiltrados[index];
                return TarjetaPerfiles(
                  titulo: perfil['descripcionPerfil'],
                  estado: perfil[EnvironmentApiRest.estado],
                  tooltipDescripcion: estableceDescripcionProductoTooltip(
                    perfil['productoPerfil'],
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
  String estableceDescripcionProductoTooltip(List<TipoProducto> productos) {
    return productos.isNotEmpty
        ? productos
              .map((p) => p.descripcion.toString().split('.').last)
              .join(', \n')
              .toString()
        : "No tiene productos asociados";
  }
}
class TarjetaPerfiles extends StatefulWidget {
  const TarjetaPerfiles({
    super.key,
    required this.titulo,
    required this.estado,
    required this.tooltipDescripcion,
  });
  final String titulo;
  final bool estado;
  final String tooltipDescripcion;
  @override
  State<TarjetaPerfiles> createState() => _TarjetaPerfilesState();
}
class _TarjetaPerfilesState extends State<TarjetaPerfiles> {
  bool _isHover = false;
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      margin: EdgeInsets.only(right: 20),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(width: 0.5, color: Colors.black45),
        borderRadius: BorderRadius.circular(25),
        color: Colors.white,
      ),
      child: _buildTituloCard(),
    );
  }
  Row _buildTituloCard() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Flexible(
          child: TextWidget.textLarge(texto: widget.titulo, maxlineas: 3),
        ),
        MouseRegion(
          onEnter: (_) => setState(() => _isHover = true),
          onExit: (_) => setState(() => _isHover = false),
          child: Tooltip(
            message: widget.tooltipDescripcion,
            child: AnimatedScale(
              duration: const Duration(milliseconds: 200),
              scale: _isHover ? 1.3 : 1,
              curve: Curves.easeInOut,
              child: Icon(
                Icons.eco_outlined,
                color: ThemeCDM.colorVerdeClaroCeTYM,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
class _BuildContenedorParaApartados extends StatelessWidget {
  const _BuildContenedorParaApartados({
    required this.child,
    required this.descripcionContenedor,
  });
  final Widget child;
  final String descripcionContenedor;
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SizedBox(
          width: constraints.maxWidth * 0.9,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                descripcionContenedor,
                style: TextStyle(
                  fontSize: 45,
                  fontWeight: FontWeight.w600,
                  color: Colors.black.withValues(alpha: 0.8),
                ),
              ),
              child,
            ],
          ),
        );
      },
    );
  }
}
class HeaderRow extends StatelessWidget {
  final String nombreApellidoUsuarioLogueado;
  final Map<String, dynamic> usuarioAuth;
  const HeaderRow({
    super.key,
    required this.nombreApellidoUsuarioLogueado,
    required this.usuarioAuth,
  });
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraint) {
        return Container(
          padding: EdgeInsets.symmetric(horizontal: 10),
          width: constraint.maxWidth,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [_logoCeTYM(), _userCardAndNotification()],
          ),
        );
      },
    );
  }
  Flexible _userCardAndNotification() {
    return Flexible(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          NotificacionesCeTYM.web(),
          Flexible(
            child: UserProfileCard(
              nombreApellidoUsuarioLogueado: nombreApellidoUsuarioLogueado,
              usuarioAuth: usuarioAuth,
            ),
          ),
        ],
      ),
    );
  }
  Column _logoCeTYM() {
    return Column(
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(maxHeight: 85, minHeight: 40),
          child: Image.asset('assets/cetym_logo.png'),
        ),
        if (!Env.environmentProduccion) ...[
          const SizedBox(height: 5),
          Padding(
            padding: const EdgeInsets.only(left: 20),
            child: IndicadorEndpoint(),
          ),
        ],
      ],
    );
  }
}
class IndicadorEndpoint extends StatelessWidget {
  const IndicadorEndpoint({super.key});
  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(Icons.warning_amber_outlined, color: Colors.orangeAccent),
        TextWidget.titleMedium(
          texto: Env.typeEnvironment,
          colorTextoDark: Colors.orangeAccent,
          colorTextoLight: Colors.orangeAccent,
          tipoFuente: FontWeight.bold,
        ),
      ],
    );
  }
}
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final usuarioAuth = context.read<AuthBloc>().state.usuarioAuth;
    return LayoutBuilder(
      builder: (context, constraints) {
        double maxWidth = constraints.maxWidth;
        int itemsPerRow = maxWidth > 900 ? 2 : 1;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 5),
          child: Wrap(
            spacing: 20,
            runSpacing: 20,
            children: [
              DashboardCard(
                maxWidth: maxWidth / itemsPerRow - 20,
                onTapNavegacion: () =>
                    context.customPush(Gorouter.datosProductorPrimario),
                habilitado: UtilsUi.rutaHabilitada(
                  ruta: Gorouter.datosProductorPrimario,
                  usuarioAuth: usuarioAuth,
                ),
                title: 'Datos Producción Primaria',
                description: 'Registro de datos de producción primaria',
                icon: Icons.agriculture_outlined,
              ),
              DashboardCard(
                maxWidth: maxWidth / itemsPerRow - 20,
                onTapNavegacion: () =>
                    context.customPush(Gorouter.datosOperador),
                habilitado: UtilsUi.rutaHabilitada(
                  ruta: Gorouter.datosOperador,
                  usuarioAuth: usuarioAuth,
                ),
                title: 'Datos Operador',
                description: 'Gestión de Plantas de producción y Depósitos',
                icon: Icons.badge_outlined,
              ),
              DashboardCard(
                maxWidth: maxWidth / itemsPerRow - 20,
                onTapNavegacion: () =>
                    context.customPush(Gorouter.inventarioInicial),
                habilitado: UtilsUi.rutaHabilitada(
                  ruta: Gorouter.inventarioInicial,
                  usuarioAuth: usuarioAuth,
                ),
                title: 'Inventario',
                description: 'Control de stock de materia prima y productos',
                icon: Icons.inventory_2_outlined,
              ),
              DashboardCard(
                maxWidth: maxWidth / itemsPerRow - 20,
                onTapNavegacion: () =>
                    context.customPush(Gorouter.misLotesYerba),
                habilitado: true,
                title: 'Mis lotes',
                description: 'Gestión de lotes de yerba',
                icon: Icons.grass_outlined,
              ),
            ],
          ),
        );
      },
    );
  }
}
class DashboardCard extends StatefulWidget {
  final String title;
  final String description;
  final IconData icon;
  final bool habilitado;
  final Function() onTapNavegacion;
  final double maxWidth;
  const DashboardCard({
    required this.title,
    required this.description,
    required this.icon,
    super.key,
    required this.habilitado,
    required this.onTapNavegacion,
    required this.maxWidth,
  });
  @override
  State<DashboardCard> createState() => _DashboardCardState();
}
class _DashboardCardState extends State<DashboardCard> {
  bool _isHover = false;
  @override
  Widget build(BuildContext context) {
    Color colorDeshabilitado = Colors.grey[100]!;
    return AbsorbPointer(
      absorbing: !widget.habilitado,
      child: InkWellWidget(
        onTap: widget.onTapNavegacion,
        child: IntrinsicHeight(
          child: MouseRegion(
            onEnter: (_) => setState(() => _isHover = true),
            onExit: (_) => setState(() => _isHover = false),
            child: _BuildContenedorPrincipalDashboardCard(
              maxWidth: widget.maxWidth,
              backgroundColor: estableceColorSiEsHabilitado(
                widget.habilitado,
                colorHabilitado: Colors.white,
                colorDeshabilitado: colorDeshabilitado,
              ),
              elevation: 2,
              habilitado: widget.habilitado,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildIconoDashBoardCard(),
                  const SizedBox(height: 10),
                  _buildTituloDashboardCard(),
                  const SizedBox(height: 5),
                  Flexible(child: _buildDescripcionDashboardCard()),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
  AnimatedScale _buildIconoDashBoardCard() {
    return AnimatedScale(
      duration: const Duration(milliseconds: 300),
      scale: _isHover ? 1.3 : 1,
      curve: Curves.easeInOut,
      child: Icon(
        widget.icon,
        size: 40,
        color: estableceColorSiEsHabilitado(
          widget.habilitado,
          colorHabilitado: ThemeCDM.colorVerdeOscuroCeTYM,
          colorDeshabilitado: Colors.black26,
        ),
      ),
    );
  }
  TextWidget _buildTituloDashboardCard() {
    return TextWidget.titleLarge(
      texto: widget.title,
      colorTextoDark: estableceColorSiEsHabilitado(
        widget.habilitado,
        colorHabilitado: Colors.black,
        colorDeshabilitado: Colors.black26,
      ),
      colorTextoLight: estableceColorSiEsHabilitado(
        widget.habilitado,
        colorHabilitado: Colors.black,
        colorDeshabilitado: Colors.black26,
      ),
    );
  }
  TextWidget _buildDescripcionDashboardCard() {
    return TextWidget.titleSmall(
      texto: widget.description,
      maxlineas: 2,
      colorTextoDark: estableceColorSiEsHabilitado(
        widget.habilitado,
        colorHabilitado: Colors.black45,
        colorDeshabilitado: Colors.black26,
      ),
      colorTextoLight: estableceColorSiEsHabilitado(
        widget.habilitado,
        colorHabilitado: Colors.black45,
        colorDeshabilitado: Colors.black26,
      ),
    );
  }
  Color estableceColorSiEsHabilitado(
    bool habilitado, {
    required Color colorHabilitado,
    required Color colorDeshabilitado,
  }) {
    return habilitado ? colorHabilitado : colorDeshabilitado;
  }
}
class _BuildContenedorPrincipalDashboardCard extends StatelessWidget {
  const _BuildContenedorPrincipalDashboardCard({
    required this.child,
    required this.habilitado,
    required this.elevation,
    required this.backgroundColor,
    required this.maxWidth,
  });
  final Widget child;
  final bool habilitado;
  final double elevation;
  final Color backgroundColor;
  final double maxWidth;
  @override
  Widget build(BuildContext context) {
    return Container(
      width: maxWidth,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 25),
      decoration: _decoracionContenedor(),
      child: child,
    );
  }
  BoxDecoration _decoracionContenedor() {
    return BoxDecoration(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(30),
      border: Border.all(
        color: !habilitado ? Colors.black12 : Colors.transparent,
        width: 1,
      ),
      boxShadow: [
        if (habilitado)
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: elevation,
            spreadRadius: elevation * 0.2,
            offset: Offset(0, elevation / 2),
          ),
      ],
    );
  }
}
