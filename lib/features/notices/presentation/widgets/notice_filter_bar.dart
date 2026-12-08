import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/core/theme/app_theme.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';
import 'package:notice_101/features/notices/presentation/providers/notices_providers.dart';

/// Filter bar with All / Unread chips and bonus Category filter chips.
class NoticeFilterBar extends ConsumerWidget {
  const NoticeFilterBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spacing = context.spacing;
    final activeFilter = ref.watch(noticeFilterControllerProvider);
    final activeCategory = ref.watch(categoryFilterControllerProvider);
    final unreadCount = ref.watch(unreadCountProvider);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: spacing.lg),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Wrap(
          spacing: spacing.sm,
          runSpacing: spacing.sm,
          children: [
            _FilterPill(
              label: 'filters.all'.tr(),
              selected:
                  activeFilter == NoticeFilter.all && activeCategory == null,
              onTap: () {
                ref
                    .read(noticeFilterControllerProvider.notifier)
                    .setFilter(NoticeFilter.all);
                ref.read(categoryFilterControllerProvider.notifier).clear();
              },
            ),
            _FilterPill(
              label: unreadCount > 0
                  ? '${'filters.unread'.tr()} ($unreadCount)'
                  : 'filters.unread'.tr(),
              selected: activeFilter == NoticeFilter.unread,
              onTap: () {
                final next = activeFilter == NoticeFilter.unread
                    ? NoticeFilter.all
                    : NoticeFilter.unread;
                ref
                    .read(noticeFilterControllerProvider.notifier)
                    .setFilter(next);
              },
            ),
            for (final category in NoticeCategory.values)
              _FilterPill(
                label: 'filters.${category.key}'.tr(),
                selected: activeCategory == category,
                onTap: () => ref
                    .read(categoryFilterControllerProvider.notifier)
                    .toggle(category),
              ),
          ],
        ),
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(spacing.chipRadius),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: EdgeInsets.symmetric(
          horizontal: spacing.md,
          vertical: spacing.xs + spacing.xxs,
        ),
        decoration: BoxDecoration(
          color: selected ? colors.primary : colors.surfaceCard,
          borderRadius: BorderRadius.circular(spacing.chipRadius),
          border: Border.all(
            color: selected ? colors.primary : colors.borderSubtle,
          ),
        ),
        child: Text(
          label,
          style: context.textTheme.labelMedium?.copyWith(
            color: selected ? Colors.white : colors.inkSecondary,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
