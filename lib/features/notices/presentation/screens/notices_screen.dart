import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/core/theme/app_theme.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';
import 'package:notice_101/features/notices/presentation/providers/notices_providers.dart';
import 'package:notice_101/features/notices/presentation/widgets/notice_card.dart';
import 'package:notice_101/features/notices/presentation/widgets/notice_filter_bar.dart';
import 'package:notice_101/features/notices/presentation/widgets/notices_header.dart';
import 'package:notice_101/features/notices/presentation/widgets/notices_skeleton.dart';
import 'package:notice_101/features/notices/presentation/widgets/notices_state_view.dart';

/// Single-screen Notice Board. Notices expand in place (no detail route).
class NoticesScreen extends ConsumerWidget {
  const NoticesScreen({super.key});

  Future<void> _handleNoticeTap(
    BuildContext context,
    WidgetRef ref,
    Notice notice,
  ) async {
    ref.read(expandedNoticeIdsProvider.notifier).toggle(notice.id);
    if (!notice.isRead) {
      await _markReadWithFeedback(context, ref, notice.id);
    }
  }

  Future<void> _markReadWithFeedback(
    BuildContext context,
    WidgetRef ref,
    String id,
  ) async {
    final ok = await ref
        .read(noticesControllerProvider.notifier)
        .markAsRead(id);
    if (!ok && context.mounted) {
      _showActionSnackbar(
        context,
        message: 'snackbar.mark_read_failed'.tr(),
        actionLabel: 'snackbar.retry'.tr(),
        onAction: () => _markReadWithFeedback(context, ref, id),
      );
    }
  }

  Future<void> _handleSwipeToggle(
    BuildContext context,
    WidgetRef ref,
    Notice notice,
  ) async {
    final notifier = ref.read(noticesControllerProvider.notifier);
    final wasUnread = !notice.isRead;
    final ok = wasUnread
        ? await notifier.markAsRead(notice.id)
        : await notifier.markAsUnread(notice.id);

    if (!context.mounted) return;

    if (!ok) {
      _showActionSnackbar(
        context,
        message: 'snackbar.mark_read_failed'.tr(),
        actionLabel: 'snackbar.retry'.tr(),
        onAction: () => _handleSwipeToggle(context, ref, notice),
      );
      return;
    }

    _showActionSnackbar(
      context,
      message: wasUnread
          ? 'snackbar.marked_read'.tr()
          : 'snackbar.marked_unread'.tr(),
      actionLabel: 'snackbar.undo'.tr(),
      onAction: () => wasUnread
          ? notifier.markAsUnread(notice.id)
          : notifier.markAsRead(notice.id),
    );
  }

  Future<void> _handleMarkAllRead(BuildContext context, WidgetRef ref) async {
    final ok = await ref
        .read(noticesControllerProvider.notifier)
        .markAllAsRead();
    if (!ok && context.mounted) {
      _showActionSnackbar(
        context,
        message: 'snackbar.mark_all_failed'.tr(),
        actionLabel: 'snackbar.retry'.tr(),
        onAction: () => _handleMarkAllRead(context, ref),
      );
    }
  }

  void _showActionSnackbar(
    BuildContext context, {
    required String message,
    required String actionLabel,
    required VoidCallback onAction,
  }) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        action: SnackBarAction(label: actionLabel, onPressed: onAction),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spacing = context.spacing;
    final noticesAsync = ref.watch(noticesControllerProvider);
    final filtered = ref.watch(filteredNoticesProvider);
    final expandedIds = ref.watch(expandedNoticeIdsProvider);
    final activeFilter = ref.watch(noticeFilterControllerProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            NoticesHeader(
              onMarkAllRead: () => _handleMarkAllRead(context, ref),
            ),
            const NoticeFilterBar(),
            SizedBox(height: spacing.md),
            Expanded(
              child: noticesAsync.when(
                skipLoadingOnReload: false,
                skipLoadingOnRefresh: false,
                loading: () => const NoticesSkeleton(),
                error: (_, _) => NoticesStateView.error(
                  onRetry: () =>
                      ref.read(noticesControllerProvider.notifier).refresh(),
                ),
                data: (allNotices) {
                  if (allNotices.isEmpty) {
                    return RefreshIndicator(
                      onRefresh: () => ref
                          .read(noticesControllerProvider.notifier)
                          .refresh(),
                      child: LayoutBuilder(
                        builder: (context, constraints) => ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: [
                            SizedBox(
                              height: constraints.maxHeight,
                              child: NoticesStateView.empty(),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  if (filtered.isEmpty) {
                    return RefreshIndicator(
                      onRefresh: () => ref
                          .read(noticesControllerProvider.notifier)
                          .refresh(),
                      child: LayoutBuilder(
                        builder: (context, constraints) => ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: [
                            SizedBox(
                              height: constraints.maxHeight,
                              child: activeFilter == NoticeFilter.unread
                                  ? NoticesStateView.unreadEmpty()
                                  : NoticesStateView.empty(),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () =>
                        ref.read(noticesControllerProvider.notifier).refresh(),
                    child: ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(
                        spacing.lg,
                        spacing.xs,
                        spacing.lg,
                        spacing.xl,
                      ),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => SizedBox(height: spacing.md),
                      itemBuilder: (context, index) {
                        final notice = filtered[index];
                        return NoticeCard(
                          notice: notice,
                          isExpanded: expandedIds.contains(notice.id),
                          onTap: () => _handleNoticeTap(context, ref, notice),
                          onSwipeToggleRead: () =>
                              _handleSwipeToggle(context, ref, notice),
                          onAttachmentTap: notice.attachmentUrl == null
                              ? null
                              : () {
                                  ScaffoldMessenger.of(context)
                                    ..hideCurrentSnackBar()
                                    ..showSnackBar(
                                      SnackBar(
                                        content: Text(notice.attachmentUrl!),
                                      ),
                                    );
                                },
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
