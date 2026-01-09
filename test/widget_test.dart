// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'dart:convert';
import 'dart:developer';

import 'package:flutter_data_cloud_provider/flutter_data_cloud_provider.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:flutter_models_provider/model/campo_esquema_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_utils_providers/flutter_utils_providers.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:yerba_mate_app/global/environment.dart';

void main() {
  test('Launch actualizacion', () async {
    final urlActualizacion = 'https://play.google.com/store/apps/details?id=ar.cetym.app.yerba_mate_app';
    final isValidUrl = Uri.tryParse(urlActualizacion)?.isAbsolute ?? false;
    if (!isValidUrl) {
      throw 'La URL de actualización no es válida: $urlActualizacion';
    }
    launchUrl(Uri.parse(urlActualizacion));
  });
  test('data', () {
    final usuarioAuth = null;
    final nombre = usuarioAuth[EnvironmentApiRest.data]
            ?[Environment.usuarioKeyDenominacion] ??
        '';
    CloudDb.logDebug('Nombre: $nombre');
  });
  test('is Working', () {
    final Map<String, bool> doneWorkingAccion = const {
      "blocOnInitMolienda": false,
      "blocOnNuevoMolienda": false,
      "blocOnObtenerMolienda": false,
      "blocOnEstableceIdsOrigenNuevaTransaccionMolienda": false,
      "blocOnValidaMolienda": true,
      "blocOnGuardarMolienda": false,
      "blocOnFinalizaIsWorkingContinuoMolienda": false,
    };
    final isWorking = doneWorkingAccion.values.any((isWorking) => isWorking);
    CloudDb.logDebug('isWorking: $isWorking');
  });
  test('jsonEncode', () {
    final Map<String, dynamic> data = {
      "key1": "valor1",
      "key2": "valor2",
    };
    final Map<String, dynamic> dataUrlImagenes = {
      "url1": "wwww",
      "url2": "http",
    };

    for (final item in dataUrlImagenes.entries) {
      final itemincoded = jsonEncode({item.key: item.value});
      CloudDb.logDebug(itemincoded);
    }
    CloudDb.logDebug('$data');
  });
  test('documento', () {
    final bool cuilObtenido = FlutterUtilsProvider.validarCUIT('20223334440');
    CloudDb.logDebug('CUIL: $cuilObtenido');
  });

  test('parsea FehcaDNI', () {
    String convertirFechaDocumento(String? fecha) {
      ///Si la fecha viene bien no lo formatea
      if (Environment.fullDateRegex.hasMatch(fecha ?? '')) {
        return fecha!;
      }
      if (fecha == null) {
        return '';
      }
      List<String> numeros = [];
      List<String> palabras = [];

      bool esNumero = false;
      bool esLetra = false;
      String bufferActual = '';

      // Recorrer el texto caracter por caracter
      for (int i = 0; i < fecha.length; i++) {
        String caracter = fecha[i];

        // Verificar si es un dígito
        if (RegExp(r'[0-9]').hasMatch(caracter)) {
          // Si estamos procesando letras y cambiamos a números
          if (esLetra) {
            if (bufferActual.isNotEmpty) {
              palabras.add(bufferActual);
              bufferActual = '';
            }
            esLetra = false;
          }

          esNumero = true;
          bufferActual += caracter;
        }
        // Verificar si es una letra
        else if (RegExp(r'[A-Za-z]').hasMatch(caracter)) {
          // Si estamos procesando números y cambiamos a letras
          if (esNumero) {
            if (bufferActual.isNotEmpty) {
              numeros.add(bufferActual);
              bufferActual = '';
            }
            esNumero = false;
          }

          esLetra = true;
          bufferActual += caracter;
        }
        // Si no es ni letra ni número
        else {
          // Finalizar el buffer actual si existe
          if (esNumero && bufferActual.isNotEmpty) {
            numeros.add(bufferActual);
            bufferActual = '';
            esNumero = false;
          } else if (esLetra && bufferActual.isNotEmpty) {
            palabras.add(bufferActual);
            bufferActual = '';
            esLetra = false;
          }
        }
      }

      // Verificar si quedó algo en el buffer al final del texto
      if (esNumero && bufferActual.isNotEmpty) {
        numeros.add(bufferActual);
      } else if (esLetra && bufferActual.isNotEmpty) {
        palabras.add(bufferActual);
      }

      String dia = '01', anio = '1900';

      for (final valor in numeros) {
        final valorNumero = double.tryParse(valor) ?? 0;
        if (valorNumero > 31) {
          anio = valor.toString().padLeft(4, '0');
        }
        if (valorNumero > 0 && valorNumero <= 31) {
          dia = valor.toString().padLeft(2, '0');
        }
      }

      // final dia =
      //     (numeros.isNotEmpty) ? numeros[0].toString().padLeft(2, '0') : '00';
      // final anio =
      //     (numeros.length > 1) ? numeros[1].toString().padLeft(2, '0') : '0000';

      final Map<String, String> meses = {
        'ENE': '01',
        'JAN': '01',
        'FEB': '02',
        'MAR': '03',
        'ABR': '04',
        'APR': '04',
        'MAY': '05',
        'JUN': '06',
        'JUL': '07',
        'AGO': '08',
        'AUG': '08',
        'SEP': '09',
        'OCT': '10',
        'NOV': '11',
        'DIC': '12',
        'DEC': '12',
      };
      String mes = '00';
      for (final item in meses.entries) {
        if (palabras.isNotEmpty &&
            palabras[0].toUpperCase().contains(item.key)) {
          mes = item.value;
          break;
        }
      }
      return "$dia/$mes/$anio";
    }

    String result = convertirFechaDocumento('13FEBFEB1975');
    CloudDb.logDebug(result);
    result = convertirFechaDocumento('FEB 1975');
    CloudDb.logDebug(result);
  });
  test('convertir fecha', () {
    String extraeDiaAnoDNI(String valor) {
      int numero = 0;
      // Crear una expresión regular que busque secuencias de dígitos
      RegExp regex = RegExp(r'\d+');

      // Buscar la primera coincidencia en el string
      Match? match = regex.firstMatch(valor);

      if (match != null) {
        // Convertir el resultado a int
        numero = int.parse(match.group(0)!);
      }
      return numero.toString().padLeft(2, '0');
    }

    String extraMesDNI(String valor) {
      final Map<String, String> meses = {
        'ENE': '01',
        'JAN': '01',
        'FEB': '02',
        'MAR': '03',
        'ABR': '04',
        'APR': '04',
        'MAY': '05',
        'JUN': '06',
        'JUL': '07',
        'AGO': '08',
        'AUG': '08',
        'SEP': '09',
        'OCT': '10',
        'NOV': '11',
        'DIC': '12',
        'DEC': '12',
      };

      String textoUpper = valor.toUpperCase();

      // Se utiliza una expresión regular para extraer palabras de 3 letras.
      RegExp regex = RegExp(r'\b[A-Z]{3}\b');
      Iterable<Match> coincidencias = regex.allMatches(textoUpper);

      for (var match in coincidencias) {
        String palabra = match.group(0)!;
        if (meses.containsKey(palabra)) {
          return meses[palabra]!;
        }
      }
      return '';
    }

    String convertirFechaDocumentoNue(String? fecha) {
      if (fecha == null) {
        return '';
      }
      // Ejemplos de entrada: "04 ENE/ JAN 1994" o "29 MAR/ MAR 2010"
      final partes = fecha.split("/");
      if (partes.length != 2) {
        return fecha; // Si el formato es inesperado, retorna la cadena original.
      }

      final dia = extraeDiaAnoDNI(partes[0]);
      final mes = (extraMesDNI(partes[0]) == '')
          ? extraMesDNI(partes[1])
          : extraMesDNI(partes[0]);
      final anio = extraeDiaAnoDNI(partes[1]);

      return "$dia/$mes/$anio";
    }

    final fecha = '13 FEB / FEB 1975';
    final fechaConvertidaN = convertirFechaDocumentoNue(fecha);
    CloudDb.logDebug(fechaConvertidaN);
  });
  testWidgets('Counter increments smoke test', (WidgetTester tester) async {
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
    actualizarEstructuraDatos(
      keys,
      '',
      data,
      esquema,
      streamValue,
      streamCampoValue,
    );
    CloudDb.logDebug('$data');
  });
}

