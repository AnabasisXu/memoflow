import 'tls_certificate_override_stub.dart'
    if (dart.library.io) 'tls_certificate_override_io.dart' as impl;

/// Global switch for the "忽略证书校验" login option: when enabled, HTTP clients
/// accept self-signed / untrusted certificates (private or LAN Memos servers).
void applyTlsCertificateOverride(bool ignore) {
  impl.applyTlsCertificateOverride(ignore);
}
