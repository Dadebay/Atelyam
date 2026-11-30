import 'package:atelyam/app/product/custom_widgets/app_update_dialog.dart';
import 'package:flutter/material.dart';
import 'package:upgrader/upgrader.dart';
import 'package:url_launcher/url_launcher.dart';

/// Uses the existing store lookup, version comparison and saved reminder timing.
class AppUpdateAlert extends UpgradeAlert {
  AppUpdateAlert({required super.upgrader, required super.child, super.key})
      : super(showIgnore: false, showReleaseNotes: false);

  @override
  UpgradeAlertState createState() => _AppUpdateAlertState();
}

class _AppUpdateAlertState extends UpgradeAlertState {
  @override
  bool onCanPop() => !widget.upgrader.blocked();

  @override
  Widget alertDialog(
    Key? key,
    String title,
    String message,
    String? releaseNotes,
    BuildContext context,
    bool cupertino,
    UpgraderMessages messages,
  ) {
    final required = widget.upgrader.blocked();
    // The app shell currently fixes text scale at 1; this dialog still honors
    // the operating system's accessibility size without changing other screens.
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: MediaQueryData.fromView(View.of(context)).textScaler,
      ),
      child: PopScope(
        canPop: !required,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) {
            displayed = false;
          }
        },
        child: AppUpdateDialog(
          key: key,
          installedVersion: widget.upgrader.currentInstalledVersion,
          storeVersion: widget.upgrader.currentAppStoreVersion,
          requiredUpdate: required,
          onLater: () => onUserLater(context, true),
          onUpdate: () async {
            final uri =
                Uri.tryParse(widget.upgrader.currentAppStoreListingURL ?? '');
            if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
              return false;
            }
            final opened =
                await launchUrl(uri, mode: LaunchMode.externalApplication);
            if (opened && context.mounted && !required) {
              popNavigator(context);
            }
            return opened;
          },
        ),
      ),
    );
  }
}
