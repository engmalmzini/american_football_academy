import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/format_keys.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/training_format_provider.dart';

class TrainingFormatSelectionScreen extends ConsumerWidget {
  final bool fromSettings;

  const TrainingFormatSelectionScreen({
    super.key,
    this.fromSettings = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final selectedFormat = ref.watch(trainingFormatProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.selectFormatTitle),
        automaticallyImplyLeading: fromSettings,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.isAr
                    ? 'اختر نوع كرة القدم الأمريكية التي ترغب في أداء تدريباتك اليومية بناءً عليها:'
                    : 'Choose your American Football training format:',
                style: const TextStyle(
                  fontSize: 16,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: ListView(
                  children: [
                    _FormatOptionCard(
                      title: l10n.formatFlag,
                      description: l10n.formatFlagDesc,
                      icon: Icons.flag,
                      accentColor: AppColors.flagOrange,
                      isSelected: selectedFormat == FormatKeys.flag,
                      onTap: () {
                        ref.read(trainingFormatProvider.notifier).setFormat(FormatKeys.flag);
                      },
                    ),
                    const SizedBox(height: 16),
                    _FormatOptionCard(
                      title: l10n.formatTackle,
                      description: l10n.formatTackleDesc,
                      icon: Icons.shield,
                      accentColor: AppColors.gold,
                      isSelected: selectedFormat == FormatKeys.tackle,
                      onTap: () {
                        ref.read(trainingFormatProvider.notifier).setFormat(FormatKeys.tackle);
                      },
                    ),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  if (fromSettings) {
                    context.pop();
                  } else {
                    context.push('/onboarding/level');
                  }
                },
                child: Text(l10n.continueBtn),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FormatOptionCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final Color accentColor;
  final bool isSelected;
  final VoidCallback onTap;

  const _FormatOptionCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.accentColor,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.cardElevated : AppColors.cardBackground,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? accentColor : AppColors.surfaceBorder,
            width: isSelected ? 2.0 : 1.0,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: accentColor.withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  )
                ]
              : [],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: accentColor.withValues(alpha: 0.15),
              ),
              child: Icon(icon, color: accentColor, size: 32),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? AppColors.textWhite : AppColors.textWhite,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected) ...[
              const SizedBox(width: 8),
              Icon(Icons.check_circle, color: accentColor, size: 28),
            ],
          ],
        ),
      ),
    );
  }
}
