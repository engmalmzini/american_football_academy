import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/post_model.dart';
import '../../../providers/auth_provider.dart';
import '../guest_participation_gate.dart';

class PostOverflowMenu extends ConsumerWidget {
  const PostOverflowMenu({
    super.key,
    required this.post,
    this.iconColor = AppColors.textMuted,
  });

  final PostModel post;
  final Color iconColor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final me = ref.watch(authServiceProvider).currentUser?.uid;
    final isOwnPost = me != null && post.authorUid != null && post.authorUid == me;
    if (isOwnPost) return const SizedBox.shrink();

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {},
      child: PopupMenuButton<String>(
        tooltip: l10n.moreOptions,
        padding: EdgeInsets.zero,
        icon: Icon(Icons.more_vert_rounded, color: iconColor, size: 22),
        color: AppColors.cardElevated,
        onSelected: (value) {
          if (value == 'report') {
            reportPostFlow(context, ref, post);
          }
        },
        itemBuilder: (_) => [
          PopupMenuItem(
            value: 'report',
            child: Row(
              children: [
                const Icon(
                  Icons.flag_outlined,
                  color: AppColors.errorRed,
                  size: 18,
                ),
                const SizedBox(width: 10),
                Text(l10n.reportPost),
              ],
            ),
          ),
        ],
      ),
    );
  }

}

Future<void> reportPostFlow(
  BuildContext context,
  WidgetRef ref,
  PostModel post,
) async {
  final l10n = context.l10n;
  final me = ref.read(authServiceProvider).currentUser?.uid;
  if (me != null && post.authorUid != null && post.authorUid == me) {
    return;
  }

  final ok = await ensureParticipationAccess(context, ref);
  if (!ok || !context.mounted) return;

  final reporterUid = ref.read(authServiceProvider).currentUser?.uid;
  if (reporterUid == null) return;
  if (post.authorUid != null && post.authorUid == reporterUid) return;

  final reasons = <String, String>{
    'spam': l10n.reportReasonSpam,
    'harassment': l10n.reportReasonHarassment,
    'inappropriate': l10n.reportReasonInappropriate,
    'copyright': l10n.reportReasonCopyright,
    'other': l10n.reportReasonOther,
  };

  var selected = 'inappropriate';
  final confirmed = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.cardBackground,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) {
      return StatefulBuilder(
        builder: (ctx, setModal) {
          return SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                16,
                20,
                20 + MediaQuery.viewInsetsOf(ctx).bottom,
              ),
              child: SingleChildScrollView(
                child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceBorder,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.reportPostTitle,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.reportPostBody,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (final entry in reasons.entries)
                    RadioListTile<String>(
                      value: entry.key,
                      groupValue: selected,
                      activeColor: AppColors.gold,
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        entry.value,
                        style: const TextStyle(fontSize: 14),
                      ),
                      onChanged: (value) {
                        if (value == null) return;
                        setModal(() => selected = value);
                      },
                    ),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    child: Text(l10n.reportSubmit),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: Text(l10n.cancel),
                  ),
                ],
                ),
              ),
            ),
          );
        },
      );
    },
  );

  if (confirmed != true || !context.mounted) return;

  try {
    await ref.read(firestoreServiceProvider).reportPost(
          postId: post.id,
          reason: reasons[selected] ?? l10n.reportReasonInappropriate,
          reporterUid: reporterUid,
        );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.reportThanks)),
    );
  } catch (e) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.reportFailed)),
    );
  }
}
