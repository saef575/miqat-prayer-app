import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:material_ui/material_ui.dart';

import '../services/web_compass.dart';
import '../state/app_controller.dart';
import '../widgets/city_picker_sheet.dart';
import '../widgets/islamic_pattern_painter.dart';

class QiblaScreen extends StatefulWidget {
  const QiblaScreen({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  State<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends State<QiblaScreen> {
  StreamSubscription<CompassEvent>? _nativeCompassSub;
  StreamSubscription<double>? _webCompassSub;

  double? _sensorHeading;
  double _manualHeading = 0;
  bool _hasSensor = false;
  bool _wasAligned = false;
  WebCompassStatus _webStatus = WebCompassStatus.unsupported;

  @override
  void initState() {
    super.initState();
    _initCompass();
  }

  Future<void> _initCompass() async {
    if (kIsWeb) {
      final status = await WebCompass.instance.start(requestPermission: false);
      if (!mounted) return;
      setState(() => _webStatus = status);
      if (status == WebCompassStatus.active) {
        _listenWebCompass();
      }
      return;
    }

    final events = FlutterCompass.events;
    if (events == null) return;

    _nativeCompassSub = events.listen(
      (event) {
        if (!mounted) return;
        final heading = event.heading;
        if (heading != null && heading.isFinite) {
          _updateSmoothedHeading((heading + 360) % 360);
        }
      },
      onError: (_) {
        if (mounted) setState(() => _hasSensor = false);
      },
    );
  }

  Future<void> _requestWebCompassPermission() async {
    final status = await WebCompass.instance.start(requestPermission: true);
    if (!mounted) return;
    setState(() => _webStatus = status);
    if (status == WebCompassStatus.active) {
      _listenWebCompass();
    } else if (status == WebCompassStatus.denied && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'لم يتم السماح للبوصلة. أعد فتح الصفحة أو فعّل الوصول للحركة من إعدادات Safari.',
          ),
        ),
      );
    }
  }

  void _listenWebCompass() {
    _webCompassSub?.cancel();
    _webCompassSub = WebCompass.instance.headings.listen((heading) {
      if (!mounted) return;
      _updateSmoothedHeading(heading);
    });
  }

  /// Smoothly interpolates compass angles across the 359°/0° boundary.
  void _updateSmoothedHeading(double rawHeading) {
    final normalized = (rawHeading + 360.0) % 360.0;
    setState(() {
      _hasSensor = true;
      if (_sensorHeading == null) {
        _sensorHeading = normalized;
      } else {
        final delta = _angleDifference(normalized, _sensorHeading!);
        _sensorHeading = (_sensorHeading! + delta * 0.28 + 360.0) % 360.0;
      }
    });
  }

  @override
  void dispose() {
    _nativeCompassSub?.cancel();
    _webCompassSub?.cancel();
    if (kIsWeb) {
      WebCompass.instance.stop();
    }
    super.dispose();
  }

