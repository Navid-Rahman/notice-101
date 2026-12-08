import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

/// Single-screen Notice Board. Notices expand in place (no detail route).
class NoticesScreen extends StatelessWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('app_title'.tr())),
      body: const SizedBox.shrink(),
    );
  }
}
