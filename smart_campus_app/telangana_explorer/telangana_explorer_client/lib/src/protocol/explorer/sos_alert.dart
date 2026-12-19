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

abstract class SosAlert
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  SosAlert._({
    this.id,
    required this.userId,
    required this.message,
    this.latitude,
    this.longitude,
    this.mapsUrl,
    required this.createdAt,
  });

  factory SosAlert({
    int? id,
    required String userId,
    required String message,
    double? latitude,
    double? longitude,
    String? mapsUrl,
    required DateTime createdAt,
  }) = _SosAlertImpl;

  factory SosAlert.fromJson(Map<String, dynamic> jsonSerialization) {
    return SosAlert(
      id: jsonSerialization['id'] as int?,
      userId: jsonSerialization['userId'] as String,
      message: jsonSerialization['message'] as String,
      latitude: (jsonSerialization['latitude'] as num?)?.toDouble(),
      longitude: (jsonSerialization['longitude'] as num?)?.toDouble(),
      mapsUrl: jsonSerialization['mapsUrl'] as String?,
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

  String message;

  double? latitude;

  double? longitude;

  String? mapsUrl;

  DateTime createdAt;

  /// Returns a shallow copy of this [SosAlert]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  SosAlert copyWith({
    int? id,
    String? userId,
    String? message,
    double? latitude,
    double? longitude,
    String? mapsUrl,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SosAlert',
      if (id != null) 'id': id,
      'userId': userId,
      'message': message,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (mapsUrl != null) 'mapsUrl': mapsUrl,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'SosAlert',
      if (id != null) 'id': id,
      'userId': userId,
      'message': message,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (mapsUrl != null) 'mapsUrl': mapsUrl,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _SosAlertImpl extends SosAlert {
  _SosAlertImpl({
    int? id,
    required String userId,
    required String message,
    double? latitude,
    double? longitude,
    String? mapsUrl,
    required DateTime createdAt,
  }) : super._(
         id: id,
         userId: userId,
         message: message,
         latitude: latitude,
         longitude: longitude,
         mapsUrl: mapsUrl,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [SosAlert]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  SosAlert copyWith({
    Object? id = _Undefined,
    String? userId,
    String? message,
    Object? latitude = _Undefined,
    Object? longitude = _Undefined,
    Object? mapsUrl = _Undefined,
    DateTime? createdAt,
  }) {
    return SosAlert(
      id: id is int? ? id : this.id,
      userId: userId ?? this.userId,
      message: message ?? this.message,
      latitude: latitude is double? ? latitude : this.latitude,
      longitude: longitude is double? ? longitude : this.longitude,
      mapsUrl: mapsUrl is String? ? mapsUrl : this.mapsUrl,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
