/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_client/serverpod_client.dart' as _isc;

abstract class EmergencyContact
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  EmergencyContact._({
    this.id,
    required this.userId,
    required this.name,
    required this.relation,
    required this.phone,
    required this.createdAt,
  });

  factory EmergencyContact({
    int? id,
    required String userId,
    required String name,
    required String relation,
    required String phone,
    required DateTime createdAt,
  }) = _EmergencyContactImpl;

  factory EmergencyContact.fromJson(Map<String, dynamic> jsonSerialization) {
    return EmergencyContact(
      id: jsonSerialization['id'] as int?,
      userId: jsonSerialization['userId'] as String,
      name: jsonSerialization['name'] as String,
      relation: jsonSerialization['relation'] as String,
      phone: jsonSerialization['phone'] as String,
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String userId;

  String name;

  String relation;

  String phone;

  DateTime createdAt;

  /// Returns a shallow copy of this [EmergencyContact]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  EmergencyContact copyWith({
    int? id,
    String? userId,
    String? name,
    String? relation,
    String? phone,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'EmergencyContact',
      if (id != null) 'id': id,
      'userId': userId,
      'name': name,
      'relation': relation,
      'phone': phone,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'EmergencyContact',
      if (id != null) 'id': id,
      'userId': userId,
      'name': name,
      'relation': relation,
      'phone': phone,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _EmergencyContactImpl extends EmergencyContact {
  _EmergencyContactImpl({
    int? id,
    required String userId,
    required String name,
    required String relation,
    required String phone,
    required DateTime createdAt,
  }) : super._(
         id: id,
         userId: userId,
         name: name,
         relation: relation,
         phone: phone,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [EmergencyContact]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  EmergencyContact copyWith({
    Object? id = _Undefined,
    String? userId,
    String? name,
    String? relation,
    String? phone,
    DateTime? createdAt,
  }) {
    return EmergencyContact(
      id: id is int? ? id : this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      relation: relation ?? this.relation,
      phone: phone ?? this.phone,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
