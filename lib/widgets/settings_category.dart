// Copyright (C) 2026 Demizo and contributors
// SPDX-License-Identifier: GPL-3.0-only
// Additional terms under GPLv3 section 7 apply; see ADDITIONAL_TERMS.md.

import 'package:material_ui/material_ui.dart';

class SettingsCategory extends StatelessWidget {
  final String title;
  final String? hint;
  final IconData icon;
  final Widget page;

  /// Wraps the icon, e.g. with a dot for things to review (3.7.0.76).
  final Widget Function(Widget icon)? decorateIcon;

  const SettingsCategory({
    super.key,
    required this.title,
    this.hint,
    required this.icon,
    required this.page,
    this.decorateIcon,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(
        title,
      ),
      subtitle: hint != null ? Text(hint!) : null,
      leading: decorateIcon?.call(Icon(icon)) ?? Icon(icon),
      trailing: Icon(Icons.chevron_right_rounded,
          color: Theme.of(context).colorScheme.onSurfaceVariant),
      minVerticalPadding: 14,
      onTap: () async {
        await Navigator.of(context).push(MaterialPageRoute(
          allowSnapshotting: false,
          builder: (context) => page,
        ));
      },
    );
  }
}
