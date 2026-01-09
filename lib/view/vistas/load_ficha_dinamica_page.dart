import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/wizard/wizard_bloc.dart';
class LoadFichaDinamicaPage extends StatelessWidget {
  const LoadFichaDinamicaPage({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WizardBloc, WizardState>(
      builder: (context, stateWizad) {
        if (stateWizad.accion == WizardBloc.onModificaFormularioColeccion &&
            stateWizad.isWorking) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }
        return child;
      },
    );
  }
}
