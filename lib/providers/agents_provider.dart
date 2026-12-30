import '../models/agent.dart';
import '../repositories/agent_repository.dart';
import 'paged_list.dart';

/// Active agents of an office (SCR-24).
class AgentsProvider extends PagedList<Agent> {
  AgentsProvider({required AgentRepository agents, required String officeId})
    : super((after) => agents.active(officeId, after: after));
}
