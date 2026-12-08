import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/core/theme/app_theme.dart';

void main() {
  test('AppTheme provides light and dark themes', () {
    expect(AppTheme.light.brightness.name, 'light');
    expect(AppTheme.dark.brightness.name, 'dark');
  });
}
