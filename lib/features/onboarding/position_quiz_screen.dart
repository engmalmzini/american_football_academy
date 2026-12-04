import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/position_quiz_data.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/position_provider.dart';

class PositionQuizScreen extends ConsumerStatefulWidget {
  final bool fromSettings;

  const PositionQuizScreen({
    super.key,
    this.fromSettings = false,
  });

  @override
  ConsumerState<PositionQuizScreen> createState() => _PositionQuizScreenState();
}

class _PositionQuizScreenState extends ConsumerState<PositionQuizScreen> {
  int _currentQuestionIndex = 0;
  String? _selectedPositionRecommendation;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final questions = PositionQuizData.questions;
    final currentQ = questions[_currentQuestionIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.takeQuiz),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LinearProgressIndicator(
                value: (_currentQuestionIndex + 1) / questions.length,
                backgroundColor: AppColors.surfaceBorder,
                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.gold),
              ),
              const SizedBox(height: 24),
              Text(
                l10n.isAr ? currentQ.questionAr : currentQ.questionEn,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textWhite,
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: ListView.separated(
                  itemCount: currentQ.options.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final option = currentQ.options[index];
                    return ListTile(
                      tileColor: AppColors.cardBackground,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: const BorderSide(color: AppColors.surfaceBorder),
                      ),
                      title: Text(
                        l10n.isAr ? option.textAr : option.textEn,
                        style: const TextStyle(color: AppColors.textWhite, fontSize: 15),
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios, color: AppColors.gold, size: 16),
                      onTap: () {
                        _selectedPositionRecommendation = option.recommendedPosition;
                        if (_currentQuestionIndex < questions.length - 1) {
                          setState(() {
                            _currentQuestionIndex++;
                          });
                        } else {
                          _showResultDialog(context, l10n, _selectedPositionRecommendation!);
                        }
                      },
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

  void _showResultDialog(BuildContext context, AppLocalizations l10n, String posKey) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          l10n.isAr ? 'المركز الموصى به لمهاراتك' : 'Recommended Position',
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.stars, color: AppColors.gold, size: 56),
            const SizedBox(height: 12),
            Text(
              l10n.positionName(posKey),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textWhite,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.positionDesc(posKey),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              ref.read(positionProvider.notifier).setPosition(posKey);
              Navigator.of(ctx).pop();
              if (widget.fromSettings) {
                context.pop();
              } else {
                context.push('/onboarding/position');
              }
            },
            child: Text(l10n.isAr ? 'اعتماد هذا المركز' : 'Select This Position'),
          ),
        ],
      ),
    );
  }
}
