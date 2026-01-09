import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/environment_form.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/dropdow_seleccion_simple_widget.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/dynamic_list_widget.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/field_search_widget/field_search_widget.dart'
    show FieldSearchWidget;
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/widget_marca_obligatorio.dart';
import 'package:flutter_models_provider/global/environment.dart'
    show EnvironmentApiRest, TipoId;
import 'package:flutter_models_provider/model/campo_esquema_model.dart'
    show CampoEsquema;
import 'package:flutter_tflite_mobile/bloc/reconocimiento/reconocimiento_bloc.dart';
import 'package:flutter_utils_providers/flutter_utils_providers.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:view_ui_flutter/models/item_model.dart';
import 'package:view_ui_flutter/widgets/textfield/textfield_widget.dart';
import 'package:yerba_mate_app/bloc/registro/registro_bloc.dart';
import 'package:yerba_mate_app/global/environment.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/custom_button.dart';
class ValidacionDatosObtenidosDNI extends StatefulWidget {
  const ValidacionDatosObtenidosDNI({
    super.key,
    required this.mapDatosDNI,
    required this.reconocimientoState,
  });
  final Map<String, dynamic> mapDatosDNI;
  final ReconocimientoState reconocimientoState;
  @override
  State<ValidacionDatosObtenidosDNI> createState() =>
      _ValidacionDatosObtenidosDNIState();
}
class _ValidacionDatosObtenidosDNIState
    extends State<ValidacionDatosObtenidosDNI> {
  final Map<String, TextEditingController> _controllers = {};
  Map<String, dynamic> datosFrente = {};
  Map<String, dynamic> datosDorso = {};
  static const Map<String, dynamic> _defaultDatosFrente = {
    "Apellido": "",
    "Nombre": "",
    "Sexo": "",
    "Nacionalidad": "",
    "Ejemplar": "",
    "Fecha de nacimiento": "",
    "Fecha de emisión": "",
    "Fecha de vencimiento": "",
    "Trámite N": "",
    "Documento": ""
  };
  static const Map<String, dynamic> _defaultDatosDorso = {
    "DOMICILIO": "",
    "CUIL": "",
    "LUGAR DE NACIMIENTO": ""
  };
  CampoEsquema campoPais = CampoEsquema(
      key: TipoId.idServer.name,
      currentKeyController: 'nacionalidad',
      label: 'Pais',
      campoColeccion: 'pais',
      dynamicListValue: {
        EnvironmentForm.camposClave: ['descripcion']
      });
  @override
  void initState() {
    super.initState();
    _initialize();
  }
  void _initialize() {
    datosFrente = {
      ..._defaultDatosFrente,
      ...(widget.mapDatosDNI[Environment.textoFrenteDNI] ?? {})
    };
    datosDorso = {
      ..._defaultDatosDorso,
      ...(widget.mapDatosDNI[Environment.textoDorsoDNI] ?? {})
    };
    datosFrente.forEach((key, value) {
      String valor = value?.toString() ?? '';
      String clave = key.toLowerCase();
      if (clave == 'fecha de nacimiento' ||
          clave == 'fecha de emisión' ||
          clave == 'fecha de vencimiento') {
        valor = RegistroFunc.convertirFechaDocumento(valor);
      }
      final controller = TextEditingController(text: valor);
      _controllers[key] = controller;
      if (clave == 'nacionalidad') {
        campoPais = campoPais.copyWith(controller: controller);
      }
    });
    datosDorso.forEach((key, value) {
      _controllers[key] = TextEditingController(text: value?.toString() ?? '');
    });
    if (_controllers.containsKey('CUIL') &&
        _controllers['CUIL']!.text.isEmpty) {
      final String dni = _controllers['Documento']?.text ?? '';
      final String sexo = _controllers['Sexo']?.text ?? '';
      final String cuilObtenido =
          FlutterUtilsProvider.generarCUIT(dni: dni, sexo: sexo);
      _controllers['CUIL']!.text = cuilObtenido;
    }
  }
  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }
  Widget _buildTextFields(String title, Map<String, dynamic> data) {
    return Card(
      margin: const EdgeInsets.all(10),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            ...data.entries.map((entry) {
              if (entry.key == 'urlImagenFrenteDNI' ||
                  entry.key == 'urlImagenDorsoDNI') {
                return SizedBox.shrink();
              }
              final claves = entry.key.toLowerCase();
              final controller = _controllers[entry.key];
              switch (claves) {
                case 'fecha de nacimiento' ||
                      'fecha de emisión' ||
                      'fecha de vencimiento':
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: TextfieldWidget.fecha(
                      onSubmitted: (valor) {
                        if (controller != null) {
                          controller.text = valor;
                        }
                      },
                      labelTitulo: entry.key,
                      controller: controller,
                    ),
                  );
                case 'sexo':
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: DropdowSeleccionWidget(
                        campoRequerido: true,
                        labelTitulo: entry.key,
                        idItemSeleccion: controller?.text ?? '',
                        lstItems: [
                          ItemModel(idItem: 'M', descripcionItem: 'Masculino'),
                          ItemModel(idItem: 'F', descripcionItem: 'Femenino'),
                        ],
                        onSeleccion: (valor) {
                          if (controller != null) {
                            controller.text = valor!.idItem;
                          }
                        }),
                  );
                case 'nacionalidad':
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: FieldSearchWidget(
                        dataCampo: const <String, dynamic>{
                          EnvForm.campoRequerido: true
                        },
                        keyData: EnvironmentApiRest.idServer,
                        campo: campoPais,
                        onChanged: (value) {
                          campoPais = campoPais.copyWith(valor: value?.idItem);
                        }),
                  );
                default:
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: TextfieldWidget.texto(
                      rightWidget: WidgetMarcaObligatorio(
                        obligatorio: esRequerido(entry.key),
                      ),
                      labelTitulo:
                          entry.key == 'Trámite N' ? 'Trámite N°' : entry.key,
                      controller: controller,
                      onChanged: (p0) {
                        if (controller != null) {
                          controller.text = p0;
                        }
                      },
                    ),
                  );
              }
            })
          ],
        ),
      ),
    );
  }
  bool esRequerido(String clave) {
    return clave == 'Trámite N' ||
        clave == 'Ejemplar' ||
        clave == 'Nombre' ||
        clave == 'Documento' ||
        clave == 'CUIL' ||
        clave == 'DOMICILIO' ||
        clave == 'Apellido';
  }
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RegistroBloc, RegistroState>(
      builder: (context, stateRegistro) {
        return Stack(
          alignment: Alignment.center,
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 50),
              child: Column(
                children: [
                  _buildTextFields(
                    "Datos del Frente",
                    {
                      ..._defaultDatosFrente,
                      ...widget.mapDatosDNI[Environment.textoFrenteDNI] ?? {}
                    },
                  ),
                  _buildTextFields(
                    "Datos del Dorso",
                    {
                      ..._defaultDatosDorso,
                      ...widget.mapDatosDNI[Environment.textoDorsoDNI] ?? {}
                    },
                  ),
                ],
              ),
            ),
            Positioned(
              bottom: 5,
              child: CustomButton(
                isWorking: stateRegistro.isWorking,
                textoBoton: 'Continuar',
                onPressed: _onPressedBtnContinuar,
              ),
            ),
          ],
        );
      },
    );
  }
  void _onPressedBtnContinuar() async {
    try {
      final cuit = _controllers['CUIL']?.text ?? '';
      Map<String, dynamic> textoFrente = {
        ..._defaultDatosFrente,
        ...widget.mapDatosDNI[Environment.textoFrenteDNI] ?? {}
      };
      Map<String, dynamic> textoDorso = {
        ..._defaultDatosDorso,
        ...widget.mapDatosDNI[Environment.textoDorsoDNI] ?? {}
      };
      final updatedTextoFrente = textoFrente.map(
          (key, value) => MapEntry(key, '${_controllers[key]?.text ?? value}'));
      final updatedTextoDorso = textoDorso.map(
          (key, value) => MapEntry(key, '${_controllers[key]?.text ?? value}'));
      final updatedMapDatosDNI = {
        ...widget.mapDatosDNI,
        Environment.textoFrenteDNI: updatedTextoFrente,
        Environment.textoDorsoDNI: updatedTextoDorso,
      };
      context.read<RegistroBloc>().add(OnCargaDataPersonaJuridica(
          cuit: cuit.replaceAll('-', ''),
          responseValdiacionDocumento: updatedMapDatosDNI,
          dataUrlImagenes: widget.reconocimientoState.dataUrlImagenes));
    } catch (error, stackTrace) {
      await Sentry.captureException(
          'error  el contenido de documento es: ${widget.mapDatosDNI}, las url de imagen posee ${widget.reconocimientoState.dataUrlImagenes}',
          stackTrace: stackTrace);
    }
  }
}
