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

abstract class FavouritePlace
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  FavouritePlace._({
    this.id,
    required this.userId,
    required this.placeName,
    required this.savedAt,
  });

  factory FavouritePlace({
    int? id,
    required String userId,
    required String placeName,
    required DateTime savedAt,
  }) = _FavouritePlaceImpl;

  factory FavouritePlace.fromJson(Map<String, dynamic> jsonSerialization) {
    return FavouritePlace(
      id: jsonSerialization['id'] as int?,
      userId: jsonSerialization['userId'] as String,
      placeName: jsonSerialization['placeName'] as String,
      savedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['savedAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String userId;

  String placeName;

  DateTime savedAt;

  /// Returns a shallow copy of this [FavouritePlace]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  FavouritePlace copyWith({
    int? id,
    String? userId,
    String? placeName,
    DateTime? savedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'FavouritePlace',
      if (id != null) 'id': id,
      'userId': userId,
      'placeName': placeName,
      'savedAt': savedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'FavouritePlace',
      if (id != null) 'id': id,
      'userId': userId,
      'placeName': placeName,
      'savedAt': savedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _FavouritePlaceImpl extends FavouritePlace {
  _FavouritePlaceImpl({
    int? id,
    required String userId,
    required String placeName,
    required DateTime savedAt,
  }) : super._(
         id: id,
         userId: userId,
         placeName: placeName,
         savedAt: savedAt,
       );

  /// Returns a shallow copy of this [FavouritePlace]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  FavouritePlace copyWith({
    Object? id = _Undefined,
    String? userId,
    String? placeName,
    DateTime? savedAt,
  }) {
    return FavouritePlace(
      id: id is int? ? id : this.id,
      userId: userId ?? this.userId,
      placeName: placeName ?? this.placeName,
      savedAt: savedAt ?? this.savedAt,
    );
  }
}
