import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_tflite_mobile/bloc/reconocimiento/reconocimiento_bloc.dart';
import 'package:yerba_mate_app/bloc/registro/registro_bloc.dart';
import 'package:yerba_mate_app/global/environment.dart';
import 'package:yerba_mate_app/widgets/loading_texto_animado.dart';
import 'package:yerba_mate_app/widgets/registro_manual_persona_fisica/error_validacion_identidad_view.dart';
import 'package:yerba_mate_app/widgets/registro_manual_persona_fisica/instrucciones_carga_widget.dart';
import 'package:yerba_mate_app/widgets/registro_manual_persona_fisica/instrucciones_foto_dni_manual.dart';
import 'package:yerba_mate_app/widgets/registro_manual_persona_fisica/instrucciones_selfie_carga_manual.dart';
class InstruccionesCargaManual extends StatefulWidget {
  const InstruccionesCargaManual(
      {super.key,
      required this.onPressedSiguiente,
      required this.onPressedReintentarValidacion});
  final Function() onPressedSiguiente;
  final Function() onPressedReintentarValidacion;
  @override
  State<InstruccionesCargaManual> createState() =>
      _InstruccionesCargaManualState();
}
class _InstruccionesCargaManualState extends State<InstruccionesCargaManual> {
  final PageController _pageController = PageController();
  void _onTapSiguiente() {
    _pageController.nextPage(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }
  void _onEstableceMetodoDeValidacion(MetodoDeValidacion metodoDeValidacion) {
    context.read<RegistroBloc>().add(
        OnEstableceMetodoDeValidacion(metodoDeValidacion: metodoDeValidacion));
  }
  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ReconocimientoBloc, ReconocimientoState>(
      listenWhen: (previous, current) => !current.isWorking,
      listener: (context, state) {
        if (state.error.isEmpty) {
          switch (state.capturaManualActual) {
            case CapturaImagen.dniFrente:
              _onTapSiguiente();
              break;
            case CapturaImagen.dniDorso:
              _onTapSiguiente();
              break;
            case CapturaImagen.selfieCerca:
              _onTapSiguiente();
              break;
            case CapturaImagen.selfieConDni:
              _onTapSiguiente();
              break;
            default:
              break;
          }
        }
      },
      builder: (context, state) => LayoutBuilder(
        builder: (context, constraints) {
          return SizedBox(
              height: constraints.maxHeight,
              child: PageView(
                physics: const NeverScrollableScrollPhysics(),
                controller: _pageController,
                children: [
                  ErrorValidacionIdentidadView(
                      onPressedContinuarManualmente: () {
                    _onEstableceMetodoDeValidacion(MetodoDeValidacion.manual);
                    return _onTapSiguiente();
                  }, onPressedReintentarValidacion: () {
                    _onEstableceMetodoDeValidacion(
                        MetodoDeValidacion.automatica);
                    widget.onPressedReintentarValidacion();
                  }),
                  InstruccionesFotoManual(
                    title: 'Fotografía de tu DNI',
                    onPressed: () {
                      _onTapSiguiente();
                    },
                  ),
                  state.isWorking
                      ? Center(
                          child: LoadingTextoAnimado(
                            mensaje_1: 'Procesando imágenes del DNI',
                            mensaje_2: 'Por favor, espere un momento',
                          ),
                        )
                      : SolicitudDocumento(
                          titulo:
                              'Saca una foto del frente del DNI\n asegurate de que se vea por\n completo',
                          urlImagen: 'assets/dniFrente.png',
                          onTap: () {
                            context.read<ReconocimientoBloc>().add(
                                OnCapturaImagenManual(
                                    capturaManual: CapturaImagen.dniFrente));
                          },
                        ),
                  state.isWorking
                      ? Center(
                          child: LoadingTextoAnimado(
                            mensaje_1: 'Procesando imágenes del DNI',
                            mensaje_2: 'Por favor, espere un momento',
                          ),
                        )
                      : SolicitudDocumento(
                          titulo: 'Ahora saca una foto del dorso del DNI',
                          urlImagen: 'assets/dniDorso.png',
                          onTap: () {
                            context.read<ReconocimientoBloc>().add(
                                OnCapturaImagenManual(
                                    capturaManual: CapturaImagen.dniDorso));
                          },
                        ),
                  SelfieRostroCerca(),
                  SelfieRostroConDNI(),
                  IngresoCuit()
                ],
              ));
        },
      ),
    );
  }
}
