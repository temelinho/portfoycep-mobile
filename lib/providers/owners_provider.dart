import '../models/owner.dart';
import '../models/portfolio_scope.dart';
import '../repositories/owner_repository.dart';
import 'paged_list.dart';

/// Owner records of an office, or those that an agent added (SCR-18).
class OwnersProvider extends PagedList<Owner> {
  OwnersProvider({
    required OwnerRepository owners,
    required PortfolioScope scope,
  }) : super((after) => owners.list(scope, after: after));
}