  double _angleDifference(double target, double current) {
    var diff = (target - current + 540) % 360 - 180;
    if (diff < -180) diff += 360;
    return diff;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final qiblaBearing = widget.controller.qiblaBearing;
    final distanceKm = widget.controller.distanceToKaabaKm;
    final heading = _hasSensor ? (_sensorHeading ?? 0) : _manualHeading;

    final diff = _angleDifference(qiblaBearing, heading);
    final isAligned = diff.abs() <= 4.0;

    if (isAligned && !_wasAligned && _hasSensor) {
      HapticFeedback.mediumImpact();
    }
    _wasAligned = isAligned;

    final dialRotationRad = -heading * math.pi / 180.0;
    final qiblaNeedleRad = (qiblaBearing - heading) * math.pi / 180.0;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Location accuracy bar (crucial for accurate Qibla angle!)
          Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  Icon(
                    widget.controller.location.isGps
                        ? Icons.gps_fixed_rounded
                        : Icons.location_on_outlined,
                    color: colors.primary,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: InkWell(
                      onTap: () =>
                          CityPickerSheet.show(context, widget.controller),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.controller.location.displayLabel,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            widget.controller.location.isGps
                                ? 'موقعك الدقيق عبر GPS'
                                : 'اضغط لتغيير المدينة أو فعّل GPS لدقة أعلى',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurface.withValues(alpha: 0.62),
                              fontSize: 11.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: widget.controller.isDetectingLocation
                        ? null
                        : () async {
                            final err =
                                await widget.controller.detectGpsLocation();
                            if (err != null && context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(err)),
                              );
                            }
                          },
                    icon: widget.controller.isDetectingLocation
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.my_location_rounded, size: 16),
                    label: const Text('GPS'),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // iOS Safari explicit compass activation button
          if (kIsWeb && !_hasSensor && _webStatus == WebCompassStatus.needsPermission)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: FilledButton.icon(
                onPressed: _requestWebCompassPermission,
                icon: const Icon(Icons.explore_rounded),
                label: const Text('تفعيل البوصلة الحية للآيفون'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),

          if (kIsWeb && !_hasSensor && _webStatus == WebCompassStatus.denied)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: OutlinedButton.icon(
                onPressed: _requestWebCompassPermission,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('إعادة طلب إذن البوصلة'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),

          // Direction alignment banner
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isAligned
                  ? colors.primary.withValues(alpha: 0.16)
                  : colors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isAligned ? colors.primary : colors.outline,
                width: isAligned ? 1.6 : 1,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  isAligned
                      ? Icons.check_circle_rounded
                      : Icons.explore_outlined,
                  color: isAligned ? colors.primary : colors.secondary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    isAligned
                        ? 'أنت الآن متجه نحو القبلة الشريفة بدقة!'
                        : diff > 0
                            ? 'لفّ الجوال جهة اليمين (${diff.abs().round()}°)'
                            : 'لفّ الجوال جهة اليسار (${diff.abs().round()}°)',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: isAligned ? colors.primary : colors.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          // Compass Dial
          Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 260),
              width: 292,
              height: 292,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.surface,
                boxShadow: [
                  BoxShadow(
                    color: (isAligned ? colors.primary : Colors.black)
                        .withValues(alpha: isAligned ? 0.28 : 0.08),
                    blurRadius: isAligned ? 32 : 18,
                    spreadRadius: isAligned ? 4 : 0,
                  ),
                ],
                border: Border.all(
                  color: isAligned ? colors.primary : colors.outline,
                  width: isAligned ? 2.5 : 1.2,
                ),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Fixed top marker (top of iPhone)
                  Positioned(
                    top: 6,
                    child: Container(
                      width: 11,
                      height: 11,
                      decoration: BoxDecoration(
                        color: isAligned ? colors.primary : colors.secondary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),

                  // Rotating graduated dial
                  Transform.rotate(
                    angle: dialRotationRad,
                    child: CustomPaint(
                      size: const Size(272, 272),
                      painter: CompassDialPainter(
                        ringColor: colors.outline,
                        tickColor: colors.onSurface.withValues(alpha: 0.6),
                        accentColor: colors.secondary,
                        textColor: colors.onSurface,
                      ),
                    ),
                  ),

                  // Qibla Kaaba needle
                  Transform.rotate(
                    angle: qiblaNeedleRad,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: isAligned ? colors.primary : colors.secondary,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: (isAligned
                                        ? colors.primary
                                        : colors.secondary)
                                    .withValues(alpha: 0.45),
                                blurRadius: 12,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.mosque_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        Container(
                          width: 4,
                          height: 74,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                isAligned ? colors.primary : colors.secondary,
                                (isAligned ? colors.primary : colors.secondary)
                                    .withValues(alpha: 0.2),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(height: 80),
                      ],
                    ),
                  ),

                  // Center hub
                  Container(
                    width: 62,
                    height: 62,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: colors.surface,
                      border: Border.all(
                        color: isAligned ? colors.primary : colors.secondary,
                        width: 2.5,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${qiblaBearing.round()}°',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: isAligned ? colors.primary : colors.onSurface,
                          ),
                        ),
                        Text(
                          'القبلة',
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontSize: 10,
                            color: colors.onSurface.withValues(alpha: 0.65),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),

          // Live sensor status OR manual fallback slider
          if (_hasSensor)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Text(
                'البوصلة الحية مفعّلة (اتجاهك الحالي: ${heading.round()}°) • امسك الجوال مسطّحاً وبعيداً عن المعادن',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
            )
          else
            Card(
              margin: const EdgeInsets.only(bottom: 14),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          size: 18,
                          color: colors.secondary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _webStatus == WebCompassStatus.needsPermission
                                ? 'اضغط "تفعيل البوصلة الحية للآيفون" بالأعلى لتشغيل حساس البوصلة'
                                : 'لا يوجد حساس بوصلة نشط — يمكنك المعاينة يدوياً بالشريط:',
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Slider(
                      value: _manualHeading,
                      min: 0,
                      max: 359,
                      label: '${_manualHeading.round()}°',
                      onChanged: (v) => setState(() => _manualHeading = v),
                    ),
                  ],
                ),
              ),
            ),

          // Stats row
          Row(
            children: [
              Expanded(
                child: _QiblaInfoTile(
                  icon: Icons.navigation_rounded,
                  label: 'زاوية القبلة',
                  value: '${qiblaBearing.toStringAsFixed(1)}° من الشمال',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _QiblaInfoTile(
                  icon: Icons.straighten_rounded,
                  label: 'المسافة لمكة',
                  value: '${distanceKm.round()} كم',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QiblaInfoTile extends StatelessWidget {
  const _QiblaInfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Column(
          children: [
            Icon(icon, color: colors.primary, size: 22),
            const SizedBox(height: 6),
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurface.withValues(alpha: 0.65),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
