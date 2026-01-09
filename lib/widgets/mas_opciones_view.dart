import 'package:auth_api_rest_mobile/bloc/auth/auth_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:view_ui_flutter/widgets/widgets.dart';
import 'package:yerba_mate_app/data/data_provider.dart';
import 'package:yerba_mate_app/router/go_router.dart';
class MasOpcionesView extends StatefulWidget {
  const MasOpcionesView({super.key});
  @override
  State<MasOpcionesView> createState() => _MasOpcionesViewState();
}
class _MasOpcionesViewState extends State<MasOpcionesView> {
  @override
  Widget build(BuildContext context) {
    final sections = [
      Section(
        sectionTitle: 'PERFIL USUARIO',
        items: [
          SectionItem(
            icon: Icons.account_box_outlined,
            title: 'Mi perfil',
            onTap: () =>
                context.customGo(Gorouter.contenidoInicialPerfilUsuario),
            perfilesHabilitados: [],
          ),
          SectionItem(
            icon: Icons.person_search_outlined,
            title: 'Mis Auditorias',
            onTap: () => context.customGo(Gorouter.misAuditorias),
            perfilesHabilitados: [],
          ),
        ],
      ),
      Section(
        sectionTitle: 'APP',
        items: [
          SectionItem(
            icon: Icons.contact_support_outlined,
            title: 'Soporte',
            onTap: () => context.customGo(Gorouter.contactoSoporte),
            perfilesHabilitados: [],
          ),
          SectionItem(
            icon: Icons.info,
            title: 'Info. de la Aplicación',
            onTap: () => context.customGo(Gorouter.informacionApp),
            perfilesHabilitados: [],
          ),
        ],
      ),
      Section(
        sectionTitle: 'Inicio sesión',
        items: [
          SectionItem(
            icon: Icons.logout_outlined,
            title: 'Cerrar sesión',
            onTap: () => context.read<AuthBloc>().add(OnLogoutAuth()),
            perfilesHabilitados: [],
          ),
        ],
      ),
    ];
    return CustomSectionList(
      sections: sections,
      dividerColor: Colors.grey.shade300,
    );
  }
}
class SectionItem {
  final IconData icon;
  final String title;
  final VoidCallback? onTap;
  final List<String> perfilesHabilitados;
  SectionItem({
    required this.icon,
    required this.title,
    this.onTap,
    required this.perfilesHabilitados,
  });
}
class Section {
  final String sectionTitle;
  final List<SectionItem> items;
  Section({required this.sectionTitle, required this.items});
}
class CustomSectionList extends StatefulWidget {
  final List<Section> sections;
  final Color? dividerColor;
  const CustomSectionList({
    super.key,
    required this.sections,
    this.dividerColor,
  });
  @override
  State<CustomSectionList> createState() => _CustomSectionListState();
}
class _CustomSectionListState extends State<CustomSectionList> {
  List<String> perfilesUsuario = [];
  List<String> obtenerPerfilUsuario(Map<String, dynamic> usuarioAuth) {
    final perfilUsuarioLogueado = DataProvider.determinaPerfilUsuario(
      usuarioAuth,
    );
    return perfilUsuarioLogueado;
  }
  List<SectionItem> _obtenerItemsVisibles(Section section) {
    return section.items.where((item) {
      if (item.perfilesHabilitados.isEmpty) return true;
      return item.perfilesHabilitados.any(
        (perfil) => perfilesUsuario.contains(perfil),
      );
    }).toList();
  }
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, stateAuth) {
        perfilesUsuario = obtenerPerfilUsuario(stateAuth.usuarioAuth);
        final List<Section> filteredSections = widget.sections
            .map((section) {
              final visibleItems = _obtenerItemsVisibles(section);
              return Section(
                sectionTitle: section.sectionTitle,
                items: visibleItems,
              );
            })
            .where((section) => section.items.isNotEmpty)
            .toList();
        return ListView.separated(
          separatorBuilder: (context, index) => _buildSeparador(),
          itemCount: filteredSections.length,
          itemBuilder: (context, index) {
            final section = filteredSections[index];
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: TextWidget.textLarge(
                    texto: section.sectionTitle,
                    colorTextoDark: Colors.black,
                    colorTextoLight: Colors.white,
                    tipoFuente: FontWeight.bold,
                  ),
                ),
                ...section.items.map((item) {
                  return ListTile(
                    leading: Icon(item.icon, color: Colors.grey[800]),
                    title: TextWidget.textMedium(
                      texto: item.title,
                      maxlineas: 2,
                      colorTextoDark: Colors.black,
                      colorTextoLight: Colors.white,
                    ),
                    onTap: item.onTap,
                  );
                }),
              ],
            );
          },
        );
      },
    );
  }
  Divider _buildSeparador() {
    return Divider(
      color: widget.dividerColor ?? Colors.grey.shade300,
      thickness: 1,
      height: 1,
    );
  }
}
