import 'package:flutter/material.dart';

import '../../rewards/rewards.dart';
import '../../theme/neils_theme.dart';
import '../../theme/palette.dart';
import '../shared/date_format.dart';
import 'points_format.dart';

/// El saldo de puntos sobre el panel cálido: "1 250 puntos", cuándo vencen
/// si no hay actividad y, si es VIP, cuánto más gana.
class RewardsBalanceCard extends StatelessWidget {
  const RewardsBalanceCard(this.me, {super.key});

  final RewardsMe me;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: palette.inkMuted);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surfaceAlt,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tu saldo',
              style: text.labelLarge?.copyWith(color: palette.inkMuted),
            ),
            const SizedBox(height: 4),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: formatPoints(me.balance),
                    style: NeilsText.price(fontSize: 34, color: palette.ink),
                  ),
                  TextSpan(
                    text: ' ${me.pointsName}',
                    style: text.titleMedium?.copyWith(color: palette.ink),
                  ),
                ],
              ),
            ),
            if (me.expiresAt case final expiresAt?) ...[
              const SizedBox(height: 8),
              Text(
                'Tus ${me.pointsName} vencen el '
                '${formatLongDate(expiresAt)} si no '
                'compras ni canjeas antes.',
                style: muted,
              ),
            ],
            if (me.vipMultiplier case final multiplier?) ...[
              const SizedBox(height: 8),
              Text(
                'Como cliente VIP, ganas ×${formatMultiplier(multiplier)} '
                'con tus compras.',
                style: muted,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
