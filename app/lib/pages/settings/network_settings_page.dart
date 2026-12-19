import 'package:flutter/material.dart';
import 'package:localsend_app/config/theme.dart';
import 'package:localsend_app/gen/strings.g.dart';
import 'package:localsend_app/pages/settings/network_interfaces_page.dart';
import 'package:localsend_app/pages/settings/settings_widgets.dart';
import 'package:localsend_app/pages/tabs/settings_tab_controller.dart';
import 'package:localsend_app/provider/settings_provider.dart';
import 'package:localsend_app/util/alias_generator.dart';
import 'package:localsend_app/util/device_type_ext.dart';
import 'package:localsend_app/util/native/device_info_helper.dart';
import 'package:localsend_app/util/native/macos_channel.dart';
import 'package:localsend_app/widget/custom_dropdown_button.dart';
import 'package:localsend_app/widget/dialogs/encryption_disabled_notice.dart';
import 'package:localsend_app/widget/dialogs/text_field_tv.dart';
import 'package:localsend_app/widget/dialogs/text_field_with_actions.dart';
import 'package:localsend_app/widget/responsive_list_view.dart';
import 'package:localsend_isolates/constants.dart';
import 'package:localsend_isolates/model/device.dart';
import 'package:refena_flutter/refena_flutter.dart';
import 'package:routerino/routerino.dart';

