import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:localsend_app/gen/strings.g.dart';
import 'package:localsend_app/model/persistence/color_mode.dart';
import 'package:localsend_app/pages/settings/settings_widgets.dart';
import 'package:localsend_app/pages/tabs/settings_tab_controller.dart';
import 'package:localsend_app/provider/settings_provider.dart';
import 'package:localsend_app/util/i18n.dart';
import 'package:localsend_app/util/native/platform_check.dart';
import 'package:localsend_app/widget/custom_dropdown_button.dart';
import 'package:localsend_app/widget/responsive_list_view.dart';
import 'package:refena_flutter/refena_flutter.dart';

/// "General" settings: appearance, language, animations and desktop-only
/// window behavior. Reads the same controller as the settings tab.
class GeneralSettingsPage extends StatelessWidget {
  const GeneralSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder(
      provider: (ref) => settingsTabControllerProvider,
      builder: (context, vm) {
        final ref = context.ref;
        return Scaffold(
          appBar: AppBar(title: Text(t.settingsTab.general.title)),
          body: ResponsiveListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            children: [
              SettingsEntry(
                label: t.settingsTab.general.brightness,
                child: CustomDropdownButton<ThemeMode>(
                  value: vm.settings.theme,
                  items: vm.themeModes.map((theme) {
                    return DropdownMenuItem(
                      value: theme,
                      alignment: Alignment.center,
                      child: Text(theme.humanName),
                    );
                  }).toList(),
                  onChanged: (theme) => vm.onChangeTheme(context, theme),
                ),
              ),
              SettingsEntry(
                label: t.settingsTab.general.color,
                child: CustomDropdownButton<ColorMode>(
                  value: vm.settings.colorMode,
                  items: vm.colorModes.map((colorMode) {
                    return DropdownMenuItem(
                      value: colorMode,
                      alignment: Alignment.center,
                      child: Text(colorMode.humanName, overflow: TextOverflow.ellipsis),
                    );
                  }).toList(),
                  onChanged: (colorMode) => vm.onChangeColorMode(context, colorMode),
                ),
              ),
              ButtonEntry(
                label: t.settingsTab.general.language,
                buttonLabel: vm.settings.locale?.getLocaleName() ??
                    t.settingsTab.general.languageOptions.system,
                onTap: () => vm.onTapLanguage(context),
              ),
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
