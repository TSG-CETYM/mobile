import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/custom_button.dart';
import 'package:flutter_tflite_mobile/bloc/reconocimiento/reconocimiento_bloc.dart';
import 'package:view_ui_flutter/widgets/text/text_widget.dart';
import 'package:view_ui_flutter/widgets/textfield/textfield_widget.dart';
import 'package:yerba_mate_app/bloc/registro/registro_bloc.dart';
import 'package:yerba_mate_app/global/theme.dart';
import 'package:yerba_mate_app/widgets/custom_text_widget.dart';
import 'package:yerba_mate_app/widgets/loading_texto_animado.dart';
class SelfieRostroCerca extends StatefulWidget {
  const SelfieRostroCerca({super.key});
  @override
  State<SelfieRostroCerca> createState() => _SelfieRostroCercaState();
}
class _SelfieRostroCercaState extends State<SelfieRostroCerca> {
  void _onBotonPressed() => context.read<ReconocimientoBloc>().add(
        OnCapturaImagenManual(capturaManual: CapturaImagen.selfieCerca),
      );
  Widget _buildInstructionSteps() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Titulo(
            titulo: 'Toma de selfie cerca',
          ),
          _SubTitulo(
            subTitulo:
                'Para confirmar tu identidad, necesitamos que te tomes una foto de tu rostro:',
          ),
          const SizedBox(height: 10),
          InstructionStep(
            description: [
              'Tómate una foto de frente, asegurándote de que tu rostro se vea completo y sin obstrucciones.',
              'Evita gorras, lentes oscuros o cualquier objeto que dificulte el reconocimiento facial.',
              'Busca un lugar bien iluminado y con fondo neutro.'
            ],
          ),
        ],
      ),
    );
  }
  Widget _buildContent() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            _buildInstructionSteps(),
            Positioned(
              bottom: 10,
              child: _BotonTomarSelfie(onPressed: _onBotonPressed),
            ),
          ],
        ),
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ReconocimientoBloc, ReconocimientoState>(
      builder: (context, state) {
        return state.isWorking
            ? const LoadingTextoAnimado(
                mensaje_1: 'Subiendo selfie...',
                mensaje_2: 'Por favor, espere un momento',
              )
            : _buildContent();
      },
    );
  }
}
class SelfieRostroConDNI extends StatefulWidget {
  const SelfieRostroConDNI({super.key});
  @override
  State<SelfieRostroConDNI> createState() => _SelfieRostroConDNIState();
}
class _SelfieRostroConDNIState extends State<SelfieRostroConDNI> {
  void _onBotonPressed() => context.read<ReconocimientoBloc>().add(
        OnCapturaImagenManual(capturaManual: CapturaImagen.selfieConDni),
      );
  Widget _buildInstructionSteps() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Titulo(
            titulo: 'Toma de selfie con DNI',
          ),
          _SubTitulo(
            subTitulo:
                'Para confirmar tu identidad, necesitamos que te tomes una foto con tu DNI en mano:',
          ),
          const SizedBox(height: 10),
          InstructionStep(
            description: [
              'Tómate otra foto sosteniendo tu DNI en la mano.',
              'Asegúrate de que el documento sea visible y legible, sin reflejos ni dedos cubriendo la información.',
              'Mantén una postura natural y evita tapar tu rostro.'
            ],
          ),
        ],
      ),
    );
  }
  Widget _buildContent() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            _buildInstructionSteps(),
            Positioned(
              bottom: 10,
              child: _BotonTomarSelfie(onPressed: _onBotonPressed),
            ),
          ],
        ),
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ReconocimientoBloc, ReconocimientoState>(
      builder: (context, state) {
        return state.isWorking
            ? const LoadingTextoAnimado(
                mensaje_1: 'Subiendo selfie...',
                mensaje_2: 'Por favor, espere un momento',
              )
            : _buildContent();
      },
    );
  }
}
class IngresoCuit extends StatefulWidget {
  const IngresoCuit({super.key});
  @override
  State<IngresoCuit> createState() => _IngresoCuitState();
}
class _IngresoCuitState extends State<IngresoCuit> {
  final TextEditingController _cuitController = TextEditingController();
  void _onBotonPressed(ReconocimientoState state) =>
      context.read<RegistroBloc>().add(
            OnCargaDataPersonaJuridica(
                cuit: _cuitController.text,
                dataUrlImagenes: state.dataUrlImagenes),
          );
  Widget _buildInstructionSteps() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Titulo(
            titulo: 'Para continuar ingresa tu CUIT',
          ),
          _SubTitulo(
            subTitulo:
                'Necesitamos que ingreses tu CUIT para continuar con el proceso de validación de identidad.',
          ),
          const SizedBox(height: 10),
          TextfieldWidget.numero(
              controller: _cuitController,
              labelTitulo: 'CUIT',
              hintText: 'Ingrese su CUIT sin guiones',
              maxlength: 11),
        ],
      ),
    );
  }
  Widget _buildContent() {
    return SafeArea(
      child: BlocBuilder<RegistroBloc, RegistroState>(
        builder: (context, state) {
          return BlocBuilder<ReconocimientoBloc, ReconocimientoState>(
            builder: (context, stateReconocimiento) {
              return Padding(
                padding: const EdgeInsets.all(16.0),
                child: Stack(
                  alignment: Alignment.topCenter,
                  children: [
                    _buildInstructionSteps(),
                    Positioned(
                      bottom: 10,
                      child: CustomButton(
                        isWorking: state.isWorking,
                        onPressed: () {
                          _onBotonPressed(stateReconocimiento);
                        },
                        textoBoton: 'Continuar',
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ReconocimientoBloc, ReconocimientoState>(
      builder: (context, state) {
        return state.isWorking
            ? const LoadingTextoAnimado(
                mensaje_1: 'Subiendo selfie...',
                mensaje_2: 'Por favor, espere un momento',
              )
            : _buildContent();
      },
    );
  }
  @override
  void dispose() {
    _cuitController.dispose();
    super.dispose();
  }
}
class InstructionStep extends StatelessWidget {
  final List<String> description;
  final bool completed;
  final bool enabled;
  const InstructionStep({
    required this.description,
    this.completed = false,
    this.enabled = true,
    super.key,
  });
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 5),
        ...description.map((desc) => Padding(
              padding: const EdgeInsets.only(left: 16, bottom: 20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Icon(Icons.circle, size: 6, color: Colors.green),
                  const SizedBox(width: 10),
                  Expanded(
                    child: CustomTextWidget(
                      desc,
                      baseFontSize: 24,
                      minFontSize: 24,
                      maxFontSize: 24,
                      color: Colors.black,
                      bold: true,
                      maxLines: 6,
                      height: 1.33,
                      ignorarEscalado: true,
                    ),
                  )
                ],
              ),
            )),
      ],
    );
  }
}
class _BotonTomarSelfie extends StatelessWidget {
  const _BotonTomarSelfie({
    required this.onPressed,
  });
  final Function() onPressed;
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        IconButton(
          style: ButtonStyle(
            padding: WidgetStateProperty.resolveWith<EdgeInsetsGeometry?>(
              (Set<WidgetState> states) {
                return EdgeInsets.all(15);
              },
            ),
            backgroundColor: WidgetStateProperty.resolveWith<Color>(
              (Set<WidgetState> states) {
                return ThemeCDM.colorVerde;
              },
            ),
          ),
          onPressed: onPressed,
          icon: Icon(Icons.camera, size: 40),
          color: ThemeCDM.colorBlanco,
        ),
        TextWidget.textMedium(texto: 'Tomar selfie')
      ],
    );
  }
}
class _Titulo extends StatelessWidget {
  const _Titulo({required this.titulo});
  final String titulo;
  @override
  Widget build(BuildContext context) {
    return CustomTextWidget(
      titulo,
      baseFontSize: 36,
      minFontSize: 24,
      maxFontSize: 36,
      color: Colors.black,
      bold: true,
      maxLines: 2,
      height: 1.33,
      ignorarEscalado: true,
    );
  }
}
class _SubTitulo extends StatelessWidget {
  const _SubTitulo({required this.subTitulo});
  final String subTitulo;
  @override
  Widget build(BuildContext context) {
    return CustomTextWidget(
      subTitulo,
      baseFontSize: 22,
      minFontSize: 22,
      maxFontSize: 22,
      maxLines: 6,
      height: 1.33,
      ignorarEscalado: true,
    );
  }
}
