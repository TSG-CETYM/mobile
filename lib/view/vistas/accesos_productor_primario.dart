import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:yerba_mate_app/bloc/mis_documentos/mis_documentos_bloc.dart';
import 'package:yerba_mate_app/bloc/navegacion/navegacion_bloc.dart';
import 'package:yerba_mate_app/init_config.dart';
import 'package:yerba_mate_app/router/go_router.dart';
import 'package:yerba_mate_app/widgets/card_acceso_apartados.dart';
class DatosProductosPrimarios extends StatelessWidget {
  const DatosProductosPrimarios({super.key, required this.initConfig});
  final InitConfig initConfig;
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: BlocBuilder<NavegacionBloc, NavegacionState>(
        builder: (context, state) {
          return Column(
            children: [
              PodcastCard(
                title: 'Partida Inmobiliaria',
                subtitle:
                    'Consulte y registre los datos catastrales del inmueble asociado a la producción',
                isPerfilHabilitado: true,
                iconData: Icons.location_city_outlined,
                onTap: () => context.customGo(Gorouter.adminPartidaInmobiliaria,
                    extra: (VistasApp.partidaInmobiliaria.coleccion, '')),
              ),
              PodcastCard(
                title: 'Producción primaria',
                subtitle:
                    'Ingrese y gestione la información vinculada a la actividad productiva',
                isPerfilHabilitado: true,
                iconData: Icons.agriculture,
                onTap: () => context.customGo(Gorouter.adminProduccionPrimaria,
                    extra: (VistasApp.produccionPrimaria.coleccion, '')),
              ),
              if (state.usuarioEnATM) ...{
                PodcastCard(
                  title: 'Generacion de certificado tipo A ',
                  subtitle:
                      'Generacion de certificado tipo A para la actividad productiva',
                  isPerfilHabilitado: true,
                  iconData: Icons.description_outlined,
                  onTap: () => context.customGo(Gorouter.adminCertificadoTipoA),
                ),
                PodcastCard(
                  title: 'Estimación de producción anual',
                  subtitle:
                      'Registre la proyección anual de producción, detallando insumos utilizados, prácticas de cultivo y el volumen estimado a obtener',
                  isPerfilHabilitado: true,
                  iconData: Icons.assessment_outlined,
                  onTap: () => context.customGo(
                      Gorouter.adminDDJJProductorPrimario,
                      extra: (VistasApp.ddjjProductorPrimario.coleccion, '')),
                )
              },
              BlocListener<MisDocumentosBloc, MisDocumentosState>(
                listenWhen: (previous, current) => !current.isWorking,
                listener: (context, state) {
                  if (state.accion ==
                      MisDocumentosBloc.blocOnInitMisDocumentos) {
                    context.read<MisDocumentosBloc>().add(
                        OnObtienerMisDocumentos(
                            operador: OperadorLogicoMongo.and, params: {}));
                    context.customGo(Gorouter.documentosPDF);
                  }
                },
                child: PodcastCard(
                    title: 'Documentos',
                    subtitle:
                        'Consulte la documentación respaldatoria vinculada a su actividad como productor primario',
                    isPerfilHabilitado: true,
                    iconData: Icons.description_outlined,
                    onTap: () {
                      context
                          .read<MisDocumentosBloc>()
                          .add(OnInitMisDocumentos());
                    }),
              ),
            ],
          );
        },
      ),
    );
  }
}
