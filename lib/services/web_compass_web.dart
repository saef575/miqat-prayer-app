import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

enum WebCompassStatus {
  unsupported,
  needsPermission,
  active,
  denied,
}

class WebCompass {
  WebCompass._();

  static final WebCompass instance = WebCompass._();

  final StreamController<double> _controller =
      StreamController<double>.broadcast();
  JSFunction? _listener;
  bool _listening = false;

  JSObject? get _deviceOrientationCtor {
    final global = globalContext;
    if (!global.has('DeviceOrientationEvent')) return null;
    final ctor = global.getProperty('DeviceOrientationEvent'.toJS);
    if (ctor == null || ctor.isUndefinedOrNull) return null;
    return ctor as JSObject;
  }

  bool get isSupported => _deviceOrientationCtor != null;

  bool get needsExplicitPermission {
    final ctor = _deviceOrientationCtor;
    if (ctor == null) return false;
    return ctor.has('requestPermission');
  }

  Stream<double> get headings => _controller.stream;

  Future<WebCompassStatus> start({bool requestPermission = false}) async {
    final ctor = _deviceOrientationCtor;
    if (ctor == null) return WebCompassStatus.unsupported;

    if (ctor.has('requestPermission')) {
      if (!requestPermission) {
        return WebCompassStatus.needsPermission;
      }
      try {
        final promise = ctor.callMethod<JSPromise<JSString>>(
          'requestPermission'.toJS,
        );
        final result = (await promise.toDart).toDart;
        if (result != 'granted') {
          return WebCompassStatus.denied;
        }
      } catch (_) {
        return WebCompassStatus.denied;
      }
    }

    _attachListeners();
    return WebCompassStatus.active;
  }

  void _attachListeners() {
    if (_listening) return;
    _listening = true;

    _listener = ((web.Event rawEvent) {
      final eventObj = rawEvent as JSObject;
      double? heading;

      // 1) iOS Safari provides exact magnetic heading via webkitCompassHeading (0..360 CW from North)
      if (eventObj.has('webkitCompassHeading')) {
        final val = eventObj.getProperty('webkitCompassHeading'.toJS);
        if (val != null && val.isA<JSNumber>()) {
          final h = (val as JSNumber).toDartDouble;
          if (h.isFinite && h >= 0) {
            heading = (h + _screenOrientationAngle()) % 360.0;
          }
        }
      }

      // 2) Android Chrome absolute orientation fallback (alpha is CCW from North)
      if (heading == null && eventObj.has('alpha')) {
        final isAbsolute = eventObj.has('absolute') &&
            eventObj.getProperty('absolute'.toJS)?.isA<JSBoolean>() == true &&
            (eventObj.getProperty('absolute'.toJS) as JSBoolean).toDart;
        final isAbsoluteEvent = rawEvent.type == 'deviceorientationabsolute';

        if (isAbsolute || isAbsoluteEvent) {
          final alphaVal = eventObj.getProperty('alpha'.toJS);
          if (alphaVal != null && alphaVal.isA<JSNumber>()) {
            final alpha = (alphaVal as JSNumber).toDartDouble;
            if (alpha.isFinite) {
              heading = (360.0 - alpha + _screenOrientationAngle()) % 360.0;
            }
          }
        }
      }

      if (heading != null && !_controller.isClosed) {
        _controller.add((heading + 360.0) % 360.0);
      }
    }).toJS;

    web.window.addEventListener('deviceorientationabsolute', _listener);
    web.window.addEventListener('deviceorientation', _listener);
  }

  double _screenOrientationAngle() {
    try {
      return web.window.screen.orientation.angle.toDouble();
    } catch (_) {
      return 0.0;
    }
  }

  void stop() {
    if (!_listening || _listener == null) return;
    web.window.removeEventListener('deviceorientationabsolute', _listener);
    web.window.removeEventListener('deviceorientation', _listener);
    _listening = false;
  }
}
