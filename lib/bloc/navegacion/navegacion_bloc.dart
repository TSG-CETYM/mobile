import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:flutter_utils_providers/flutter_utils_providers.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:yerba_mate_app/global/environment.dart';
import 'package:yerba_mate_app/router/go_router.dart';
import 'package:yerba_mate_app/router/go_router_model.dart';
part 'navegacion_event.dart';
part 'navegacion_state.dart';
part 'navegacion_func.dart';
enum VistasApp {
  cosechaProductor('6798cc772997a3f9fd1ea695', 'transaccion'),
  cosechaSecadero('6798cfdc2997a3f9fd1ea698', 'transaccion'),
  cosechaPrestador('6798d65f2997a3f9fd1ea69d', 'transaccion'),
  misLotesHV('idMisLotesHV', ''),
  transaccionVenta('idTransaccionVenta', ''),
  filtroParaSapecadoSecadoCanchado('679a4cae49c0ff9cdb9f1c32', 'transaccion'),
  sapecadoHumedadAlcanzada('679e195f019fd47c15efa63d', 'transaccion'),
  pesajeSecadero('679a4bac49c0ff9cdb9f1c30', 'transaccion'),
  pesajeFicha('679e0843019fd47c15efa63b', 'transaccion'),
  produccionPrimaria('6787f6458fc7ea3baecc61eb', 'produccionPrimaria'),
  partidaInmobiliaria('678816668fc7ea3baecc61f2', 'partidaInmobiliaria'),
  plantaProcesamiento('678957a95bb53ac42ee248d7', 'plantaProcesamiento'),
  deposito('678a694bbb7f986bf1ee4ba4', 'deposito'),
  ddjjProductorPrimario('6787f9008fc7ea3baecc61ed', 'estimacionProduccion'),
  secaderoInicio('67a5ea558d6c54aed4fe2be0', 'transaccion'),
  datosHumedadSecadero('67a5eb068d6c54aed4fe2be2', 'transaccion'),
  busquedaEstacionamientoInicio('67aa0e8531db6700bcd24944', 'transaccion'),
  datosEstacionamientoFin('67aa10a031db6700bcd24947', 'transaccion'),
  filtroParaMolienda('67ab591031db6700bcd24988', 'transaccion'),
  datosMolienda('67ab59fd31db6700bcd2498a', 'transaccion'),
  filtroParaEnvasado('67ab5aa231db6700bcd2498d', 'transaccion'),
  datosEnvasado('67ab5b3731db6700bcd2498f', 'transaccion'),
  filtroParaTransferenciaAdministrador(
      '67b4848a32439a45b3bd184e', 'transaccion'),
  datosTransferenciaAdministrador('67b4852332439a45b3bd1852', 'transaccion'),
  filtroParaTransferenciaPropietario('67b4848a32439a45b3bd184e', 'transaccion'),
  datosTransferenciaPropietario('67b5bdb8c423d0213ca7e6fe', 'transaccion'),
  liquidacion('67ced34b5abca6d2a88f29f5', 'liquidacion'),
  datosPerfilUsuario('680a666ffc1720e638053fb5', 'usuario'),
  pesajeBascula(
      '689b46e3d5e4836bfeb53022', Environment.coleccionRegistroPesaje),
  estableceTara(
      '68a4734dd5e4836bfeb53037', Environment.coleccionRegistroPesaje),
  defaultValue('', '');
  final String idFormulario;
  final String coleccion;
  const VistasApp(this.idFormulario, this.coleccion);
}
class NavegacionBloc extends Bloc<NavegacionEvent, NavegacionState> {
  static const String onSeleccionaRuta = 'onSeleccionaRuta';
  static const String onInitNavegacion = 'onInitNavegacion';
  static const String onSeleccionaGrupo = 'onSeleccionaGrupo';
  NavegacionBloc() : super(NavegacionState()) {
    on<OnInitNavegacion>(onInizializaNavegacion);
    on<OnSeleccionaRuta>(_onSeleccionaRuta);
    on<OnSeleccionaGrupo>(_onSeleccionaGrupo);
  }
  Future<void> onInizializaNavegacion(
      OnInitNavegacion event, Emitter<NavegacionState> emit) async {
    emit(state.copyWith(isWorking: true, accion: onInitNavegacion, error: ''));
    try {
      List<RouteModel> menu = [];
      final usuarioEnAtm = FlutterUtilsProvider.determinaValorCampo(
          [EnvironmentApiRest.data, 'usuarioEnATM'], event.usuario);
      final enAtm = usuarioEnAtm == 'S';
      menu = [...NavegacionFunc.rutaDefecto(enAtm)];
      emit(state.copyWith(
        usuarioEnATM: enAtm,
        accion: onInitNavegacion,
        menu: menu,
      ));
    } catch (error, stackTrace) {
      await Sentry.captureException(error, stackTrace: stackTrace);
      emit(state.copyWith(accion: onInitNavegacion, error: error.toString()));
    } finally {
      emit(state.copyWith(isWorking: false, accion: onInitNavegacion));
    }
  }
  Future<void> _onSeleccionaRuta(
      OnSeleccionaRuta event, Emitter<NavegacionState> emit) async {
    emit(state.copyWith(isWorking: true, accion: onSeleccionaRuta, error: ''));
    try {
      emit(state.copyWith(
          accion: onSeleccionaRuta,
          rutaActual: event.ruta,
          isFichaView: event.isFichaView));
    } catch (error, stackTrace) {
      await Sentry.captureException(error, stackTrace: stackTrace);
      emit(state.copyWith(accion: onSeleccionaRuta, error: error.toString()));
    } finally {
      emit(state.copyWith(isWorking: false, accion: onSeleccionaRuta));
    }
  }
  Future<void> _onSeleccionaGrupo(
      OnSeleccionaGrupo event, Emitter<NavegacionState> emit) async {
    emit(state.copyWith(isWorking: true, accion: onSeleccionaGrupo, error: ''));
    try {
      emit(state.copyWith(accion: onSeleccionaGrupo, grupo: event.grupo));
    } catch (error, stackTrace) {
      await Sentry.captureException(error, stackTrace: stackTrace);
      emit(state.copyWith(accion: onSeleccionaGrupo, error: error.toString()));
    } finally {
      emit(state.copyWith(isWorking: false, accion: onSeleccionaGrupo));
    }
  }
}