/// "Network" settings: server control, device identity and connection options.
class NetworkSettingsPage extends StatelessWidget {
  const NetworkSettingsPage({super.key});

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
              AnimatedCrossFade(
                crossFadeState: vm.serverState != null &&
                        (vm.serverState!.alias != vm.settings.alias ||
                            vm.serverState!.port != vm.settings.port ||
                            vm.serverState!.https != vm.settings.https)
                    ? CrossFadeState.showSecond
                    : CrossFadeState.showFirst,
                duration: const Duration(milliseconds: 200),
                alignment: Alignment.topLeft,
                firstChild: Container(),
                secondChild: Padding(
                  padding: const EdgeInsets.only(bottom: 15),
                  child: Text(
                    t.settingsTab.network.needRestart,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.warning,
                        ),
                  ),
                ),
              ),
              SettingsEntry(
                label:
                    '${t.settingsTab.network.server}${vm.serverState == null ? ' (${t.general.offline})' : ''}',
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    if (vm.serverState == null)
                      Tooltip(
                        message: t.general.start,
                        child: TextButton(
                          style: TextButton.styleFrom(
                              foregroundColor: Theme.of(context).colorScheme.onSurface,
                              iconSize: 24),
                          onPressed: () => vm.onTapStartServer(context),
                          child: const Icon(Icons.play_arrow),
                        ),
                      )
                    else
                      Tooltip(
                        message: t.general.restart,
                        child: TextButton(
                          style: TextButton.styleFrom(
                              foregroundColor: Theme.of(context).colorScheme.onSurface,
                              iconSize: 24),
                          onPressed: () => vm.onTapRestartServer(context),
                          child: const Icon(Icons.refresh),
                        ),
                      ),
                    Tooltip(
                      message: t.general.stop,
                      child: TextButton(
                        style: TextButton.styleFrom(
                            foregroundColor: Theme.of(context).colorScheme.onSurface,
                            iconSize: 24),
                        onPressed: vm.serverState == null ? null : vm.onTapStopServer,
                        child: const Icon(Icons.stop),
                      ),
                    ),
                  ],
                ),
              ),
              SettingsEntry(
                label: t.settingsTab.network.alias,
                child: TextFieldWithActions(
                  name: t.settingsTab.network.alias,
                  controller: vm.aliasController,
                  allowEmpty: false,
                  onSubmitted: (confirmedAlias) async {
                    final alias = confirmedAlias.trim();
                    vm.aliasController.text = alias;
                    await ref.notifier(settingsProvider).setAlias(alias);
                  },
                  actions: [
                    Tooltip(
                      message: t.settingsTab.network.generateRandomAlias,
                      child: IconButton(
                        onPressed: () {
                          final randomAlias = generateRandomAlias();
                          vm.aliasController.text = randomAlias;
                        },
                        icon: const Icon(Icons.casino),
                      ),
                    ),
                    Builder(
                      builder: (dialogContext) => Tooltip(
                        message: t.settingsTab.network.useSystemName,
                        child: IconButton(
                          onPressed: () async {
                            final systemName = await getDeviceName();
                            if (systemName == null || !dialogContext.mounted) {
                              return;
                            }

                            final isDialogOpen =
                                ModalRoute.of(dialogContext)?.isCurrent ?? false;
                            if (!isDialogOpen) {
                              return;
                            }

                            vm.aliasController.text = systemName;
                          },
                          icon: const Icon(Icons.desktop_windows_rounded),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SettingsEntry(
                label: t.settingsTab.network.deviceType,
                child: CustomDropdownButton<DeviceType>(
                  value: vm.deviceInfo.deviceType,
                  items: DeviceType.values.map((type) {
                    return DropdownMenuItem(
                      value: type,
                      alignment: Alignment.center,
                      child: Icon(type.icon),
                    );
                  }).toList(),
                  onChanged: (type) async {
                    await ref.notifier(settingsProvider).setDeviceType(type);
                  },
                ),
              ),
              SettingsEntry(
                label: t.settingsTab.network.deviceModel,
                child: TextFieldTv(
                  name: t.settingsTab.network.deviceModel,
                  controller: vm.deviceModelController,
                  onChanged: (s) async {
                    await ref.notifier(settingsProvider).setDeviceModel(s);
                  },
                ),
              ),
              SettingsEntry(
                label: t.settingsTab.network.port,
                child: TextFieldTv(
                  name: t.settingsTab.network.port,
                  controller: vm.portController,
                  onChanged: (s) async {
                    final port = int.tryParse(s);
                    if (port != null) {
                      await ref.notifier(settingsProvider).setPort(port);
                    }
                  },
                ),
              ),
              ButtonEntry(
                label: t.settingsTab.network.network,
                buttonLabel: '',
                onTap: () async {
                  await context.push(
                    () => const NetworkInterfacesPage(),
                    transition: RouterinoTransition.fade(duration: const Duration(milliseconds: 180)),
                  );
                },
              ),
              SettingsEntry(
                label: t.settingsTab.network.discoveryTimeout,
                child: TextFieldTv(
                  name: t.settingsTab.network.discoveryTimeout,
                  controller: vm.timeoutController,
                  onChanged: (s) async {
                    final timeout = int.tryParse(s);
                    if (timeout != null) {
                      await ref.notifier(settingsProvider).setDiscoveryTimeout(timeout);
                    }
                  },
                ),
              ),
              BooleanEntry(
                label: t.settingsTab.network.encryption,
                value: vm.settings.https,
                onChanged: (b) async {
                  final old = vm.settings.https;
                  await ref.notifier(settingsProvider).setHttps(b);
                  if (old && !b && context.mounted) {
                    await EncryptionDisabledNotice.open(context);
                  }
                },
              ),
              SettingsEntry(
                label: t.settingsTab.network.multicastGroup,
                child: TextFieldTv(
                  name: t.settingsTab.network.multicastGroup,
                  controller: vm.multicastController,
                  onChanged: (s) async {
                    await ref.notifier(settingsProvider).setMulticastGroup(s);
                  },
                ),
              ),
              AnimatedCrossFade(
                crossFadeState: vm.settings.port != defaultPort
                    ? CrossFadeState.showSecond
                    : CrossFadeState.showFirst,
                duration: const Duration(milliseconds: 200),
                alignment: Alignment.topLeft,
                firstChild: Container(),
                secondChild: Padding(
                  padding: const EdgeInsets.only(bottom: 15),
                  child: Text(
                    t.settingsTab.network.portWarning(defaultPort: defaultPort),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey),
                  ),
                ),
              ),
              AnimatedCrossFade(
                crossFadeState: vm.settings.multicastGroup != defaultMulticastGroup
                    ? CrossFadeState.showSecond
                    : CrossFadeState.showFirst,
                duration: const Duration(milliseconds: 200),
                alignment: Alignment.topLeft,
                firstChild: Container(),
                secondChild: Padding(
                  padding: const EdgeInsets.only(bottom: 15),
                  child: Text(
                    t.settingsTab.network
                        .multicastGroupWarning(defaultMulticast: defaultMulticastGroup),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
