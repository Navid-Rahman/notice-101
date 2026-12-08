import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/core/theme/app_theme.dart';

/// Centered state view for Empty, Unread-Empty, and Error states.
class NoticesStateView extends StatelessWidget {
  const NoticesStateView._({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.isError = false,
    this.actionLabel,
    this.onAction,
  });

  factory NoticesStateView.empty() => NoticesStateView._(
    icon: Icons.campaign_rounded,
    title: 'states.empty_title'.tr(),
    subtitle: 'states.empty_subtitle'.tr(),
  );

  factory NoticesStateView.unreadEmpty() => NoticesStateView._(
    icon: Icons.done_all_rounded,
    title: 'states.unread_empty_title'.tr(),
    subtitle: 'states.unread_empty_subtitle'.tr(),
  );

  factory NoticesStateView.error({required VoidCallback onRetry}) =>
      NoticesStateView._(
        icon: Icons.warning_amber_rounded,
        isError: true,
        title: 'states.error_title'.tr(),
        subtitle: 'states.error_subtitle'.tr(),
        actionLabel: 'states.retry'.tr(),
        onAction: onRetry,
      );

  final IconData icon;
  final bool isError;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;

    return Center(
      child: Padding(
        padding: EdgeInsets.all(spacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: isError ? colors.errorTint : colors.primaryTint,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 34,
                color: isError ? colors.error : colors.primary,
              ),
            ),
            SizedBox(height: spacing.lg),
            Text(
              title,
              textAlign: TextAlign.center,
              style: context.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 17,
              ),
            ),
            SizedBox(height: spacing.sm),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: context.textTheme.bodyMedium,
            ),
            if (actionLabel != null && onAction != null) ...[
              SizedBox(height: spacing.lg),
              FilledButton(
                onPressed: onAction,
                style: FilledButton.styleFrom(
                  backgroundColor: colors.primary,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(
                    horizontal: spacing.xl,
                    vertical: spacing.md,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(spacing.chipRadius),
                  ),
                ),
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
