import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/core/theme/app_theme.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';

/// Notice list item that expands in place, shows non-color unread cues,
/// supports swipe-to-toggle read state, and displays an optional attachment chip.
class NoticeCard extends StatelessWidget {
  const NoticeCard({
    required this.notice,
    required this.isExpanded,
    required this.onTap,
    required this.onSwipeToggleRead,
    this.onAttachmentTap,
    super.key,
  });

  final Notice notice;
  final bool isExpanded;
  final VoidCallback onTap;
  final VoidCallback onSwipeToggleRead;
  final VoidCallback? onAttachmentTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final lang = context.locale.languageCode;
    final isUnread = !notice.isRead;

    return Dismissible(
      key: ValueKey('swipe_${notice.id}'),
      direction: DismissDirection.horizontal,
      confirmDismiss: (_) async {
        onSwipeToggleRead();
        return false;
      },
      background: _SwipeActionBackground(
        alignment: Alignment.centerLeft,
        icon: isUnread
            ? Icons.mark_email_read_rounded
            : Icons.mark_email_unread_rounded,
        label: isUnread
            ? 'actions.mark_read'.tr()
            : 'actions.mark_unread'.tr(),
      ),
      secondaryBackground: _SwipeActionBackground(
        alignment: Alignment.centerRight,
        icon: isUnread
            ? Icons.mark_email_read_rounded
            : Icons.mark_email_unread_rounded,
        label: isUnread
            ? 'actions.mark_read'.tr()
            : 'actions.mark_unread'.tr(),
      ),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: isUnread ? colors.surfaceCard : colors.surfaceReadCard,
          borderRadius: BorderRadius.circular(spacing.cardRadius),
          border: Border.all(
            color: isUnread ? colors.borderUnread : colors.borderSubtle,
            width: isUnread ? 1.2 : 1,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(spacing.cardRadius),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(spacing.cardRadius),
            child: Padding(
              padding: EdgeInsets.all(spacing.md + spacing.xxs),
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 200),
                opacity: isUnread ? 1.0 : 0.72,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _CategoryIconBox(
                          category: notice.category,
                          isUnread: isUnread,
                        ),
                        SizedBox(width: spacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (isUnread) ...[
                                    Padding(
                                      padding: EdgeInsets.only(
                                        top: spacing.xs + spacing.xxs,
                                        right: spacing.xs + spacing.xxs,
                                      ),
                                      child: Container(
                                        width: 7,
                                        height: 7,
                                        decoration: BoxDecoration(
                                          color: colors.primary,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ),
                                  ],
                                  Expanded(
                                    child: Text(
                                      notice.titleFor(lang),
                                      style: context.textTheme.titleMedium
                                          ?.copyWith(
                                        fontWeight: isUnread
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                        color: isUnread
                                            ? colors.inkPrimary
                                            : colors.inkSecondary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: spacing.xs),
                              Text(
                                '${notice.publishedAt} · ${'filters.${notice.category.key}'.tr()}',
                                style: context.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: spacing.sm),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            if (isUnread)
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: spacing.sm,
                                  vertical: spacing.xxs,
                                ),
                                decoration: BoxDecoration(
                                  color: colors.primaryTint,
                                  borderRadius: BorderRadius.circular(
                                    spacing.chipRadius,
                                  ),
                                ),
                                child: Text(
                                  'new_badge'.tr(),
                                  style: context.textTheme.labelMedium?.copyWith(
                                    color: colors.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            SizedBox(height: spacing.xs),
                            Icon(
                              isExpanded
                                  ? Icons.keyboard_arrow_up_rounded
                                  : Icons.keyboard_arrow_down_rounded,
                              size: 18,
                              color: colors.inkMuted,
                            ),
                          ],
                        ),
                      ],
                    ),
                    AnimatedCrossFade(
                      firstChild: const SizedBox.shrink(),
                      secondChild: Padding(
                        padding: EdgeInsets.only(
                          top: spacing.md,
                          left: 40 + spacing.md,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Divider(
                              height: 1,
                              color: colors.borderSubtle,
                            ),
                            SizedBox(height: spacing.sm),
                            Text(
                              notice.bodyFor(lang),
                              style: context.textTheme.bodyMedium?.copyWith(
                                color: colors.inkPrimary,
                              ),
                            ),
                            if (notice.attachmentUrl != null) ...[
                              SizedBox(height: spacing.sm),
                              ActionChip(
                                avatar: Icon(
                                  Icons.attach_file_rounded,
                                  size: 16,
                                  color: colors.primary,
                                ),
                                label: Text(
                                  'actions.attachment'.tr(),
                                  style: context.textTheme.labelMedium
                                      ?.copyWith(color: colors.primary),
                                ),
                                backgroundColor: colors.primaryTint,
                                side: BorderSide(color: colors.borderUnread),
                                onPressed: onAttachmentTap,
                              ),
                            ],
                          ],
                        ),
                      ),
                      crossFadeState: isExpanded
                          ? CrossFadeState.showSecond
                          : CrossFadeState.showFirst,
                      duration: const Duration(milliseconds: 200),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryIconBox extends StatelessWidget {
  const _CategoryIconBox({
    required this.category,
    required this.isUnread,
  });

  final NoticeCategory category;
  final bool isUnread;

  IconData get _icon => switch (category) {
        NoticeCategory.exams => Icons.campaign_rounded,
        NoticeCategory.classes => Icons.videocam_rounded,
        NoticeCategory.general => Icons.event_note_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;

    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: isUnread ? colors.primaryTint : colors.surfaceBackground,
        borderRadius: BorderRadius.circular(spacing.iconBoxRadius),
        border: Border.all(
          color: isUnread ? colors.borderUnread : colors.borderSubtle,
        ),
      ),
      child: Icon(
        _icon,
        size: 20,
        color: isUnread ? colors.primary : colors.inkMuted,
      ),
    );
  }
}

class _SwipeActionBackground extends StatelessWidget {
  const _SwipeActionBackground({
    required this.alignment,
    required this.icon,
    required this.label,
  });

  final Alignment alignment;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;

    return Container(
      alignment: alignment,
      padding: EdgeInsets.symmetric(horizontal: spacing.lg),
      decoration: BoxDecoration(
        color: colors.primaryTint,
        borderRadius: BorderRadius.circular(spacing.cardRadius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: colors.primary, size: 18),
          SizedBox(width: spacing.xs),
          Text(
            label,
            style: context.textTheme.labelMedium?.copyWith(
              color: colors.primary,
            ),
          ),
        ],
      ),
    );
  }
}
