import 'package:dio/dio.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';

/// Remote datasource backed by Dio (configured with [MockNoticeAdapter]).
class NoticeRemoteDatasource {
  NoticeRemoteDatasource(this._dio);

  final Dio _dio;

  Future<List<Notice>> fetchNotices({bool unreadOnly = false}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/notices',
      queryParameters: unreadOnly ? {'filter': 'unread'} : null,
    );

    final data = response.data;
    if (data == null || data['notices'] is! List) {
      throw DioException(
        requestOptions: response.requestOptions,
        response: response,
        message: 'Invalid notices payload',
      );
    }

    return (data['notices'] as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .map(Notice.fromJson)
        .toList();
  }

  Future<void> markAsRead(String id) async {
    await _dio.post<Map<String, dynamic>>('/notices/$id/read');
  }

  Future<void> markAsUnread(String id) async {
    await _dio.post<Map<String, dynamic>>('/notices/$id/unread');
  }

  Future<int> markAllAsRead() async {
    final response = await _dio.post<Map<String, dynamic>>('/notices/read-all');
    return (response.data?['updated'] as num?)?.toInt() ?? 0;
  }

  Future<void> resetReadState() async {
    await _dio.post<Map<String, dynamic>>('/notices/reset');
  }
}
