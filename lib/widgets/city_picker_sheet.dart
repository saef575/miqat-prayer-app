import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/cities_data.dart';
import '../models/prayer_models.dart';
import '../services/city_search_service.dart';
import '../state/app_controller.dart';

class CityPickerSheet extends StatefulWidget {
  const CityPickerSheet({
    super.key,
    required this.controller,
  });

  final AppController controller;

  static Future<void> show(BuildContext context, AppController controller) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => CityPickerSheet(controller: controller),
    );
  }

  @override
  State<CityPickerSheet> createState() => _CityPickerSheetState();
}

class _CityPickerSheetState extends State<CityPickerSheet> {
  String _query = '';
  CityRegion _selectedRegion = CityRegion.all;
  List<CityLocation> _onlineResults = const [];
  bool _isSearchingOnline = false;
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    setState(() {
      _query = value;
      if (value.trim().length < 2) {
        _onlineResults = const [];
        _isSearchingOnline = false;
      }
    });

    _debounce?.cancel();
    final trimmed = value.trim();
    if (trimmed.length < 2) return;

    _debounce = Timer(const Duration(milliseconds: 450), () async {
      if (!mounted) return;
      setState(() => _isSearchingOnline = true);
      final results = await CitySearchService.searchOnline(trimmed);
      if (!mounted || _query.trim() != trimmed) return;
      setState(() {
        _onlineResults = results;
        _isSearchingOnline = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final offlineMatches = CitiesData.filter(
      query: _query,
      region: _selectedRegion,
    );

    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final isDetecting = widget.controller.isDetectingLocation;
        return DraggableScrollableSheet(
          initialChildSize: 0.84,
          minChildSize: 0.55,
          maxChildSize: 0.94,
          expand: false,
          builder: (context, scrollController) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'اختيار المدينة أو الموقع',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'أكثر من ${CitiesData.all.length} مدينة مدمجة + بحث عالمي مباشر لأي مدينة أو قرية',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurface.withValues(alpha: 0.65),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: isDetecting
                        ? null
                        : () async {
                            final error =
                                await widget.controller.detectGpsLocation();
                            if (!context.mounted) return;
                            if (error != null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(error)),
                              );
                            } else {
                              Navigator.of(context).pop();
                            }
                          },
                    icon: isDetecting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.my_location_rounded),
                    label: Text(
                      isDetecting
                          ? 'جاري تحديد موقعك عبر GPS...'
                          : 'تحديد موقعي تلقائياً (GPS)',
                    ),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    onChanged: _onSearchChanged,
                    decoration: InputDecoration(
                      hintText: 'ابحث عن أي مدينة أو محافظة في العالم...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _isSearchingOnline
                          ? const Padding(
                              padding: EdgeInsets.all(12),
                              child: SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                            )
                          : null,
                      filled: true,
                      fillColor: colors.surfaceContainerHighest
                          .withValues(alpha: 0.6),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 38,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: CityRegion.values.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final region = CityRegion.values[index];
                        return ChoiceChip(
                          label: Text(region.arabicLabel),
                          selected: _selectedRegion == region,
                          onSelected: (_) {
                            setState(() => _selectedRegion = region);
                          },
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: ListView(
                      controller: scrollController,
                      children: [
                        if (offlineMatches.isNotEmpty) ...[
                          _ListSectionLabel(
                            text: _query.trim().isEmpty
                                ? 'المدن المدمجة (${offlineMatches.length})'
                                : 'نتائج القائمة المدمجة (${offlineMatches.length})',
                          ),
                          ...offlineMatches.map(
                            (city) => _CityTile(
                              city: city,
                              isSelected: !widget.controller.location.isGps &&
                                  widget.controller.location.name ==
                                      city.name &&
                                  widget.controller.location.country ==
                                      city.country,
                              onTap: () async {
                                await widget.controller.setCity(city);
                                if (context.mounted) {
                                  Navigator.of(context).pop();
                                }
                              },
                            ),
                          ),
                        ],
                        if (_onlineResults.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          _ListSectionLabel(
                            text:
                                'نتائج البحث العالمي (${_onlineResults.length})',
                          ),
                          ..._onlineResults.map(
                            (city) => _CityTile(
                              city: city,
                              isSelected: false,
                              isOnline: true,
                              onTap: () async {
                                await widget.controller.setCity(city);
                                if (context.mounted) {
                                  Navigator.of(context).pop();
                                }
                              },
                            ),
                          ),
                        ],
                        if (offlineMatches.isEmpty &&
                            _onlineResults.isEmpty &&
                            !_isSearchingOnline)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 36),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.travel_explore_rounded,
                                  size: 42,
                                  color: colors.onSurface.withValues(alpha: 0.4),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  'لم يتم العثور على مدينة بهذا الاسم',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'جرب كتابة اسم المدينة بشكل آخر أو استخدم زر GPS بالأعلى',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color:
                                        colors.onSurface.withValues(alpha: 0.6),
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _ListSectionLabel extends StatelessWidget {
  const _ListSectionLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: Theme.of(context).colorScheme.primary,
            ),
      ),
    );
  }
}

class _CityTile extends StatelessWidget {
  const _CityTile({
    required this.city,
    required this.isSelected,
    required this.onTap,
    this.isOnline = false,
  });

  final CityLocation city;
  final bool isSelected;
  final VoidCallback onTap;
  final bool isOnline;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: ListTile(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: isSelected
                ? colors.primary
                : colors.outline.withValues(alpha: 0.45),
          ),
        ),
        tileColor: isSelected
            ? colors.primary.withValues(alpha: 0.1)
            : colors.surface,
        leading: Icon(
          isOnline ? Icons.public_rounded : Icons.location_city_rounded,
          color: isSelected
              ? colors.primary
              : colors.onSurface.withValues(alpha: 0.6),
        ),
        title: Text(
          city.name,
          style: TextStyle(
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
        subtitle: Text(city.country),
        trailing: isSelected
            ? Icon(Icons.check_circle_rounded, color: colors.primary)
            : null,
        onTap: onTap,
      ),
    );
  }
}
