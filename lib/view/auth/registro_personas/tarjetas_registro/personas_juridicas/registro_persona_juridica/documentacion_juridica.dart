import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:view_ui_flutter/widgets/widgets.dart';
import 'package:yerba_mate_app/bloc/registro/registro_bloc.dart';
import 'package:yerba_mate_app/global/theme.dart';
import 'package:yerba_mate_app/widgets/buttons/btn_siguiente.dart';
import 'package:yerba_mate_app/widgets/vista_base_registro_mobile.dart';
class DocumentacionJuridica extends StatelessWidget {
  final Function() onPressed;
  const DocumentacionJuridica({super.key, required this.onPressed});
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RegistroBloc, RegistroState>(
      builder: (context, state) {
        return LayoutBuilder(builder: (context, constraints) {
          return VistaBaseRegistroMobile(
            titulo: 'Paso 2°: Documentación',
            children: [
              if (state.documentos.isEmpty)
                ..._buildCargaDeArchivos(context)
              else
                ..._buildPrevisualizacionArchivo(
                    constraints: constraints, documento: state.documentos)
            ],
          );
        });
      },
    );
  }
  List<Widget> _buildPrevisualizacionArchivo(
          {required BoxConstraints constraints,
          required Map<String, dynamic> documento}) =>
      [
        Card(
          child: Container(
            height: constraints.maxHeight * 0.35,
            width: constraints.maxWidth * 0.5,
            padding: const EdgeInsets.all(10),
            color: Colors.black12,
            child: Stack(
              children: [
                Column(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(5),
                        child: Container(
                          color: Colors.grey,
                        ),
                      ),
                    ),
                    SizedBox(height: 3),
                    Row(
                      children: [
                        Flexible(
                            child: TextWidget.textSmall(
                          texto: _nombreDelArchivo(
                              keyDocumento: documento.keys.last),
                          maxlineas: 2,
                        )),
                      ],
                    )
                  ],
                ),
              ],
            ),
          ),
        ),
        Spacer(),
        Align(
            alignment: Alignment.bottomRight,
            child: BtnSiguiente(
              onPressed: onPressed,
            ))
      ];
  String _nombreDelArchivo({required String keyDocumento}) {
    final List<String> nombreArchivo = keyDocumento.split('/');
    return nombreArchivo.last;
  }
  List<Widget> _buildCargaDeArchivos(BuildContext context) => [
        Spacer(),
        Align(
            alignment: Alignment.center,
            child: FittedBox(
                child: Icon(
              Icons.assignment_add,
              size: 150,
              color: Colors.black12,
            ))),
        Spacer(),
        Align(
          alignment: Alignment.centerRight,
          child: FloatingActionButton(
            backgroundColor: ThemeCDM.colorPrimario,
            onPressed: () =>
                context.read<RegistroBloc>().add(OnAdjuntaDocumentacion()),
            child:
                SizedBox.square(dimension: 170, child: const Icon(Icons.add)),
          ),
        )
      ];
}
