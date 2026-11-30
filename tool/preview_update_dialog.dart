// Native visual preview only. Sample version numbers; never opens a store.
// flutter run --debug -t tool/preview_update_dialog.dart
import 'package:atelyam/app/product/custom_widgets/app_update_dialog.dart';
import 'package:atelyam/app/product/theme/color_constants.dart';
import 'package:atelyam/app/product/theme/theme.dart';
import 'package:atelyam/app/utils/utils.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

void main() {
  if (!kDebugMode) {
    throw StateError('The update dialog preview is for debug builds only.');
  }
  runApp(GetMaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppThemes.lightTheme,
    locale: const Locale(
        String.fromEnvironment('PREVIEW_LANGUAGE', defaultValue: 'tm'),),
    translations: MyTranslations(),
    home: const _Preview(),
  ),);
}

class _Preview extends StatefulWidget {
  const _Preview();
  @override
  State<_Preview> createState() => _PreviewState();
}

class _PreviewState extends State<_Preview> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _show());
  }

  Future<void> _show() => showDialog<void>(
        context: context,
        builder: (context) => AppUpdateDialog(
          installedVersion: '9.0.6',
          storeVersion: '9.0.7',
          onUpdate: () async => false,
          onLater: () => Navigator.of(context).pop(),
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: ColorConstants.surfaceColor,
        body: SafeArea(
            child: Center(
                child: TextButton(
                    onPressed: _show, child: const Text('Atelýam · Preview'),),),),
      );
}
