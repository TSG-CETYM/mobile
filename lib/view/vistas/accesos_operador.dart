import 'package:flutter/material.dart';
import 'package:yerba_mate_app/bloc/navegacion/navegacion_bloc.dart';
import 'package:yerba_mate_app/router/go_router.dart';
import 'package:yerba_mate_app/widgets/card_acceso_apartados.dart';
class DatosOperador extends StatelessWidget {
  const DatosOperador({super.key});
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          PodcastCard(
            title: 'Planta de procesamiento',
            subtitle: 'Gestioná los datos y configuraciones de las plantas',
            isPerfilHabilitado: true,
            onTap: () => context.customGo(
              Gorouter.adminPlantaProcesamiento,
              extra: (VistasApp.plantaProcesamiento.coleccion, ''),
            ),
            iconData: Icons.precision_manufacturing_outlined,
          ),
          PodcastCard(
            title: 'Depósito',
            subtitle:
                'Administrá la información y ubicación de los depósitos donde se almacenan los productos',
            isPerfilHabilitado: true,
            onTap: () => context.customGo(
              Gorouter.adminDeposito,
              extra: (VistasApp.deposito.coleccion, ''),
            ),
            iconData: Icons.inventory_2_outlined,
          ),
        ],
      ),
    );
  }
}
