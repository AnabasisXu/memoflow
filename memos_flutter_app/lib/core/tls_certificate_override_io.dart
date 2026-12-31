import 'dart:io';

class _IgnoreTlsCertificateHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    final client = super.createHttpClient(context);
    client.badCertificateCallback = (_, _, _) => true;
    return client;
  }
}

void applyTlsCertificateOverride(bool ignore) {
  if (ignore) {
    HttpOverrides.global = _IgnoreTlsCertificateHttpOverrides();
  } else if (HttpOverrides.global is _IgnoreTlsCertificateHttpOverrides) {
    HttpOverrides.global = null;
  }
}
