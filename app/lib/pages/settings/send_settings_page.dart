import 'package:flutter/material.dart';
import 'package:localsend_app/gen/strings.g.dart';
import 'package:localsend_app/pages/settings/settings_widgets.dart';
import 'package:localsend_app/pages/tabs/settings_tab_controller.dart';
import 'package:localsend_app/provider/settings_provider.dart';
import 'package:localsend_app/widget/responsive_list_view.dart';
import 'package:refena_flutter/refena_flutter.dart';

/// "Send" settings: link sharing auto-accept and checksum generation.
class SendSettingsPage extends StatelessWidget {
  const SendSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder(
      provider: (ref) => settingsTabControllerProvider,
      builder: (context, vm) {
        final ref = context.ref;
        return Scaffold(
          appBar: AppBar(title: Text(t.settingsTab.send.title)),
          body: ResponsiveListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            children: [
              BooleanEntry(
                label: t.settingsTab.send.shareViaLinkAutoAccept,
                value: vm.settings.shareViaLinkAutoAccept,
                onChanged: (b) async {
                  await ref.notifier(settingsProvider).setShareViaLinkAutoAccept(b);
                },
              ),
              BooleanEntry(
                label: t.settingsTab.send.createChecksums,
                value: vm.settings.createChecksums,
                onChanged: (b) async {
                  await ref.notifier(settingsProvider).setCreateChecksums(b);
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
