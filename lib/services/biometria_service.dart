import 'package:local_auth/local_auth.dart';

class BiometriaService {
  final LocalAuthentication _auth = LocalAuthentication();

  Future<bool> podeUsarBiometria() async {
    return await _auth.canCheckBiometrics || await _auth.isDeviceSupported();
  }

  Future<bool> autenticar() async {
    return await _auth.authenticate(
      localizedReason: 'Confirme a sua identidade para abrir o app.',
    );
  }
}
