import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/core/debug/debug_controls.dart';
import 'package:notice_101/core/theme/app_theme.dart';
import 'package:notice_101/core/theme/theme_mode_provider.dart';
import 'package:notice_101/features/notices/presentation/providers/notices_providers.dart';

/// Top header with title, unread count badge, Mark all read, and utility controls.
class NoticesHeader extends ConsumerWidget {
  const NoticesHeader({required this.onMarkAllRead, super.key});

  final VoidCallback onMarkAllRead;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final spacing = context.spacing;
    final unread = ref.watch(unreadCountProvider);
    final isDark = ref.watch(themeModeControllerProvider) == ThemeMode.dark;
    final debugControls = ref.watch(debugControlsProvider);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        spacing.lg,
        spacing.md,
        spacing.sm,
        spacing.sm,
      ),
      child: Row(
        children: [
          Text(
            'app_title'.tr(),
            style: context.textTheme.headlineSmall,
          ),
          if (unread > 0) ...[
            SizedBox(width: spacing.sm),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: spacing.sm,
                vertical: spacing.xxs,
              ),
              decoration: BoxDecoration(
                color: colors.primaryTint,
                borderRadius: BorderRadius.circular(spacing.chipRadius),
                border: Border.all(color: colors.borderUnread),
              ),
              child: Text(
                'unread_count'.tr(args: ['$unread']),
                style: context.textTheme.labelMedium?.copyWith(
                  color: colors.primary,
                ),
              ),
            ),
          ],
          const Spacer(),
          TextButton(
            onPressed: unread > 0 ? onMarkAllRead : null,
            style: TextButton.styleFrom(
              foregroundColor: colors.primary,
              disabledForegroundColor: colors.inkMuted,
              padding: EdgeInsets.symmetric(horizontal: spacing.sm),
            ),
            child: Text('mark_all_read'.tr()),
          ),
          _UtilityMenu(
            isDark: isDark,
            debugControls: debugControls,
            onToggleTheme: () =>
                ref.read(themeModeControllerProvider.notifier).toggle(),
            onToggleLanguage: () {
              final next = context.locale.languageCode == 'bn'
                  ? const Locale('en')
                  : const Locale('bn');
              context.setLocale(next);
            },
            onResetReadState: () =>
                ref.read(noticesControllerProvider.notifier).resetReadState(),
            onRefresh: () =>
                ref.read(noticesControllerProvider.notifier).refresh(),
          ),
        ],
      ),
    );
  }
}

class _UtilityMenu extends StatefulWidget {
  const _UtilityMenu({
    required this.isDark,
    required this.debugControls,
    required this.onToggleTheme,
    required this.onToggleLanguage,
    required this.onResetReadState,
    required this.onRefresh,
  });

  final bool isDark;
  final DebugControls debugControls;
  final VoidCallback onToggleTheme;
  final VoidCallback onToggleLanguage;
  final VoidCallback onResetReadState;
  final VoidCallback onRefresh;

  @override
  State<_UtilityMenu> createState() => _UtilityMenuState();
}

class _UtilityMenuState extends State<_UtilityMenu> {
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final hasDebugActive =
        widget.debugControls.failNextLoad ||
        widget.debugControls.failNextSave ||
        widget.debugControls.returnEmptyList;

    return PopupMenuButton<String>(
      tooltip: 'actions.debug_menu'.tr(),
      icon: Icon(
        Icons.tune_rounded,
        color: hasDebugActive ? colors.error : colors.inkSecondary,
      ),
      onSelected: (value) {
        setState(() {
          switch (value) {
            case 'language':
              widget.onToggleLanguage();
            case 'theme':
              widget.onToggleTheme();
            case 'fail_load':
              widget.debugControls.failNextLoad =
                  !widget.debugControls.failNextLoad;
            case 'fail_save':
              widget.debugControls.failNextSave =
                  !widget.debugControls.failNextSave;
            case 'empty':
              widget.debugControls.returnEmptyList =
                  !widget.debugControls.returnEmptyList;
              widget.onRefresh();
            case 'reset':
              widget.debugControls.failNextLoad = false;
              widget.debugControls.failNextSave = false;
              widget.debugControls.returnEmptyList = false;
              widget.onResetReadState();
          }
        });
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'language',
          child: Row(
            children: [
              const Icon(Icons.translate_rounded, size: 18),
              SizedBox(width: context.spacing.sm),
              Text(
                '${'actions.language'.tr()}: '
                '${context.locale.languageCode.toUpperCase()}',
              ),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'theme',
          child: Row(
            children: [
              Icon(
                widget.isDark
                    ? Icons.light_mode_rounded
                    : Icons.dark_mode_rounded,
                size: 18,
              ),
              SizedBox(width: context.spacing.sm),
              Text(
                widget.isDark
                    ? 'actions.theme_light'.tr()
                    : 'actions.theme_dark'.tr(),
              ),
            ],
          ),
        ),
        const PopupMenuDivider(),
        CheckedPopupMenuItem(
          value: 'fail_load',
          checked: widget.debugControls.failNextLoad,
          child: Text('actions.fail_next_load'.tr()),
        ),
        CheckedPopupMenuItem(
          value: 'fail_save',
          checked: widget.debugControls.failNextSave,
          child: Text('actions.fail_next_save'.tr()),
        ),
        CheckedPopupMenuItem(
          value: 'empty',
          checked: widget.debugControls.returnEmptyList,
          child: Text('actions.empty_mock'.tr()),
        ),
        PopupMenuItem(
          value: 'reset',
          child: Row(
            children: [
              const Icon(Icons.restart_alt_rounded, size: 18),
              SizedBox(width: context.spacing.sm),
              Text('actions.reset_read_state'.tr()),
            ],
          ),
        ),
      ],
    );
  }
}