void actualizarEstructuraDatos(
    List<String> keys,
    String currentParentKeys,
    dynamic data,
    Map<String, dynamic> esquema,
    Map<String, dynamic> streamValue,
    Map<String, CampoEsquema> streamCampoValue) {
  for (final key in keys) {
    String currentKey = '$currentParentKeys$key';
    dynamic valor = streamValue[currentKey];
    final campo = streamCampoValue[currentKey];
    if (valor == null || campo == null) continue;
    final propiedades = FlutterUtilsProvider.obtenerEsquemaSegunKey(
        esquema, FlutterUtilsProvider.descomponerKey(key));
    final type = TypeEsquema.fromString(propiedades['type'] ?? '');
    if (type == TypeEsquema.arrayObjects) {
      continue;
    }
    actualizarValorCampo(FlutterUtilsProvider.descomponerKey(key), data, valor,
        esquema, campo.tipoDato);
  }
}

void actualizarValorCampo(List<String> keys, dynamic data, dynamic valor,
    Map<String, dynamic> esquema,
    [TipoDato? typeData]) {
  if (data == null || keys.isEmpty) return;
  final contieneIndice = keys.any((element) => int.tryParse(element) != null);
  try {
    for (int i = 0; i < keys.length; i++) {
      final key = keys[i];
      final index = int.tryParse(key);
      final ultimaKey = i == keys.length - 1;

      //Con esto evito que actulize un valor de un arrayObject sin tener el
      //indice de la lista
      if (!contieneIndice) {
        final propiedades = FlutterUtilsProvider.obtenerEsquemaSegunKey(
            esquema,
            FlutterUtilsProvider.estableceKeyParaEsquema(
                keys.sublist(0, i + 1)));
        final type = TypeEsquema.fromString(propiedades['type'] ?? '');
        if (type == TypeEsquema.arrayObjects) {
          return;
        }
      }
      // Si es el último key, actualiza el valor
      if (ultimaKey) {
        if (typeData == null) {
          final propiedades = FlutterUtilsProvider.obtenerEsquemaSegunKey(
              esquema, FlutterUtilsProvider.estableceKeyParaEsquema(keys));
          typeData = TipoDato.fromString(
              propiedades[CamposPropiedadEsquema.tipoDato.name] ?? '');
        }

        valor = FlutterUtilsProvider.convierteValorSegunTipo(typeData, valor);

        if (index != null) {
          if (data[index] != null) {
            // Si el key es un índice de lista
            data[index] = valor;
          }
        } else {
          data[key] = valor;
        }
      } else {
        if (index != null) {
          if (data[index] != null) {
            data = data[index];
          }
        } else {
          if (data[key] != null) {
            data = data[key];
          } else {
            break;
          }
        }
      }
    }
  } catch (error) {
    log('actualizarValorCampo $keys Error al actualizar el valor del campo: $error');
  }
}

