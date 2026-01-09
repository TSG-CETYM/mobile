part of 'navegacion_bloc.dart';
extension NavegacionFunc on NavegacionBloc {
  static const String home = '#home#';
  static List<RouteModel> rutaDefecto(bool usuarioEnATM) => [
        RouteGroup(id: 'cosecha', titulo: 'Cosecha', icono: Icons.eco, views: [
          RouteItem(
            id: VistasApp.cosechaProductor.idFormulario,
            titulo: 'Cosecha HV',
            descripcion: 'Cosecha',
            path: Gorouter.datosCosecha,
            icono: Icons.heart_broken,
          ),
        ]),
        RouteGroup(
            id: 'Procesos',
            titulo: 'Procesos',
            icono: Icons.factory_outlined,
            views: [
              RouteItem(
                id: VistasApp.pesajeBascula.idFormulario,
                titulo: 'Báscula',
                descripcion: 'Pesaje en báscula',
                path: Gorouter.adminPesajeBascula,
                icono: Icons.heart_broken,
              ),
              RouteItem(
                id: 'historialRegistroPesajeBascula',
                titulo: 'Historial Báscula',
                descripcion: 'Historial de pesajes en báscula',
                path: Gorouter.historialRegistroPesajeBascula,
                icono: Icons.heart_broken,
              ),
              RouteItem(
                id: 'tipoPesaje',
                titulo: 'Pesaje',
                descripcion: 'Pesaje de hoja verde',
                path: Gorouter.seleccionTipoPesaje,
                icono: Icons.heart_broken,
              ),
              RouteItem(
                id: VistasApp.filtroParaSapecadoSecadoCanchado.idFormulario,
                titulo: 'Pasaje a Yerba Mate Canchada',
                descripcion: 'Sapeco Secado Canchado de hoja verde',
                path: Gorouter.loteHojaVerdeSapecadoSecadoCanchado,
                icono: Icons.heart_broken,
              ),
              RouteItem(
                id: VistasApp.secaderoInicio.idFormulario,
                path: Gorouter.seleccionLstPesajes,
                titulo: 'Estacionamiento inicio',
                descripcion: 'Estacionamiento inicio',
              ),
              RouteItem(
                id: VistasApp.busquedaEstacionamientoInicio.idFormulario,
                path: Gorouter.seleccionEstacionamientoInicio,
                titulo: 'Estacionamiento fin',
                descripcion: 'Estacionamiento fin',
              ),
              RouteItem(
                id: VistasApp.filtroParaMolienda.idFormulario,
                path: Gorouter.filtroParaMolienda,
                titulo: 'Molienda',
                descripcion: 'Molienda',
              ),
              RouteItem(
                id: VistasApp.filtroParaEnvasado.idFormulario,
                path: Gorouter.filtroParaEnvasado,
                titulo: 'Envasado',
                descripcion: 'Envasado',
              ),
            ]),
        if (usuarioEnATM)
          RouteGroup(
            id: 'transferencia',
            titulo: 'Transferir',
            icono: Icons.swap_horiz,
            views: [
              RouteItem(
                id: VistasApp.filtroParaTransferenciaAdministrador.idFormulario,
                path: Gorouter.listaTransaccionesATransferir,
                titulo: 'Transferencia administrador',
                descripcion: 'Transferencia administrador',
              ),
              RouteItem(
                id: VistasApp.filtroParaTransferenciaPropietario.idFormulario,
                path: Gorouter.listaTransaccionesATransferirPropietario,
                titulo: 'Transferir Lotes de Yerba',
                descripcion: 'Transferir Lotes de Yerba',
              ),
            ],
          ),
        if (usuarioEnATM)
          RouteGroup(
              id: 'liquidacion',
              titulo: 'Liquidación',
              icono: Icons.assignment_add,
              views: [
                RouteItem(
                  id: Gorouter.listaTransaccionVenta,
                  titulo: 'Transacciones',
                  descripcion: 'Transacciones',
                  path: Gorouter.listaTransaccionVenta,
                ),
                RouteItem(
                  id: VistasApp.liquidacion.idFormulario,
                  titulo: 'Liquidación',
                  descripcion: 'Liquidación',
                  path: Gorouter.adminLiquidacion,
                  icono: Icons.heart_broken,
                ),
                RouteItem(
                  id: VistasApp.misLotesHV.idFormulario,
                  titulo: 'Mis Liquidaciones',
                  descripcion: 'Mis liquidaciones',
                  path: Gorouter.misLiquidaciones,
                  icono: Icons.heart_broken,
                ),
              ]),
        RouteGroup(
            id: 'misAuditorias',
            titulo: 'Auditorias',
            icono: Icons.person_search_outlined,
            views: [
              RouteItem(
                id: Gorouter.misAuditorias,
                titulo: 'Mis Auditorias',
                descripcion: 'Estado de auditorias realizadas',
                path: Gorouter.misAuditorias,
              ),
            ]),
        RouteGroup(
            id: 'soporte',
            titulo: 'Soporte',
            icono: Icons.contact_support_outlined,
            views: [
              RouteItem(
                id: Gorouter.contactoSoporte,
                titulo: 'Soporte',
                descripcion: 'Soporte para consultas y asistencia',
                path: Gorouter.contactoSoporte,
                icono: Icons.phone_android,
              ),
            ]),
        RouteGroup(
            id: 'acercaDe',
            titulo: 'Acerca de',
            icono: Icons.info,
            views: [
              RouteItem(
                id: Gorouter.informacionApp,
                titulo: 'Info. de la Aplicación',
                descripcion: 'Información de la aplicación',
                path: Gorouter.informacionApp,
                icono: Icons.info_outline,
              ),
            ]),
      ];
}
