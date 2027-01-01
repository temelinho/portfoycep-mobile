import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/collections.dart';
import '../core/errors/app_exception.dart';
import '../core/errors/error_mapper.dart';
import '../core/state/result_page.dart';
import '../models/customer.dart';
import '../models/portfolio_scope.dart';
import 'guarded_transaction.dart';
import 'paged_query.dart';
import 'scoped_query.dart';

/// The `customers` collection with its notes (FR-CRM).
class CustomerRepository {
  CustomerRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _customers =>
      _firestore.collection(Collections.customers);

  CollectionReference<Map<String, dynamic>> _notes(String id) =>
      _customers.doc(id).collection(Collections.customerNotes);

  /// Made before writing, so that trying again adds one record (AR-21).
  String newId() => _customers.doc().id;
  String newNoteId(String id) => _notes(id).doc().id;

  Future<ResultPage<Customer>> list(PortfolioScope scope, {Object? after}) =>
      _customers
          .scopedTo(scope)
          .orderBy('fullName')
          .page(after, Customer.fromMap);

  Future<Customer> read(String id) async =>
      await find(id) ?? (throw AppException(AppErrorKind.notFound));

  Future<Customer?> find(String id) => guard(() async {
    final data = (await _customers.doc(id).get()).data();
    return data == null ? null : Customer.fromMap(id, data);
  });

  Future<void> add(Customer customer) => _firestore.guardedTransaction(
    (transaction) async => transaction.set(_customers.doc(customer.id), {
      'officeId': customer.officeId,
      'agentId': customer.agentId,
      'userId': customer.userId,
      'fullName': customer.fullName,
      'phone': customer.phone,
      'email': customer.email,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }),
  );

  Future<void> update(Customer customer) => _firestore.guardedTransaction(
    (transaction) async => transaction.update(_customers.doc(customer.id), {
      'fullName': customer.fullName,
      'phone': customer.phone,
      'email': customer.email,
      'updatedAt': FieldValue.serverTimestamp(),
    }),
  );

  /// Latest first.
  Future<List<CustomerNote>> notes(String id) => guard(() async {
    final found = await _notes(id)
        .orderBy('createdAt', descending: true)
        .limit(50)
        .get();
    return [
      for (final note in found.docs) CustomerNote.fromMap(note.id, note.data()),
    ];
  });

  Future<void> addNote(
    String id, {
    required String noteId,
    required String text,
    required String createdBy,
  }) => _firestore.guardedTransaction(
    (transaction) async => transaction.set(_notes(id).doc(noteId), {
      'text': text,
      'createdBy': createdBy,
      'createdAt': FieldValue.serverTimestamp(),
    }),
  );

  Future<void> deleteNote(String id, String noteId) =>
      _firestore.guardedTransaction(
        (transaction) async => transaction.delete(_notes(id).doc(noteId)),
      );
}
