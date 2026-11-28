import 'dart:math';

/// Los caracteres de los códigos de recompensas (para invitar y de los
/// vales): dígitos y mayúsculas sin los que se confunden al dictarlos (0/O y
/// 1/I), los mismos que los códigos de recojo. Son 32.
const rewardCodeAlphabet = '23456789ABCDEFGHJKLMNPQRSTUVWXYZ';

const rewardCodeLength = 8;

final _random = Random.secure();

/// Un código al azar de [rewardCodeLength] caracteres de
/// [rewardCodeAlphabet]: más de un billón posibles.
String randomRewardCode() => String.fromCharCodes([
  for (var i = 0; i < rewardCodeLength; i++)
    rewardCodeAlphabet.codeUnitAt(_random.nextInt(rewardCodeAlphabet.length)),
]);
