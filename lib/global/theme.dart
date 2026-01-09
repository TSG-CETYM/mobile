import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:view_ui_flutter/theme/theme.dart';
double defaultTextSmall = 13;
double defaultTextMedium = 15;
double defaultTextLarge = 17;
double defaultTextTitleSmall = 20;
double defaultTextTitleMedium = 22;
double defaultTextTitleLarge = 24;
double defaultTextHeadlineSmall = 28;
double defaultTextHeadlineMedium = 30;
double defaultTextHeadlineLarge = 32;
class ThemeCDM {
  ThemeCDM._();
  static final instance = ThemeCDM._();
  static double bordeRadius = 10;
  static double bordeRadiusBotones = 40;
  static double barraDivisoriaWidth = 1.3;
  static const Color colorAzulCeTYM = Color(0xFF012F37);
  static const Color colorVerdeOscuroCeTYM = Color(0xFF1C7332);
  static const Color colorVerdeClaroCeTYM = Color(0xFF88BF54);
  static const Color colorBlancoLoginPage = Color(0xFFFAFAFA);
  static Color colorRojo = const Color.fromRGBO(255, 60, 50, 1);
  static Color colorBlanco = Colors.white;
  static Color colorVerde = Color(0xFF42D778);
  static const Color colorMarron = Color(0xff5B5048);
  static const Color fondoTerminal = Color(0xFF11131D);
  static Color colorPrimario =
      const Color(0xFF42D778);
  static FlexScheme scheme = FlexScheme.greenM3;
  static const colorFondoMarron = Color(0xffFCF5EB);
  static Color colorAppBarThemeLight = const Color.fromARGB(255, 186, 230, 176);
  static Color colorAppBarThemeDark = const Color.fromARGB(255, 43, 80, 43);
  double anchoLineaRemarcado = 0.8;
  ThemeMode themeMode = ThemeMode.system;
  static TextStyle style = GoogleFonts.notoSans();
  late ThemeData lightTheme;
  late ThemeData darkTheme;
  void initTheme({ThemeData? lightTheme, ThemeData? darkTheme}) {
    Color scaffoldColorLight = !kIsWeb ? Colors.white : colorFondoMarron;
    this.lightTheme = lightTheme ??
        FlexThemeData.light(
          primaryContainer: Colors.black12,
          scheme: scheme,
          scaffoldBackground: scaffoldColorLight,
          surfaceMode: FlexSurfaceMode.levelSurfacesLowScaffold,
          blendLevel: 9,
          tooltipsMatchBackground: true,
          appBarStyle: FlexAppBarStyle.scaffoldBackground,
          subThemesData: FlexSubThemesData(
            fabSchemeColor: SchemeColor.primary,
            interactionEffects: true,
            tintedDisabledControls: true,
            useM2StyleDividerInM3: true,
            inputDecoratorIsFilled: true,
            inputDecoratorBorderType: FlexInputBorderType.outline,
            alignedDropdown: true,
            navigationRailUseIndicator: true,
            navigationRailLabelType: NavigationRailLabelType.all,
            defaultRadius: bordeRadius,
            filledButtonRadius: bordeRadiusBotones,
            inputDecoratorFillColor: Colors.white,
          ),
          surfaceTint: Colors.white,
          textTheme: TextTheme(
            bodySmall:
                style.copyWith(fontSize: defaultTextSmall, color: colorMarron),
            bodyMedium:
                style.copyWith(fontSize: defaultTextMedium, color: colorMarron),
            bodyLarge: style.copyWith(fontSize: defaultTextLarge),
            titleSmall: style.copyWith(
                fontSize: defaultTextTitleSmall,
                fontWeight: FontWeight.w500,
                color: colorMarron),
            titleMedium: style.copyWith(
              fontSize: defaultTextTitleMedium,
              fontWeight: FontWeight.w500,
            ),
            titleLarge: style.copyWith(
                fontSize: defaultTextTitleLarge, color: fondoTerminal),
            headlineSmall: style.copyWith(
                fontSize: defaultTextHeadlineSmall, color: fondoTerminal),
            headlineMedium: style.copyWith(
                fontSize: defaultTextHeadlineMedium, color: fondoTerminal),
            headlineLarge: style.copyWith(
                fontSize: defaultTextHeadlineLarge, color: fondoTerminal),
          ),
          tones: FlexTones.vivid(Brightness.light),
          visualDensity: FlexColorScheme.comfortablePlatformDensity,
          cupertinoOverrideTheme:
              const CupertinoThemeData(applyThemeToAll: true),
          useMaterial3: true,
          fontFamily: GoogleFonts.robotoFlex().fontFamily,
          swapLegacyOnMaterial3: true,
        ).copyWith(
            dividerTheme:
                const DividerThemeData(thickness: 0.3, color: Colors.grey));
    this.darkTheme = darkTheme ??
        FlexThemeData.dark(
          scheme: scheme,
          surfaceMode: FlexSurfaceMode.levelSurfacesLowScaffold,
          blendLevel: 15,
          tooltipsMatchBackground: true,
          appBarStyle: FlexAppBarStyle.scaffoldBackground,
          subThemesData: FlexSubThemesData(
            fabSchemeColor: SchemeColor.primary,
            defaultRadius: bordeRadius,
            elevatedButtonRadius: bordeRadius,
            inputDecoratorIsFilled: false,
            switchThumbFixedSize: true,
            filledButtonRadius: bordeRadiusBotones,
            buttonPadding:
                const EdgeInsets.symmetric(horizontal: 15, vertical: 7),
            inputDecoratorBorderType: FlexInputBorderType.outline,
            inputDecoratorBorderWidth: 0.4,
            inputDecoratorFocusedBorderWidth: 1.2,
            outlinedButtonBorderWidth: 0.2,
          ),
          textTheme: TextTheme(
            bodySmall:
                style.copyWith(fontSize: defaultTextSmall, color: colorBlanco),
            bodyMedium:
                style.copyWith(fontSize: defaultTextMedium, color: colorBlanco),
            bodyLarge:
                style.copyWith(fontSize: defaultTextLarge, color: colorBlanco),
            titleSmall: style.copyWith(
                fontSize: defaultTextTitleSmall,
                fontWeight: FontWeight.w500,
                color: colorBlanco),
            titleMedium: style.copyWith(
                fontSize: defaultTextTitleMedium,
                fontWeight: FontWeight.bold,
                color: colorBlanco),
            titleLarge: style.copyWith(
                fontSize: defaultTextTitleLarge, color: colorBlanco),
            headlineSmall: style.copyWith(
                fontSize: defaultTextHeadlineSmall, color: colorBlanco),
            headlineMedium: style.copyWith(
                fontSize: defaultTextHeadlineMedium, color: colorBlanco),
            headlineLarge: style.copyWith(
                fontSize: defaultTextHeadlineLarge, color: colorBlanco),
          ),
          visualDensity: FlexColorScheme.comfortablePlatformDensity,
          useMaterial3: true,
          fontFamily: style.fontFamily,
          swapLegacyOnMaterial3: true,
        ).copyWith(
            dividerTheme:
                const DividerThemeData(thickness: 0.3, color: Colors.grey));
    ThemeModel().initTheme(
        altoCampos: 40,
        paddingInput: const EdgeInsets.only(left: 5, right: 5, bottom: 5),
        colorPrimario: colorVerde,
        cdmAzul: colorVerde,
        lightTheme: lightTheme,
        bordeRadius: 10,
        colorTitulosCajasDeTexto: colorMarron.withValues(alpha: 0.7),
        sizeTituloTextfield: 15,
        darkTheme: darkTheme);
  }
}