void eliminaKeyTemporales(
    {required Map<String, dynamic> esquema,
    required Map<String, dynamic> data,
    required List<String> lstPrefijosExcluir}) {
  try {
    void recorreYEliminaKeys(
        Map<String, dynamic> data, Map<String, dynamic> esquema) {
      List<String> keysToRemove = [];

      data.forEach((key, value) {
        if (lstPrefijosExcluir.any((element) => key.contains(element))) {
          keysToRemove.add(key);
        } else {
          final mapEsquema = esquema[CamposPropiedadEsquema.properties.name]
                  ?[key] ??
              <String, dynamic>{};
          final tipoValue = TypeEsquema.fromString(
              esquema[CamposPropiedadEsquema.properties.name]?[key]
                      ?[EnvironmentApiRest.type] ??
                  '');

          switch (tipoValue) {
            case TypeEsquema.unknown:
              CloudDb.logDebug(
                  'No se encontró el tipo de dato para el key: $key');
              break;
            case TypeEsquema.arrayObjects:
              for (final item in value) {
                if (!FlutterUtilsProvider.esUnMapa(item)) {
                  throw ('Un elemento de la lista $key no es un mapa $item');
                }
                if (item != null && item.isNotEmpty) {
                  recorreYEliminaKeys(item, mapEsquema);
                }
              }
              break;
            case TypeEsquema.object:
              if (!FlutterUtilsProvider.esUnMapa(value)) {
                throw ('Un elemento $key no es un mapa');
              }
              if (value != null && value.isNotEmpty) {
                recorreYEliminaKeys(value, mapEsquema);
              }
              break;
            default:
          }
        }
      });

      // Elimina las claves en el nivel actual del mapa
      for (final key in keysToRemove) {
        data.remove(key);
      }
      keysToRemove.clear();
    }

    recorreYEliminaKeys(data, esquema);
  } catch (error) {
    CloudDb.logDebug('Error al eliminar keys temporales (error): $error');
    CloudDb.logDebug('Error al eliminar keys temporales: (esquema) $esquema');
    CloudDb.logDebug('Error al eliminar keys temporales: (data) $data');
    CloudDb.logDebug(
        'Error al eliminar keys temporales: (lstPrefijosExcluir) $lstPrefijosExcluir');
  }
}

final esquema = {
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
          "paramsConsultaColeccion":
              "[{\"\$and\": [{ \"estado\": \"A\" },{\"data.idPlantaProcesamiento\":\"~pesaje.idSecadero~\"} ] }]"
        },
        "ubicacionGeo": {"type": "array", "required": true, "tipoDato": "lista"}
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
          "label": "Deposito"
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
