import 'package:dio/dio.dart';
import 'package:notice_101/features/notices/data/datasources/notice_remote_datasource.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';
import 'package:notice_101/features/notices/domain/repositories/notice_repository.dart';

/// Concrete [NoticeRepository] mapping transport errors to [NoticeFailure].
class NoticeRepositoryImpl implements NoticeRepository {
  NoticeRepositoryImpl(this._datasource);

  final NoticeRemoteDatasource _datasource;

  @override
  Future<List<Notice>> fetchNotices({bool unreadOnly = false}) async {
    return _guard(() => _datasource.fetchNotices(unreadOnly: unreadOnly));
  }

  @override
  Future<void> markAsRead(String id) async {
    return _guard(() => _datasource.markAsRead(id));
  }

  @override
  Future<void> markAsUnread(String id) async {
    return _guard(() => _datasource.markAsUnread(id));
  }

  @override
  Future<int> markAllAsRead() async {
    return _guard(_datasource.markAllAsRead);
  }

  @override
  Future<void> resetReadState() async {
    return _guard(_datasource.resetReadState);
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on DioException catch (e) {
      throw NoticeFailure(e.message ?? 'network_error');
    } catch (_) {
      throw const NoticeFailure('unexpected_error');
    }
  }
}
