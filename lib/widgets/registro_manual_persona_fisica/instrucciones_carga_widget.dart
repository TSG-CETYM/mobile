import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_tflite_mobile/bloc/reconocimiento/reconocimiento_bloc.dart';
import 'package:flutter_tflite_mobile/widget/btn_siguiente.dart';
class SolicitudDocumento extends StatelessWidget {
  const SolicitudDocumento({
    super.key,
    required this.titulo,
    required this.urlImagen,
    required this.onTap,
  });
  final String titulo;
  final String urlImagen;
  final Function() onTap;
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ReconocimientoBloc, ReconocimientoState>(
      builder: (context, state) {
        return Container(
          padding: EdgeInsets.symmetric(horizontal: 7, vertical: 10),
          color: Theme.of(context).scaffoldBackgroundColor,
          child: Column(
            children: [
              const Spacer(),
              Text('Instrucciones:',
                  style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 5),
              FittedBox(
                child: Text(
                  titulo,
                  style: Theme.of(context)
                      .textTheme
                      .headlineMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
              ),
              Image.asset(urlImagen),
              const SizedBox(height: 15),
              BtnSiguiente(
                isLoading: state.isWorking,
                onPressed: onTap,
                texto: 'Siguiente',
              ),
              const Spacer()
            ],
          ),
        );
      },
    );
  }
}
