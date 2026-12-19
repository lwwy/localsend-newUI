import 'package:flutter/material.dart';
import 'package:localsend_app/gen/strings.g.dart';
import 'package:localsend_app/pages/about/about_page.dart';
import 'package:localsend_app/pages/donation/donation_page.dart';
import 'package:localsend_app/pages/settings/settings_widgets.dart';
import 'package:localsend_app/util/native/platform_check.dart';
import 'package:localsend_app/widget/responsive_list_view.dart';
import 'package:routerino/routerino.dart';
import 'package:url_launcher/url_launcher.dart';

/// "Other/About" settings: about, donation, privacy policy, terms of use.
class AboutSettingsPage extends StatelessWidget {
  const AboutSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(t.settingsTab.other.title)),
      body: ResponsiveListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        children: [
          ButtonEntry(
            label: t.aboutPage.title,
            buttonLabel: t.general.open,
            showChevron: false,
            onTap: () async {
              await context.push(() => const AboutPage());
            },
          ),
          ButtonEntry(
            label: t.settingsTab.other.support,
            buttonLabel: t.settingsTab.other.donate,
            showChevron: false,
            onTap: () async {
              await context.push(() => const DonationPage());
            },
          ),
          ButtonEntry(
            label: t.settingsTab.other.privacyPolicy,
            buttonLabel: t.general.open,
            showChevron: false,
            onTap: () async {
              await launchUrl(
                Uri.parse('https://localsend.org/privacy'),
                mode: LaunchMode.externalApplication,
              );
            },
          ),
          if (checkPlatform([TargetPlatform.iOS, TargetPlatform.macOS]))
            ButtonEntry(
              label: t.settingsTab.other.termsOfUse,
              buttonLabel: t.general.open,
              showChevron: false,
              onTap: () async {
                await launchUrl(
                  Uri.parse('https://www.apple.com/legal/internet-services/itunes/dev/stdeula/'),
                  mode: LaunchMode.externalApplication,
                );
              },
            ),
        ],
      ),
    );
  }
}
