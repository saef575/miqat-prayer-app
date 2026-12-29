import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../data/adhkar_data.dart';
import '../state/app_controller.dart';

class AdhkarScreen extends StatefulWidget {
  const AdhkarScreen({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  State<AdhkarScreen> createState() => _AdhkarScreenState();
}

class _AdhkarScreenState extends State<AdhkarScreen> {
  int _selectedSection = 0; // 0: الأذكار, 1: المسبحة الإلكترونية
  DhikrCategory _selectedCategory = DhikrCategory.morning;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: SegmentedButton<int>(
            segments: const [
              ButtonSegment(
                value: 0,
                icon: Icon(Icons.menu_book_rounded),
                label: Text('الأذكار اليومية'),
              ),
              ButtonSegment(
                value: 1,
                icon: Icon(Icons.touch_app_rounded),
                label: Text('المسبحة الإلكترونية'),
              ),
            ],
            selected: {_selectedSection},
            onSelectionChanged: (values) {
              setState(() => _selectedSection = values.first);
            },
          ),
        ),
        Expanded(
          child: _selectedSection == 0
              ? _AdhkarListView(
                  controller: widget.controller,
                  category: _selectedCategory,
                  onCategoryChanged: (cat) =>
                      setState(() => _selectedCategory = cat),
                )
              : _TasbihView(controller: widget.controller),
        ),
      ],
    );
  }
}

class _AdhkarListView extends StatelessWidget {
  const _AdhkarListView({
    required this.controller,
    required this.category,
    required this.onCategoryChanged,
  });

  final AppController controller;
  final DhikrCategory category;
  final ValueChanged<DhikrCategory> onCategoryChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final items = AdhkarData.byCategory(category);
    final completedAll = items.every(
      (item) => controller.dhikrDoneCount(item.id) >= item.targetCount,
    );

    return Column(
      children: [
        SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: DhikrCategory.values.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final cat = DhikrCategory.values[index];
              final isSelected = cat == category;
              return ChoiceChip(
                label: Text(cat.arabicTitle),
                selected: isSelected,
                onSelected: (_) => onCategoryChanged(cat),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        if (completedAll)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: colors.primary.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Icon(Icons.verified_rounded, color: colors.primary),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'تقبل الله منك! أتممت جميع أذكار هذا القسم.',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  TextButton(
                    onPressed: () => controller.resetAdhkarCategory(category),
                    child: const Text('إعادة'),
                  ),
                ],
              ),
            ),
          ),
        Expanded(
          child: ListView.separated(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final item = items[index];
              final done = controller.dhikrDoneCount(item.id);
              final remaining = (item.targetCount - done).clamp(
                0,
                item.targetCount,
              );
              final isComplete = remaining == 0;
              final progress = item.targetCount > 0
                  ? (done / item.targetCount).clamp(0.0, 1.0)
                  : 1.0;

              return InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: isComplete
                    ? null
                    : () {
                        HapticFeedback.lightImpact();
                        controller.incrementDhikr(item);
                      },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: isComplete
                        ? colors.primary.withValues(alpha: 0.08)
                        : colors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isComplete ? colors.primary : colors.outline,
                      width: isComplete ? 1.4 : 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        item.text,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          height: 1.8,
                          fontWeight: FontWeight.w600,
                          color: isComplete
                              ? colors.onSurface.withValues(alpha: 0.65)
                              : colors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.reference,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onSurface.withValues(alpha: 0.6),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          SizedBox(
                            width: 48,
                            height: 48,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                CircularProgressIndicator(
                                  value: progress,
                                  strokeWidth: 4,
                                  backgroundColor:
                                      colors.outline.withValues(alpha: 0.5),
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    isComplete
                                        ? colors.primary
                                        : colors.secondary,
                                  ),
                                ),
                                isComplete
                                    ? Icon(
                                        Icons.check_rounded,
                                        color: colors.primary,
                                        size: 22,
                                      )
                                    : Text(
                                        '$remaining',
                                        style: theme.textTheme.labelLarge
                                            ?.copyWith(
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _TasbihView extends StatelessWidget {
  const _TasbihView({required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final preset = controller.activeTasbihPreset;
    final count = controller.tasbihCount;
    final target = controller.tasbihTarget;
    final progress = target > 0 ? (count / target).clamp(0.0, 1.0) : 0.0;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Preset selector chips
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: AdhkarData.tasbihPresets.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final item = AdhkarData.tasbihPresets[index];
                final isSelected = index == controller.tasbihPresetIndex;
                return ChoiceChip(
                  label: Text(item.phrase),
                  selected: isSelected,
                  onSelected: (_) => controller.selectTasbihPreset(index),
                );
              },
            ),
          ),
          const SizedBox(height: 18),

          // Active phrase card
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              child: Column(
                children: [
                  Text(
                    preset.phrase,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: colors.primary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    preset.subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurface.withValues(alpha: 0.65),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 26),

          // Big tactile counter ring
          Center(
            child: GestureDetector(
              onTap: () async {
                final reachedGoal = await controller.incrementTasbih();
                if (reachedGoal) {
                  await HapticFeedback.heavyImpact();
                } else {
                  await HapticFeedback.lightImpact();
                }
              },
              child: SizedBox(
                width: 236,
                height: 236,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 236,
                      height: 236,
                      child: CircularProgressIndicator(
                        value: target > 0 ? progress : 1.0,
                        strokeWidth: 10,
                        strokeCap: StrokeCap.round,
                        backgroundColor: colors.outline.withValues(alpha: 0.45),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          target > 0 && count >= target
                              ? colors.secondary
                              : colors.primary,
                        ),
                      ),
                    ),
                    Container(
                      width: 204,
                      height: 204,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: colors.surface,
                        boxShadow: [
                          BoxShadow(
                            color: colors.primary.withValues(alpha: 0.14),
                            blurRadius: 20,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '$count',
                            style: theme.textTheme.displayLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: colors.primary,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          Text(
                            target > 0 ? 'الهدف: $target' : 'عدّ مفتوح',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colors.onSurface.withValues(alpha: 0.65),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'اضغط للتسبيح',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colors.secondary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Target selector & Reset
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [33, 99, 100, 0].map((goal) {
              final isSelected = target == goal;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: FilterChip(
                  label: Text(goal == 0 ? 'مفتوح' : '$goal'),
                  selected: isSelected,
                  onSelected: (_) => controller.setTasbihTarget(goal),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),

          // Footer stats & reset
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Icon(Icons.auto_awesome_rounded, color: colors.secondary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'إجمالي تسبيحاتك: ${controller.tasbihLifetimeTotal}',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: controller.resetTasbihCount,
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: const Text('تصفير'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
