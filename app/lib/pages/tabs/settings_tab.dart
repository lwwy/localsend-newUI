import 'package:flutter/material.dart';
import 'package:localsend_app/gen/strings.g.dart';
import 'package:localsend_app/pages/changelog_page.dart';
import 'package:localsend_app/pages/settings/network_settings_page.dart';
import 'package:localsend_app/pages/settings/receive_settings_page.dart';
import 'package:localsend_app/pages/settings/send_settings_page.dart';
import 'package:localsend_app/pages/settings/settings_widgets.dart';
import 'package:localsend_app/pages/tabs/settings_tab_controller.dart';
import 'package:localsend_app/provider/version_provider.dart';
import 'package:localsend_app/widget/local_send_logo.dart';
import 'package:localsend_app/widget/responsive_list_view.dart';
import 'package:refena_flutter/refena_flutter.dart';
import 'package:routerino/routerino.dart';

class SettingsTab extends StatelessWidget {
  const SettingsTab();

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder(
      provider: (ref) => settingsTabControllerProvider,
      builder: (context, vm) {
        final ref = context.ref;
        return ResponsiveListView(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 40),
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Text(
                t.settingsTab.title,
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 30),
            ButtonEntry(
              label: t.settingsTab.receive.title,
              buttonLabel: '',
              onTap: () => context.push(
                () => const ReceiveSettingsPage(),
                transition: RouterinoTransition.fade(duration: const Duration(milliseconds: 180)),
              ),
            ),
            ButtonEntry(
              label: t.settingsTab.send.title,
              buttonLabel: '',
              onTap: () => context.push(
                () => const SendSettingsPage(),
                transition: RouterinoTransition.fade(duration: const Duration(milliseconds: 180)),
              ),
            ),
            ButtonEntry(
              label: t.settingsTab.network.title,
              buttonLabel: '',
              onTap: () => context.push(
                () => const NetworkSettingsPage(),
                transition: RouterinoTransition.fade(duration: const Duration(milliseconds: 180)),
              ),
            ),
            const SizedBox(height: 20),
            const LocalSendLogo(withText: true),
            const SizedBox(height: 5),
            ref
                .watch(versionProvider)
                .maybeWhen(
                  data: (version) => Text(
                    'Version: ${version.combinedString}',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                  orElse: () => Container(),
                ),
            Text(
              '© ${DateTime.now().year} Tien Nam Do',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            Center(
              child: TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.onSurface,
                ),
                onPressed: () async {
                  await context.push(() => const ChangelogPage());
                },
                icon: const Icon(Icons.history),
                label: Text(
                  t.changelogPage.title,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ),
            const SizedBox(height: 80),
          ],
        );
      },
    );
  }
}

