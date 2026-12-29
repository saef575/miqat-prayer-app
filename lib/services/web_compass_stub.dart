import 'dart:async';

enum WebCompassStatus {
  unsupported,
  needsPermission,
  active,
  denied,
}

class WebCompass {
  WebCompass._();

  static final WebCompass instance = WebCompass._();

  bool get isSupported => false;
  bool get needsExplicitPermission => false;

  Stream<double> get headings => const Stream<double>.empty();

  Future<WebCompassStatus> start({bool requestPermission = false}) async {
    return WebCompassStatus.unsupported;
  }

  void stop() {}
}
