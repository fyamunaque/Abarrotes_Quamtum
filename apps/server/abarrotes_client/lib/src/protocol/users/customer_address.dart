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
import 'package:abarrotes_client/src/protocol/protocol.dart' as _iv4mbvnl;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import '../users/address_kind.dart' as _ipbykopk;
import '../users/user.dart' as _iqzoui01;

/// Una dirección guardada del cliente, como en las apps de entregas: su tipo,
/// la calle y el número, el detalle, la referencia y, si la guardó estando
/// ahí, su ubicación. Una es la principal (la que el carrito elige primero).
/// Hasta 10 por cliente (`AddressBookService`).
abstract class CustomerAddress
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  CustomerAddress._({
    this.id,
    required this.userId,
    this.user,
    required this.kind,
    this.name,
    required this.line,
    this.details,
    this.reference,
    this.latitude,
    this.longitude,
    bool? isDefault,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : isDefault = isDefault ?? false,
       createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  factory CustomerAddress({
    _isc.UuidValue? id,
    required _isc.UuidValue userId,
    _iqzoui01.User? user,
    required _ipbykopk.AddressKind kind,
    String? name,
    required String line,
    String? details,
    String? reference,
    double? latitude,
    double? longitude,
    bool? isDefault,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _CustomerAddressImpl;

  factory CustomerAddress.fromJson(Map<String, dynamic> jsonSerialization) {
    return CustomerAddress(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      userId: _isc.UuidValueJsonExtension.fromJson(jsonSerialization['userId']),
      user: jsonSerialization['user'] == null
          ? null
          : _iv4mbvnl.Protocol().deserialize<_iqzoui01.User>(
              jsonSerialization['user'],
            ),
      kind: _ipbykopk.AddressKind.fromJson(
        (jsonSerialization['kind'] as String),
      ),
      name: jsonSerialization['name'] as String?,
      line: jsonSerialization['line'] as String,
      details: jsonSerialization['details'] as String?,
      reference: jsonSerialization['reference'] as String?,
      latitude: (jsonSerialization['latitude'] as num?)?.toDouble(),
      longitude: (jsonSerialization['longitude'] as num?)?.toDouble(),
      isDefault: jsonSerialization['isDefault'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['isDefault']),
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
      updatedAt: jsonSerialization['updatedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['updatedAt']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  _isc.UuidValue? id;

  _isc.UuidValue userId;

  _iqzoui01.User? user;

  _ipbykopk.AddressKind kind;

  /// Solo en `other`: hasta 30 caracteres ("Casa de mamá").
  String? name;

  /// La calle y el número, hasta 120 caracteres.
  String line;

  /// Departamento, piso o interior, hasta 60 caracteres.
  String? details;

  /// Cómo encontrarla, hasta 120 caracteres.
  String? reference;

  /// La ubicación: las dos juntas o ninguna.
  double? latitude;

  double? longitude;

  bool isDefault;

  DateTime createdAt;

  DateTime updatedAt;

  /// Returns a shallow copy of this [CustomerAddress]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CustomerAddress copyWith({
    _isc.UuidValue? id,
    _isc.UuidValue? userId,
    _iqzoui01.User? user,
    _ipbykopk.AddressKind? kind,
    String? name,
    String? line,
    String? details,
    String? reference,
    double? latitude,
    double? longitude,
    bool? isDefault,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CustomerAddress',
      if (id != null) 'id': id?.toJson(),
      'userId': userId.toJson(),
      if (user != null) 'user': user?.toJson(),
      'kind': kind.toJson(),
      if (name != null) 'name': name,
      'line': line,
      if (details != null) 'details': details,
      if (reference != null) 'reference': reference,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      'isDefault': isDefault,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CustomerAddress',
      if (id != null) 'id': id?.toJson(),
      'userId': userId.toJson(),
      if (user != null) 'user': user?.toJsonForProtocol(),
      'kind': kind.toJson(),
      if (name != null) 'name': name,
      'line': line,
      if (details != null) 'details': details,
      if (reference != null) 'reference': reference,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      'isDefault': isDefault,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CustomerAddressImpl extends CustomerAddress {
  _CustomerAddressImpl({
    _isc.UuidValue? id,
    required _isc.UuidValue userId,
    _iqzoui01.User? user,
    required _ipbykopk.AddressKind kind,
    String? name,
    required String line,
    String? details,
    String? reference,
    double? latitude,
    double? longitude,
    bool? isDefault,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : super._(
         id: id,
         userId: userId,
         user: user,
         kind: kind,
         name: name,
         line: line,
         details: details,
         reference: reference,
         latitude: latitude,
         longitude: longitude,
         isDefault: isDefault,
         createdAt: createdAt,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [CustomerAddress]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CustomerAddress copyWith({
    Object? id = _Undefined,
    _isc.UuidValue? userId,
    Object? user = _Undefined,
    _ipbykopk.AddressKind? kind,
    Object? name = _Undefined,
    String? line,
    Object? details = _Undefined,
    Object? reference = _Undefined,
    Object? latitude = _Undefined,
    Object? longitude = _Undefined,
    bool? isDefault,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CustomerAddress(
      id: id is _isc.UuidValue? ? id : this.id,
      userId: userId ?? this.userId,
      user: user is _iqzoui01.User? ? user : this.user?.copyWith(),
      kind: kind ?? this.kind,
      name: name is String? ? name : this.name,
      line: line ?? this.line,
      details: details is String? ? details : this.details,
      reference: reference is String? ? reference : this.reference,
      latitude: latitude is double? ? latitude : this.latitude,
      longitude: longitude is double? ? longitude : this.longitude,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
