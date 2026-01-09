import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/custom_text_widget.dart';
import 'package:go_router/go_router.dart';
import 'package:view_ui_flutter/widgets/inwell_widget.dart';
import 'package:yerba_mate_app/global/theme.dart';
import 'package:yerba_mate_app/utils/utils_ui.dart';
class RegistroNoDisponibleWeb extends StatelessWidget {
  const RegistroNoDisponibleWeb({super.key});
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
      builder: (context, state) {
        final isMobile = state.screenType == ScreenType.compact;
        final theme = Theme.of(context);
        const radius = 24.0;
        Widget rightPane() => Container(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
              decoration: BoxDecoration(
                color: theme.colorScheme.onPrimary,
                borderRadius: BorderRadius.horizontal(
                  right: Radius.circular(isMobile ? radius : 0),
                  left: Radius.circular(isMobile ? radius : 0),
                ),
              ),
              width: double.infinity,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          CustomTextWidget(
                            'Registro personal solo\n'
                            'disponible en la app móvil',
                            bold: true,
                            baseFontSize: 28,
                            maxFontSize: 34,
                            maxLines: 7,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          CustomTextWidget(
                            'Para registrarte como persona física, necesitas utilizar '
                            'nuestra aplicación móvil que facilita el proceso de '
                            'verificación de identidad.',
                            baseFontSize: 18,
                            maxFontSize: 22,
                            maxLines: 10,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 26),
                          Container(
                            padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                            decoration: BoxDecoration(
                              color: ThemeCDM.colorFondoMarron,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(Icons.smartphone, size: 20),
                                    SizedBox(width: 8),
                                    Flexible(
                                      child: Text('¿Por qué en la app?',
                                          style: TextStyle(
                                              fontWeight: FontWeight.w600)),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 16),
                                _Bullet(
                                    text:
                                        'Captura de documentos con la cámara'),
                                _Bullet(text: 'Verificación biométrica segura'),
                                _Bullet(
                                    text:
                                        'Proceso optimizado para mayor seguridad'),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          CustomTextWidget(
                            'Escanea el código QR para descargar la app',
                            maxLines: 4,
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                              width: isMobile ? 150 : 200,
                              child: Image.asset(
                                'assets/QR.jpeg',
                                fit: BoxFit.contain,
                              )),
                          const SizedBox(height: 32),
                        ],
                      ),
                    ),
                  ),
                  InkWellWidget(
                    onTap: () => context.pop(),
                    child: CustomTextWidget(
                      'Volver',
                      baseFontSize: 18,
                      color: ThemeCDM.colorAzulCeTYM,
                    ),
                  ),
                ],
              ),
            );
        Widget leftPane() => Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF21C064), Color(0xFF0C9B4B)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius:
                    BorderRadius.horizontal(left: Radius.circular(radius)),
              ),
              child: Stack(
                children: [
                  Positioned(
                    top: 24,
                    left: 24,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: const [
                          Icon(Icons.info_outline,
                              size: 14, color: Colors.white),
                          SizedBox(width: 4),
                          Text('Aviso importante',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ),
                  Center(
                    child: SizedBox(
                      width: 400,
                      child: Image.asset(
                        'assets/registro_no_disponible.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ],
              ),
            );
        return Scaffold(
          appBar: isMobile ? _buildAppBarMobile(context) : null,
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 920),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(radius),
                child: isMobile
                    ? rightPane()
                    : Row(
                        children: [
                          Expanded(child: leftPane()),
                          Expanded(child: rightPane()),
                        ],
                      ),
              ),
            ),
          ),
        );
      },
    );
  }
  AppBar _buildAppBarMobile(BuildContext context) => AppBar(
        title: const Text('Registro no disponible'),
        leading: InkWellWidget(
          onTap: () => context.pop(),
          child:
              Icon(UtilsUi.isIOS() ? Icons.arrow_back_ios : Icons.arrow_back),
        ),
      );
}
class _Bullet extends StatelessWidget {
  const _Bullet({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: Icon(Icons.circle, size: 8, color: Color(0xFF21C064)),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
