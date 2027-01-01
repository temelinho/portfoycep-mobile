import '../models/customer.dart';
import '../models/portfolio_scope.dart';
import '../repositories/customer_repository.dart';
import 'paged_list.dart';
import 'record_changes.dart';

/// The book of an agent, or of every agent in an office (SCR-16).
class CustomersProvider extends PagedList<Customer> {
  CustomersProvider({
    required CustomerRepository customers,
    required RecordChanges changes,
    required PortfolioScope scope,
  }) : super(
         (after) => customers.list(scope, after: after),
         changes: changes.of({RecordKind.customer}),
       );
}
