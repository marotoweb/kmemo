// lib/ui/widgets/settings_widgets.dart

import 'package:flutter/material.dart';

/// Section title above a settings card: small, bold and uppercase.
///
/// The uppercase form comes from the translations, which already spell the
/// section names that way (EDITOR, IMAGENS, SOBRE). A label that also names a
/// screen (such as the trash) is uppercased by the caller.
class SettingsSectionTitle extends StatelessWidget {
  const SettingsSectionTitle(this.text, {super.key, this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: color ?? Colors.grey,
        ),
      ),
    );
  }
}

/// Rounded card that groups the rows of a settings section.
class SettingsCard extends StatelessWidget {
  const SettingsCard({
    super.key,
    required this.child,
    this.borderColor,
    this.padding = EdgeInsets.zero,
  });

  final Widget child;
  final Color? borderColor;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color:
              borderColor ??
              (isDarkMode ? Colors.grey.shade800 : Colors.grey.shade300),
        ),
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

/// Card that opens another page: an icon, the title, a short description and
/// the chevron that says where the tap goes.
class SettingsDestinationCard extends StatelessWidget {
  const SettingsDestinationCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SettingsCard(
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(
          subtitle,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

/// Dropdown used by the settings rows.
///
/// Every row gives it the same width, and the selected value is flush with the
/// arrow, so the values line up across cards even when the labels are longer
/// ("Automático", "MM/DD/AAAA", "30 dias"). Without the fixed width each
/// dropdown sized itself to its own widest item, which left the arrows and the
/// values at different positions.
class SettingsDropdown<T> extends StatelessWidget {
  const SettingsDropdown({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final T value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButton<T>(
      value: value,
      // The button keeps its natural width (the widest item of its own menu)
      // and the trailing area of the row is right-aligned, so every arrow sits
      // at the same place. A fixed width squeezed the longer titles and wrapped
      // values such as "Reduzir sempre".
      alignment: Alignment.centerRight,
      underline: const SizedBox.shrink(),
      // The closed button renders the selected item inside a stack sized to
      // the widest item of the menu, and that stack alone is right-aligned:
      // the shorter labels ("Sistema") would then stop far from the arrow.
      // Right-aligning each label here keeps every value flush with the icon.
      selectedItemBuilder: (context) => items
          .map(
            (item) =>
                Align(alignment: Alignment.centerRight, child: item.child),
          )
          .toList(),
      items: items,
      onChanged: onChanged,
    );
  }
}
