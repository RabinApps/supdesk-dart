import 'json.dart';

/// Someone who contacts you.
class Customer {
  /// Creates a customer.
  const Customer({
    required this.id,
    required this.email,
    this.name,
    this.createdAt,
    this.primaryCustomerId,
  });

  /// Reads a customer object from a list response.
  factory Customer.fromJson(Map<String, dynamic> json) => Customer(
        id: stringOrEmpty(json['id']),
        email: stringOrEmpty(json['email']),
        name: stringOrNull(json['name']),
        createdAt: dateTimeOrNull(json['created_at']),
        primaryCustomerId: stringOrNull(json['primary_customer_id']),
      );

  /// Server-assigned identifier.
  final String id;

  /// Email address.
  final String email;

  /// Display name, when one is known.
  final String? name;

  /// When they first contacted you.
  final DateTime? createdAt;

  /// Set when this customer is linked to another as the same person.
  final String? primaryCustomerId;

  /// The wire representation.
  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'name': name,
        'created_at': createdAt?.toIso8601String(),
        'primary_customer_id': primaryCustomerId,
      };

  @override
  String toString() => 'Customer(id: $id)';

  @override
  bool operator ==(Object other) =>
      other is Customer &&
      other.runtimeType == runtimeType &&
      other.id == id &&
      other.email == email &&
      other.name == name &&
      other.createdAt == createdAt &&
      other.primaryCustomerId == primaryCustomerId;

  @override
  int get hashCode =>
      Object.hash(id, email, name, createdAt, primaryCustomerId);
}

/// A customer linked to another as the same person.
class LinkedCustomer {
  /// Creates a linked customer.
  const LinkedCustomer({required this.id, required this.email, this.name});

  /// Reads an entry of `linked_customers`.
  factory LinkedCustomer.fromJson(Map<String, dynamic> json) => LinkedCustomer(
        id: stringOrEmpty(json['id']),
        email: stringOrEmpty(json['email']),
        name: stringOrNull(json['name']),
      );

  /// Server-assigned identifier.
  final String id;

  /// Email address.
  final String email;

  /// Display name, when one is known.
  final String? name;

  /// The wire representation.
  Map<String, dynamic> toJson() => {'id': id, 'email': email, 'name': name};

  @override
  bool operator ==(Object other) =>
      other is LinkedCustomer &&
      other.id == id &&
      other.email == email &&
      other.name == name;

  @override
  int get hashCode => Object.hash(id, email, name);
}

/// A customer fetched by id or updated, which includes the customers linked to
/// it.
class CustomerWithLinks extends Customer {
  /// Creates a customer with its links.
  const CustomerWithLinks({
    required super.id,
    required super.email,
    required this.linkedCustomers,
    super.name,
    super.createdAt,
    super.primaryCustomerId,
  });

  /// Reads a customer object that carries `linked_customers`.
  factory CustomerWithLinks.fromJson(Map<String, dynamic> json) =>
      CustomerWithLinks(
        id: stringOrEmpty(json['id']),
        email: stringOrEmpty(json['email']),
        name: stringOrNull(json['name']),
        createdAt: dateTimeOrNull(json['created_at']),
        primaryCustomerId: stringOrNull(json['primary_customer_id']),
        linkedCustomers: objectList(json['linked_customers'])
            .map(LinkedCustomer.fromJson)
            .toList(growable: false),
      );

  /// The other customers that are the same person.
  final List<LinkedCustomer> linkedCustomers;

  @override
  Map<String, dynamic> toJson() => {
        ...super.toJson(),
        'linked_customers':
            linkedCustomers.map((customer) => customer.toJson()).toList(),
      };

  @override
  bool operator ==(Object other) =>
      other is CustomerWithLinks &&
      super == other &&
      listEquals(other.linkedCustomers, linkedCustomers);

  @override
  int get hashCode =>
      Object.hash(super.hashCode, Object.hashAll(linkedCustomers));
}
