import 'dart:io';

class _IgnoreTlsCertificateHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    final client = super.createHttpClient(context);
    client.badCertificateCallback = (_, _, _) => true;
    return client;
  }
}

bool _tlsOverrideApplied = false;

void applyTlsCertificateOverride(bool ignore) {
  if (ignore) {
    HttpOverrides.global = _IgnoreTlsCertificateHttpOverrides();
    _tlsOverrideApplied = true;
  } else if (_tlsOverrideApplied) {
    HttpOverrides.global = null;
    _tlsOverrideApplied = false;
  }
}
