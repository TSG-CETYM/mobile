import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/stream_data/stream_data_bloc.dart';
import 'package:view_ui_flutter/bloc/notificaciones/notificaciones_bloc.dart';
import 'package:view_ui_flutter/models/notificacion.dart';
import 'package:yerba_mate_app/bloc/registro/registro_bloc.dart';
import 'package:yerba_mate_app/global/environment.dart';
import 'package:yerba_mate_app/widgets/buttons/btn_siguiente.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/custom_button.dart';
class RegistroFAB extends StatelessWidget {
  const RegistroFAB({
    super.key,
    required this.pageIndex,
    required this.registroState,
    required this.onSiguientePagina,
    required this.correoCtrl,
    required this.passCtrl,
    required this.pass2Ctrl,
    this.anchoBotonCustomButton,
    this.txtBtnRegistrarATM = 'Registrarme en ATM',
    this.txtBtnGuardar = 'Guardar',
  });
  final int pageIndex;
  final RegistroState registroState;
  final Function() onSiguientePagina;
  final TextEditingController correoCtrl;
  final TextEditingController passCtrl;
  final TextEditingController pass2Ctrl;
  final double? anchoBotonCustomButton;
  final String txtBtnRegistrarATM;
  final String txtBtnGuardar;
  @override
  Widget build(BuildContext context) {
    if (!registroState.poseePerfilAtm && pageIndex == 0) {
      return CustomButton(
        textoBoton: txtBtnRegistrarATM,
        anchoBoton: anchoBotonCustomButton,
        onPressed: onSiguientePagina,
      );
    }
    return BlocBuilder<StreamDataBloc, StreamDataState>(
      builder: (context, streamState) {
        if (pageIndex <= 2) {
          return BtnSiguiente(
            anchoBoton: 150,
            borderRadius: 15,
            isWorking: registroState.isWorking,
            onPressed: () => _onPressed(context, streamState),
          );
        }
        return CustomButton(
          textoBoton: txtBtnGuardar,
          anchoBoton: anchoBotonCustomButton,
          isWorking: registroState.isWorking,
          onPressed: () => context.read<RegistroBloc>().add(
                OnCargaActividadProductiva(
                  actividadesProductivas: [
                    ...registroState.actividadesProductivasUsuario.where(
                      (e) => e['origen'] == PlataformaOrigen.cetym.valor,
                    )
                  ],
                ),
              ),
        );
      },
    );
  }
  void _onPressed(BuildContext context, StreamDataState streamState) {
    if (pageIndex == 1 || (pageIndex == 0 && registroState.poseePerfilAtm)) {
      final error = _validaDatosAcceso();
      if (error.isNotEmpty) {
        context.read<NotificacionesBloc>().add(
              OnNuevaNotificacionEvent(
                nuevaNotificacion: Notificacion(
                  tipoNotificacion: TipoNotificacion.error,
                  descripcion: error,
                ),
              ),
            );
        return;
      }
      context.read<RegistroBloc>().add(
            OnCargaFormaAcceso(
              correo: correoCtrl.text,
              password1: passCtrl.text,
              password2: pass2Ctrl.text,
            ),
          );
    }
    if (pageIndex == 2) {
      context.read<RegistroBloc>().add(
            OnCargaDataAdicional(
              data: registroState.dataPersona,
              streamValue: streamState.streamValue,
              streamCampoValue: streamState.streamCampoValue,
            ),
          );
    }
  }
  String _validaDatosAcceso() {
    if (correoCtrl.text.isEmpty) {
      return 'El correo no puede ser vacío';
    }
    if (passCtrl.text.isEmpty) {
      return 'La contraseña no puede ser vacía';
    }
    if (pass2Ctrl.text.isEmpty) {
      return 'Vuelva a ingresar su contraseña';
    }
    if (passCtrl.text != pass2Ctrl.text) {
      return 'Las contraseñas deben ser iguales';
    }
    return '';
  }
}
