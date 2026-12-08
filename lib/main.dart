import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/core/debug/debug_controls.dart';
import 'package:notice_101/core/network/mock_notice_adapter.dart';
import 'package:notice_101/core/router/app_router.dart';
import 'package:notice_101/core/storage/read_state_storage.dart';
import 'package:notice_101/core/theme/app_theme.dart';
import 'package:notice_101/core/theme/theme_mode_provider.dart';
import 'package:notice_101/features/notices/data/datasources/notice_remote_datasource.dart';
import 'package:notice_101/features/notices/data/repositories/notice_repository_impl.dart';
import 'package:notice_101/features/notices/domain/repositories/notice_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  final debugControls = DebugControls();
  final storage = ReadStateStorage(prefs);
  final dio = Dio()
    ..httpClientAdapter = MockNoticeAdapter(
      storage: storage,
      debugControls: debugControls,
    );
  final repository = NoticeRepositoryImpl(NoticeRemoteDatasource(dio));

  runApp(
    ProviderScope(
      overrides: [
        debugControlsProvider.overrideWithValue(debugControls),
        noticeRepositoryProvider.overrideWithValue(repository),
      ],
      child: EasyLocalization(
        supportedLocales: const [Locale('en'), Locale('bn')],
        path: 'assets/translations',
        fallbackLocale: const Locale('en'),
        child: const NoticeApp(),
      ),
    ),
  );
}

class NoticeApp extends ConsumerWidget {
  const NoticeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeControllerProvider);
    return MaterialApp.router(
      title: 'Notice 101',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      routerConfig: appRouter,
      localizationsDelegates: [
        ...context.localizationDelegates,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: context.supportedLocales,
      locale: context.locale,
    );
  }
}
