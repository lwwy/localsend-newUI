import 'package:flutter/material.dart';
import 'package:localsend_app/config/theme.dart';
import 'package:localsend_app/gen/strings.g.dart';
import 'package:localsend_app/model/state/server/server_state.dart';
import 'package:localsend_app/pages/changelog_page.dart';
import 'package:localsend_app/pages/home_page.dart';
import 'package:localsend_app/pages/home_page_controller.dart';
import 'package:localsend_app/pages/receive_history_page.dart';
import 'package:localsend_app/pages/web_share_page.dart';
import 'package:localsend_app/provider/animation_provider.dart';
import 'package:localsend_app/provider/local_ip_provider.dart';
import 'package:localsend_app/provider/network/server/server_provider.dart';
import 'package:localsend_app/provider/settings_provider.dart';
import 'package:localsend_app/provider/whats_new_provider.dart';
import 'package:localsend_app/util/ip_helper.dart';
import 'package:localsend_app/widget/animations/initial_fade_transition.dart';
import 'package:localsend_app/widget/custom_icon_button.dart';
import 'package:localsend_app/widget/dialogs/whats_new_dialog.dart';
import 'package:localsend_app/widget/local_send_logo.dart';
import 'package:localsend_app/widget/responsive_list_view.dart';
import 'package:localsend_app/widget/rotating_widget.dart';
import 'package:localsend_isolates/util/sleep.dart';
import 'package:refena_flutter/addons.dart';
import 'package:refena_flutter/refena_flutter.dart';
import 'package:routerino/routerino.dart';

class ReceiveTab extends StatefulWidget {
  const ReceiveTab();

  @override
  State<ReceiveTab> createState() => _ReceiveTabState();
}

class _ReceiveTabState extends State<ReceiveTab> {
  /// Whether the advanced network info is shown
  bool _showAdvanced = false;

  /// Whether the history button is shown
  /// This extra boolean is needed to delay the animation
  bool _showHistoryButton = true;

  Future<void> _toggleAdvanced() async {
    if (_showAdvanced) {
      setState(() => _showAdvanced = false);
      await sleepAsync(200);
      if (mounted) {
        setState(() => _showHistoryButton = true);
      }
    } else {
      setState(() {
        _showAdvanced = true;
        _showHistoryButton = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final alias = context.watch(settingsProvider.select((s) => s.alias));
    final serverState = context.watch(serverProvider);
    final localIps = context.watch(localIpProvider.select((s) => s.localIps));
    final theme = Theme.of(context);
    final isOnline = serverState != null;

    final content = ResponsiveListView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                t.receiveTab.title,
                style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        AnimatedOpacity(
          opacity: !_showAdvanced && _showHistoryButton ? 1 : 0,
          duration: const Duration(milliseconds: 200),
          child: IgnorePointer(
            ignoring: _showAdvanced || !_showHistoryButton,
            child: const Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: EdgeInsets.only(top: 8),
                child: _WhatsNewBanner(),
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Container(
                  width: 112,
                  height: 112,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: InitialFadeTransition(
                      duration: const Duration(milliseconds: 300),
                      delay: const Duration(milliseconds: 200),
                      child: Consumer(
                        builder: (context, ref) {
                          final animations = ref.watch(animationProvider);
                          final activeTab = ref.watch(homePageControllerProvider.select((state) => state.currentTab));
                          return RotatingWidget(
                            duration: const Duration(seconds: 15),
                            spinning: isOnline && animations && activeTab == HomeTab.receive,
                            child: const LocalSendLogo(withText: false, size: 72),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    serverState?.alias ?? alias,
                    style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 10),
                InitialFadeTransition(
                  duration: const Duration(milliseconds: 300),
                  delay: const Duration(milliseconds: 500),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: isOnline ? theme.colorScheme.primary : theme.colorScheme.outline,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          !isOnline ? t.general.offline : localIps.map((ip) => '#${ip.visualId}').toSet().join(' '),
                          style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton.tonalIcon(
                    onPressed: () async {
                      await context.global.dispatchAsync(NavigateAction.push(const WebSharePage()));
                    },
                    icon: const Icon(Icons.language),
                    label: Text(t.receiveTab.link),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
    return Stack(
      children: [
        content,
        Positioned.fill(
          child: IgnorePointer(
            ignoring: !_showAdvanced,
            child: _InfoBox(
              serverState: serverState,
              localIps: localIps,
              showAdvanced: _showAdvanced,
            ),
          ),
        ),
        Positioned(
          top: 24,
          right: 16,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!_showAdvanced)
                AnimatedOpacity(
                  opacity: _showHistoryButton ? 1 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: CustomIconButton(
                    onPressed: () async {
                      await context.push(() => const ReceiveHistoryPage());
                    },
                    child: const Icon(Icons.history),
                  ),
                ),
              CustomIconButton(
                key: const ValueKey('info-btn'),
                onPressed: _toggleAdvanced,
                child: Icon(_showAdvanced ? Icons.info : Icons.info_outline),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Announces the release the app was just updated to, see [whatsNewBannerProvider].
class _WhatsNewBanner extends StatelessWidget {
  const _WhatsNewBanner();

  @override
  Widget build(BuildContext context) {
    final release = context.watch(whatsNewBannerProvider);
    if (release == null) {
      return const SizedBox();
    }

    void dismiss() => context.ref.notifier(whatsNewBannerProvider).setState((_) => null);

    final colors = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(right: 8),
      clipBehavior: Clip.antiAlias,
      shape: const StadiumBorder(),
      color: colors.secondaryContainerIfDark,
      child: InkWell(
        onTap: () async {
          final ref = context.ref;
          final showChangelog = await WhatsNewDialog.open(context, release);
          // Dismissing removes this widget, so the context is no longer usable afterwards.
          ref.notifier(whatsNewBannerProvider).setState((_) => null);
          if (showChangelog) {
            await ref.global.dispatchAsync(NavigateAction.push(const ChangelogPage()));
          }
        },
        child: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.auto_awesome, size: 18, color: colors.primary),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  t.whatsNewPage.title(version: release.version),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                onPressed: dismiss,
                tooltip: t.general.close,
                iconSize: 18,
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.close),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoBox extends StatelessWidget {
  final ServerState? serverState;
  final List<String> localIps;
  final bool showAdvanced;

  const _InfoBox({
    required this.serverState,
    required this.localIps,
    required this.showAdvanced,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedCrossFade(
      crossFadeState: showAdvanced ? CrossFadeState.showSecond : CrossFadeState.showFirst,
      duration: const Duration(milliseconds: 200),
      firstChild: Container(),
      secondChild: Align(
        alignment: Alignment.topRight,
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: Table(
                columnWidths: const {
                  0: IntrinsicColumnWidth(),
                  1: IntrinsicColumnWidth(),
                  2: IntrinsicColumnWidth(),
                },
                children: [
                  TableRow(
                    children: [
                      Text(t.receiveTab.infoBox.alias),
                      const SizedBox(width: 10),
                      Padding(
                        padding: const EdgeInsets.only(right: 30),
                        child: SelectableText(serverState?.alias ?? '-'),
                      ),
                    ],
                  ),
                  TableRow(
                    children: [
                      Text(t.receiveTab.infoBox.ip),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (localIps.isEmpty) Text(t.general.unknown),
                          ...localIps.map((ip) => SelectableText(ip)),
                        ],
                      ),
                    ],
                  ),
                  TableRow(
                    children: [
                      Text(t.receiveTab.infoBox.port),
                      const SizedBox(width: 10),
                      SelectableText(serverState?.port.toString() ?? '-'),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
