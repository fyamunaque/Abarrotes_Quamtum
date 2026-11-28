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

/// Qué fue un movimiento del libro de puntos.
enum RewardEntryKind implements _isc.SerializableModel {
  /// Ganados: un pedido, un hito o un referido.
  earned,

  /// Gastados en un canje.
  redeemed,

  /// Vencidos por inactividad: todo el saldo.
  expired,

  /// Dados o quitados por el personal, con motivo.
  adjusted,

  /// Devueltos: un vale anulado o vencido en un pedido cancelado.
  refunded;

  static RewardEntryKind fromJson(String name) {
    switch (name) {
      case 'earned':
        return RewardEntryKind.earned;
      case 'redeemed':
        return RewardEntryKind.redeemed;
      case 'expired':
        return RewardEntryKind.expired;
      case 'adjusted':
        return RewardEntryKind.adjusted;
      case 'refunded':
        return RewardEntryKind.refunded;
      default:
        return RewardEntryKind.earned;
    }
  }

  @override
  String toJson() => name;

  @override
  String toString() => name;
}
