import 'package:flutter_data_cloud_provider/flutter_data_cloud_provider.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:flutter_models_provider/model/campo_esquema_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_utils_providers/flutter_utils_providers.dart';

void main() {
  testWidgets('Counter increments smoke test', (WidgetTester tester) async {
    // ignore: unused_local_variable
    List<String> keys = [
      "lastEmmit",
      "pesaje.idSecadero",
      "pesaje.idDeposito",
      "idPropietario",
      "producto",
      "fechaHora",
      "cosecha.idPrestadorServicio",
      "cosecha.idMetodoCosecha",
      "cosecha.idLoteOrigen",
      "cantidad",
      "precioUnitario",
      "idAdministrador",
    ];
    Map<String, dynamic> data = {
      "cosecha": {
        "idLoteOrigen": "",
        "ubicacionGeo": [],
        "idPrestadorServicio": "",
        "idMetodoCosecha": "",
        "idLoteOrigen_dynamicValue": "",
        "idPrestadorServicio_dynamicValue": "",
        "idMetodoCosecha_dynamicValue": ""
      },
      "firma": {},
      "idPropietario": "677fda13d7b467136663864",
      "producto": "HV",
      "idPropietario_dynamicValue": "Global Administrator",
      "producto_dynamicValue": "Hoja Verde",
    };
    Map<String, dynamic> streamCampoValueMap = {
      "pesaje.idSecadero": {
        "key": "pesaje.idSecadero",
        "label": "Secadero",
        "mostrarTabla": false,
        "tipoDato": "TipoDato.coleccion",
        "campoColeccion": "plantaProcesamiento",
        "keyDesarrollo": ""
      },
      "pesaje.idDeposito": {
        "key": "pesaje.idDeposito",
        "label": "Deposito",
        "mostrarTabla": false,
        "tipoDato": "TipoDato.coleccion",
        "campoColeccion": "deposito",
        "keyDesarrollo": ""
      },
      "": {
        "key": "",
        "label": "",
        "mostrarTabla": false,
        "tipoDato": "TipoDato.unknown",
        "campoColeccion": "",
        "keyDesarrollo": ""
      },
      "idPropietario": {
        "key": "idPropietario",
        "label": "Propietario",
        "mostrarTabla": true,
        "tipoDato": "TipoDato.coleccion",
        "campoColeccion": "usuario",
        "keyDesarrollo": ""
      },
      "producto": {
        "key": "producto",
        "label": "Producto",
        "mostrarTabla": true,
        "tipoDato": "TipoDato.string",
        "campoColeccion": "",
        "keyDesarrollo": ""
      },
      "fechaHora": {
        "key": "fechaHora",
        "label": "Fecha y hora",
        "mostrarTabla": true,
        "tipoDato": "TipoDato.fechaHora",
        "campoColeccion": "",
        "keyDesarrollo": ""
      },
      "cosecha.idPrestadorServicio": {
        "key": "cosecha.idPrestadorServicio",
        "label": "Prestador de servicios",
        "mostrarTabla": false,
        "tipoDato": "TipoDato.coleccion",
        "campoColeccion": "usuario",
        "keyDesarrollo": ""
      },
      "cosecha.idMetodoCosecha": {
        "key": "cosecha.idMetodoCosecha",
        "label": "Metodo de cosecha",
        "mostrarTabla": false,
        "tipoDato": "TipoDato.coleccion",
        "campoColeccion": "metodoCosecha",
        "keyDesarrollo": ""
      },
      "cosecha.idLoteOrigen": {
        "key": "cosecha.idLoteOrigen",
        "label": "Lote de origen",
        "mostrarTabla": false,
        "tipoDato": "TipoDato.coleccion",
        "campoColeccion": "partidaInmobiliaria",
        "keyDesarrollo": ""
      },
      "cantidad": {
        "key": "cantidad",
        "label": "Cantidad",
        "mostrarTabla": true,
        "tipoDato": "TipoDato.decimal",
        "campoColeccion": "",
        "keyDesarrollo": ""
      },
      "precioUnitario": {
        "key": "precioUnitario",
        "label": "Precio unitario",
        "mostrarTabla": true,
        "tipoDato": "TipoDato.decimal",
        "campoColeccion": "",
        "keyDesarrollo": ""
      },
      "idAdministrador": {
        "key": "idAdministrador",
        "label": "Administrador",
        "mostrarTabla": true,
        "tipoDato": "TipoDato.coleccion",
        "campoColeccion": "usuario",
        "keyDesarrollo": ""
      }
    };
    Map<String, dynamic> esquema = {
      "type": "object",
      "properties": {
        "idPropietario": {
          "type": "string",
          "required": false,
          "mostrarTabla": true,
          "tipoDato": "coleccion",
          "campoColeccion": "usuario",
          "dynamicListValue": {
            "camposClave": ["apellido", "nombre"]
          },
          "label": "Propietario"
        },
        "producto": {
          "type": "string",
          "required": false,
          "mostrarTabla": true,
          "tipoDato": "string",
          "label": "Producto",
          "dynamicListValue": {
            "valoresDeFiltrado": {
              "HV": "Hoja Verde",
              "YMC": "Yerba Mate Canchada",
              "YME": "Yerba Mate Estacionada",
              "YMM": "Yerba Mate Molida",
              "YMF": "Yerba Mate Fraccionada"
            }
          }
        },
        "cantidad": {
          "type": "number",
          "required": false,
          "tipoDato": "decimal",
          "mostrarTabla": true,
          "label": "Cantidad"
        },
        "fraccionUnitaria": {
          "type": "number",
          "required": false,
          "tipoDato": "decimal",
          "mostrarTabla": true,
          "label": "Fraccion unitaria"
        },
        "precioUnitario": {
          "type": "number",
          "required": false,
          "tipoDato": "decimal",
          "label": "Precio unitario",
          "mostrarTabla": true
        },
        "idOrigen": {
          "type": "array",
          "required": false,
          "tipoDato": "lista",
          "label": "Origen",
          "campoColeccion": "transaccion",
          "dynamicListValue": {
            "camposClave": ["idProducto"]
          }
        },
        "idAdministrador": {
          "type": "string",
          "required": false,
          "mostrarTabla": true,
          "tipoDato": "coleccion",
          "campoColeccion": "usuario",
          "dynamicListValue": {
            "camposClave": ["apellido", "nombre"]
          },
          "label": "Administrador"
        },
        "fechaHora": {
          "type": "date",
          "required": false,
          "tipoDato": "fechaHora",
          "mostrarTabla": true,
          "label": "Fecha y hora"
        },
        "cosecha": {
          "type": "object",
          "required": false,
          "properties": {
            "idLoteOrigen": {
              "type": "string",
              "required": true,
              "tipoDato": "coleccion",
              "campoColeccion": "partidaInmobiliaria",
              "dynamicListValue": {
                "camposClave": ["seccion", "lote"]
              },
              "label": "Lote de origen"
            },
            "ubicacionGeo": {
              "type": "array",
              "required": true,
              "tipoDato": "lista"
            },
            "idPrestadorServicio": {
              "type": "string",
              "required": true,
              "tipoDato": "coleccion",
              "campoColeccion": "usuario",
              "dynamicListValue": {
                "camposClave": ["apellido", "nombre"]
              },
              "label": "Prestador de servicios"
            },
            "idMetodoCosecha": {
              "type": "string",
              "required": true,
              "tipoDato": "coleccion",
              "campoColeccion": "metodoCosecha",
              "dynamicListValue": {
                "camposClave": ["descripcion"]
              },
              "label": "Metodo de cosecha"
            }
          }
        },
        "pesaje": {
          "type": "object",
          "required": false,
          "properties": {
            "idSecadero": {
              "type": "string",
              "required": true,
              "tipoDato": "coleccion",
              "campoColeccion": "plantaProcesamiento",
              "dynamicListValue": {
                "camposClave": ["descripcion"]
              },
              "label": "Secadero"
            },
            "idDeposito": {
              "type": "string",
              "required": true,
              "tipoDato": "coleccion",
              "campoColeccion": "deposito",
              "dynamicListValue": {
                "camposClave": ["descripcion"],
                "redexCampo": ""
              },
              "label": "Deposito",
              "paramsConsultaColeccion": [
                {
                  "\$and": [
                    {"estado": "A"},
                    {"data.idPlantaProcesamiento": "~pesaje.idSecadero~"}
                  ]
                }
              ]
            },
            "ubicacionGeo": {
              "type": "array",
              "required": true,
              "tipoDato": "lista"
            }
          }
        },
        "sapecadoSecadoCanchado": {
          "type": "object",
          "required": false,
          "properties": {
            "idSecadero": {
              "type": "string",
              "required": true,
              "tipoDato": "coleccion",
              "campoColeccion": "plantaProcesamiento",
              "dynamicListValue": {
                "camposClave": ["descripcion"]
              },
              "label": "Secadero"
            },
            "idDeposito": {
              "type": "string",
              "required": true,
              "tipoDato": "coleccion",
              "campoColeccion": "deposito",
              "dynamicListValue": {
                "camposClave": ["descripcion"]
              },
              "label": "Deposito",
              "paramsConsultaColeccion": [
                {
                  "\$and": [
                    {"estado": "A"},
                    {
                      "data.idPlantaProcesamiento":
                          "~sapecadoSecadoCanchado.idSecadero~"
                    }
                  ]
                }
              ]
            },
            "ubicacionGeo": {
              "type": "array",
              "required": true,
              "tipoDato": "lista",
              "label": "Ubicacion"
            },
            "humedadAlcanzada": {
              "type": "number",
              "required": true,
              "tipoDato": "decimal",
              "label": "Porcentaje de humedad alcanzada"
            }
          }
        },
        "estacionamientoInicio": {
          "type": "object",
          "required": false,
          "properties": {
            "idPlantaEstacionado": {
              "type": "string",
              "required": true,
              "tipoDato": "coleccion",
              "campoColeccion": "plantaProcesamiento",
              "dynamicListValue": {
                "camposClave": ["descripcion"]
              },
              "label": "Planta de estacionado"
            },
            "idDeposito": {
              "type": "string",
              "required": true,
              "tipoDato": "coleccion",
              "campoColeccion": "deposito",
              "dynamicListValue": {
                "camposClave": ["descripcion"]
              },
              "label": "Deposito"
            },
            "ubicacionGeo": {
              "type": "array",
              "required": true,
              "tipoDato": "lista"
            },
            "humedadInicial": {
              "type": "number",
              "required": true,
              "tipoDato": "decimal",
              "label": "Humedad inicial"
            },
            "fechaInicioEstacionamiento": {
              "type": "date",
              "required": true,
              "label": "Fecha de inicio de estacionamiento"
            }
          }
        },
        "estacionamientoFin": {
          "type": "object",
          "required": false,
          "properties": {
            "fechaFinalizacionEstacionamiento": {
              "type": "date",
              "required": true,
              "label": "Fecha de finalizacion de estacionamiento"
            },
            "idTipoEstacionado": {
              "type": "string",
              "required": true,
              "tipoDato": "coleccion",
              "campoColeccion": "tipoEstacionado",
              "dynamicListValue": {
                "camposClave": ["descripcion"]
              },
              "label": "Tipo de estacionado"
            },
            "periodoEstacionamiento": {
              "type": "number",
              "required": true,
              "tipoDato": "decimal",
              "label": "Periodo de estacionamiento"
            },
            "humedadAdquirida": {
              "type": "number",
              "required": true,
              "tipoDato": "decimal",
              "label": "Humedad adquirida"
            },
            "pesoAdquiridoFraccion": {
              "type": "number",
              "required": true,
              "tipoDato": "decimal",
              "label": "Peso adquirido"
            },
            "idMolino": {
              "type": "string",
              "required": true,
              "tipoDato": "coleccion",
              "campoColeccion": "plantaProcesamiento",
              "dynamicListValue": {
                "camposClave": ["descripcion"]
              },
              "label": "Molino"
            },
            "idDeposito": {
              "type": "string",
              "required": true,
              "tipoDato": "coleccion",
              "campoColeccion": "deposito",
              "dynamicListValue": {
                "camposClave": ["descripcion"]
              },
              "label": "Deposito"
            }
          }
        },
        "molienda": {
          "type": "object",
          "required": false,
          "properties": {
            "idPlantaFraccionadora": {
              "type": "string",
              "required": true,
              "tipoDato": "coleccion",
              "campoColeccion": "plantaProcesamiento",
              "dynamicListValue": {
                "camposClave": ["descripcion"]
              },
              "label": "Planta fraccionadora"
            },
            "idDeposito": {
              "type": "string",
              "required": true,
              "tipoDato": "coleccion",
              "campoColeccion": "deposito",
              "dynamicListValue": {
                "camposClave": ["descripcion"]
              },
              "label": "Deposito"
            },
            "ubicacionGeo": {
              "type": "array",
              "required": true,
              "tipoDato": "lista"
            },
            "idTipoMolienda": {
              "type": "string",
              "required": true,
              "tipoDato": "coleccion",
              "campoColeccion": "tipoMolienda",
              "dynamicListValue": {
                "camposClave": ["descripcion"]
              },
              "label": "Tipo molienda"
            },
            "gradoPulverizacion": {
              "type": "number",
              "required": true,
              "tipoDato": "decimal",
              "label": "Grado pulverizacion"
            },
            "porcentajePalos": {
              "type": "number",
              "required": true,
              "tipoDato": "decimal",
              "label": "Porcentaje de palos"
            },
            "porcentajePolvo": {
              "type": "number",
              "required": true,
              "tipoDato": "decimal",
              "label": "Porcentaje de polvo"
            },
            "mezcla": {
              "type": "arrayObjects",
              "required": true,
              "properties": {
                "id": {
                  "type": "string",
                  "required": true,
                  "functionGenerate": "generaId"
                },
                "estado": {"type": "string", "required": false},
                "porcentaje": {
                  "type": "number",
                  "required": true,
                  "tipoDato": "decimal"
                },
                "descripcion": {"type": "string", "required": true}
              }
            }
          },
          "mostrarTabla": false
        },
        "envasado": {
          "type": "object",
          "required": false,
          "properties": {
            "idPlantaFraccionadora": {
              "type": "string",
              "required": true,
              "tipoDato": "coleccion",
              "campoColeccion": "plantaProcesamiento",
              "dynamicListValue": {
                "camposClave": ["descripcion"]
              },
              "label": "Planta fraccionadora",
              "default": ""
            },
            "idDeposito": {
              "type": "string",
              "required": true,
              "tipoDato": "coleccion",
              "campoColeccion": "deposito",
              "dynamicListValue": {
                "camposClave": ["descripcion"]
              },
              "label": "Deposito"
            },
            "ubicacionGeo": {
              "type": "array",
              "required": true,
              "tipoDato": "lista"
            },
            "idSistemaEnvasado": {
              "type": "string",
              "required": true,
              "tipoDato": "coleccion",
              "campoColeccion": "sistemaEnvasado",
              "dynamicListValue": {
                "camposClave": ["descripcion"]
              },
              "label": "Sistema de envasado"
            },
            "idRecipiente": {
              "type": "string",
              "required": true,
              "tipoDato": "coleccion",
              "campoColeccion": "recipientes",
              "dynamicListValue": {
                "camposClave": ["descripcion"]
              },
              "label": "Recipient"
            },
            "marca": {"type": "string", "required": true}
          }
        },
        "rechazoHV": {
          "type": "object",
          "required": false,
          "properties": {
            "idTransaccion": {
              "type": "string",
              "required": true,
              "tipoDato": "coleccion",
              "campoColeccion": "transaccion",
              "dynamicListValue": {
                "camposClave": ["idProducto"]
              },
              "label": "Transaccion",
              "default": ""
            }
          }
        },
        "firma": {
          "type": "object",
          "required": true,
          "properties": {
            "firmaAutorizada": {"type": "string", "required": false}
          }
        }
      }
    };
    Map<String, CampoEsquema> streamCampoValue = {};
    Map<String, dynamic> streamValue = {
      "lastEmit": "idAdministrador",
      "pesaje.idSecadero": "",
      "pesaje.idDeposito": "",
      "idPropietario": "677fda13d7b467136663864",
      "producto": "HV",
      "fechaHora": "",
      "cosecha.idPrestadorServicio": "",
      "cosecha.idMetodoCosecha": "",
      "cosecha.idLoteOrigen": "",
      "cantidad": 0,
      "precioUnitario": 0,
      "idAdministrador": ""
    };
    streamCampoValueMap.forEach((key, value) {
      streamCampoValue[key] =
          CampoEsquema.fromJson(currentKeyController: key, esquema: value);
    });
    // Se actualiza el mapa [data] utilizando los valores del stream, pero sólo en campos definidos en el esquema.
    actualizarDataDesdeStream(
      data: data,
      esquema: esquema,
      streamValues: streamValue,
    );

    // Se imprime el resultado para verificar la actualización.
    CloudDb.logDebug('$data');
  });
}

