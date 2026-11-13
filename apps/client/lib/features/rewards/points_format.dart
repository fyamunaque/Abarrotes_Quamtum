/// El separador de miles: un espacio que no se parte entre líneas.
const _thousands = ' ';

/// [points] con los miles separados: "1 250".
String formatPoints(int points) {
  final digits = points.abs().toString();
  final grouped = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) grouped.write(_thousands);
    grouped.write(digits[i]);
  }
  return points < 0 ? '−$grouped' : grouped.toString();
}

/// Un movimiento con su signo: "+20", "−1 500".
String signedPoints(int points) =>
    points > 0 ? '+${formatPoints(points)}' : formatPoints(points);

/// El multiplicador VIP como se lee: 1.5 → "1,5", 2.0 → "2".
String formatMultiplier(double multiplier) {
  final text = multiplier == multiplier.roundToDouble()
      ? multiplier.toStringAsFixed(0)
      : multiplier.toString();
  return text.replaceAll('.', ',');
}
