import 'package:atelyam/app/product/theme/color_constants.dart';
import 'package:atelyam/app/product/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Presentation only. Store availability and reminder timing belong to Upgrader.
class AppUpdateDialog extends StatefulWidget {
  const AppUpdateDialog({
    required this.onUpdate,
    required this.onLater,
    this.installedVersion,
    this.storeVersion,
    this.requiredUpdate = false,
    super.key,
  });

  final Future<bool> Function() onUpdate;
  final VoidCallback onLater;
  final String? installedVersion;
  final String? storeVersion;
  final bool requiredUpdate;

  @override
  State<AppUpdateDialog> createState() => _AppUpdateDialogState();
}

class _AppUpdateDialogState extends State<AppUpdateDialog> {
  bool _opening = false;
  bool _failed = false;

  Future<void> _update() async {
    if (_opening) {
      return;
    }
    setState(() {
      _opening = true;
      _failed = false;
    });
    var opened = false;
    try {
      opened = await widget.onUpdate();
    } catch (_) {
      // Keep the dialog open so the customer can retry or return to the app.
    }
    if (mounted) {
      setState(() {
        _opening = false;
        _failed = !opened;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const ink = ColorConstants.kPrimaryColor;
    final showVersions = widget.installedVersion?.isNotEmpty == true &&
        widget.storeVersion?.isNotEmpty == true;
    return Dialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 12,
      shadowColor: ink.withValues(alpha: .18),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(28, 32, 28, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Image.asset(Assets.logoWhite,
                    width: 64, height: 64, excludeFromSemantics: true,),
              ),
              const SizedBox(height: 24),
              Semantics(
                namesRoute: true,
                header: true,
                child: Text(
                  'update_title'.tr,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: ink,
                    fontSize: 30,
                    height: 1.12,
                    letterSpacing: -.6,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                (widget.requiredUpdate ? 'update_required_body' : 'update_body')
                    .tr,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: ColorConstants.mutedTextColor,
                  fontSize: 15,
                  height: 1.5,
                ),
              ),
              if (showVersions) ...[
                const SizedBox(height: 26),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: ColorConstants.surfaceColor,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 18,),
                    child: Row(
                      children: [
                        Expanded(
                            child: _version('update_current'.tr,
                                widget.installedVersion!, false,),),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12),
                          child: Icon(Icons.arrow_forward_rounded,
                              size: 22, color: ColorConstants.kSecondaryColor,),
                        ),
                        Expanded(
                            child: _version(
                                'update_new'.tr, widget.storeVersion!, true,),),
                      ],
                    ),
                  ),
                ),
              ],
              if (_failed) ...[
                const SizedBox(height: 18),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    'update_open_error'.tr,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: Color(0xFF9B332A), fontSize: 14, height: 1.4,),
                  ),
                ),
              ],
              const SizedBox(height: 28),
              FilledButton(
                key: const Key('app-update-now'),
                onPressed: _opening ? null : _update,
                style: FilledButton.styleFrom(
                  backgroundColor: ink,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: ColorConstants.kSecondaryColor,
                  disabledForegroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(56),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),),
                  textStyle: const TextStyle(
                      fontFamily: Fonts.gilroy,
                      fontWeight: FontWeight.w700,
                      fontSize: 17,),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                        child: Text(
                            (_opening ? 'update_opening' : 'update_now').tr,
                            textAlign: TextAlign.center,),),
                    const SizedBox(width: 10),
                    if (_opening)
                      const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white,),)
                    else
                      const Icon(Icons.north_east_rounded, size: 20),
                  ],
                ),
              ),
              if (!widget.requiredUpdate)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: TextButton(
                    key: const Key('app-update-later'),
                    onPressed: _opening ? null : widget.onLater,
                    style: TextButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      foregroundColor: ColorConstants.kSecondaryColor,
                      textStyle: const TextStyle(
                          fontFamily: Fonts.gilroy,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,),
                    ),
                    child: Text('update_later'.tr),
                  ),
                )
              else
                const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _version(String label, String version, bool latest) => Column(
        children: [
          Text(label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: ColorConstants.mutedTextColor,
                  fontSize: 12,
                  height: 1.3,),),
          const SizedBox(height: 6),
          Text(version,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: latest
                    ? ColorConstants.kPrimaryColor
                    : ColorConstants.mutedTextColor,
                fontSize: 20,
                height: 1.2,
                fontWeight: latest ? FontWeight.w700 : FontWeight.w500,
              ),),
        ],
      );
}
