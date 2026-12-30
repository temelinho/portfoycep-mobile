import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/collections.dart';
import '../core/errors/app_exception.dart';
import '../core/errors/error_mapper.dart';
import '../core/state/result_page.dart';
import '../models/agent.dart';
import '../models/user_role.dart';
import 'guarded_transaction.dart';
import 'paged_query.dart';

/// The `agents` collection. Cards are created by accepting an invitation.
class AgentRepository {
  AgentRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _agents =>
      _firestore.collection(Collections.agents);

  Future<ResultPage<Agent>> active(String officeId, {Object? after}) =>
      _activeOf(officeId).orderBy('fullName').page(after, Agent.fromMap);

  Future<int> countActive(String officeId) => guard(() async {
    final result = await _activeOf(officeId).count().get();
    return result.count ?? 0;
  });

  Future<Agent> read(String id) => guard(() async {
    final data = (await _agents.doc(id).get()).data();
    if (data == null) throw AppException(AppErrorKind.notFound);
    return Agent.fromMap(id, data);
  });

  /// Ends the access of the agent at once (AU-02). The office owner may not
  /// read the user document, so it is changed without reading.
  Future<void> remove(Agent agent) =>
      _firestore.guardedTransaction((transaction) async {
        final document = _agents.doc(agent.id);
        final data = (await transaction.get(document)).data();
        final current = data == null ? null : Agent.fromMap(agent.id, data);
        if (current == null ||
            current.status != AgentStatus.active ||
            current.officeId != agent.officeId) {
          throw AppException.rule('Bu danışman artık ofisinizde değil.');
        }
        if (current.openPropertyCount > 0) {
          throw AppException.rule(current.handOverFirst);
        }

        transaction
          ..update(document, {
            'status': AgentStatus.left.id,
            'updatedAt': FieldValue.serverTimestamp(),
          })
          ..update(_firestore.collection(Collections.users).doc(agent.id), {
            'role': UserRole.customer.id,
            'officeId': null,
            'updatedAt': FieldValue.serverTimestamp(),
          });
      });

  Query<Map<String, dynamic>> _activeOf(String officeId) => _agents
      .where('officeId', isEqualTo: officeId)
      .where('status', isEqualTo: AgentStatus.active.id);
}
