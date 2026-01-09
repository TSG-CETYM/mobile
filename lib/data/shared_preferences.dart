import 'package:shared_preferences/shared_preferences.dart';
class ShpTrazabilidad {
  static final ShpTrazabilidad _instancia = ShpTrazabilidad._internal();
  factory ShpTrazabilidad() {
    return _instancia;
  }
  ShpTrazabilidad._internal();
  late SharedPreferences _prefs;
  void limpiarPreferencias() {
    _prefs.clear();
  }
  Future<void> initPrefs() async {
    _prefs = await SharedPreferences.getInstance();
  }
  String get idUltimaNotificacion => _prefs.getString('idUltimaNotificacion') ?? '';
  set idUltimaNotificacion(String value) {
    _prefs.setString('idUltimaNotificacion', value);
  }
}
