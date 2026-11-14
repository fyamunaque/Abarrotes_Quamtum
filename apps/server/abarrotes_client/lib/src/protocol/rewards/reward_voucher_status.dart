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

/// En qué está un vale.
enum RewardVoucherStatus implements _isc.SerializableModel {
  /// Recién canjeado; también al cancelarse el pedido que lo usó, si no
  /// venció.
  available,

  /// En un pedido (`orderId`) o entregado en tienda (`deliveredByEmail`).
  used,

  /// Pasó `expiresAt` sin usarse (se marca al leerlo). Los puntos no vuelven.
  expired,

  /// Lo anuló el personal con motivo; los puntos vuelven (`refunded`).
  cancelled;

  static RewardVoucherStatus fromJson(String name) {
    switch (name) {
      case 'available':
        return RewardVoucherStatus.available;
      case 'used':
        return RewardVoucherStatus.used;
      case 'expired':
        return RewardVoucherStatus.expired;
      case 'cancelled':
        return RewardVoucherStatus.cancelled;
      default:
        return RewardVoucherStatus.available;
    }
  }

  @override
  String toJson() => name;

  @override
  String toString() => name;
}
