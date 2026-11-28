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

/// Qué da un premio del catálogo. El descuento de cada tipo está en
/// `rewards/voucher_discount.dart`.
enum RewardItemType implements _isc.SerializableModel {
  /// Un descuento fijo en un pedido (`amountCents`).
  discountFixed,

  /// Un porcentaje del pedido (`percent`), con un tope opcional
  /// (`maxDiscountCents`).
  discountPercent,

  /// Un producto gratis en un pedido (`product`, `quantity`).
  freeProduct,

  /// Un premio que se entrega en la tienda al mostrar el código.
  inStorePrize;

  static RewardItemType fromJson(String name) {
    switch (name) {
      case 'discountFixed':
        return RewardItemType.discountFixed;
      case 'discountPercent':
        return RewardItemType.discountPercent;
      case 'freeProduct':
        return RewardItemType.freeProduct;
      case 'inStorePrize':
        return RewardItemType.inStorePrize;
      default:
        return RewardItemType.discountFixed;
    }
  }

  @override
  String toJson() => name;

  @override
  String toString() => name;
}
