import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/custom_button.dart';
import 'package:yerba_mate_app/bloc/config_app/config_app_bloc.dart';
class ActualizacionDisponible extends StatelessWidget {
  const ActualizacionDisponible({
    super.key,
  });
  static const _green = Color(0xFF0AA56B);
  static const _greenSoft = Color(0xFFE6F9EE);
  static const _grayText = Color(0xFF4F4F4F);
  static const _borderGray = Color(0xFFE0E0E0);
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constrains) {
      return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
        builder: (context, stateUI) {
          double ancho = constrains.maxWidth;
          double alto = constrains.maxWidth * 0.3;
          if (stateUI.screenType == ScreenType.expanded) {
            ancho = 400;
            alto = 200;
          }
          return BlocBuilder<ConfigAppBloc, ConfigAppState>(
            builder: (context, state) {
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: ancho,
                    child: Dialog(
                      insetPadding: const EdgeInsets.all(24),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      child: Padding(
                        padding: const EdgeInsets.only(
                            left: 10, right: 10, top: 5, bottom: 15),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Image.asset(
                              'assets/logo.png',
                              width: constrains.maxWidth * 0.3,
                              height: alto,
                              fit: BoxFit.contain,
                            ),
                            const SizedBox(height: 24),
                            Text(
                              'Actualización disponible',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w600),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(
                                color: _greenSoft,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                'Versión ${state.versionApp}',
                                style: const TextStyle(
                                  color: _green,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            RichText(
                              text: TextSpan(
                                children: [
                                  TextSpan(
                                    text:
                                        'Se han agregado nuevas funcionalidades.\n \n',
                                    style: TextStyle(color: _grayText),
                                  ),
                                  if (state.actualizacionObligatoria)
                                    TextSpan(
                                      text:
                                          'Esta actualización es obligatoria para continuar usando la aplicación.',
                                      style: TextStyle(
                                        color: state.actualizacionObligatoria
                                            ? Colors.red
                                            : _grayText,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    )
                                  else
                                    TextSpan(
                                      text:
                                          'Si no actualizas, podrías perder acceso a algunas funciones.',
                                      style: TextStyle(
                                          color: _grayText,
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold),
                                    ),
                                ],
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 32),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (kIsWeb) ...{
                                  CustomButton(
                                      textoBoton: 'Recargar página',
                                      onPressed: () {
                                        context.read<ConfigAppBloc>().add(
                                            DialogoEnVisualizacion(
                                                mostrarDialogo: false));
                                        context.read<ConfigAppBloc>().add(
                                              OnActualizaAplicacion(),
                                            );
                                      })
                                } else ...{
                                  CustomButton(
                                      textoBoton: 'Actualizar ahora',
                                      onPressed: () {
                                        context.read<ConfigAppBloc>().add(
                                            DialogoEnVisualizacion(
                                                mostrarDialogo: false));
                                        context.read<ConfigAppBloc>().add(
                                              OnActualizaAplicacion(),
                                            );
                                      }),
                                  if (!state.actualizacionObligatoria) ...{
                                    SizedBox(height: 10),
                                    SizedBox(
                                      width: constrains.maxWidth,
                                      child: OutlinedButton(
                                        style: OutlinedButton.styleFrom(
                                          side: const BorderSide(
                                              color: _borderGray),
                                          foregroundColor: _grayText,
                                          backgroundColor: Colors.white,
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(6),
                                          ),
                                        ),
                                        onPressed: () {
                                          context.read<ConfigAppBloc>().add(
                                              DialogoEnVisualizacion(
                                                  mostrarDialogo: false));
                                          Navigator.of(context).pop();
                                        },
                                        child: const Text('Más tarde'),
                                      ),
                                    ),
                                  }
                                }
                              ],
                            )
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          );
        },
      );
    });
  }
}
