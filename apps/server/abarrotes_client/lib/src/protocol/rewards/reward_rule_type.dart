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

/// Qué hace que una regla dé puntos. El cálculo de cada una está en
/// `rewards/points_calculator.dart`; los hitos y referidos, en el libro.
enum RewardRuleType implements _isc.SerializableModel {
  /// X puntos por cada S/ Y del total pagado (`pointsPerStep`, `stepCents`).
  purchase,

  /// Puntos extra por las líneas de un producto (`product`).
  productBonus,

  /// Puntos extra por las líneas de una categoría (`category`).
  categoryBonus,

  /// Multiplica los puntos de compra entre dos fechas (`multiplierPercent`).
  campaign,

  /// Puntos una sola vez por un hito de la cuenta (`milestone`, `points`).
  milestone,

  /// Puntos para quien invita y para el invitado (`inviterPoints`,
  /// `inviteePoints`).
  referral;

  static RewardRuleType fromJson(String name) {
    switch (name) {
      case 'purchase':
        return RewardRuleType.purchase;
      case 'productBonus':
        return RewardRuleType.productBonus;
      case 'categoryBonus':
        return RewardRuleType.categoryBonus;
      case 'campaign':
        return RewardRuleType.campaign;
      case 'milestone':
        return RewardRuleType.milestone;
      case 'referral':
        return RewardRuleType.referral;
      default:
        return RewardRuleType.purchase;
    }
  }

  @override
  String toJson() => name;

  @override
  String toString() => name;
}
