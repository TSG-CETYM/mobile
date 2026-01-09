import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:flutter_utils_providers/flutter_utils_providers.dart';
import 'package:yerba_mate_app/bloc/mis_auditorias/mis_auditorias_bloc.dart';
import 'package:yerba_mate_app/utils/utils_ui.dart';
class EstadoAuditoriaBoton extends StatefulWidget {
  final Function()? onTap;
  final Map<String, dynamic> data;
  const EstadoAuditoriaBoton({super.key, this.onTap, required this.data});
  @override
  State<EstadoAuditoriaBoton> createState() => _EstadoAuditoriaBotonState();
}
class _EstadoAuditoriaBotonState extends State<EstadoAuditoriaBoton> {
  bool _isHover = false;
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MisAuditoriasBloc, MisAuditoriasState>(
      builder: (context, state) {
        return MouseRegion(
          onEnter: (_) => setState(() => _isHover = true),
          onExit: (_) => setState(() => _isHover = false),
          child: Tooltip(
            message: obtenerDescripcionEstado(),
            child: AnimatedScale(
              duration: const Duration(milliseconds: 200),
              scale: _isHover ? 1.3 : 1,
              curve: Curves.easeInOut,
              child: InkWell(
                onTap: widget.onTap,
                child: Icon(
                  Icons.eco_outlined,
                  size: 30,
                  color: UtilsUi.determinaColorSegunEstado(
                      estadoRegistro: valorEstado()),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
  String valorEstado() {
    String valorEstado = FlutterUtilsProvider.determinaValorCampo(
            [EnvironmentApiRest.estado], widget.data) ??
        '';
    return valorEstado;
  }
  EstadoRegistro _obtenerEstadoRegistro() {
    final raw = valorEstado();
    return EstadoRegistro.fromString(raw);
  }
  String obtenerDescripcionEstado() => _obtenerEstadoRegistro().descripcion;
}
