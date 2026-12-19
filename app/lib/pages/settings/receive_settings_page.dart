import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:localsend_app/gen/strings.g.dart';
import 'package:localsend_app/pages/settings/settings_widgets.dart';
import 'package:localsend_app/pages/tabs/settings_tab_controller.dart';
import 'package:localsend_app/provider/network/server/server_provider.dart';
import 'package:localsend_app/provider/settings_provider.dart';
import 'package:localsend_app/util/native/macos_channel.dart';
import 'package:localsend_app/util/native/pick_directory_path.dart';
import 'package:localsend_app/util/native/platform_check.dart';
import 'package:localsend_app/widget/dialogs/pin_dialog.dart';
import 'package:localsend_app/widget/dialogs/quick_save_from_favorites_notice.dart';
import 'package:localsend_app/widget/dialogs/quick_save_notice.dart';
import 'package:localsend_app/widget/responsive_list_view.dart';
import 'package:refena_flutter/refena_flutter.dart';

/// "Receive" settings: quick save, PIN, destination folder, gallery, history.
class ReceiveSettingsPage extends StatelessWidget {
  const ReceiveSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder(
      provider: (ref) => settingsTabControllerProvider,
      builder: (context, vm) {
        final ref = context.ref;
        return Scaffold(
          appBar: AppBar(title: Text(t.settingsTab.receive.title)),
          body: ResponsiveListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            children: [
              BooleanEntry(
                label: t.settingsTab.receive.quickSave,
                value: vm.settings.quickSave,
                onChanged: (b) async {
                  final old = vm.settings.quickSave;
                  await ref.notifier(settingsProvider).setQuickSave(b);
                  if (b) {
                    await ref.notifier(settingsProvider).setQuickSaveFromFavorites(false);
                  }
                  if (!old && b && context.mounted) {
                    await QuickSaveNotice.open(context);
                  }
                },
              ),
              BooleanEntry(
                label: t.settingsTab.receive.quickSaveFromFavorites,
                value: vm.settings.quickSaveFromFavorites,
                onChanged: (b) async {
                  final old = vm.settings.quickSaveFromFavorites;
                  await ref.notifier(settingsProvider).setQuickSaveFromFavorites(b);
                  if (b) {
                    await ref.notifier(settingsProvider).setQuickSave(false);
                  }
                  if (!old && b && context.mounted) {
                    await QuickSaveFromFavoritesNotice.open(context);
                  }
                },
              ),
              BooleanEntry(
                label: t.settingsTab.receive.requirePin,
                value: vm.settings.receivePin != null,
                onChanged: (b) async {
                  final currentPIN = vm.settings.receivePin;
                  if (currentPIN != null) {
                    await ref.notifier(settingsProvider).setReceivePin(null);
                  } else {
                    final String? newPin = await showDialog<String>(
                      context: context,
                      builder: (_) => const PinDialog(
                        obscureText: false,
                        generateRandom: false,
                      ),
                    );

                    if (newPin != null && newPin.isNotEmpty) {
                      await ref.notifier(settingsProvider).setReceivePin(newPin);
                    }
                  }

                  // The pin is enforced by the Rust server, so it needs a restart.
                  if (ref.read(serverProvider) != null) {
                    await ref.notifier(serverProvider).restartServerFromSettings();
                  }
                },
              ),
              if (checkPlatformWithFileSystem())
                SettingsEntry(
                  label: t.settingsTab.receive.destination,
                  child: TextButton(
                    onPressed: () async {
                      if (vm.settings.destination != null) {
                        await ref.notifier(settingsProvider).setDestination(null);
                        if (defaultTargetPlatform == TargetPlatform.macOS) {
                          await removeExistingDestinationAccess();
                        }
                        return;
                      }

                      final directory = await pickDirectoryPath();
                      if (directory != null) {
                        if (defaultTargetPlatform == TargetPlatform.macOS) {
                          await persistDestinationFolderAccess(directory);
                        }
                        await ref.notifier(settingsProvider).setDestination(directory);
                      }
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Text(
                        vm.settings.destination ?? t.settingsTab.receive.downloads,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  ),
                ),
              if (checkPlatformWithGallery())
                BooleanEntry(
                  label: t.settingsTab.receive.saveToGallery,
                  value: vm.settings.saveToGallery,
                  onChanged: (b) async {
                    await ref.notifier(settingsProvider).setSaveToGallery(b);
                  },
                ),
              BooleanEntry(
                label: t.settingsTab.receive.autoFinish,
                value: vm.settings.autoFinish,
                onChanged: (b) async {
                  await ref.notifier(settingsProvider).setAutoFinish(b);
                },
              ),
              BooleanEntry(
                label: t.settingsTab.receive.saveToHistory,
                value: vm.settings.saveToHistory,
                onChanged: (b) async {
                  await ref.notifier(settingsProvider).setSaveToHistory(b);
                },
              ),
              BooleanEntry(
                label: t.settingsTab.receive.verifyChecksums,
                value: vm.settings.verifyChecksums,
                onChanged: (b) async {
                  await ref.notifier(settingsProvider).setVerifyChecksums(b);

                  // The checksums are verified by the Rust server, so it needs a restart.
                  if (ref.read(serverProvider) != null) {
                    await ref.notifier(serverProvider).restartServerFromSettings();
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
