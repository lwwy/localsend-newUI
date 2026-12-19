import 'package:flutter/material.dart';
import 'package:localsend_app/gen/strings.g.dart';
import 'package:localsend_app/model/persistence/color_mode.dart';
import 'package:localsend_app/widget/tv_focus_ring.dart';

const double _settingsEntryVerticalPadding = 12;

/// Shared, flat settings row widgets used by the settings tab and its sub-pages.
///
/// Layout notes:
/// - No card wrapper, no background fill color. Rows sit directly on the
///   page background and are separated by vertical spacing only.
/// - [SettingsEntry] lays the label out on the left and the control on the
///   right (fixed width).
class SettingsEntry extends StatelessWidget {
  final String label;
  final Widget child;
  final String? description;

  const SettingsEntry({
    super.key,
    required this.label,
    required this.child,
    this.description,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final labelStyle = theme.textTheme.bodyLarge?.copyWith(height: 1.35);
    final descriptionStyle = theme.textTheme.bodyMedium?.copyWith(
      height: 1.3,
      color: theme.colorScheme.onSurfaceVariant,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: _settingsEntryVerticalPadding),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: labelStyle),
                if (description != null) ...[
                  const SizedBox(height: 4),
                  Text(description!, style: descriptionStyle),
                ],
              ],
            ),
          ),
          const SizedBox(width: 16),
          SizedBox(
            width: 150,
            child: child,
          ),
        ],
      ),
    );
  }
}

/// A boolean row with a native [Switch], without any filled background box.
class BooleanEntry extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? description;

  const BooleanEntry({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.description,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const borderRadius = BorderRadius.all(Radius.circular(10));
    final toggle = Switch(
      value: value,
      onChanged: onChanged,
      activeTrackColor: theme.colorScheme.primary,
      activeThumbColor: theme.colorScheme.onPrimary,
      inactiveThumbColor: theme.colorScheme.outline,
      inactiveTrackColor: theme.colorScheme.surface,
    );

    return SettingsEntry(
      label: label,
      description: description,
      child: InkWell(
        onTap: onChanged == null ? null : () => onChanged!(!value),
        borderRadius: borderRadius,
        child: TvFocusRing(
          shape: RoundedRectangleBorder(borderRadius: borderRadius),
          child: Center(child: ExcludeFocus(child: toggle)),
        ),
      ),
    );
  }
}

/// A navigation/action row: label on the left, a plain text value on the right,
/// and an optional trailing chevron. Tapping triggers [onTap].
class ButtonEntry extends StatelessWidget {
  final String label;
  final String buttonLabel;
  final VoidCallback onTap;
  final bool showChevron;

  const ButtonEntry({
    super.key,
    required this.label,
    required this.buttonLabel,
    required this.onTap,
    this.showChevron = true,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: SettingsEntry(
        label: label,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            if (buttonLabel.isNotEmpty)
              Flexible(
                child: Text(
                  buttonLabel,
                  style: Theme.of(context).textTheme.bodyLarge,
                  textAlign: TextAlign.right,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            if (showChevron) ...[
              const SizedBox(width: 4),
              Icon(
                Icons.chevron_right,
                size: 20,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Human-readable label for a [ThemeMode], shared across settings pages.
extension ThemeModeHumanName on ThemeMode {
  String get humanName {
    switch (this) {
      case ThemeMode.system:
        return t.settingsTab.general.brightnessOptions.system;
      case ThemeMode.light:
        return t.settingsTab.general.brightnessOptions.light;
      case ThemeMode.dark:
        return t.settingsTab.general.brightnessOptions.dark;
    }
  }
}

extension ColorModeHumanName on ColorMode {
  String get humanName {
    return switch (this) {
      ColorMode.system => t.settingsTab.general.colorOptions.system,
      ColorMode.localsend => t.appName,
      ColorMode.oled => t.settingsTab.general.colorOptions.oled,
      ColorMode.yaru => 'Yaru',
      ColorMode.custom => t.settingsTab.general.colorOptions.custom,
    };
  }
}

