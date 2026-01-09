import 'package:auth_api_rest_mobile/bloc/auth/auth_bloc.dart';
import 'package:auth_api_rest_mobile/bloc/simple_bloc_observer_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:view_ui_flutter/bloc/menu/menu_bloc.dart';
import 'package:view_ui_flutter/bloc/notificaciones/notificaciones_bloc.dart';
import 'package:view_ui_flutter/data/shp_ui.dart';
import 'package:view_ui_flutter/widgets/notificacion/notificacion_widget.dart';
import 'package:yerba_mate_app/bloc/bloc_listeners_trazabilidad.dart';
import 'package:yerba_mate_app/data/shared_preferences.dart';
import 'package:yerba_mate_app/env/env.dart';
import 'package:yerba_mate_app/firebase_options.dart';
import 'package:yerba_mate_app/global/environment.dart';
import 'package:yerba_mate_app/global/theme.dart';
import 'package:yerba_mate_app/init_config.dart';
import 'package:yerba_mate_app/router/go_router.dart';
import 'package:yerba_mate_app/widgets/custom_scroll_behavior.dart';
void main() async {
  Sentry.runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
      ]);
      await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      SystemChrome.setSystemUIOverlayStyle(
        SystemUiOverlayStyle(statusBarColor: ThemeCDM.colorBlancoLoginPage),
      );
      await SentryFlutter.init(
        (options) {
          options.dsn = Env.sentryDsn;
          options.environment = Env.typeEnvironment;
          options
            ..enableNativeCrashHandling = true
            ..attachThreads = true
            ..attachStacktrace = true
            ..captureFailedRequests =
                true
            ..enableAutoNativeBreadcrumbs =
                true
            ..enableAutoPerformanceTracing =
                true
            ..enableWatchdogTerminationTracking =
                true;
          options
            ..enableAutoSessionTracking = true
            ..autoSessionTrackingInterval = const Duration(seconds: 30);
          options
            ..tracesSampleRate = (Env.typeEnvironment == 'desarrollo')
                ? 1.0
                : 0.20
            ..profilesSampleRate = (Env.typeEnvironment == 'desarrollo')
                ? 1.0
                : 0.10;
          options
            ..attachScreenshot = true
            ..screenshotQuality = SentryScreenshotQuality
                .medium
            ..attachViewHierarchy = true
            ..maxBreadcrumbs =
                300
            ..enablePrintBreadcrumbs = true
            ..enableUserInteractionBreadcrumbs = true
            ..recordHttpBreadcrumbs = true
            ..enableFramesTracking = true
            ..enableUserInteractionTracing = true
            ..anrEnabled =
                true
            ..enableAppHangTracking =
                true
            ..appHangTimeoutInterval = const Duration(
              seconds: 2,
            );
          options.beforeSend = (SentryEvent event, Hint hint) {
            return event;
          };
        },
        appRunner: () async {
          await ShpTrazabilidad().initPrefs();
          runApp(
            SentryWidget(
              child: DefaultAssetBundle(
                bundle: SentryAssetBundle(),
                child: MyApp(),
              ),
            ),
          );
        },
      );
    },
    (error, stackTrace) async {
      await Sentry.captureException(error, stackTrace: stackTrace);
    },
  );
}
class MyApp extends StatefulWidget {
  const MyApp({super.key});
  @override
  State<MyApp> createState() => _MyAppState();
}
class _MyAppState extends State<MyApp> {
  final _router = Gorouter();
  final configApp = InitConfig();
  bool isInit = false;
  @override
  void initState() {
    Bloc.observer = SimpleBlocObserverAuth();
    _router.initGorouter();
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: configApp.init(
        coleccionAuth: Environment.coleccionUsuario,
        redirectUri: RedirectUri.loginPost,
        origenColeccion: Environment.origenColeccion,
        coleccionFuncionesBackend: Environment.coleccionFuncionesBackend,
        soloColeccionesOrigen: false,
      ),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.amber),
          );
        }
        return MultiBlocProvider(
          providers: [
            ...configApp.authApiRest.lstBlocsAuth,
            ...configApp.blocInicio(),
          ],
          child: Builder(
            builder: (context) {
              if (!isInit) {
                isInit = true;
                context.read<MenuBloc>().add(OnInitEvent());
              }
              return BlocListener<AuthBloc, AuthState>(
                listener: (context, state) async {
                  if (state.error.isEmpty) {
                    if (state.accion == AuthBloc.blocOnLoginAuth &&
                        !state.isWorking) {
                      if (!state.isLoggedIn) {
                        Gorouter.contextoGoRouter()?.customGo(Gorouter.login);
                      }
                    }
                    if (state.accion == AuthBloc.blocOnLogoutAuth) {
                      Gorouter.contextoGoRouter()?.customGo(Gorouter.login);
                    }
                  }
                },
                child: BlocBuilder<MenuBloc, MenuState>(
                  buildWhen: (previous, current) =>
                      previous.theme != current.theme,
                  builder: (context, stateMenu) {
                    return MaterialApp.router(
                      localizationsDelegates: const [
                        GlobalMaterialLocalizations.delegate,
                        GlobalWidgetsLocalizations.delegate,
                        GlobalCupertinoLocalizations.delegate,
                      ],
                      supportedLocales: [
                        const Locale('es'),
                        const Locale('en'),
                      ],
                      locale: const Locale('es'),
                      scrollBehavior: MyCustomScrollBehavior(),
                      routeInformationParser:
                          _router.router.routeInformationParser,
                      routerDelegate: _router.router.routerDelegate,
                      routeInformationProvider:
                          _router.router.routeInformationProvider,
                      debugShowCheckedModeBanner: (!Env.environmentProduccion),
                      title: 'Trazabilidad de Yerba Mate',
                      darkTheme: configApp.theme.darkTheme,
                      themeMode: stateMenu.theme,
                      theme: ShpUi().modoOscuro
                          ? configApp.theme.darkTheme
                          : configApp.theme.lightTheme,
                      builder: (context, child) => Stack(
                        alignment: Alignment.topCenter,
                        children: [
                          const BlocListenersTrazabilidad(),
                          child!,
                          BlocBuilder<NotificacionesBloc, NotificacionesState>(
                            builder: (context, state) {
                              return Material(
                                color: Colors.transparent,
                                child: Stack(
                                  alignment: Alignment.topCenter,
                                  children: [
                                    Column(
                                      mainAxisSize: MainAxisSize.min,
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      children: [
                                        ...state.notificaciones.entries.map(
                                          (e) => NotificacionWidget(
                                            indice: e.key,
                                            notificacion: e.value,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    );
                  },
                ),
              );
            },
          ),
        );
      },
    );
  }
}
