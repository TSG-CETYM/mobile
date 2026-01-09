import 'package:envied/envied.dart';
import 'package:yerba_mate_app/global/environment.dart';
part 'env.g.dart';

@Envied(path: '.env')
abstract class Env {
  static const String typeEnvironment = String.fromEnvironment(
    'APP_ENV',
    defaultValue: Environment.test,
  );
  static String get clientId {
    switch (Env.typeEnvironment) {
      case Environment.produccion:
        return Env.clientIdProduccion;
      case Environment.test:
        return Env.clientIdTest;
      default:
        return Env.clientIdDesarrollo;
    }
  }

  static String get clientSecret {
    switch (Env.typeEnvironment) {
      case Environment.produccion:
        return Env.clientSecretProduccion;
      case Environment.test:
        return Env.clientSecretTest;
      default:
        return Env.clientSecretDesarrollo;
    }
  }

  static String get endpointApi {
    switch (Env.typeEnvironment) {
      case Environment.produccion:
        return Env.endpointApiProduccion;
      case Environment.test:
        return Env.endpointApiTest;
      default:
        return Env.endpointApiDesarrollo;
    }
  }

  static String get endpointAuth {
    switch (Env.typeEnvironment) {
      case Environment.produccion:
        return Env.endpointAuthProduccion;
      case Environment.test:
        return Env.endpointAuthTest;
      default:
        return Env.endpointAuthDesarrollo;
    }
  }

  static String get endpointSocket {
    switch (Env.typeEnvironment) {
      case Environment.produccion:
        return Env.endpointSocketProduccion;
      case Environment.test:
        return Env.endpointSocketTest;
      default:
        return Env.endpointSocketDesarrollo;
    }
  }

  static bool get environmentProduccion {
    return Env.typeEnvironment == Environment.produccion;
  }

  @EnviedField(varName: 'SENTRY_DSN')
  static const String sentryDsn = _Env.sentryDsn;
  @EnviedField(varName: 'KEYQR', obfuscate: true)
  static String keyQr = _Env.keyQr;
  @EnviedField(varName: 'CLIENT_ID_DES', obfuscate: true)
  static String clientIdDesarrollo = _Env.clientIdDesarrollo;
  @EnviedField(varName: 'CLIENT_SECRET_DES', obfuscate: true)
  static String clientSecretDesarrollo = _Env.clientSecretDesarrollo;
  @EnviedField(varName: 'ENDPOINT_API_DES')
  static const String endpointApiDesarrollo = _Env.endpointApiDesarrollo;
  @EnviedField(varName: 'ENDPOINT_AUTH_DES')
  static const String endpointAuthDesarrollo = _Env.endpointAuthDesarrollo;
  @EnviedField(varName: 'ENDPOINT_SOCKET_DES')
  static const String endpointSocketDesarrollo = _Env.endpointSocketDesarrollo;
  @EnviedField(varName: 'CLIENT_ID_PRO', obfuscate: true)
  static String clientIdProduccion = _Env.clientIdProduccion;
  @EnviedField(varName: 'CLIENT_SECRET_PRO', obfuscate: true)
  static String clientSecretProduccion = _Env.clientSecretProduccion;
  @EnviedField(varName: 'ENDPOINT_API_PRO')
  static const String endpointApiProduccion = _Env.endpointApiProduccion;
  @EnviedField(varName: 'ENDPOINT_AUTH_PRO')
  static const String endpointAuthProduccion = _Env.endpointAuthProduccion;
  @EnviedField(varName: 'ENDPOINT_SOCKET_PRO')
  static const String endpointSocketProduccion = _Env.endpointSocketProduccion;
  @EnviedField(varName: 'CLIENT_ID_TES', obfuscate: true)
  static String clientIdTest = _Env.clientIdTest;
  @EnviedField(varName: 'CLIENT_SECRET_TES', obfuscate: true)
  static String clientSecretTest = _Env.clientSecretTest;
  @EnviedField(varName: 'ENDPOINT_API_TES')
  static const String endpointApiTest = _Env.endpointApiTest;
  @EnviedField(varName: 'ENDPOINT_AUTH_TES')
  static const String endpointAuthTest = _Env.endpointAuthTest;
  @EnviedField(varName: 'ENDPOINT_SOCKET_TES')
  static const String endpointSocketTest = _Env.endpointSocketTest;
}
