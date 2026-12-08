import 'package:notice_101/features/notices/domain/entities/notice.dart';
import 'package:notice_101/features/notices/domain/repositories/notice_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notices_providers.g.dart';

@riverpod
class NoticeFilterController extends _$NoticeFilterController {
  @override
  NoticeFilter build() => NoticeFilter.all;

  void setFilter(NoticeFilter filter) => state = filter;
}

@riverpod
class CategoryFilterController extends _$CategoryFilterController {
  @override
  NoticeCategory? build() => null;

  void toggle(NoticeCategory category) {
    state = state == category ? null : category;
  }

  void clear() => state = null;
}

@riverpod
class ExpandedNoticeIds extends _$ExpandedNoticeIds {
  @override
  Set<String> build() => <String>{};

  void toggle(String id) {
    final next = Set<String>.from(state);
    if (!next.add(id)) {
      next.remove(id);
    }
    state = next;
  }
}

@riverpod
class NoticesController extends _$NoticesController {
  final Set<String> _inFlightIds = <String>{};
  bool _markingAllInFlight = false;

  @override
  Future<List<Notice>> build() async {
    final repo = ref.read(noticeRepositoryProvider);
    return repo.fetchNotices();
  }

  Future<void> refresh({bool showSkeleton = true}) async {
    if (showSkeleton) {
      state = const AsyncLoading();
    }
    final repo = ref.read(noticeRepositoryProvider);
    state = await AsyncValue.guard(() => repo.fetchNotices());
  }

  /// Optimistically marks [id] as read. Returns `true` on success or no-op,
  /// `false` if the save failed and was rolled back.
  Future<bool> markAsRead(String id) async {
    final current = state.value;
    if (current == null) return true;
    if (_markingAllInFlight || _inFlightIds.contains(id)) return true;

    final index = current.indexWhere((n) => n.id == id);
    if (index == -1 || current[index].isRead) return true;

    _inFlightIds.add(id);
    _setNoticeReadFlag(id, true);

    try {
      await ref.read(noticeRepositoryProvider).markAsRead(id);
      return true;
    } catch (_) {
      _setNoticeReadFlag(id, false);
      return false;
    } finally {
      _inFlightIds.remove(id);
    }
  }

  /// Optimistically marks [id] as unread (used by swipe-to-unread / undo).
  Future<bool> markAsUnread(String id) async {
    final current = state.value;
    if (current == null) return true;
    if (_markingAllInFlight || _inFlightIds.contains(id)) return true;

    final index = current.indexWhere((n) => n.id == id);
    if (index == -1 || !current[index].isRead) return true;

    _inFlightIds.add(id);
    _setNoticeReadFlag(id, false);

    try {
      await ref.read(noticeRepositoryProvider).markAsUnread(id);
      return true;
    } catch (_) {
      _setNoticeReadFlag(id, true);
      return false;
    } finally {
      _inFlightIds.remove(id);
    }
  }

  /// Optimistically marks all notices as read. Rolls back on failure.
  Future<bool> markAllAsRead() async {
    final current = state.value;
    if (current == null) return true;
    if (_markingAllInFlight) return true;
    if (current.every((n) => n.isRead)) return true;

    _markingAllInFlight = true;
    final snapshot = List<Notice>.from(current);
    state = AsyncData(current.map((n) => n.copyWith(isRead: true)).toList());

    try {
      await ref.read(noticeRepositoryProvider).markAllAsRead();
      return true;
    } catch (_) {
      state = AsyncData(snapshot);
      return false;
    } finally {
      _markingAllInFlight = false;
    }
  }

  Future<void> resetReadState() async {
    await ref.read(noticeRepositoryProvider).resetReadState();
    await refresh();
  }

  void _setNoticeReadFlag(String id, bool isRead) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData([
      for (final notice in current)
        if (notice.id == id) notice.copyWith(isRead: isRead) else notice,
    ]);
  }
}

@riverpod
int unreadCount(Ref ref) {
  final notices = ref.watch(noticesControllerProvider).value;
  if (notices == null) return 0;
  return notices.where((n) => !n.isRead).length;
}

@riverpod
List<Notice> filteredNotices(Ref ref) {
  final notices = ref.watch(noticesControllerProvider).value ?? const [];
  final filter = ref.watch(noticeFilterControllerProvider);
  final category = ref.watch(categoryFilterControllerProvider);

  return notices.where((notice) {
    if (filter == NoticeFilter.unread && notice.isRead) return false;
    if (category != null && notice.category != category) return false;
    return true;
  }).toList();
}
