part of 'contenido_inicial_perfil_usuario.dart';
extension on _BuildItemsContenidoInicialState {
  List<Map<String, dynamic>> get listItems => [
        {
          'icon': Icons.badge_outlined,
          'title': 'Información personal',
          'subtitle':
              'Información de tu documento de identidad y actividad fiscal',
          'ruta': Gorouter.datosPerfilUsuarios,
        },
        {
          'icon': Icons.grass_outlined,
          'title': 'Actividad productiva',
          'subtitle': 'Información de tu actividad productiva',
          'ruta': Gorouter.actividadProductivaUsuario,
        },
        {
          'icon': Icons.file_copy_outlined,
          'title': 'Validacion de identidad',
          'subtitle': 'Archivos de la validacion de identidad',
          'ruta': Gorouter.archivosPerfilUsuarios,
        },
        {
          'icon': Icons.email_outlined,
          'title': 'Correo electrónico',
          'subtitle':
              'Información relacionada con tu correo electrónico registrado en la plataforma',
          'ruta': Gorouter.validarEmail,
        },
        {
          'icon': Icons.password_outlined,
          'title': 'Contraseña',
          'subtitle': 'Restablecer contraseña para acceder a la plataforma',
          'ruta': Gorouter.restablecerContrasena,
        },
      ];
  ListTile _buildItemList({
    required IconData iconLeading,
    required String title,
    required String subtitle,
    required IconData iconTrailing,
    required Function() onTap,
    Color? iconColor,
    Color? titleColor,
    Color? subtitleColor,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 15),
      leading: Icon(
        iconLeading,
        size: 33,
        color: iconColor,
      ),
      title: _titleItemList(title, color: titleColor),
      subtitle: _subTitleItemList(subtitle, color: subtitleColor),
      trailing: Icon(
        iconTrailing,
        size: 16,
        color: iconColor,
      ),
      onTap: onTap,
    );
  }
  TextWidget _subTitleItemList(String subtitle, {Color? color}) =>
      TextWidget.textMedium(
        texto: subtitle,
        tipoFuente: FontWeight.w400,
        colorTextoDark: color ?? Colors.black26,
        colorTextoLight: color ?? Colors.black26,
        maxlineas: 4,
      );
  TextWidget _titleItemList(String title, {Color? color}) =>
      TextWidget.textLarge(
        texto: title,
        tipoFuente: FontWeight.bold,
        colorTextoDark: color ?? Colors.black,
        colorTextoLight: color ?? Colors.black,
      );
  void _mostrarDialogoEliminarCuenta(BuildContext context,
      {required ScreenType screenType}) {
    if (screenType == ScreenType.compact) {
      showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          builder: (context) => const ModalBottomSheetEliminarCuenta());
    } else {
      showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => PopUpEliminarCuenta());
    }
  }
}
class PopUpEliminarCuenta extends StatefulWidget {
  const PopUpEliminarCuenta({super.key});
  @override
  State<PopUpEliminarCuenta> createState() => _PopUpEliminarCuentaState();
}
class _PopUpEliminarCuentaState extends State<PopUpEliminarCuenta> {
  final TextEditingController controller = TextEditingController();
  String textoConfirmacion = '';
  double tamanioDialog = 350;
  @override
  Widget build(BuildContext context) {
    return BlocListener<PerfilOperadorBloc, PerfilOperadorState>(
      listenWhen: (previous, current) => !current.isWorking,
      listener: (context, state) {
        if (state.error.isEmpty) {
          if (state.accion == PerfilOperadorBloc.blocOnEliminarCuentaUsuario) {
            Navigator.pop(context);
          }
        }
      },
      child: AlertDialog(
        scrollable: true,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        titlePadding:
            const EdgeInsets.only(left: 20, right: 20, top: 20, bottom: 10),
        contentPadding: const EdgeInsets.symmetric(horizontal: 24),
        actionsPadding:
            const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        title: SizedBox(
          width: tamanioDialog,
          child: _CabeceraEliminarCuenta(),
        ),
        content: SizedBox(
          width: tamanioDialog,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _CuerpoEliminarCuenta(),
              _CajaTextoEliminarCuenta(
                controller: controller,
                onChanged: (value) {
                  setState(() => textoConfirmacion = value);
                },
              )
            ],
          ),
        ),
        actions: [
          SizedBox(
            width: tamanioDialog,
            child: _BotonesEliminarCuenta(textoConfirmacion: textoConfirmacion),
          ),
        ],
      ),
    );
  }
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}
class ModalBottomSheetEliminarCuenta extends StatefulWidget {
  const ModalBottomSheetEliminarCuenta({super.key});
  @override
  State<ModalBottomSheetEliminarCuenta> createState() =>
      _ModalBottomSheetEliminarCuentaState();
}
class _ModalBottomSheetEliminarCuentaState
    extends State<ModalBottomSheetEliminarCuenta> {
  final TextEditingController controller = TextEditingController();
  String textoConfirmacion = '';
  @override
  Widget build(BuildContext context) {
    return BlocListener<PerfilOperadorBloc, PerfilOperadorState>(
      listenWhen: (previous, current) => !current.isWorking,
      listener: (context, state) {
        if (state.error.isEmpty) {
          if (state.accion == PerfilOperadorBloc.blocOnEliminarCuentaUsuario) {
            Navigator.pop(context);
          }
        }
      },
      child: Padding(
        padding: MediaQuery.of(context).viewInsets,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.black26,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 20),
                _CabeceraEliminarCuenta(),
                const SizedBox(height: 20),
                _CuerpoEliminarCuenta(),
                const SizedBox(height: 10),
                _CajaTextoEliminarCuenta(
                  controller: controller,
                  onChanged: (value) {
                    setState(() => textoConfirmacion = value);
                  },
                ),
                const SizedBox(height: 20),
                _BotonesEliminarCuenta(textoConfirmacion: textoConfirmacion),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}
class _CajaTextoEliminarCuenta extends StatelessWidget {
  final TextEditingController controller;
  final Function(String) onChanged;
  const _CajaTextoEliminarCuenta(
      {required this.controller, required this.onChanged});
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        decoration: InputDecoration(
          contentPadding: EdgeInsets.all(10),
          hintStyle: TextStyle(
            fontFamily: GoogleFonts.notoSans().fontFamily,
          ),
          hintText: Environment.fraseValidacionEliminarCuenta,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          isDense: true,
        ),
      ),
    );
  }
}
class _BotonesEliminarCuenta extends StatelessWidget {
  const _BotonesEliminarCuenta({
    required this.textoConfirmacion,
  });
  final String textoConfirmacion;
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _BotonActionCancelar(
          titulo: 'Cancelar',
        ),
        SizedBox(width: 10),
        _BotonActionEliminar(
          titulo: 'Eliminar',
          isEnabled: textoConfirmacion.trim() ==
              Environment.fraseValidacionEliminarCuenta,
        ),
      ],
    );
  }
}
class _CuerpoEliminarCuenta extends StatelessWidget {
  const _CuerpoEliminarCuenta();
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(
            radius: 30,
            backgroundColor: Colors.red.shade100,
            child: const Icon(
              Icons.delete_outline_outlined,
              size: 40,
              color: Colors.red,
            )),
        const SizedBox(height: 10),
        TextWidget.textMedium(
          maxlineas: 5,
          texto: '¿Estás seguro que deseas eliminar tu cuenta?',
          textAling: TextAlign.center,
          tipoFuente: FontWeight.bold,
          colorTextoDark: Colors.black,
          colorTextoLight: Colors.black,
        ),
        const SizedBox(height: 10),
        TextWidget.textSmall(
          texto:
              'Esta acción no se puede deshacer. Se eliminarán permanentemente todos tus datos, incluyendo tu perfil, actividad productiva y toda la información asociada.',
          maxlineas: 15,
          textAling: TextAlign.center,
        ),
        const SizedBox(height: 15),
        Text.rich(
          textAlign: TextAlign.center,
          TextSpan(
            text: 'Para confirmar, escribe ',
            children: [
              TextSpan(
                text: '"${Environment.fraseValidacionEliminarCuenta}"',
                style:
                    TextStyle(fontWeight: FontWeight.bold, color: Colors.red),
              ),
              TextSpan(text: ' en el campo de abajo:'),
            ],
          ),
          style: TextStyle(fontSize: 13),
        ),
        const SizedBox(height: 10),
      ],
    );
  }
}
class _CabeceraEliminarCuenta extends StatelessWidget {
  const _CabeceraEliminarCuenta();
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomTextWidget(
          'Eliminar Cuenta',
          baseFontSize: 36,
          maxFontSize: 36,
          minFontSize: 36,
          bold: true,
          color: Colors.black,
          ignorarEscalado: true,
        ),
        const SizedBox(height: 4),
        CustomTextWidget(
          'Esta acción es irreversible',
          baseFontSize: 27,
          maxFontSize: 27,
          minFontSize: 27,
          maxLines: 3,
          ignorarEscalado: true,
        ),
      ],
    );
  }
}
class _BotonActionCancelar extends StatelessWidget {
  final String titulo;
  const _BotonActionCancelar({
    required this.titulo,
  });
  @override
  Widget build(BuildContext context) {
    return Flexible(
      child: InkWell(
        onTap: () {
          Navigator.pop(context);
        },
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.black12),
            borderRadius: BorderRadius.circular(7),
          ),
          alignment: Alignment.center,
          width: double.infinity,
          padding: EdgeInsets.all(10),
          child: TextWidget.textSmall(
            texto: titulo,
            tipoFuente: FontWeight.bold,
            colorTextoDark: Colors.black,
            colorTextoLight: Colors.black,
          ),
        ),
      ),
    );
  }
}
class _BotonActionEliminar extends StatelessWidget {
  final String titulo;
  final bool isEnabled;
  const _BotonActionEliminar({
    required this.titulo,
    required this.isEnabled,
  });
  @override
  Widget build(BuildContext context) {
    return Flexible(
      child: InkWell(
        onTap: isEnabled
            ? () {
                context.read<PerfilOperadorBloc>().add(
                      const OnEliminarCuentaUsuario(),
                    );
              }
            : null,
        child: Container(
          decoration: BoxDecoration(
            color: isEnabled ? Colors.red : Colors.red.shade100,
            borderRadius: BorderRadius.circular(7),
          ),
          alignment: Alignment.center,
          width: double.infinity,
          padding: EdgeInsets.all(10),
          child: TextWidget.textSmall(
            texto: titulo,
            colorTextoDark: Colors.white,
            colorTextoLight: Colors.white,
            tipoFuente: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
