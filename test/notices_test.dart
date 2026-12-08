import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/core/debug/debug_controls.dart';
import 'package:notice_101/core/network/mock_notice_adapter.dart';
import 'package:notice_101/core/storage/read_state_storage.dart';
import 'package:notice_101/features/notices/data/datasources/notice_remote_datasource.dart';
import 'package:notice_101/features/notices/data/repositories/notice_repository_impl.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';
import 'package:notice_101/features/notices/domain/repositories/notice_repository.dart';
import 'package:notice_101/features/notices/presentation/providers/notices_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _sampleJson = '''
{
  "notices": [
    {
      "id": "n_001",
      "category": "classes",
      "title_en": "Class rescheduled",
      "title_bn": "ক্লাসের সময় পরিবর্তন",
      "body_en": "Tomorrow's Math class moves from 4 PM to 5 PM.",
      "body_bn": "আগামীকালের গণিত ক্লাস বিকাল ৪টার বদলে ৫টায় হবে।",
      "published_at": "09:45:00",
      "is_read": false
    },
    {
      "id": "n_002",
      "category": "exams",
      "title_en": "Exam reminder",
      "title_bn": "পরীক্ষার অনুস্মারক",
      "body_en": "Model Test 2 starts tomorrow at 10 AM.",
      "body_bn": "মডেল টেস্ট ২ আগামীকাল সকাল ১০টায় শুরু হবে।",
      "published_at": "16:00:01",
      "is_read": false
    },
    {
      "id": "n_003",
      "category": "general",
      "title_en": "Holiday notice",
      "title_bn": "ছুটির বিজ্ঞপ্তি",
      "body_en": "Classes will be off on Monday.",
      "body_bn": "সোমবার ক্লাস বন্ধ থাকবে।",
      "published_at": "11:59:59",
      "is_read": true
    }
  ]
}
''';

class _CountingRepository implements NoticeRepository {
  _CountingRepository(this.inner);
  final NoticeRepository inner;
  int markReadCalls = 0;

  @override
  Future<List<Notice>> fetchNotices({bool unreadOnly = false}) =>
      inner.fetchNotices(unreadOnly: unreadOnly);

  @override
  Future<void> markAsRead(String id) {
    markReadCalls++;
    return inner.markAsRead(id);
  }

  @override
  Future<void> markAsUnread(String id) => inner.markAsUnread(id);

  @override
  Future<int> markAllAsRead() => inner.markAllAsRead();

  @override
  Future<void> resetReadState() => inner.resetReadState();
}

Future<
  ({NoticeRepositoryImpl repo, DebugControls debug, ReadStateStorage storage})
>
_createStack() async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final storage = ReadStateStorage(prefs);
  final debug = DebugControls();
  final dio = Dio()
    ..httpClientAdapter = MockNoticeAdapter(
      storage: storage,
      debugControls: debug,
      fetchDelay: Duration.zero,
      saveDelay: Duration.zero,
      loadAssetJson: () async => _sampleJson,
    );
  return (
    repo: NoticeRepositoryImpl(NoticeRemoteDatasource(dio)),
    debug: debug,
    storage: storage,
  );
}

void main() {
  group('MockNoticeAdapter & ReadStateStorage', () {
    test('persists read state across adapter restarts', () async {
      final stack = await _createStack();
      final initial = await stack.repo.fetchNotices();
      expect(initial.where((n) => !n.isRead).length, 2);

      await stack.repo.markAsRead('n_001');

      // Simulate app restart with a fresh adapter reading the same storage.
      final dio2 = Dio()
        ..httpClientAdapter = MockNoticeAdapter(
          storage: stack.storage,
          debugControls: DebugControls(),
          fetchDelay: Duration.zero,
          saveDelay: Duration.zero,
          loadAssetJson: () async => _sampleJson,
        );
      final repo2 = NoticeRepositoryImpl(NoticeRemoteDatasource(dio2));
      final reloaded = await repo2.fetchNotices();
      final n1 = reloaded.firstWhere((n) => n.id == 'n_001');
      expect(n1.isRead, isTrue);
    });

    test('unread filter returns only unread notices', () async {
      final stack = await _createStack();
      final unread = await stack.repo.fetchNotices(unreadOnly: true);
      expect(unread.map((n) => n.id), ['n_001', 'n_002']);
    });

    test('debug failNextLoad fails once then succeeds', () async {
      final stack = await _createStack();
      stack.debug.failNextLoad = true;

      await expectLater(
        stack.repo.fetchNotices(),
        throwsA(isA<NoticeFailure>()),
      );

      final notices = await stack.repo.fetchNotices();
      expect(notices.length, 3);
    });
  });

  group('NoticesController & Filters', () {
    test(
      'optimistic markAsRead updates unreadCount and rolls back on failure',
      () async {
        final stack = await _createStack();
        final container = ProviderContainer(
          overrides: [noticeRepositoryProvider.overrideWithValue(stack.repo)],
        );
        addTearDown(container.dispose);
        container.listen(noticesControllerProvider, (_, _) {});

        await container.read(noticesControllerProvider.future);
        expect(container.read(unreadCountProvider), 2);

        // Force save failure -> should roll back to unread and return false.
        stack.debug.failNextSave = true;
        final ok = await container
            .read(noticesControllerProvider.notifier)
            .markAsRead('n_001');

        expect(ok, isFalse);
        expect(container.read(unreadCountProvider), 2);
        final n1AfterFail = container
            .read(noticesControllerProvider)
            .requireValue
            .firstWhere((n) => n.id == 'n_001');
        expect(n1AfterFail.isRead, isFalse);

        // Retry succeeds.
        final retryOk = await container
            .read(noticesControllerProvider.notifier)
            .markAsRead('n_001');
        expect(retryOk, isTrue);
        expect(container.read(unreadCountProvider), 1);
      },
    );

    test('double-tap protection prevents duplicate markAsRead calls', () async {
      final stack = await _createStack();
      final countingRepo = _CountingRepository(stack.repo);
      final container = ProviderContainer(
        overrides: [noticeRepositoryProvider.overrideWithValue(countingRepo)],
      );
      addTearDown(container.dispose);
      container.listen(noticesControllerProvider, (_, _) {});

      await container.read(noticesControllerProvider.future);

      final notifier = container.read(noticesControllerProvider.notifier);
      final results = await Future.wait([
        notifier.markAsRead('n_001'),
        notifier.markAsRead('n_001'),
      ]);

      expect(results, [true, true]);
      expect(countingRepo.markReadCalls, 1);
    });

    test('markAllAsRead rolls back all notices on failure', () async {
      final stack = await _createStack();
      final container = ProviderContainer(
        overrides: [noticeRepositoryProvider.overrideWithValue(stack.repo)],
      );
      addTearDown(container.dispose);
      container.listen(noticesControllerProvider, (_, _) {});

      await container.read(noticesControllerProvider.future);
      stack.debug.failNextSave = true;

      final ok = await container
          .read(noticesControllerProvider.notifier)
          .markAllAsRead();
      expect(ok, isFalse);
      expect(container.read(unreadCountProvider), 2);

      final okRetry = await container
          .read(noticesControllerProvider.notifier)
          .markAllAsRead();
      expect(okRetry, isTrue);
      expect(container.read(unreadCountProvider), 0);
    });

    test('filteredNotices applies unread and category filters', () async {
      final stack = await _createStack();
      final container = ProviderContainer(
        overrides: [noticeRepositoryProvider.overrideWithValue(stack.repo)],
      );
      addTearDown(container.dispose);
      container.listen(noticesControllerProvider, (_, _) {});

      await container.read(noticesControllerProvider.future);

      container
          .read(noticeFilterControllerProvider.notifier)
          .setFilter(NoticeFilter.unread);
      expect(container.read(filteredNoticesProvider).map((n) => n.id), [
        'n_001',
        'n_002',
      ]);

      container
          .read(categoryFilterControllerProvider.notifier)
          .toggle(NoticeCategory.exams);
      expect(container.read(filteredNoticesProvider).map((n) => n.id), [
        'n_002',
      ]);
    });

    test('sample JSON decodes cleanly with Notice.fromJson', () {
      final map = jsonDecode(_sampleJson) as Map<String, dynamic>;
      final list = (map['notices'] as List<dynamic>)
          .cast<Map<String, dynamic>>()
          .map(Notice.fromJson)
          .toList();
      expect(list.first.titleFor('bn'), 'ক্লাসের সময় পরিবর্তন');
      expect(list.first.titleFor('en'), 'Class rescheduled');
    });
  });
}
