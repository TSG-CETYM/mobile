import 'package:auth_api_rest_mobile/bloc/auth/auth_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_data_cloud_provider/flutter_data_cloud_provider.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:yerba_mate_app/global/environment.dart';
import 'package:yerba_mate_app/widgets/contenedor_lote/contenedor_lote_widget.dart';

final List<Map<String, dynamic>> data = [
  {
    "idServer": "6823e07f17bc07d07622401f",
    "data": {
      "fecha": "2025-05-13T21:13:46.000Z",
      "idVendedor": "682398fb17bc07d076223fdc",
      "producto": "HV",
      "cantidad": "500",
      "precioUnitarioEstablecido": "6000",
      "idVendedor_dynamicValue": "GAMBOA, NICOLAS ALBERTO",
      "cuit_dynamicValue": "23375835789"
    }
  },
  {
    'idServer': '67fe6c8cddedcbddb7f1b71b',
    'data': {
      "cosecha": {
        "idLoteOrigen": "67fe598cffd1621b1cc1571e",
        "idLoteOrigen_dynamicValue": 'Milugar ("Seccion": 0005 - "Lote": 17)',
        "idMetodoCosecha": "678174048fc7ea3baecc6168",
        "idMetodoCosecha_dynamicValue": "manual"
      },
      "idPropietario": "67fe5811ffd1621b1cc156f0",
      "producto": "HV",
      "producto_dynamicValue": "Hoja Verde",
      "cantidad": 100500,
      "idAdministrador": "67fe66bcddedcbddb7f1b6cf",
      "fechaHora": '2025-04-16T09:26:05.000Z',
      "estadoProcesamiento": "CO",
      "estadoProcesamiento_dynamicValue": "Cosecha",
      "fechaElaboracion": '2025-04-16T09:26:05.000Z',
      "idPropietario_dynamicValue": "TROVA, SILVIA ANDREA ",
      "idAdministrador_dynamicValue": "ROBLE SISTEMAS S.R.L. ",
      "pesaje": {"idSecadero_dynamicValue": [], "idDeposito_dynamicValue": []},
      "idPrestadorServicio": "67fe32ac5c0781e4c1499a2b",
      "idPrestadorServicio_dynamicValue": "LACOUR, FEDERICO ALEJANDROO"
    }
  },
  {
    "idServer": "68fe6c8cddedcbddb7f1b71b",
    "data": {
      "estacionamientoFin": {
        "idTipoEstacionado": "6781746e8fc7ea3baecc6180",
        "idTipoEstacionado_dynamicValue": "natural ",
        "idPlantaEstacionado": "67fe6c8cddedcbddb7f1b71b",
        "idPlantaEstacionado_dynamicValue": "Mi secadero Roble ",
        "idDeposito": "67fe6ce4ddedcbddb7f1b71d",
        "idDeposito_dynamicValue": "Deposito principal"
      },
      "idPropietario": "67ffae42730e19111d8d5a25",
      "producto": "YME",
      "producto_dynamicValue": "Yerba Mate Estacionada",
      "cantidad": 2000,
      "idAdministrador": "67fe66bcddedcbddb7f1b6cf",
      "fechaHora": "2025-05-09T09:45:07.000Z",
      "estadoProcesamiento": "ES",
      "estadoProcesamiento_dynamicValue": "Estacionado",
      "fechaElaboracion": "2025-05-09T09:43:33.000Z",
      "idPropietario_dynamicValue": "ROBLE SISTEMAS S.R.L.",
      "idAdministrador_dynamicValue": "ROBLE SISTEMAS S.R.L.",
    }
  },
  {
    'idServer': '69fe6c8cddedcbddb7f1b71b',
    'data': {
      "estacionamientoInicio": {
        "idPlantaEstacionado": "67fe6c8cddedcbddb7f1b71b",
        "idPlantaEstacionado_dynamicValue": "Mi secadero Roble",
        "idDeposito": "67fe6ce4ddedcbddb7f1b71d",
        "idDeposito_dynamicValue": "Deposito principal"
      },
      "idPropietario": "67fe66bcddedcbddb7f1b6cf",
      "producto": "YMC",
      "producto_dynamicValue": "Yerba Mate Canchada",
      "cantidad": 4000,
      "idAdministrador": "67fe66bcddedcbddb7f1b6cf",
      "fechaHora": "2025-05-09T10:57:57.000Z",
      "estadoProcesamiento": "EI",
      "estadoProcesamiento_dynamicValue": "Estacionamiento Inicio",
      "fechaElaboracion": "2025-05-09T10:56:19.000Z",
      "idPropietario_dynamicValue": "ROBLE SISTEMAS S.R.L.",
      "idAdministrador_dynamicValue": "ROBLE SISTEMAS S.R.L."
    }
  },
  {
    'idServer': '70fe6c8cddedcbddb7f1b71b',
    "data": {
      "sapecadoSecadoCanchado": {
        "idSecadero": "67fe6c8cddedcbddb7f1b71b",
        "idSecadero_dynamicValue": "Mi secadero Roble",
        "idDeposito": "67fe6ce4ddedcbddb7f1b71d",
        "idDeposito_dynamicValue": "Deposito principal"
      },
      "idPropietario": "67fe66bcddedcbddb7f1b6cf",
      "producto": "YMC",
      "producto_dynamicValue": "Yerba Mate Canchada",
      "cantidad": 4000,
      "idAdministrador": "67fe66bcddedcbddb7f1b6cf",
      "fechaHora": "2025-05-09T10:56:19.000Z",
      "estadoProcesamiento": "SE",
      "estadoProcesamiento_dynamicValue": "Sapecado, Secado y Canchado",
      "fechaElaboracion": "2025-05-09T10:56:19.000Z",
      "idPropietario_dynamicValue": "ROBLE SISTEMAS S.R.L.",
      "idAdministrador_dynamicValue": "ROBLE SISTEMAS S.R.L."
    }
  },
  {
    "idServer": "71fe6c8cddedcbddb7f1b71b",
    "data": {
      "pesaje": {
        "idSecadero": "67fe6c8cddedcbddb7f1b71b",
        "idSecadero_dynamicValue": "Mi secadero Roble ",
        "idDeposito": "67fe6ce4ddedcbddb7f1b71d",
        "idDeposito_dynamicValue": "Deposito principal"
      },
      "idPropietario": "67fe66bcddedcbddb7f1b6cf",
      "producto": "HV",
      "producto_dynamicValue": "Hoja Verde",
      "cantidad": 12000,
      "precioUnitario": 200,
      "idAdministrador": "67fe66bcddedcbddb7f1b6cf",
      "fechaHora": "2025-05-09T10:54:22.000Z",
      "estadoProcesamiento": "PE",
      "estadoProcesamiento_dynamicValue": "Pesaje",
      "fechaElaboracion": "2025-05-03T17:30:52.000Z",
      "idPropietario_dynamicValue": "ROBLE SISTEMAS S.R.L.",
      "idAdministrador_dynamicValue": "ROBLE SISTEMAS S.R.L."
    }
  },
];

