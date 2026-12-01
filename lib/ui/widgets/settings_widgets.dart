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
