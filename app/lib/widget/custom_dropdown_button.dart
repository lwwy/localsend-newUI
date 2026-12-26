import 'package:flutter/material.dart';
import 'package:localsend_app/config/theme.dart';
import 'package:localsend_app/widget/tv_focus_ring.dart';

/// A dropdown with a custom theme and an animated popup menu.
/// [DropdownButton] is not used because its menu animation cannot be customized.
class CustomDropdownButton<T> extends StatelessWidget {
  final T value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T>? onChanged;
  final bool expanded;

  const CustomDropdownButton({
    required this.value,
    required this.items,
    this.onChanged,
    this.expanded = true,
  });

  @override
  Widget build(BuildContext context) {
    final borderRadius = Theme.of(context).inputDecorationTheme.borderRadius;
    final shape = RoundedRectangleBorder(borderRadius: borderRadius);
    final selected = items.firstWhere((item) => item.value == value, orElse: () => items.first);
    final label = Align(alignment: selected.alignment, child: selected.child);

    return TvFocusRing.around(
      shape: shape,
      child: Material(
        color: Theme.of(context).inputDecorationTheme.fillColor,
        shape: shape,
        child: PopupMenuButton<T>(
          enabled: onChanged != null,
          initialValue: value,
          position: PopupMenuPosition.under,
          offset: const Offset(0, 4),
          padding: EdgeInsets.zero,
          borderRadius: borderRadius,
          shape: shape,
          popUpAnimationStyle: AnimationStyle(
            duration: const Duration(milliseconds: 250),
            reverseDuration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          ),
          onSelected: (value) => onChanged?.call(value),
          itemBuilder: (context) {
            return items.map((item) {
              return PopupMenuItem<T>(
                value: item.value,
                enabled: item.enabled,
                onTap: item.onTap,
                padding: EdgeInsets.zero,
                child: Align(alignment: item.alignment, child: item.child),
              );
            }).toList();
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Row(
                mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
                children: [
                  if (expanded) Expanded(child: label) else Flexible(child: label),
                  const Icon(Icons.arrow_drop_down),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
