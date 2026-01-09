import 'package:flutter_security_provider/encriptar_modelo_gcm.dart';
import 'package:yerba_mate_app/env/env.dart';
class QrProvider {
  QrProvider._();
  static final QrProvider _instance = QrProvider._();
  static final JsonAesGcmEncryptor _enc = JsonAesGcmEncryptor(
    stringKey: Env.keyQr,
  );
  factory QrProvider() => _instance;
  String generaQR({required String idTransaccion}) {
    final Map<String, dynamic> qr = {'CETYM': idTransaccion};
    return _enc.encryptJson(qr);
  }
  String desencriptaQR({required String qr}) {
    final Map<String, dynamic> data = _enc.decryptJson(qr);
    return data['CETYM'] ?? '';
  }
}
