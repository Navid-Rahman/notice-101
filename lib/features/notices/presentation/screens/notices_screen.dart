import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/core/theme/app_theme.dart';
import 'package:notice_101/features/notices/presentation/providers/notices_providers.dart';
import 'package:notice_101/features/notices/presentation/widgets/notice_filter_bar.dart';
import 'package:notice_101/features/notices/presentation/widgets/notices_header.dart';

/// Single-screen Notice Board. Notices expand in place (no detail route).
class NoticesScreen extends ConsumerWidget {
  const NoticesScreen({super.key});

  Future<void> _handleMarkAllRead(BuildContext context, WidgetRef ref) async {
    final success =
        await ref.read(noticesControllerProvider.notifier).markAllAsRead();
    if (!success && context.mounted) {
      _showRetrySnackbar(
        context,
        message: 'snackbar.mark_all_failed'.tr(),
        onRetry: () => _handleMarkAllRead(context, ref),
      );
    }
  }

  void _showRetrySnackbar(
    BuildContext context, {
    required String message,
    required VoidCallback onRetry,
  }) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        action: SnackBarAction(
          label: 'snackbar.retry'.tr(),
          onPressed: onRetry,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spacing = context.spacing;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            NoticesHeader(
              onMarkAllRead: () => _handleMarkAllRead(context, ref),
            ),
            const NoticeFilterBar(),
            SizedBox(height: spacing.md),
            const Expanded(child: SizedBox.shrink()),
          ],
        ),
      ),
    );
  }
}
