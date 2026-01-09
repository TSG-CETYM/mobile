# CeTYM - Documentación para Desarrolladores

## Guía Completa de Onboarding

**Centro de Transacciones de Yerba Mate** - Sistema de trazabilidad para la industria yerbatera.

**Versión actual:** 1.7.50+61

**Última actualización:** Diciembre 2025

---

## Tabla de Contenidos

1. [Introducción al Proyecto](#1-introducción-al-proyecto)
2. [Configuración del Entorno](#2-configuración-del-entorno)
3. [Arquitectura del Sistema](#3-arquitectura-del-sistema)
4. [Dominio del Negocio](#4-dominio-del-negocio)
5. [Flujo de Autenticación y Registro](#5-flujo-de-autenticación-y-registro)
6. [Procesos Industriales](#6-procesos-industriales)
7. [Gestión de Estado (BLoCs)](#7-gestión-de-estado-blocs)
8. [Estructura de Vistas](#8-estructura-de-vistas)
9. [Componentes Reutilizables](#9-componentes-reutilizables)
10. [Capa de Datos](#10-capa-de-datos)
11. [Navegación](#11-navegación)
12. [Paquetes Externos Privados](#12-paquetes-externos-privados)
13. [Flujo de Trabajo para Nuevas Features](#13-flujo-de-trabajo-para-nuevas-features)
14. [Colecciones de Base de Datos](#14-colecciones-de-base-de-datos)
15. [Guía de Troubleshooting](#15-guía-de-troubleshooting)

---

## 1. Introducción al Proyecto

### ¿Qué es CeTYM?

CeTYM es una aplicación móvil/web que gestiona la **trazabilidad completa de la yerba mate** desde la cosecha hasta el envasado final. El sistema permite:

- Registrar cada etapa del proceso productivo
- Mantener trazabilidad de lotes y transacciones
- Gestionar múltiples perfiles de usuario (productores, secaderos, molinos, etc.)
- Generar certificados y documentación oficial
- Liquidar transacciones comerciales
- Integración con sistemas gubernamentales (ARCA/ATM)

### Stack Tecnológico

| Tecnología | Versión | Uso |
|------------|---------|-----|
| **Flutter** | 3.9.2+ | Framework UI multiplataforma |
| **Dart** | 3.3.0+ | Lenguaje de programación |
| **BLoC** | 9.0.1 | Gestión de estado |
| **GoRouter** | 16.2.4 | Navegación declarativa |
| **ObjectBox** | (via flutter_data_cloud_provider) | Base de datos local |
| **Firebase** | 4.1.1 | Push notifications, analytics |
| **Sentry** | 9.6.0 | Monitoreo de errores |

### Dependencias Principales

```yaml
# Paquetes de Roble Sistemas (privados)
api_rest_flutter_mobile: ^2.0.0
auth_api_rest_mobile: ^2.0.0
flutter_crud_esquemas_dynamicos_mobile: ^2.0.0
flutter_data_cloud_provider: ^1.0.0
flutter_models_provider: ^1.0.2
flutter_socket_provider: ^1.0.0
flutter_tflite_mobile: ^2.0.0
view_ui_flutter: ^1.0.0

# Paquetes públicos clave
flutter_bloc: ^9.1.1
go_router: ^16.2.4
mobile_scanner: ^7.1.2
syncfusion_flutter_charts: ^31.1.22
syncfusion_flutter_pdfviewer: ^31.1.22
```

---

## 2. Configuración del Entorno

### Requisitos

- Flutter SDK 3.9.2+
- Dart SDK 3.3.0+
- Android Studio / Xcode
- Archivo `.env` con variables de entorno (solicitar al equipo)
- Acceso al repositorio de paquetes privados de Roble Sistemas

### Instalación

```bash
# 1. Clonar repositorio
git clone [repo-url]

# 2. Instalar dependencias
flutter pub get

# 3. Generar código (variables de entorno y ObjectBox)
flutter pub run build_runner build --delete-conflicting-outputs

# 4. Ejecutar en modo desarrollo
flutter run

# 5. Ejecutar en modo test
flutter run --dart-define=APP_ENV=test

# 6. Ejecutar en modo producción
flutter run --dart-define=APP_ENV=produccion
```

### Variables de Entorno (.env)

El archivo `.env` debe contener las siguientes variables (obtener valores del equipo):

```env
# Endpoints
ENDPOINT_API=
ENDPOINT_AUTH=
ENDPOINT_SOCKET=

# Credenciales OAuth
CLIENT_ID=
CLIENT_SECRET=

# Sentry
SENTRY_DSN=

# Firebase (configuración automática via firebase_options.dart)
```

### Entornos Disponibles

| Entorno | API | Auth | Comando |
|---------|-----|------|---------|
| **Desarrollo** | localhost | localhost | `flutter run` |
| **Test** | api.test.cetym.ar | auth.test.cetym.ar | `flutter run --dart-define=APP_ENV=test` |
| **Producción** | api.cetym.ar | auth.cetym.ar | `flutter run --dart-define=APP_ENV=produccion` |

### Comandos Útiles

```bash
# Análisis de código
flutter analyze

# Tests
flutter test

# Build APK
flutter build apk

# Build con entorno específico
flutter build apk --dart-define=APP_ENV=produccion

# Generar iconos
flutter pub run flutter_launcher_icons

# Generar splash screen
flutter pub run flutter_native_splash:create

# Limpiar y regenerar
flutter clean && flutter pub get && flutter pub run build_runner build --delete-conflicting-outputs
```

---

## 3. Arquitectura del Sistema

### Estructura de Directorios

```
lib/
├── bloc/                           # BLoCs organizados por feature
│   ├── procesos_industriales/      # BLoCs de procesos industriales
│   │   ├── cosecha_hv/             # Cosecha de hoja verde
│   │   ├── pesaje_hv/              # Pesaje de hoja verde
│   │   ├── pesaje_bascula/         # Integración con báscula
│   │   ├── sapeco_secado_canchado_bloc/  # Proceso térmico
│   │   ├── estacionamiento_ymc_inicio_bloc/  # Inicio estacionamiento
│   │   ├── estacionamiento_ymc_fin_bloc/     # Fin estacionamiento
│   │   ├── molienda/               # Molienda
│   │   ├── envasado/               # Envasado
│   │   ├── mis_transacciones/      # Gestión de transacciones
│   │   └── trazabiliad/            # Trazabilidad de lotes
│   ├── config_app/                 # Configuración de la app
│   ├── navegacion/                 # Navegación y menú
│   ├── perfil_operador/            # Perfil de usuario
│   ├── registro/                   # Registro de usuarios
│   ├── liquidacion/                # Liquidaciones
│   ├── certificado_tipo_a/         # Certificados tipo A
│   ├── presentacion_ddjj/          # Declaraciones juradas
│   ├── produccion_primaria/        # Producción primaria
│   ├── mis_documentos/             # Documentos del usuario
│   ├── mis_auditorias/             # Auditorías
│   ├── inventario_inicial/         # Inventario inicial
│   ├── estadisticas/               # Estadísticas
│   ├── partida_inmobiliaria/       # Partidas inmobiliarias
│   ├── planta_procesamiento/       # Plantas de procesamiento
│   ├── deposito/                   # Depósitos
│   └── transferencia_administrador_propietario/  # Transferencias
│
├── view/                           # Pantallas UI
│   ├── auth/                       # Autenticación y registro
│   │   └── registro_personas/      # Registro de personas físicas/jurídicas
│   ├── login/                      # Login
│   ├── inicio/                     # Home dashboard
│   ├── mis_lotes/                  # Dashboard de lotes
│   ├── datos_perfil_usuario/       # Perfil de usuario
│   ├── inventario_inicial/         # Inventario inicial
│   ├── olvide_contrasena/          # Recuperación de contraseña
│   ├── escaner_qr/                 # Escáner QR
│   ├── vistas/                     # Vistas de procesos
│   │   ├── cosecha/                # Cosecha (productor/prestador/secadero)
│   │   ├── pesaje_sapecado/        # Pesaje y sapecado
│   │   ├── pesaje_bascula/         # Pesaje con báscula
│   │   ├── estacionamiento_inicio/ # Inicio estacionamiento
│   │   ├── estacionamiento_fin/    # Fin estacionamiento
│   │   ├── molienda/               # Molienda
│   │   ├── envasado/               # Envasado
│   │   ├── liquidacion/            # Liquidaciones
│   │   ├── transferencia_administrador/  # Transferencia admin
│   │   ├── transferencia_propietario/    # Transferencia propietario
│   │   ├── planta_procesamiento/   # Plantas de procesamiento
│   │   ├── deposito/               # Depósitos
│   │   ├── estadisticas/           # Estadísticas
│   │   ├── certificado_tipo_a/     # Certificados
│   │   ├── produccion_primaria/    # Producción primaria
│   │   ├── ddjj_productor_primario/# DDJJ
│   │   └── documentos_pdf/         # Visualización PDF
│   └── home_page.dart              # Shell principal
│
├── widgets/                        # Componentes reutilizables
│   ├── buttons/                    # Botones personalizados
│   ├── contenedor_lote/            # Widget de lotes
│   ├── navegacion/                 # Componentes de navegación
│   ├── estado_fichas/              # Estados de fichas
│   ├── listas_elementos/           # Listas y filtros
│   ├── base/                       # Vistas base
│   └── registro_manual_persona_fisica/  # Registro manual
│
├── data/                           # Proveedores de datos
│   ├── data_provider.dart          # Proveedor principal
│   ├── data_provider_func.dart     # Funciones auxiliares
│   ├── qr_provdier.dart            # Manejo de QR
│   └── shared_preferences.dart     # Almacenamiento local
│
├── router/                         # Configuración GoRouter
│   └── go_router.dart              # Rutas y navegación
│
├── env/                            # Variables de entorno
│   ├── env.dart                    # Clase Env
│   └── env.g.dart                  # Generado por envied
│
├── global/                         # Constantes y tema
│   ├── environment.dart            # Enums y constantes
│   └── theme.dart                  # Tema de la app
│
├── utils/                          # Utilidades
│   └── utils_ui.dart               # Utilidades de UI
│
├── init_config.dart                # Inicialización y registro de BLoCs
├── main.dart                       # Entry point
└── firebase_options.dart           # Configuración Firebase
```

### Patrón de Arquitectura

El proyecto sigue el patrón **BLoC (Business Logic Component)**:

```
┌─────────────┐     ┌─────────────┐     ┌─────────────┐
│    View     │────>│    BLoC     │────>│    Data     │
│  (Widgets)  │<────│  (Estado)   │<────│  (API/DB)   │
└─────────────┘     └─────────────┘     └─────────────┘
      │                   │                   │
   Eventos            Estados             Modelos
```

### Estructura de un BLoC

Cada feature sigue esta estructura de archivos:

```
feature_name/
├── feature_name_bloc.dart   # Clase principal del BLoC
├── feature_name_event.dart  # Definición de eventos
├── feature_name_state.dart  # Definición de estados
└── feature_name_func.dart   # Funciones de lógica de negocio (opcional)
```

### Inicialización de la App

La app se inicializa en `main.dart` y configura:

1. **Firebase** - Push notifications
2. **Sentry** - Monitoreo de errores
3. **SharedPreferences** - Almacenamiento local
4. **Orientación** - Solo portrait
5. **GoRouter** - Navegación

La clase `InitConfig` en `init_config.dart` maneja:
- Autenticación OAuth
- Registro de BLoCs
- Configuración de temas
- Conexión con API REST

---

## 4. Dominio del Negocio

### Tipos de Producto

La yerba mate pasa por diferentes estados durante su procesamiento:

| Código | Nombre | Descripción | Icono |
|--------|--------|-------------|-------|
| **HV** | Hoja Verde | Hojas recién cosechadas | eco_outlined |
| **YMC** | Yerba Mate Canchada | Hojas procesadas y secadas | grass |
| **YME** | Yerba Mate Estacionada | Producto envejecido/curado | factory |
| **YMM** | Yerba Mate Molida | Producto molido fino | wind_power |
| **YMF** | Yerba Mate Fraccionada | Producto final envasado | inventory_2_outlined |

### Procesos Industriales

| Código | Proceso | Tolerancia Min-Max | Descripción |
|--------|---------|-------------------|-------------|
| **CO** | Cosecha | 0-0% | Recolección de hoja verde |
| **PE** | Pesaje | 0-30% | Pesado de hoja verde |
| **SE** | Sapecado/Secado/Canchado | 62.55-68.75% | Proceso térmico y molienda gruesa |
| **EI** | Estacionamiento Inicio | 0-0% | Ingreso a estacionamiento |
| **ES** | Estacionamiento Fin | 0-0% | Fin del período de curado |
| **MO** | Molienda | 0-2% | Molienda fina |
| **EN** | Envasado | 0-0% | Empaquetado final |
| **TR** | Transferencia | 0-2% | Transferencia de producto |

### Perfiles de Usuario

| Código | Perfil | Productos Permitidos | Procesos Permitidos |
|--------|--------|---------------------|---------------------|
| **PO** | Productor Primario Genérico | - | - |
| **PP** | Productor Primario YM | HV | Cosecha |
| **PS** | Prestador de Servicio | HV | Cosecha |
| **AC** | Acopiador | HV | Cosecha |
| **SE** | Secadero | HV, YMC | Cosecha, Pesaje, Sapecado |
| **ES** | Estacionador | YMC, YME | Sapecado, Est. Inicio, Est. Fin |
| **MO** | Molinero | YME, YMM, YMF | Est. Fin, Molienda, Envasado |
| **FR** | Fraccionador | YMM, YMF | Molienda, Envasado |
| **CO** | Comercializador | Todos | Todos |

### Estados de Registro

| Estado | Descripción | ¿Permite edición? | ¿Permite operaciones? |
|--------|-------------|-------------------|----------------------|
| `preAprobado` | Pre-aprobado | ✅ Sí | ❌ No |
| `enRevision` | En revisión por admin | ❌ No | ❌ No |
| `activo` | Usuario activo | ❌ No | ✅ Sí |
| `aRevision` | Marcado para revisión | ❌ No | ❌ No |
| `bloqueado` | Bloqueado por admin | ❌ No | ❌ No |
| `suspendido` | Suspendido | ✅ Sí | ❌ No |
| `waiting` | En espera | ❌ No | ❌ No |

### Estados de Transferencia

| Estado | Código | Descripción |
|--------|--------|-------------|
| Pendiente | P | Transferencia pendiente de aceptación |
| Espera | E | En espera de procesamiento |
| Aceptado | A | Transferencia aceptada |
| Rechazado | R | Transferencia rechazada |
| Cancelado | C | Transferencia cancelada |

### Tipos de Persona

| Tipo | Descripción |
|------|-------------|
| FISICA | Persona física (DNI/CUIL) |
| JURIDICA | Persona jurídica (CUIT) |

### Plataformas de Origen

| Código | Descripción |
|--------|-------------|
| ATM | Sistema ATM (Agencia Tributaria de Misiones) |
| CeTYM | Sistema CeTYM |

---

## 5. Flujo de Autenticación y Registro

### Tipos de Registro

#### Persona Física (Solo en Mobile)
1. Captura de DNI (frente/dorso) usando cámara
2. Captura de selfies (cerca/lejos/con DNI)
3. Validación de CUIL contra ARCA/ATM
4. Verificación de datos extraídos del DNI
5. Configuración de acceso (email/password)
6. Selección de actividades productivas

#### Persona Jurídica (Mobile y Web)
1. Ingreso de CUIT
2. Auto-población desde ARCA
3. Carga de contrato social (PDF)
4. Selección de actividades vinculadas
5. Configuración de acceso

### Flujo de Login

```
┌──────────────┐
│   Loading    │ ──> Verifica credenciales guardadas
└──────────────┘
       │
       ▼
┌──────────────┐
│    Login     │ ──> Email/CUIT + Password
└──────────────┘
       │
       ▼
┌──────────────┐
│   AuthBloc   │ ──> Valida contra backend OAuth
└──────────────┘
       │
       ▼
┌──────────────┐
│    Home      │ ──> Dashboard principal según perfil
└──────────────┘
```

### Recuperación de Contraseña

1. **Paso 1:** Ingreso de email registrado
2. **Paso 2:** Verificación de código OTP (6 dígitos)
3. **Paso 3:** Nueva contraseña con requisitos:
   - Mínimo 6 caracteres
   - Al menos una mayúscula
   - Al menos una minúscula
   - Al menos un número
   - Al menos un carácter especial

### Eventos del RegistroBloc

```dart
// Inicialización
OnInitRegistro()

// Carga de datos persona jurídica
OnCargaDataPersonaJuridica()  // Consulta ARCA por CUIT
OnCargaFormaAcceso()          // Email/password
OnCargaActividadProductiva()  // Actividades vinculadas
OnCargaDataAdicional()        // Dirección, contacto

// Documentación
OnAdjuntaDocumentacion()
OnEliminarAdjunto()
OnCargaUrlImagenes()          // Fotos de validación

// Finalización
OnRegistrarme()
OnEstableceMetodoDeValidacion()
```

### Métodos de Validación

| Método | Código | Descripción |
|--------|--------|-------------|
| Automática | A | Validación automática por reconocimiento facial |
| Manual | M | Validación manual por administrador |

---

## 6. Procesos Industriales

### Cadena de Transformación Completa

```
COSECHA (CO)
    ↓ [HV - Hoja Verde]
PESAJE (PE)
    ↓ [HV pesada]
SAPECADO/SECADO/CANCHADO (SE)
    ↓ [YMC - Yerba Mate Canchada]
ESTACIONAMIENTO INICIO (EI)
    ↓ [YMC en curado]
ESTACIONAMIENTO FIN (ES)
    ↓ [YME - Yerba Mate Estacionada]
MOLIENDA (MO)
    ↓ [YMM - Yerba Mate Molida]
ENVASADO (EN)
    ↓ [YMF - Producto Final]
```

### 6.1 Cosecha (CosechaHvBloc)

**Ubicación:** `lib/bloc/procesos_industriales/cosecha_hv/`

**Archivos:**
- `cosecha_hv_bloc.dart` - BLoC principal
- `cosecha_hv_event.dart` - Eventos
- `cosecha_hv_state.dart` - Estados

**Propósito:** Registrar la recolección de hoja verde desde las plantaciones.

**Variantes según perfil:**
- **Productor Primario (PP):** Registra cosecha de sus propios lotes
- **Prestador de Servicio (PS):** Registra cosecha para terceros (transporte)
- **Secadero (SE):** Registra recepción de cosecha

**Datos capturados:**
- ID del propietario del lote
- ID del lote de origen (partida inmobiliaria)
- Cantidad en kg
- Fecha de cosecha
- Método de cosecha
- Firma autorizada

**Validaciones:**
- El productor debe tener DDJJ presentada
- El lote debe pertenecer al productor
- Validación de perfiles según rol

---

### 6.2 Pesaje (PesajeHvBloc / PesajeBasculaBloc)

**Ubicación:**
- `lib/bloc/procesos_industriales/pesaje_hv/`
- `lib/bloc/procesos_industriales/pesaje_bascula/`

**Dos implementaciones:**

1. **PesajeHvBloc** - Pesaje profesional que agrega múltiples lotes
2. **PesajeBasculaBloc** - Integración con báscula física

**Eventos principales:**
```dart
OnNuevoPesajeHv()
OnObtenerPesajeHv()              // Obtener lotes disponibles
OnAgregaLoteQR()                 // Escanear QR de lote
OnEstableceIdsOrigenNuevoPesajeHv()
OnValidaPesajeHv()
OnGuardarPesajeHv()
```

**Datos capturados:**
- IDs de lotes de origen (puede combinar múltiples)
- Peso bruto y tara
- Secadero destino
- Depósito destino

**Validaciones:**
- Tolerancia de pérdida de peso: 0-30%
- Expiración de hoja verde: 72+ horas (configurable via `InitConfig.horasExpiracionHV`)
- Consistencia de lotes por fecha

---

### 6.3 Sapecado/Secado/Canchado (SapecoSecadoCanchadoBloc)

**Ubicación:** `lib/bloc/procesos_industriales/sapeco_secado_canchado_bloc/`

**Propósito:** Proceso térmico que transforma HV en YMC.

**Subprocesos:**
1. **Sapecado** (5-10 min): Calentamiento rápido para detener fermentación
2. **Secado** (12-24 hrs): Secado en cámara caliente
3. **Canchado** (2-4 hrs): Molienda mecánica gruesa

**Eventos principales:**
```dart
OnNuevaTransaccionYMCSapecoSecadoCanchado()
OnObtenerSecaderoSapecoSecadoCanchado()
OnEstableceIdsOrigenNuevaTransaccionYMCSapecoSecadoCanchado()
OnValidaSapecoSecadoCanchado()
OnGuardarSapecoSecadoCanchado()
```

**Datos capturados:**
- Secadero de procesamiento
- Depósito de producto procesado
- Cantidad de salida
- Humedad final
- Temperatura de proceso

**Validaciones:**
- Rendimiento esperado: 62.55% - 68.75% del peso de entrada
- Todos los lotes de entrada deben estar en estado HV/PE

---

### 6.4 Estacionamiento Inicio (EstacionamientoYmcInicioBloc)

**Ubicación:** `lib/bloc/procesos_industriales/estacionamiento_ymc_inicio_bloc/`

**Propósito:** Iniciar el proceso de curado/envejecimiento de la YMC.

**Eventos principales:**
```dart
OnNuevoEstacionamientoYmcInicio()
OnObtenerEstacionamientoYmcInicio()
OnEstableceIdsOrigenNuevaTransaccionEstacionamientoYmcInicio()
OnValidaEstacionamientoYmcInicio()
OnGuardarEstacionamientoYmcInicio()
```

**Datos capturados:**
- Planta de estacionamiento
- Depósito de almacenamiento
- Fecha de inicio
- Período estimado de estacionamiento (6-24 meses típico)

---

### 6.5 Estacionamiento Fin (EstacionamientoYmcFinBloc)

**Ubicación:** `lib/bloc/procesos_industriales/estacionamiento_ymc_fin_bloc/`

**Propósito:** Finalizar el curado y liberar YME para molienda.

**Eventos principales:**
```dart
OnNuevoEstacionamientoYmcFin()
OnObtenerEstacionamientoYmcFin()
OnEstableceIdsOrigenNuevaTransaccionEstacionamientoYmcFin()
OnValidaEstacionamientoYmcFin()
OnGuardarEstacionamientoYmcFin()
```

**Datos capturados:**
- Período real de estacionamiento
- Evaluación de calidad (aroma, color)
- Humedad final
- Observaciones

**Validaciones:**
- Período mínimo de estacionamiento cumplido

---

### 6.6 Molienda (MoliendaBloc)

**Ubicación:** `lib/bloc/procesos_industriales/molienda/`

**Propósito:** Moler la yerba estacionada a polvo fino (YMM).

**Eventos principales:**
```dart
OnNuevoMolienda()
OnObtenerMolienda()
OnEstableceIdsOrigenNuevaTransaccionMolienda()
OnValidaMolienda()
OnGuardarMolienda()
```

**Datos capturados:**
- Planta de molienda
- Depósito de producto molido
- Porcentaje de descarte (típico 0-2%)
- Porcentaje de agregado (si hay mezcla)
- Granulometría

**Validaciones:**
- Tolerancia de desperdicio: 0-2%
- Lotes de entrada deben estar en estado YME

---

### 6.7 Envasado (EnvasadoBloc)

**Ubicación:** `lib/bloc/procesos_industriales/envasado/`

**Propósito:** Empaquetar el producto molido para consumidor final.

**Eventos principales:**
```dart
OnNuevoEnvasado()
OnObtenerEnvasado()
OnEstableceIdsOrigenNuevaTransaccionEnvasado()
OnValidaEnvasado()
OnGuardarEnvasado()
```

**Datos capturados:**
- Planta fraccionadora
- Depósito de producto envasado
- Cantidad de unidades
- Peso unitario (500g, 1kg, etc.)
- Tipo de envase
- Lote comercial
- Fecha de vencimiento

---

### Patrón Común de Eventos

Todos los procesos industriales siguen este patrón:

```dart
// 1. Inicializar formulario
OnNuevo[Proceso]()

// 2. Obtener lotes disponibles del proceso anterior
OnObtener[Proceso]()

// 3. Seleccionar lotes de origen
OnEstableceIdsOrigenNuevaTransaccion[Proceso]()

// 4. Validar datos
OnValida[Proceso]()

// 5. Guardar transacción
OnGuardar[Proceso]()
```

---

## 7. Gestión de Estado (BLoCs)

### Lista Completa de BLoCs

#### BLoCs de Sistema

| BLoC | Ubicación | Propósito |
|------|-----------|-----------|
| ConfigAppBloc | `bloc/config_app/` | Configuración de la app, versiones, notificaciones |
| NavegacionBloc | `bloc/navegacion/` | Gestión del menú según perfil |
| PerfilOperadorBloc | `bloc/perfil_operador/` | Perfil de usuario y validación |
| RegistroBloc | `bloc/registro/` | Registro de nuevos usuarios |
| EstadisticasBloc | `bloc/estadisticas/` | Estadísticas y gráficos |

#### BLoCs de Procesos Industriales

| BLoC | Ubicación | Propósito |
|------|-----------|-----------|
| CosechaHvBloc | `bloc/procesos_industriales/cosecha_hv/` | Cosecha de hoja verde |
| PesajeHvBloc | `bloc/procesos_industriales/pesaje_hv/` | Pesaje profesional |
| PesajeBasculaBloc | `bloc/procesos_industriales/pesaje_bascula/` | Pesaje con báscula |
| SapecoSecadoCanchadoBloc | `bloc/procesos_industriales/sapeco_secado_canchado_bloc/` | Proceso térmico |
| EstacionamientoYmcInicioBloc | `bloc/procesos_industriales/estacionamiento_ymc_inicio_bloc/` | Inicio estacionamiento |
| EstacionamientoYmcFinBloc | `bloc/procesos_industriales/estacionamiento_ymc_fin_bloc/` | Fin estacionamiento |
| MoliendaBloc | `bloc/procesos_industriales/molienda/` | Molienda |
| EnvasadoBloc | `bloc/procesos_industriales/envasado/` | Envasado |
| MisTransaccionesBloc | `bloc/procesos_industriales/mis_transacciones/` | Listado de transacciones |
| TrazabilidadBloc | `bloc/procesos_industriales/trazabiliad/` | Trazabilidad de lotes |

#### BLoCs de Gestión

| BLoC | Ubicación | Propósito |
|------|-----------|-----------|
| LiquidacionBloc | `bloc/liquidacion/` | Liquidaciones de ventas |
| MisDocumentosBloc | `bloc/mis_documentos/` | Documentos del usuario |
| TransferenciaAdministradorBloc | `bloc/transferencia_administrador_propietario/` | Transferencias |
| InventarioInicialBloc | `bloc/inventario_inicial/` | Inventario inicial |
| MisAuditoriasBloc | `bloc/mis_auditorias/` | Auditorías |

#### BLoCs de Entidades

| BLoC | Ubicación | Propósito |
|------|-----------|-----------|
| PartidaInmobiliariaBloc | `bloc/partida_inmobiliaria/` | Lotes de tierra |
| PlantaProcesamientoBloc | `bloc/planta_procesamiento/` | Plantas de procesamiento |
| DepositoBloc | `bloc/deposito/` | Depósitos |

#### BLoCs de Certificados

| BLoC | Ubicación | Propósito |
|------|-----------|-----------|
| CertificadoTipoABloc | `bloc/certificado_tipo_a/` | Certificados tipo A |
| ProduccionPrimariaBloc | `bloc/produccion_primaria/` | Producción primaria |
| PresentacionDDJJBloc | `bloc/presentacion_ddjj/` | Declaraciones juradas |

### Patrón de Estado Común

Todos los BLoCs comparten estas propiedades base:

```dart
abstract class BaseState {
  final bool isWorking;           // Operación en progreso
  final String error;             // Mensaje de error
  final String msj;               // Mensaje informativo
  final String accion;            // Acción actual (para identificar qué operación)
  final Map<String, bool> isWorkingAccion;  // Estado por acción específica
}
```

### Uso de BLoCs en la UI

```dart
// Escuchar cambios de estado
BlocListener<MiBloc, MiBlocState>(
  listener: (context, state) {
    if (state.error.isNotEmpty) {
      // Mostrar error
    }
    if (state.accion == 'guardar' && !state.isWorking) {
      // Acción completada
    }
  },
  child: ...,
)

// Construir UI basada en estado
BlocBuilder<MiBloc, MiBlocState>(
  buildWhen: (previous, current) => previous.isWorking != current.isWorking,
  builder: (context, state) {
    if (state.isWorking) {
      return LoadingWidget();
    }
    return MiContenido();
  },
)

// Disparar eventos
context.read<MiBloc>().add(OnMiEvento());
```

---

## 8. Estructura de Vistas

### Pantallas Principales

#### HomePage (`lib/view/home_page.dart`)
- Shell principal de la aplicación
- Layout responsive (mobile/web)
- Navigation rail (web) / Bottom bar (mobile)
- Gestión de breadcrumbs

#### HomeView (`lib/view/inicio/home_view.dart`)
- Dashboard principal del usuario
- Accesos rápidos según perfil
- Cards de "Mis lotes", "Cosecha", "Liquidaciones"

#### MisLotesView (`lib/view/mis_lotes/`)
- Dashboard de lotes del usuario
- Gráficos de resumen (usando Syncfusion Charts)
- Filtros y búsqueda
- Paginación

### Estructura de Vistas de Procesos

Cada proceso industrial tiene su carpeta en `lib/view/vistas/`:

```
vistas/
├── cosecha/
│   ├── cosecha_productor/
│   │   ├── ficha_cosecha_productor_view.dart
│   │   └── vistas/
│   │       ├── ficha_productor_mobile.dart
│   │       └── ficha_productor_web.dart
│   ├── cosecha_prestador/
│   └── cosecha_secadero/
├── pesaje_sapecado/
│   ├── pesaje/
│   │   ├── ficha_pesaje.dart
│   │   ├── ficha_pesaje_propietario.dart
│   │   ├── seleccion_tipo_pesaje.dart
│   │   └── lista_lotes_pesaje.dart
│   └── sapecado/
├── pesaje_bascula/
├── estacionamiento_inicio/
├── estacionamiento_fin/
├── molienda/
├── envasado/
├── liquidacion/
├── transferencia_administrador/
├── transferencia_propietario/
└── [otros]/
```

### Patrón de Vista Común

```
vista_name/
├── ficha_vista_name.dart              # Vista de detalle/formulario
├── admin_vista_name.dart              # Vista de listado/administración
├── lista_vista_name.dart              # Lista de items (opcional)
└── vistas/                            # Variantes responsive
    ├── ficha_vista_name_mobile.dart
    └── ficha_vista_name_web.dart
```

### Diseño Responsive

Las vistas detectan el tipo de pantalla usando `InfoUiAppBloc`:

```dart
BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
  builder: (context, state) {
    if (state.screenType == ScreenType.compact) {
      return MobileView();
    }
    return WebView();
  },
)
```

**Tipos de pantalla:**
- `ScreenType.compact` - Móvil (< 600px)
- `ScreenType.medium` - Tablet (600-1200px)
- `ScreenType.expanded` - Desktop (> 1200px)

### Vistas Base Reutilizables

**BaseAdminView** (`lib/widgets/base/base_admin_view.dart`)
- Vista base para listados administrativos
- Incluye paginación, filtros, búsqueda

**BaseAdminCard** (`lib/widgets/base/base_admin_card.dart`)
- Card base para items en listados

---

## 9. Componentes Reutilizables

### Widgets de UI

#### CustomTextWidget (`lib/widgets/custom_text_widget.dart`)
Texto escalable con límites de tamaño.

```dart
CustomTextWidget(
  text: 'Texto',
  fontSize: 16,
  maxFontSize: 20,
  minFontSize: 12,
  isBold: true,
)
```

#### BtnSiguiente (`lib/widgets/buttons/btn_siguiente.dart`)
Botón "Siguiente" con spinner de carga.

#### ButtonAnimated (`lib/widgets/buttons/button_animated.dart`)
Botón con animaciones hover.

#### BotonTxtPersonalizado (`lib/widgets/buttons/boton_txt_personalizado.dart`)
Botón de texto personalizable.

#### LoadingTextoAnimado (`lib/widgets/loading_texto_animado.dart`)
Overlay de carga con mensajes alternados.

---

### Widgets de Navegación

#### FloatingBottomNavBar (`lib/widgets/bottom_bar_personalizado.dart`)
Barra de navegación inferior flotante.
- 4 rutas principales
- Indicador de notificaciones
- Animaciones de selección

#### NavigationRail (`lib/widgets/navegacion/navigation_rail.dart`)
Rail de navegación para web/desktop.

#### AppBarConSincronizarMobile (`lib/widgets/appbar_con_sincronizar_mobile.dart`)
AppBar con botón de sincronización y breadcrumbs.

#### SearchBarMobile (`lib/widgets/search_bar_mobile.dart`)
Barra de búsqueda para navegación móvil.

---

### Widgets de Datos

#### ContenedorLoteWidget (`lib/widgets/contenedor_lote/`)
Card expandible para información de lotes.
- Muestra propietario, fechas, cantidad
- Modo edición para fraccionamiento
- Integración con trazabilidad
- Código QR opcional

```dart
ContenedorLoteWidget(
  data: loteData,
  onTap: () => ...,
  showQR: true,
  editable: false,
)
```

#### FiltrosWidget (`lib/widgets/filtros_widget.dart`)
Widget de filtros para procesos industriales.
- Soporta múltiples tipos de proceso
- Filtros dependientes (planta → depósito)
- Botones de limpiar y buscar

#### TrazabilidadWidget (`lib/widgets/trazabilidad_widget.dart`)
Muestra historial de trazabilidad de un lote.

---

### Widgets de Feedback

#### SnackBarWidget (`lib/widgets/snack_bar_widget.dart`)
Snackbar de error/éxito personalizado.

#### ListaVaciaView (`lib/widgets/lista_vacia_view.dart`)
Estado vacío con ícono SVG.

#### PdfPreviewWidget (`lib/widgets/pdf_preview_widget.dart`)
Preview de archivo PDF con opción de eliminar.

#### DialogoActualizacionApp (`lib/widgets/dialogo_actualizacion_app.dart`)
Diálogo para actualización de la app.

#### DialogoNotificacionApp (`lib/widgets/dialogo_notificacion_app.dart`)
Diálogo para notificaciones push.

---

### Widgets de Estado

#### CardEstadoFichas (`lib/widgets/estado_fichas/card_estado_fichas.dart`)
Card que muestra el estado de una ficha.

#### EstadoAuditoriaBoton (`lib/widgets/estado_fichas/estado_auditoria_boton.dart`)
Botón que muestra el estado de auditoría.

---

## 10. Capa de Datos

### DataProvider (`lib/data/data_provider.dart`)

Proveedor central de datos con funciones para:

```dart
// Lectura de usuarios
static Future<Map<String, dynamic>> leeUsuario({
  required String idUsuario,
  required UtilsDataApiRest utilsDataApiRest,
})

static Future<String> obtieneFirmaUsuario({
  required UtilsDataApiRest utilsDataApiRest,
  required String idUsuario,
})

// Lectura genérica
static Future<Map<String, dynamic>> leerRegistro({
  required UtilsDataApiRest utilsDataApiRest,
  required String coleccion,
  required Map<String, dynamic> params,
})

static Future<List<Map<String, dynamic>>> otenerRegistros({
  required UtilsDataApiRest utilsDataApiRest,
  required String coleccion,
  required Map<String, dynamic> params,
})

// Validaciones
static Future<bool> determinaSiActividadProductivaEstaOK({...})
static Future<bool> puedeGenerarCertificados({...})
static List<String> determinaPerfilUsuario(Map<String, dynamic> usuario)
```

### Integración Dual de Base de Datos

El sistema soporta:
- **MongoDB** (remoto) vía API REST
- **ObjectBox** (local) para cache/offline

```dart
// Consulta remota
final response = await utilsDataApiRest.obtenerData<ColeccionObjBox>(
  coleccion: coleccion,
  consulta: consulta,
  argsLocalBD: argsLocalBD,
  skip: '0',
);

// Consulta local
CloudDb.consultarRecursoLocal<ColeccionObjBox>(query)
```

### QrProvider (`lib/data/qr_provdier.dart`)

Encriptación/desencriptación de QR con AES-GCM:

```dart
// Generar QR encriptado
QrProvider().generaQR(idTransaccion: 'abc123')

// Desencriptar QR
QrProvider().desencriptaQR(qr: 'encrypted_string')
```

### SharedPreferences (`lib/data/shared_preferences.dart`)

Almacenamiento local simple:

```dart
class ShpTrazabilidad {
  // Almacena el ID de la última notificación vista
  String idUltimaNotificacion;

  // Inicializar
  Future<void> initPrefs();
}
```

---

## 11. Navegación

### Configuración con GoRouter

**Ubicación:** `lib/router/go_router.dart`

### Rutas Principales

```dart
// Autenticación
static const String loading = '/';
static const String login = '/login';
static const String registro = '/registro';

// Home
static const String inicio = '/inicio';

// Procesos industriales
static const String datosCosecha = '/cosecha';
static const String fichaCosechaProductor = '/cosecha/productor';
static const String fichaCosechaSecadero = '/cosecha/secadero';
static const String fichaCosechaPrestador = '/cosecha/prestador';
static const String seleccionTipoPesaje = '/pesaje';
static const String fichaPesaje = '/pesaje/ficha';
static const String loteHojaVerdeSapecadoSecadoCanchado = '/sapecado';
static const String fichaSapecadoHumedadAlcanzada = '/sapecado/ficha';
static const String seleccionLstPesajes = '/estacionamiento-inicio';
static const String datosEstacionamientoInicio = '/estacionamiento-inicio/ficha';
static const String seleccionEstacionamientoInicio = '/estacionamiento-fin';
static const String datosEstacionamientoFin = '/estacionamiento-fin/ficha';
static const String filtroParaMolienda = '/molienda';
static const String datosMolienda = '/molienda/ficha';
static const String filtroParaEnvasado = '/envasado';
static const String datosEnvasado = '/envasado/ficha';

// Administración
static const String misLotesYerba = '/mis-lotes';
static const String misLiquidaciones = '/liquidaciones';
static const String datosPerfilUsuario = '/perfil';
static const String masOpcionesView = '/mas-opciones';
```

### Enum de Rutas

El archivo contiene un enum `Rutas` que define:
- Path de la ruta
- Nombre para mostrar
- Breadcrumbs
- Perfiles permitidos
- Si es vista de administración

```dart
enum Rutas {
  inicio(Gorouter.inicio, 'Inicio', [], []),
  cosechaProductor(
    Gorouter.datosCosecha,
    'Acceso cosecha',
    [Gorouter.inicio, Gorouter.datosCosecha],
    ['PP', 'SE', 'PS'],
  ),
  // ...
}
```

### Navegación Programática

```dart
// Navegar a ruta
Gorouter.contextoGoRouter()?.customGo(Gorouter.login);

// Con parámetros
Gorouter.contextoGoRouter()?.go('/ficha/$id');

// Obtener parámetros
final id = GoRouterState.of(context).pathParameters['id'];
```

### Protección de Rutas

Las rutas están protegidas según el perfil del usuario:
- El enum `Rutas` define qué perfiles pueden acceder a cada ruta
- El sistema verifica el perfil antes de mostrar opciones de menú
- Las rutas no permitidas redirigen a `/inicio`

---

## 12. Flujo de Trabajo para Nuevas Features

### 1. Crear BLoC

```dart
// 1. Crear eventos (feature_name_event.dart)
part of 'feature_name_bloc.dart';

abstract class FeatureNameEvent extends Equatable {
  const FeatureNameEvent();
  @override
  List<Object?> get props => [];
}

class OnNuevoEvento extends FeatureNameEvent {
  final String parametro;
  const OnNuevoEvento({required this.parametro});
  @override
  List<Object?> get props => [parametro];
}

// 2. Crear estado (feature_name_state.dart)
part of 'feature_name_bloc.dart';

class FeatureNameState extends Equatable {
  final bool isWorking;
  final String error;
  final String accion;

  const FeatureNameState({
    this.isWorking = false,
    this.error = '',
    this.accion = '',
  });

  factory FeatureNameState.initial() => const FeatureNameState();

  FeatureNameState copyWith({
    bool? isWorking,
    String? error,
    String? accion,
  }) {
    return FeatureNameState(
      isWorking: isWorking ?? this.isWorking,
      error: error ?? this.error,
      accion: accion ?? this.accion,
    );
  }

  @override
  List<Object?> get props => [isWorking, error, accion];
}

// 3. Implementar BLoC (feature_name_bloc.dart)
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

part 'feature_name_event.dart';
part 'feature_name_state.dart';

class FeatureNameBloc extends Bloc<FeatureNameEvent, FeatureNameState> {
  final ApiRest apiRest;
  final UtilsDataApiRest utilsDataApiRest;

  FeatureNameBloc({
    required this.apiRest,
    required this.utilsDataApiRest,
  }) : super(FeatureNameState.initial()) {
    on<OnNuevoEvento>(_onNuevoEvento);
  }

  Future<void> _onNuevoEvento(
    OnNuevoEvento event,
    Emitter<FeatureNameState> emit,
  ) async {
    emit(state.copyWith(isWorking: true, accion: 'nuevoEvento'));
    try {
      // Lógica de negocio
      emit(state.copyWith(isWorking: false, error: ''));
    } catch (e) {
      emit(state.copyWith(isWorking: false, error: e.toString()));
    }
  }
}
```

### 2. Registrar BLoC

En `lib/init_config.dart`, agregar al método `blocInicio()`:

```dart
BlocProvider(
  create: (context) => FeatureNameBloc(
    apiRest: apiRest,
    utilsDataApiRest: utilsDataApiRest!,
  ),
),
```

### 3. Crear Vista

```dart
class FeatureNameView extends StatelessWidget {
  const FeatureNameView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<FeatureNameBloc, FeatureNameState>(
      listener: (context, state) {
        if (state.error.isNotEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.error)),
          );
        }
      },
      builder: (context, state) {
        if (state.isWorking) {
          return const LoadingTextoAnimado();
        }
        return Scaffold(
          appBar: AppBar(title: const Text('Feature Name')),
          body: FeatureNameContent(),
        );
      },
    );
  }
}
```

### 4. Agregar Ruta

En `lib/router/go_router.dart`:

```dart
// 1. Agregar constante de ruta
static const String featureName = '/feature-name';

// 2. Agregar al enum Rutas
featureName(
  Gorouter.featureName,
  'Feature Name',
  [Gorouter.inicio, Gorouter.featureName],
  ['PP', 'SE'], // Perfiles permitidos
),

// 3. Agregar GoRoute
GoRoute(
  path: featureName,
  builder: (context, state) => const FeatureNameView(),
),
```

---

## 13. Colecciones de Base de Datos

| Colección | Constante | Descripción |
|-----------|-----------|-------------|
| `usuario` | `Environment.coleccionUsuario` | Datos de usuarios |
| `transaccion` | `Environment.coleccionTransaccion` | Transacciones industriales |
| `partidaInmobiliaria` | `Environment.coleccionPartidaInmobiliaria` | Lotes/parcelas de tierra |
| `plantaProcesamiento` | `Environment.coleccionPlantaProcesamiento` | Plantas de procesamiento |
| `deposito` | `Environment.coleccionDeposito` | Depósitos/almacenes |
| `registroPesaje` | `Environment.coleccionRegistroPesaje` | Registros de báscula |
| `liquidacion` | `Environment.coleccionLiquidacion` | Liquidaciones de venta |
| `documentosUsuario` | `Environment.coleccionDocumentosUsuario` | Documentos del usuario |
| `certificadoA` | `Environment.coleccionCertificadoA` | Certificados tipo A |
| `produccionPrimaria` | `Environment.coleccionProduccionPrimaria` | Producción primaria |
| `estimacionProduccion` | `Environment.coleccionDdjjProductorPrimario` | DDJJ de producción |
| `historialAuditoria` | `Environment.coleccionHistorialAuditoria` | Historial de auditorías |
| `notificacion` | `Environment.coleccionNotificacion` | Notificaciones |
| `cetymConfig` | `Environment.coleccionConfigApp` | Configuración de la app |
| `actividadATM` | `Environment.coleccionActividadATM` | Actividades ATM |
| `actividadVinculadaATM` | `Environment.coleccionActividadVinculadaATM` | Actividades vinculadas |
| `actividadProductiva` | `Environment.coleccionActividadProductiva` | Actividades productivas |
| `firma` | `Environment.coleccionFirma` | Firmas de usuarios |
| `transaccionVenta` | `Environment.coleccionTransaccionVenta` | Transacciones de venta |
| `validacionIdentidad` | `Environment.coleccionValidacionIdentidad` | Validaciones de identidad |
| `localidad` | `Environment.coleccionLocalidad` | Localidades |
| `departamento` | `Environment.coleccionDepartamento` | Departamentos |
| `delegacion` | `Environment.coleccionDelegacion` | Delegaciones |

### Campos Comunes de Transacciones

```dart
// Identificadores
Environment.transaccionKeyIdPropietario  // 'idPropietario'
Environment.transaccionKeyIdAdministrador  // 'idAdministrador'
Environment.transaccionKeyIdPrestadorServicio  // 'idPrestadorServicio'

// Datos
Environment.transaccionKeyProducto  // 'producto'
Environment.transaccionKeyCantidad  // 'cantidad'
Environment.transaccionKeyFecha  // 'fechaHora'
Environment.transaccionKeyIdOrigen  // 'idOrigen'
Environment.transaccionKeyEstadoProcesamiento  // 'estadoProcesamiento'

// Subcolecciones por proceso
Environment.transaccionKeyCosecha  // 'cosecha'
Environment.transaccionKeyPesaje  // 'pesaje'
Environment.transaccionKeySapecadoSecadoCanchado  // 'sapecadoSecadoCanchado'
Environment.transaccionKeyEstacionamientoInicio  // 'estacionamientoInicio'
Environment.transaccionKeyEstacionamientoFin  // 'estacionamientoFin'
Environment.transaccionKeyMolienda  // 'molienda'
Environment.transaccionKeyEnvasado  // 'envasado'
```

---

## 14. Guía de Troubleshooting

### Errores Comunes

#### Error: "No se encontró el usuario logueado"
- Verificar que el token de sesión sea válido
- Verificar conexión con el backend
- Limpiar cache local y volver a iniciar sesión

#### Error: "Error en la integridad de los datos"
- Los datos del usuario fueron modificados externamente
- El SHA256 no coincide con los datos almacenados
- Solución: Cerrar sesión y volver a iniciar

#### Error: "Su perfil se encuentra bloqueado"
- El administrador bloqueó el perfil
- Contactar con soporte para regularizar situación

#### Error de certificados: "Para confeccionar el certificado..."
- El perfil debe estar en estado "activo"
- Verificar que el registro esté completo y aprobado

### Debugging

```dart
// Activar logs de debug (solo en desarrollo)
CloudDb.logDebug('Mensaje de debug');

// Capturar errores en Sentry
await Sentry.captureException(error, stackTrace: stackTrace);

// Ver estado del BLoC
print(context.read<MiBloc>().state);
```

### Configuración de Tolerancias

Las tolerancias de procesos se pueden configurar dinámicamente:

```dart
// En InitConfig
InitConfig().setPorcentajesToleranciaPorProcesoIndustrial({
  ProcesosIndustriales.pesaje: [0, 35], // Cambiar tolerancia de pesaje
});

// Configurar horas de expiración de HV
InitConfig().setHorasExpiracionHV(96); // Default: 72
```

### Regenerar Código

Cuando hay problemas con código generado:

```bash
# Limpiar todo
flutter clean

# Eliminar archivos generados
rm -rf build/
rm -rf .dart_tool/

# Reinstalar y regenerar
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
```

### Problemas de Compilación iOS

```bash
# Limpiar pods
cd ios
pod deintegrate
pod cache clean --all
pod install
cd ..
flutter clean
flutter pub get
```

### Problemas de Compilación Android

```bash
# Limpiar gradle
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
```

---

## Recursos Adicionales

- **Repositorio:** [URL del repositorio]
- **Documentación de API:** [URL de la documentación]
- **Paquetes Roble Sistemas:** Solicitar acceso al equipo

---

*Documento generado para el proyecto CeTYM v1.7.50 - Diciembre 2025*