/// Actualiza el mapa [data] con los valores contenidos en [streamValues] pero
/// únicamente para aquellos campos que están definidos en el [esquema].
/// La actualización se realiza recorriendo de forma recursiva la estructura
/// anidada del esquema.
///
/// [data]: Mapa de datos original que se desea actualizar.
/// [esquema]: Mapa que define la estructura y validación de los campos.
/// [streamValues]: Mapa de valores provenientes del stream, con claves en formato "dot-separated".
void actualizarDataDesdeStream({
  required Map<String, dynamic> data,
  required Map<String, dynamic> esquema,
  required Map<String, dynamic> streamValues,
}) {
  streamValues.forEach((key, valor) {
    // Se separa la ruta (por ejemplo: "pesaje.idSecadero" → ["pesaje", "idSecadero"])
    List<String> ruta = FlutterUtilsProvider.descomponerKey(key);

    // Sólo se actualiza si la ruta existe en el esquema.
    if (existeKeyEnEsquema(ruta, esquema)) {
      // Se obtiene la definición del campo en el esquema.
      Map<String, dynamic> campoEsquema =
          FlutterUtilsProvider.obtenerEsquemaSegunKey(esquema, ruta);
      final type = TypeEsquema.fromString(campoEsquema['type'] ?? '');
      // Si el campo es de tipo "arrayObjects", se omite la actualización.
      if (type == TypeEsquema.arrayObjects) {
        return;
      }

      // Se actualiza el mapa de datos en la ubicación correspondiente.
      actualizarValorInData(ruta, data, valor);
    }
  });
}

