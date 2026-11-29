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
import '../banners/banner_placement.dart' as _i1skkfdk;
import '../common/store_link_type.dart' as _if3e8vug;

/// Un banner de la portada: una imagen (de escritorio y, opcional, de
/// teléfono) que lleva a un lugar de la tienda. Lo sube el personal con
/// promotions.manage.
abstract class StoreBanner
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  StoreBanner._({
    this.id,
    required this.name,
    required this.placement,
    this.desktopImageUrl,
    this.phoneImageUrl,
    required this.targetType,
    this.targetId,
    this.targetSearch,
    this.startDate,
    this.endDate,
    bool? active,
    int? position,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.updatedByUserId,
  }) : active = active ?? false,
       position = position ?? 0,
       createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  factory StoreBanner({
    _isc.UuidValue? id,
    required String name,
    required _i1skkfdk.BannerPlacement placement,
    String? desktopImageUrl,
    String? phoneImageUrl,
    required _if3e8vug.StoreLinkType targetType,
    _isc.UuidValue? targetId,
    String? targetSearch,
    DateTime? startDate,
    DateTime? endDate,
    bool? active,
    int? position,
    DateTime? createdAt,
    DateTime? updatedAt,
    _isc.UuidValue? updatedByUserId,
  }) = _StoreBannerImpl;

  factory StoreBanner.fromJson(Map<String, dynamic> jsonSerialization) {
    return StoreBanner(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      name: jsonSerialization['name'] as String,
      placement: _i1skkfdk.BannerPlacement.fromJson(
        (jsonSerialization['placement'] as String),
      ),
      desktopImageUrl: jsonSerialization['desktopImageUrl'] as String?,
      phoneImageUrl: jsonSerialization['phoneImageUrl'] as String?,
      targetType: _if3e8vug.StoreLinkType.fromJson(
        (jsonSerialization['targetType'] as String),
      ),
      targetId: jsonSerialization['targetId'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['targetId']),
      targetSearch: jsonSerialization['targetSearch'] as String?,
      startDate: jsonSerialization['startDate'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['startDate']),
      endDate: jsonSerialization['endDate'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['endDate']),
      active: jsonSerialization['active'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['active']),
      position: jsonSerialization['position'] as int?,
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
      updatedAt: jsonSerialization['updatedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['updatedAt']),
      updatedByUserId: jsonSerialization['updatedByUserId'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(
              jsonSerialization['updatedByUserId'],
            ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  _isc.UuidValue? id;

  /// Para el panel y para lectores de pantalla.
  String name;

  _i1skkfdk.BannerPlacement placement;

  /// Las imágenes: una subida (/images/banners/…) o una URL http(s) externa,
  /// que sirve otro sitio; sin la de escritorio no se muestra ni se puede
  /// activar.
  String? desktopImageUrl;

  String? phoneImageUrl;

  /// A dónde lleva: el id de la categoría o del producto, o el texto de la
  /// búsqueda, según targetType.
  _if3e8vug.StoreLinkType targetType;

  _isc.UuidValue? targetId;

  String? targetSearch;

  /// Los días en que sale (opcionales), como en las promociones: startDate a
  /// las 00:00 de Lima del primer día y endDate a las 00:00 del día
  /// siguiente al último (límite exclusivo).
  DateTime? startDate;

  DateTime? endDate;

  /// Apagado al crearlo: se prende con su imagen de escritorio.
  bool active;

  /// El orden dentro de su lugar (0 primero).
  int position;

  DateTime createdAt;

  /// Serverpod no tiene @updatedAt: lo actualiza quien lo modifica.
  DateTime updatedAt;

  _isc.UuidValue? updatedByUserId;

  /// Returns a shallow copy of this [StoreBanner]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  StoreBanner copyWith({
    _isc.UuidValue? id,
    String? name,
    _i1skkfdk.BannerPlacement? placement,
    String? desktopImageUrl,
    String? phoneImageUrl,
    _if3e8vug.StoreLinkType? targetType,
    _isc.UuidValue? targetId,
    String? targetSearch,
    DateTime? startDate,
    DateTime? endDate,
    bool? active,
    int? position,
    DateTime? createdAt,
    DateTime? updatedAt,
    _isc.UuidValue? updatedByUserId,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'StoreBanner',
      if (id != null) 'id': id?.toJson(),
      'name': name,
      'placement': placement.toJson(),
      if (desktopImageUrl != null) 'desktopImageUrl': desktopImageUrl,
      if (phoneImageUrl != null) 'phoneImageUrl': phoneImageUrl,
      'targetType': targetType.toJson(),
      if (targetId != null) 'targetId': targetId?.toJson(),
      if (targetSearch != null) 'targetSearch': targetSearch,
      if (startDate != null) 'startDate': startDate?.toJson(),
      if (endDate != null) 'endDate': endDate?.toJson(),
      'active': active,
      'position': position,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
      if (updatedByUserId != null) 'updatedByUserId': updatedByUserId?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'StoreBanner',
      if (id != null) 'id': id?.toJson(),
      'name': name,
      'placement': placement.toJson(),
      if (desktopImageUrl != null) 'desktopImageUrl': desktopImageUrl,
      if (phoneImageUrl != null) 'phoneImageUrl': phoneImageUrl,
      'targetType': targetType.toJson(),
      if (targetId != null) 'targetId': targetId?.toJson(),
      if (targetSearch != null) 'targetSearch': targetSearch,
      if (startDate != null) 'startDate': startDate?.toJson(),
      if (endDate != null) 'endDate': endDate?.toJson(),
      'active': active,
      'position': position,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
      if (updatedByUserId != null) 'updatedByUserId': updatedByUserId?.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _StoreBannerImpl extends StoreBanner {
  _StoreBannerImpl({
    _isc.UuidValue? id,
    required String name,
    required _i1skkfdk.BannerPlacement placement,
    String? desktopImageUrl,
    String? phoneImageUrl,
    required _if3e8vug.StoreLinkType targetType,
    _isc.UuidValue? targetId,
    String? targetSearch,
    DateTime? startDate,
    DateTime? endDate,
    bool? active,
    int? position,
    DateTime? createdAt,
    DateTime? updatedAt,
    _isc.UuidValue? updatedByUserId,
  }) : super._(
         id: id,
         name: name,
         placement: placement,
         desktopImageUrl: desktopImageUrl,
         phoneImageUrl: phoneImageUrl,
         targetType: targetType,
         targetId: targetId,
         targetSearch: targetSearch,
         startDate: startDate,
         endDate: endDate,
         active: active,
         position: position,
         createdAt: createdAt,
         updatedAt: updatedAt,
         updatedByUserId: updatedByUserId,
       );

  /// Returns a shallow copy of this [StoreBanner]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  StoreBanner copyWith({
    Object? id = _Undefined,
    String? name,
    _i1skkfdk.BannerPlacement? placement,
    Object? desktopImageUrl = _Undefined,
    Object? phoneImageUrl = _Undefined,
    _if3e8vug.StoreLinkType? targetType,
    Object? targetId = _Undefined,
    Object? targetSearch = _Undefined,
    Object? startDate = _Undefined,
    Object? endDate = _Undefined,
    bool? active,
    int? position,
    DateTime? createdAt,
    DateTime? updatedAt,
    Object? updatedByUserId = _Undefined,
  }) {
    return StoreBanner(
      id: id is _isc.UuidValue? ? id : this.id,
      name: name ?? this.name,
      placement: placement ?? this.placement,
      desktopImageUrl: desktopImageUrl is String?
          ? desktopImageUrl
          : this.desktopImageUrl,
      phoneImageUrl: phoneImageUrl is String?
          ? phoneImageUrl
          : this.phoneImageUrl,
      targetType: targetType ?? this.targetType,
      targetId: targetId is _isc.UuidValue? ? targetId : this.targetId,
      targetSearch: targetSearch is String? ? targetSearch : this.targetSearch,
      startDate: startDate is DateTime? ? startDate : this.startDate,
      endDate: endDate is DateTime? ? endDate : this.endDate,
      active: active ?? this.active,
      position: position ?? this.position,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      updatedByUserId: updatedByUserId is _isc.UuidValue?
          ? updatedByUserId
          : this.updatedByUserId,
    );
  }
}
