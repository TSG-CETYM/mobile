import 'package:auth_api_rest_mobile/bloc/auth/auth_bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:view_ui_flutter/widgets/widgets.dart';
import 'package:yerba_mate_app/bloc/registro/registro_bloc.dart';
import 'package:yerba_mate_app/global/environment.dart';
import 'package:yerba_mate_app/global/theme.dart';
import 'package:yerba_mate_app/router/go_router.dart';
import 'package:yerba_mate_app/utils/utils_ui.dart';
import 'package:yerba_mate_app/view/terminos_y_condiciones/terminos_y_condiciones_view.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/custom_button.dart';
import 'package:yerba_mate_app/widgets/loading_texto_animado.dart';
part 'registro_personas_model.dart';
class RegistroPersonas extends StatefulWidget {
  const RegistroPersonas({super.key});
  @override
  State<RegistroPersonas> createState() => _RegistroPersonasState();
}
class _RegistroPersonasState extends State<RegistroPersonas> {
  bool _aceptaTerminosCondiciones = false;
  @override
  void initState() {
    context.read<AuthBloc>().add(OnInicioRegistroNuevoAuth());
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
      builder: (context, state) {
        switch (state.screenType) {
          case ScreenType.compact:
            return _RegistroPersonaMobile(
              aceptaTerminosCondiciones: _aceptaTerminosCondiciones,
              onChanged: (p0) =>
                  setState(() => _aceptaTerminosCondiciones = p0 ?? false),
            );
          default:
            return _RegistroPersonaWeb(
              aceptaTerminosCondiciones: _aceptaTerminosCondiciones,
              onChanged: (p0) =>
                  setState(() => _aceptaTerminosCondiciones = p0 ?? false),
            );
        }
      },
    );
  }
}
class _RegistroPersonaWeb extends StatelessWidget {
  const _RegistroPersonaWeb(
      {required this.aceptaTerminosCondiciones, required this.onChanged});
  final bool aceptaTerminosCondiciones;
  final Function(bool?)? onChanged;
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, stateAuth) {
        return BlocBuilder<RegistroBloc, RegistroState>(
          builder: (context, stateRegistro) {
            bool condicionIsWorking =
                stateRegistro.isWorking || stateAuth.isWorking;
            return LayoutBuilder(builder: (context, constraints) {
              return Stack(
                alignment: Alignment.center,
                children: [
                  Column(
                    spacing: 20,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          _tituloRegistroPersona(context),
                          Padding(
                            padding: const EdgeInsets.only(left: 50),
                            child: TextWidget.textLarge(
                              texto:
                                  'Selecciona el tipo de persona que deseas registrar y comienza a gestionar tu producción.',
                              maxlineas: 5,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: constraints.maxWidth * 0.03,
                        children: [
                          Flexible(
                            child: IntrinsicHeight(
                              child: _CardRegistroPersona(
                                isWorking: false,
                                titulo: 'Persona',
                                icono: Icons.accessibility_new,
                                descripcion:
                                    'Accede a opciones para registrar tus datos personales y gestionar informacion como individuo.',
                                desactivarCampo: !aceptaTerminosCondiciones,
                                onChanged: () =>
                                    context.read<RegistroBloc>().add(
                                          OnInitRegistro(
                                              tipoRegistro: TipoPersona.fisica),
                                        ),
                              ),
                            ),
                          ),
                          Flexible(
                            child: IntrinsicHeight(
                              child: _CardRegistroPersona(
                                isWorking: false,
                                titulo: 'Sociedad',
                                icono: Icons.gavel,
                                descripcion:
                                    'Accede a opciones para registrar datos y administrar información de empresas o entidades legales.',
                                desactivarCampo: !aceptaTerminosCondiciones,
                                onChanged: () => context
                                    .read<RegistroBloc>()
                                    .add(
                                      OnInitRegistro(
                                          tipoRegistro: TipoPersona.juridica),
                                    ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      _terminosCondiciones()
                    ],
                  ),
                  if (condicionIsWorking)
                    Center(
                      child: Container(
                        padding: EdgeInsets.all(15.0),
                        width: 100,
                        height: 70,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: FittedBox(
                          child: CircularProgressIndicator(
                            strokeAlign: 2,
                            strokeWidth: 5,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            });
          },
        );
      },
    );
  }
  Row _terminosCondiciones() => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Checkbox(value: aceptaTerminosCondiciones, onChanged: onChanged),
          Flexible(
            child: TextWidget.textLarge(
              texto: 'Aceptar los ',
              maxlineas: 1,
            ),
          ),
          BtnTerminosCondiciones(),
        ],
      );
  Row _tituloRegistroPersona(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        IconButton(
          icon: Icon(
            Icons.arrow_back,
            size: 30,
          ),
          onPressed: () => context.customPop(Gorouter.login),
        ),
        Text(
          'Registro Usuario',
          maxLines: 4,
          style: ThemeCDM.style.copyWith(
            fontSize: 30,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
      ],
    );
  }
}
class _RegistroPersonaMobile extends StatefulWidget {
  const _RegistroPersonaMobile({
    required this.aceptaTerminosCondiciones,
    required this.onChanged,
  });
  final bool aceptaTerminosCondiciones;
  final Function(bool?)? onChanged;
  @override
  State<_RegistroPersonaMobile> createState() => _RegistroPersonaMobileState();
}
class _RegistroPersonaMobileState extends State<_RegistroPersonaMobile> {
  int _cardEnProceso = 0;
  void _seleccionarCard(int index, TipoPersona tipo) {
    setState(() => _cardEnProceso = index);
    final registroBloc = context.read<RegistroBloc>();
    registroBloc.add(OnInitRegistro(tipoRegistro: tipo));
  }
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, stateAuth) {
        return Scaffold(
          appBar: _buildAppBar(context),
          body: stateAuth.isWorking ? _buildLoading() : _buildBody(context),
        );
      },
    );
  }
  LoadingTextoAnimado _buildLoading() => const LoadingTextoAnimado(
        mensaje_1: 'Cargando...',
        mensaje_2: 'Por favor espere...',
      );
  SafeArea _buildBody(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return SafeArea(
      child: BlocBuilder<RegistroBloc, RegistroState>(
        builder: (context, stateRegistro) {
          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    spacing: 35,
                    children: _buildListWidgets(context, stateRegistro),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(16, 8, 16, bottomInset + 8),
                child: _terminosCondiciones(),
              ),
            ],
          );
        },
      ),
    );
  }
  Row _terminosCondiciones() => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Checkbox(
            value: widget.aceptaTerminosCondiciones,
            onChanged: widget.onChanged,
          ),
          TextWidget.textSmall(texto: 'Aceptar los ', maxlineas: 1),
          const Flexible(child: BtnTerminosCondiciones()),
        ],
      );
  List<Widget> _buildListWidgets(
          BuildContext context, RegistroState stateRegistro) =>
      [
        const SizedBox(height: 5),
        _CardRegistroPersona(
          isWorking: stateRegistro.isWorking && _cardEnProceso == 1,
          titulo: 'Persona',
          descripcion:
              'Accede a opciones para registrar tus datos personales y gestionar información como individuo.',
          icono: Icons.accessibility_new,
          backgroundColor: !kIsWeb ? ThemeCDM.colorFondoMarron : Colors.white,
          desactivarCampo: !widget.aceptaTerminosCondiciones,
          onChanged: () => _seleccionarCard(1, TipoPersona.fisica),
        ),
        _CardRegistroPersona(
          isWorking: stateRegistro.isWorking && _cardEnProceso == 2,
          titulo: 'Sociedad',
          descripcion:
              'Accede a opciones para registrar y administrar información de empresas o entidades legales.',
          icono: Icons.gavel,
          backgroundColor: !kIsWeb ? ThemeCDM.colorFondoMarron : Colors.white,
          desactivarCampo: !widget.aceptaTerminosCondiciones,
          onChanged: () => _seleccionarCard(2, TipoPersona.juridica),
        ),
      ];
  AppBar _buildAppBar(BuildContext context) => AppBar(
        title: TextWidget.titleLarge(texto: 'Registro'),
        leading: InkWellWidget(
          onTap: () => Navigator.pop(context),
          child:
              Icon(UtilsUi.isIOS() ? Icons.arrow_back_ios : Icons.arrow_back),
        ),
      );
}
