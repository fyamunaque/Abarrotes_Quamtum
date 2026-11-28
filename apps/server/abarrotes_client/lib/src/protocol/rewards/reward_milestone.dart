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

/// Los hitos de la cuenta que pueden dar puntos, una sola vez por cliente.
enum RewardMilestone implements _isc.SerializableModel {
  /// Crear la cuenta en la plataforma.
  signup,

  /// Tener celular y DNI en la cuenta.
  profileComplete,

  /// Recibir el primer pedido.
  firstOrder;

  static RewardMilestone fromJson(String name) {
    switch (name) {
      case 'signup':
        return RewardMilestone.signup;
      case 'profileComplete':
        return RewardMilestone.profileComplete;
      case 'firstOrder':
        return RewardMilestone.firstOrder;
      default:
        return RewardMilestone.signup;
    }
  }

  @override
  String toJson() => name;

  @override
  String toString() => name;
}
