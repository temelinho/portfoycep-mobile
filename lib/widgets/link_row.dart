import 'package:flutter/material.dart';

import 'icon_box.dart';

/// Row that opens a page.
class LinkRow extends StatelessWidget {
  const LinkRow({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.description,
  });

  final IconData icon;
  final String label;
  final String? description;

  /// Null closes the row.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final description = this.description;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      enabled: onTap != null,
      leading: IconBox(icon),
      title: Text(label),
      subtitle: description == null ? null : Text(description),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