/// Verifica si la ruta definida por la lista de claves [ruta] existe dentro del [esquema].
///
/// Por ejemplo, para ruta = ["cosecha", "idLoteOrigen"], se comprueba que en el esquema
/// exista la propiedad "cosecha" y, dentro de ella, la propiedad "idLoteOrigen".
///
/// Retorna `true` si la ruta existe, o `false` en caso contrario.
bool existeKeyEnEsquema(List<String> ruta, Map<String, dynamic> esquema) {
  Map<String, dynamic>? currentEsquema = esquema;
  for (String part in ruta) {
    if (currentEsquema?['properties'] is Map &&
        currentEsquema!['properties'].containsKey(part)) {
      currentEsquema = currentEsquema['properties'][part];
    } else {
      return false;
    }
  }
  return true;
}

/// Actualiza recursivamente el mapa [data] utilizando la lista de claves [ruta]
/// para ubicar el campo a actualizar, asignándole el [valor] proporcionado.
///
/// Si en el camino no existe la estructura anidada en [data], se crea automáticamente.
///
/// Por ejemplo, para ruta = ["pesaje", "idSecadero"]:
///   - Se recorre el mapa [data] buscando (o creando) la clave "pesaje".
///   - Luego se asigna `data["pesaje"]["idSecadero"] = valor`.
void actualizarValorInData(
    List<String> ruta, Map<String, dynamic> data, dynamic valor) {
  Map<String, dynamic> currentData = data;
  for (int i = 0; i < ruta.length; i++) {
    String key = ruta[i];
    // Si es el último elemento, se asigna el valor.
    if (i == ruta.length - 1) {
      currentData[key] = valor;
    } else {
      // Si la clave no existe o no es un mapa, se crea un mapa vacío.
      if (currentData[key] is! Map<String, dynamic>) {
        currentData[key] = <String, dynamic>{};
      }
      currentData = currentData[key];
    }
  }
}
