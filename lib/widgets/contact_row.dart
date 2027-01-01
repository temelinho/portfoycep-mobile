import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/utils/formatters.dart';

/// Person with a button that copies the phone number.
class ContactRow extends StatelessWidget {
  const ContactRow({
    super.key,
    required this.leading,
    required this.name,
    required this.phone,
    this.description,
  });

  final Widget leading;
  final String name;
  final String phone;
  final String? description;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: leading,
    title: Text(name),
    subtitle: Text([?description, Formatters.phone(phone)].join('\n')),
    trailing: IconButton(
      tooltip: 'Telefonu kopyala',
      icon: const Icon(Icons.copy_outlined),
      onPressed: () async {
        final messenger = ScaffoldMessenger.of(context);
        await Clipboard.setData(ClipboardData(text: phone));
        messenger.showSnackBar(
          const SnackBar(content: Text('Telefon numarası kopyalandı.')),
        );
      },
    ),
  );
}
