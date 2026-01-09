import 'package:auth_api_rest_mobile/bloc/auth/auth_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yerba_mate_app/bloc/liquidacion/liquidacion_bloc.dart';
import 'package:yerba_mate_app/bloc/navegacion/navegacion_bloc.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/envasado/envasado_bloc.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/estacionamiento_ymc_fin_bloc/estacionamiento_ymc_fin_bloc.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/estacionamiento_ymc_inicio_bloc/estacionamiento_ymc_inicio_bloc.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/molienda/molienda_bloc.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/pesaje_hv/pesaje_hv_bloc.dart';
import 'package:yerba_mate_app/bloc/procesos_industriales/sapeco_secado_canchado_bloc/sapeco_secado_canchado_bloc.dart';
import 'package:yerba_mate_app/bloc/transferencia_administrador_propietario/transferencia_administrador_propietario_bloc.dart';
import 'package:yerba_mate_app/router/go_router.dart';
import 'package:yerba_mate_app/widgets/mas_opciones_view.dart';
class ProcesosIndustrialesView extends StatelessWidget {
  const ProcesosIndustrialesView({super.key});
  @override
  Widget build(BuildContext context) {
    final usuarioAuth = context.read<AuthBloc>().state.usuarioAuth;
    return BlocBuilder<NavegacionBloc, NavegacionState>(
      builder: (context, state) {
        final sections = [
          Section(
            sectionTitle: 'COSECHA HV',
            items: [
              SectionItem(
                icon: Icons.eco_outlined,
                title: 'Cosecha',
                onTap: () => context.customGo(Gorouter.datosCosecha),
                perfilesHabilitados: ['PP', 'PS', 'SE'],
              ),
            ],
          ),
          Section(
            sectionTitle: 'PROCESOS',
            items: [
              SectionItem(
                icon: Icons.grass_rounded,
                title: 'Pesaje',
                onTap: () {
                  context.read<PesajeHvBloc>().add(
                    OnNuevoPesajeHv(usuarioAuth: usuarioAuth),
                  );
                  context.customGo(Gorouter.seleccionTipoPesaje);
                },
                perfilesHabilitados: ['SE'],
              ),
              SectionItem(
                icon: Icons.grass_rounded,
                title: 'Pasaje a Yerba Mate Canchada',
                onTap: () {
                  context.read<SapecoSecadoCanchadoBloc>().add(
                    OnInitSapecoSecadoCanchado(),
                  );
                  context.customGo(
                    Gorouter.loteHojaVerdeSapecadoSecadoCanchado,
                  );
                },
                perfilesHabilitados: ['SE'],
              ),
              SectionItem(
                icon: Icons.factory_outlined,
                title: 'Estacionamiento inicio',
                onTap: () {
                  context.read<EstacionamientoYmcInicioBloc>().add(
                    OnInitEstacionamientoYmcInicio(),
                  );
                  context.customGo(Gorouter.seleccionLstPesajes);
                },
                perfilesHabilitados: ['ES'],
              ),
              SectionItem(
                icon: Icons.factory_outlined,
                title: 'Estacionamiento fin',
                onTap: () {
                  context.read<EstacionamientoYmcFinBloc>().add(
                    OnInitEstacionamientoYmcFin(),
                  );
                  context.customGo(Gorouter.seleccionEstacionamientoInicio);
                },
                perfilesHabilitados: ['ES'],
              ),
              SectionItem(
                icon: Icons.wind_power_rounded,
                title: 'Molienda',
                onTap: () {
                  context.read<MoliendaBloc>().add(OnInitMolienda());
                  context.customGo(Gorouter.filtroParaMolienda);
                },
                perfilesHabilitados: ['MO'],
              ),
              SectionItem(
                icon: Icons.inventory_2_rounded,
                title: 'Envasado/Fraccionado',
                onTap: () {
                  context.read<EnvasadoBloc>().add(OnInitEnvasado());
                  context.customGo(Gorouter.filtroParaEnvasado);
                },
                perfilesHabilitados: ['FR'],
              ),
            ],
          ),
          if (state.usuarioEnATM)
            Section(
              sectionTitle: 'LIQUIDACION',
              items: [
                SectionItem(
                  icon: Icons.sell_outlined,
                  title: 'Transacciones',
                  onTap: () {
                    context.read<LiquidacionBloc>().add(
                      OnInitLiquidacion(usuarioAuth),
                    );
                    context.customGo(Gorouter.listaTransaccionVenta);
                  },
                  perfilesHabilitados: [
                    'PO',
                    'PS',
                    'AC',
                    'CO',
                    'SE',
                    'ES',
                    'MO',
                    'FR',
                  ],
                ),
                SectionItem(
                  icon: Icons.request_page_outlined,
                  title: 'Liquidación',
                  onTap: () {
                    context.read<LiquidacionBloc>().add(
                      OnInitLiquidacion(usuarioAuth),
                    );
                    context.customGo(
                      Gorouter.adminLiquidacion,
                      extra: (VistasApp.liquidacion.coleccion, ''),
                    );
                  },
                  perfilesHabilitados: [
                    'PO',
                    'PS',
                    'AC',
                    'CO',
                    'SE',
                    'ES',
                    'MO',
                    'FR',
                  ],
                ),
              ],
            ),
          if (state.usuarioEnATM)
            Section(
              sectionTitle: 'TRANSFERIR',
              items: [
                SectionItem(
                  icon: Icons.swap_horiz,
                  title: 'Transferencia administrador',
                  onTap: () {
                    context.read<TransferenciaAdministradorBloc>().add(
                      OnInitTransferenciaAdministrador(
                        tipoTransferencia: TipoTransferencia.administrador,
                      ),
                    );
                    context.customGo(Gorouter.listaTransaccionesATransferir);
                  },
                  perfilesHabilitados: ['SE', 'MO', 'FR', 'ES'],
                ),
                SectionItem(
                  icon: Icons.swap_horiz,
                  title: 'Transferir Lotes de Yerba',
                  onTap: () {
                    context.read<TransferenciaAdministradorBloc>().add(
                      OnInitTransferenciaAdministrador(
                        tipoTransferencia: TipoTransferencia.propietario,
                      ),
                    );
                    context.customGo(
                      Gorouter.listaTransaccionesATransferirPropietario,
                    );
                  },
                  perfilesHabilitados: ['PP', 'SE', 'MO', 'FR', 'ES', 'CO'],
                ),
              ],
            ),
        ];
        return Column(
          children: [
            Flexible(
              child: CustomSectionList(
                sections: sections,
                dividerColor: Colors.grey.shade300,
              ),
            ),
            SizedBox(height: 95),
          ],
        );
      },
    );
  }
}
