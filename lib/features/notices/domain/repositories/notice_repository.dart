import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';

/// Domain-level failure so raw network or storage errors never reach the UI.
class NoticeFailure implements Exception {
  const NoticeFailure(this.message);
  final String message;

  @override
  String toString() => 'NoticeFailure($message)';
}

/// Contract for fetching and updating notices.
abstract interface class NoticeRepository {
  Future<List<Notice>> fetchNotices({bool unreadOnly = false});

  Future<void> markAsRead(String id);

  Future<void> markAsUnread(String id);

  Future<int> markAllAsRead();

  Future<void> resetReadState();
}

/// Overridden in [ProviderScope] at app startup so presentation never imports data.
final noticeRepositoryProvider = Provider<NoticeRepository>(
  (ref) =>
      throw UnimplementedError('noticeRepositoryProvider must be overridden'),
);
