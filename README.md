# Notice 101

A single-screen Flutter Notice Board app built with clean feature-first layering, Riverpod codegen, GoRouter, Dio mock adapter, Freezed, and English/Bangla localization.

## How to Run

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

Run static analysis & unit tests:

```bash
flutter analyze
flutter test
```

## Architecture & Key Decisions

- **Feature-First Layering (`features/notices/{data,domain,presentation}`):**
  - `domain` defines the `Notice` Freezed entity, filter enums, `NoticeFailure`, and the `NoticeRepository` interface.
  - `data` implements `NoticeRemoteDatasource` (Dio) and `NoticeRepositoryImpl`, mapping transport errors to `NoticeFailure`.
  - `presentation` never imports `data` — `noticeRepositoryProvider` is declared in `domain` and overridden in `ProviderScope` at startup.
- **State Management (`flutter_riverpod` + `riverpod_annotation`):**
  - `NoticesController` handles fetch, pull-to-refresh, optimistic `markAsRead` / `markAsUnread` / `markAllAsRead`, double-tap protection via in-flight tracking, and rollback on save failure.
- **Mock API & Persistence:**
  - `MockNoticeAdapter` (`HttpClientAdapter` on `Dio`) serves 12 English/Bangla notices from `assets/mock/notices.json` with a 5-second fetch delay so skeleton loading is visible.
  - Read flags are kept in memory and persisted in `SharedPreferences` (`ReadStateStorage`) so read state survives app restarts.
- **Theme & Localization:**
  - Light and Dark themes built from `AppColorTokens` and `AppSpacing` `ThemeExtension`s (`#0891B2`, `#E6F6FA`, `#0F2530`, `#E5484D`).
  - English & Bangla via `easy_localization` + `flutter_localizations` with zero hardcoded user strings.

## Implemented Features

- **Core:** 5s skeleton loading, All / Unread filters, live unread count badge, pull-to-refresh, in-place card expansion, non-color unread cues (bold title, dot, `New` badge, faded read cards), optimistic mark-as-read & mark-all-read with double-tap guard and rollback + Retry snackbar, local persistence, Light/Dark mode, EN/BN localization.
- **Bonus:** Category filter chips (`Exams`, `Classes`, `General`), swipe-to-mark read/unread with Undo snackbar, and attachment chip for notices with links.

## Testing All States (Tune Menu `🎛️`)

Use the top-right tune menu (`Icons.tune_rounded`) to toggle:
- **Language** (`EN` / `BN`) & **Theme** (`Light` / `Dark`)
- **Fail next load** → triggers Error state with Retry
- **Fail next save** → triggers optimistic rollback + Retry snackbar
- **Empty response** → triggers Empty state (`No notices yet`)
- **Reset read state** → clears persisted overrides

## What Was Cut & Next Steps

- **Cut:** Deep-linking to a specific notice ID and external URL launching (`url_launcher`) for attachment links (currently shows the attachment URL in a snackbar).
- **With more time:** Add widget/golden tests for Light/Dark and EN/BN layouts, `url_launcher` integration for attachments, and search/pagination support.
