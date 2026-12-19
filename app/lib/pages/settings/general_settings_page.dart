import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:localsend_app/gen/strings.g.dart';
import 'package:localsend_app/pages/settings/settings_widgets.dart';
import 'package:localsend_app/pages/tabs/settings_tab_controller.dart';
import 'package:localsend_app/provider/settings_provider.dart';
import 'package:localsend_app/util/native/platform_check.dart';
import 'package:localsend_app/widget/responsive_list_view.dart';
import 'package:refena_flutter/refena_flutter.dart';

/// "General" settings: animations and desktop-only window behavior.
/// Theme, color and language remain on the system default without an entry.
class GeneralSettingsPage extends StatelessWidget {
  const GeneralSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder(
      provider: (ref) => settingsTabControllerProvider,
      builder: (context, vm) {
        final ref = context.ref;
        return Scaffold(
          appBar: AppBar(title: const SizedBox.shrink()),
          body: ResponsiveListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            children: [
              if (checkPlatformIsDesktop()) ...[
                BooleanEntry(
                  label: t.settingsTab.general.alwaysOnTop,
                  value: checkPlatformIsNotWaylandDesktop() && vm.settings.alwaysOnTop,
                  description: checkPlatformIsNotWaylandDesktop()
                      ? null
                      : t.settingsTab.general.alwaysOnTopUnavailable,
                  onChanged: checkPlatformIsNotWaylandDesktop()
                      ? (b) async {
                          await ref.notifier(settingsProvider).setAlwaysOnTop(b);
                        }
                      : null,
                ),
                if (checkPlatformIsNotWaylandDesktop())
                  BooleanEntry(
                    label: defaultTargetPlatform == TargetPlatform.windows
                        ? t.settingsTab.general.saveWindowPlacementWindows
                        : t.settingsTab.general.saveWindowPlacement,
                    value: vm.settings.saveWindowPlacement,
                    onChanged: (b) async {
                      await ref.notifier(settingsProvider).setSaveWindowPlacement(b);
                    },
                  ),
                if (checkPlatformHasTray())
                  BooleanEntry(
                    label: t.settingsTab.general.minimizeToTray,
                    value: vm.settings.minimizeToTray,
                    onChanged: (b) async {
                      await ref.notifier(settingsProvider).setMinimizeToTray(b);
                    },
                  ),
                BooleanEntry(
                  label: t.settingsTab.general.launchAtStartup,
                  value: vm.autoStart,
                  onChanged: (_) => vm.onToggleAutoStart(context),
                ),
                Visibility(
                  visible: vm.autoStart,
                  maintainAnimation: true,
                  maintainState: true,
                  child: AnimatedOpacity(
                    opacity: vm.autoStart ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 500),
                    child: BooleanEntry(
                      label: t.settingsTab.general.launchMinimized,
                      value: vm.autoStartLaunchHidden,
                      onChanged: (_) => vm.onToggleAutoStartLaunchHidden(context),
                    ),
                  ),
                ),
                if (checkPlatform([TargetPlatform.windows]))
                  BooleanEntry(
                    label: t.settingsTab.general.showInContextMenu,
                    value: vm.showInContextMenu,
                    onChanged: (_) => vm.onToggleShowInContextMenu(context),
                  ),
                if (checkPlatform([TargetPlatform.linux]))
                  BooleanEntry(
                    label: t.settingsTab.general.softwareRendering,
                    description: t.settingsTab.general.softwareRenderingDescription,
                    value: vm.softwareRendering,
                    onChanged: (_) => vm.onToggleSoftwareRendering(context),
                  ),
              ],
              BooleanEntry(
                label: t.settingsTab.general.animations,
                value: vm.settings.enableAnimations,
                onChanged: (b) async {
                  await ref.notifier(settingsProvider).setEnableAnimations(b);
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
