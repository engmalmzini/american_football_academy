import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/exercise_catalog.dart';
import '../../core/constants/position_keys.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/position_provider.dart';
import '../../providers/training_format_provider.dart';

class ExerciseLibraryScreen extends ConsumerStatefulWidget {
  const ExerciseLibraryScreen({super.key});

  @override
  ConsumerState<ExerciseLibraryScreen> createState() => _ExerciseLibraryScreenState();
}

class _ExerciseLibraryScreenState extends ConsumerState<ExerciseLibraryScreen> {
  String _searchQuery = '';
  String _selectedCategory = 'all';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final activeFormat = ref.watch(trainingFormatProvider);
    final activePosition = ref.watch(positionProvider);

    final allDrills = ExerciseCatalog.catalog.where((e) {
      final matchesFormat = e.format == 'both' || e.format == activeFormat;
      final related = ExerciseCatalog.relatedPositions(activePosition);
      final matchesPosition = e.targetPosition == 'all' ||
          e.targetPosition == PositionKeys.athletic ||
          related.contains(e.targetPosition);
      final matchesSearch = _searchQuery.isEmpty ||
          e.localizedName(l10n.langCode).toLowerCase().contains(_searchQuery.toLowerCase()) ||
          e.category.toLowerCase().contains(_searchQuery.toLowerCase());

      final matchesCategory = _selectedCategory == 'all' || e.category == _selectedCategory;

      return matchesFormat && matchesPosition && matchesSearch && matchesCategory;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        title: Text(l10n.navLibrary),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Search Field
              TextField(
                onChanged: (val) {
                  setState(() {
                    _searchQuery = val;
                  });
                },
                style: const TextStyle(color: AppColors.textWhite),
                decoration: InputDecoration(
                  hintText: l10n.isAr ? 'بحث عن تمرين أو مهارة...' : 'Search drills or skills...',
                  hintStyle: const TextStyle(color: AppColors.textSecondary),
                  prefixIcon: const Icon(Icons.search, color: AppColors.gold),
                  filled: true,
                  fillColor: AppColors.cardBackground,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppColors.surfaceBorder),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Category Filter Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _FilterChip(
                      label: l10n.isAr ? 'الكل' : 'All',
                      isSelected: _selectedCategory == 'all',
                      onTap: () => setState(() => _selectedCategory = 'all'),
                    ),
                    _FilterChip(
                      label: l10n.isAr ? 'إحماء' : 'Warmup',
                      isSelected: _selectedCategory == 'warmup',
                      onTap: () => setState(() => _selectedCategory = 'warmup'),
                    ),
                    _FilterChip(
                      label: l10n.isAr ? 'رمي وتمرير' : 'Throwing',
                      isSelected: _selectedCategory == 'throwing',
                      onTap: () => setState(() => _selectedCategory = 'throwing'),
                    ),
                    _FilterChip(
                      label: l10n.isAr ? 'رسم مسارات' : 'Routes',
                      isSelected: _selectedCategory == 'route_running',
                      onTap: () => setState(() => _selectedCategory = 'route_running'),
                    ),
                    _FilterChip(
                      label: l10n.isAr ? 'سحب العلم' : 'Flag Pulling',
                      isSelected: _selectedCategory == 'flag_pulling',
                      onTap: () => setState(() => _selectedCategory = 'flag_pulling'),
                    ),
                    _FilterChip(
                      label: l10n.isAr ? 'رشاقة وسرعة' : 'Agility',
                      isSelected: _selectedCategory == 'agility',
                      onTap: () => setState(() => _selectedCategory = 'agility'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Drills Catalog List
              Expanded(
                child: allDrills.isEmpty
                    ? Center(
                        child: Text(
                          l10n.isAr ? 'لا توجد تمارين مطابقة' : 'No drills found',
                          style: const TextStyle(color: AppColors.textSecondary),
                        ),
                      )
                    : ListView.separated(
                        itemCount: allDrills.length,
                        separatorBuilder: (context, index) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final drill = allDrills[index];
                          return GestureDetector(
                            onTap: () => context.push('/exercise/${drill.id}'),
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.cardBackground,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: AppColors.surfaceBorder),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppColors.gold.withValues(alpha: 0.15),
                                    ),
                                    child: const Icon(Icons.sports_football, color: AppColors.gold),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          drill.localizedName(l10n.langCode),
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.textWhite,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          drill.localizedDescription(l10n.langCode),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(Icons.chevron_right, color: AppColors.gold),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) => onTap(),
        selectedColor: AppColors.gold,
        backgroundColor: AppColors.cardBackground,
        labelStyle: TextStyle(
          color: isSelected ? Colors.black : AppColors.textWhite,
          fontWeight: FontWeight.bold,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(
            color: isSelected ? AppColors.gold : AppColors.surfaceBorder,
          ),
        ),
      ),
    );
  }
}
