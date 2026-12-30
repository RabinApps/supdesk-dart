import '../core/pagination.dart';
import '../core/query.dart';
import '../models/customers.dart';
import '../models/json.dart';
import 'base.dart';

/// The people who contact you. Available whichever features the project has on.
class Customers extends APIResource {
  /// Binds the resource to a transport.
  Customers(super.client);

  /// `GET /customers` — the returned [Page] streams every page.
  ///
  /// [q] searches name and email.
  Future<Page<Customer>> list({
    String? q,
    int? limit,
    int? offset,
    CallOptions? options,
  }) =>
      listPage<Customer>(
        '/customers',
        {'q': q, 'limit': limit, 'offset': offset},
        Customer.fromJson,
        options: options,
      );

  /// `GET /customers/:id`
  Future<CustomerWithLinks> get(String id, {CallOptions? options}) =>
      requestObject(
        'GET',
        '/customers/${encodePathSegment(id)}',
        CustomerWithLinks.fromJson,
        options: options,
      );

  /// `POST /customers` — returns the existing customer when the email is already
  /// known.
  Future<Customer> create({
    required String email,
    String? name,
    CallOptions? options,
  }) =>
      requestObject(
        'POST',
        '/customers',
        Customer.fromJson,
        body: pruneNulls({'email': email, 'name': name}),
        options: options,
      );

  /// `PATCH /customers/:id` — rename, or link to another customer.
  ///
  /// [primaryCustomerId] marks this customer as the same person as that one;
  /// [unlink] undoes it. An empty [name] clears it.
  Future<CustomerWithLinks> update(
    String id, {
    String? name,
    String? primaryCustomerId,
    CallOptions? options,
  }) =>
      _patch(
        id,
        pruneNulls({'name': name, 'primary_customer_id': primaryCustomerId}),
        options,
      );

  /// `PATCH /customers/:id` — stops treating it as the same person as another.
  Future<CustomerWithLinks> unlink(String id, {CallOptions? options}) =>
      _patch(id, const {'primary_customer_id': null}, options);

  /// `DELETE /customers/:id` — needs a key with the `admin` scope.
  ///
  /// **Also deletes the customer's threads, posts and satisfaction ratings.** To
  /// stop grouping two customers, use [unlink] instead.
  Future<void> delete(String id, {CallOptions? options}) => requestEmpty(
        'DELETE',
        '/customers/${encodePathSegment(id)}',
        options: options,
      );

  Future<CustomerWithLinks> _patch(
    String id,
    Map<String, Object?> body,
    CallOptions? options,
  ) =>
      requestObject(
        'PATCH',
        '/customers/${encodePathSegment(id)}',
        CustomerWithLinks.fromJson,
        body: body,
        options: options,
      );
}
