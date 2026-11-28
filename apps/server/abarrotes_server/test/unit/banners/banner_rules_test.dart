import 'package:abarrotes_server/src/banners/banner_rules.dart';
import 'package:abarrotes_server/src/generated/protocol.dart';
import 'package:test/test.dart';

/// El estado de un banner sale de su interruptor y de sus días (los de la
/// tienda, en Lima, ambos incluidos).
void main() {
  StoreBanner banner({bool active = true, String? from, String? to}) {
    final period = toStoredBannerPeriod(from, to);
    return StoreBanner(
      name: 'Semana del embutido',
      placement: BannerPlacement.carousel,
      targetType: StoreLinkType.promotions,
      active: active,
      startDate: period.startDate,
      endDate: period.endDate,
    );
  }

  final now = DateTime.utc(2026, 11, 23, 15);

  test('apagado gana', () {
    expect(
      bannerStatus(banner(active: false, from: '2026-11-20'), now),
      BannerStatus.disabled,
    );
  });

  test('programado antes de su primer día', () {
    expect(
      bannerStatus(banner(from: '2026-11-24'), now),
      BannerStatus.scheduled,
    );
    // Su primer día empieza a las 00:00 de Lima (05:00 UTC).
    final b = banner(from: '2026-11-24');
    expect(
      bannerStatus(b, DateTime.utc(2026, 11, 24, 4, 59, 59)),
      BannerStatus.scheduled,
    );
    expect(bannerStatus(b, DateTime.utc(2026, 11, 24, 5)), BannerStatus.active);
  });

  test('el día hasta es incluido', () {
    final b = banner(to: '2026-11-30');

    expect(
      bannerStatus(b, DateTime.utc(2026, 12, 1, 4, 59, 59)),
      BannerStatus.active,
    );
    expect(bannerStatus(b, DateTime.utc(2026, 12, 1, 5)), BannerStatus.expired);
  });

  test('sin fechas, siempre vigente', () {
    expect(bannerStatus(banner(), now), BannerStatus.active);
  });

  test('los días guardados vuelven como se escribieron', () {
    final b = banner(from: '2026-11-23', to: '2026-11-30');

    expect(storedStartDay(b.startDate), '2026-11-23');
    expect(storedEndDay(b.endDate), '2026-11-30');
    expect((storedStartDay(null), storedEndDay(null)), (null, null));
  });
}