class TestView extends StatefulWidget {
  const TestView({super.key});

  @override
  State<TestView> createState() => _TestViewState();
}

class _TestViewState extends State<TestView> {
  late String _idAuth;
  int _estadoSeleccion = 0;
  bool isEdit = false;
  final List<Map<String, dynamic>> _lstIds = [];
  void _inicializar() async {
    try {
      final authBloc = context.read<AuthBloc>();
      _idAuth = authBloc.state.idColeccionAuth;
    } catch (e) {
      CloudDb.logDebug('Error al inicializar: $e');
      // Manejo de error si falla la inicialización
    }
  }

  @override
  void initState() {
    _inicializar();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
      builder: (context, stateUi) {
        return LayoutBuilder(builder: (context, constrains) {
          return Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: Colors.white,
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () {
                      setState(() {
                        isEdit = true;
                        _toggleSeleccion();
                      });
                    },
                    child: Text(
                      Environment.literalSeleccion[_estadoSeleccion],
                      style: TextStyle(fontSize: 18),
                    ),
                  ),
                  SizedBox(
                    height: 10,
                  ),
                  Wrap(
                    spacing:
                        Environment.spacing, // Espaciado horizontal entre ítems
                    runSpacing: Environment
                        .runSpacing, // Espaciado vertical entre filas
                    children: [
                      ...data.map((e) {
                        return SizedBox(
                          width: Environment.itemsPorFila(constrains, stateUi),
                          child: ContenedorLoteWidget(
                            idAuth: _idAuth,
                            edicionActivada: (_estadoSeleccion > 0),
                            visualizarPlantaIndustrial: true,
                            data: e,
                            listaIdCantidadParaTransferenciaAdministradador:
                                _lstIds,
                            onTap: _actualizarData,
                            onElimina: _eliminarElemento,
                            onAnulaLoteInServer: null,
                          ),
                        );
                      }),
                    ],
                  ),
                  ..._lstIds.map((e) => Text('$e'))
                ],
              ),
            ),
          );
        });
      },
    );
  }

  void _toggleSeleccion() {
    setState(() {
      _estadoSeleccion++;
      if (_estadoSeleccion > 2) _estadoSeleccion = 0;

      if (_estadoSeleccion == 1) {
        _lstIds.clear();
        _lstIds.addAll(data.map((e) {
          return {
            Environment.transferenciaIdTransaccion:
                e[EnvironmentApiRest.idServer],
            'cantidad': e[EnvironmentApiRest.data]
                [Environment.transaccionKeyCantidad]
          };
        }).toList());
      } else {
        _lstIds.clear();
      }
    });
  }

  void _eliminarElemento(String id) {
    if (!mounted) return;

    setState(() {
      _lstIds.removeWhere(
          (element) => element[Environment.transferenciaIdTransaccion] == id);
    });
  }

  void _actualizarData(Map<String, dynamic> data) {
    if (!mounted) return;

    final transferenciaId = data[Environment.transferenciaIdTransaccion];
    if (transferenciaId == null) return;

    setState(() {
      // Buscar si ya existe el elemento
      final index = _lstIds.indexWhere(
          (e) => e[Environment.transferenciaIdTransaccion] == transferenciaId);

      if (index >= 0) {
        // Actualizar elemento existente
        _lstIds[index] = Map<String, dynamic>.from(data);
      } else {
        // Agregar nuevo elemento
        _lstIds.add(Map<String, dynamic>.from(data));
      }
    });
  }
}
