import 'package:flutter/material.dart';

/// Shown to an agent account that is not in an office (K33).
class WaitingForInvitationCard extends StatelessWidget {
  const WaitingForInvitationCard({super.key});

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: ListTile(
        leading: Icon(Icons.hourglass_empty),
        title: Text('Ofisinizden davet bekleniyor'),
        subtitle: Text(
          'Ofis yöneticinizden, bu hesabın e-posta adresine danışman daveti '
          'göndermesini isteyin.',
        ),
      ),
    );
  }
}
