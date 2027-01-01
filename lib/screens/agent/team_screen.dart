import 'package:flutter/material.dart';

import '../invitation/sent_invitations_screen.dart';
import 'agent_list_screen.dart';

/// The agents and the sent invitations are two tabs of one page (K40). Each
/// has its own address.
class TeamScreen extends StatelessWidget {
  const TeamScreen({super.key, required this.showsInvitations});

  final bool showsInvitations;

  @override
  Widget build(BuildContext context) => showsInvitations
      ? const SentInvitationsScreen()
      : const AgentListScreen();
}
