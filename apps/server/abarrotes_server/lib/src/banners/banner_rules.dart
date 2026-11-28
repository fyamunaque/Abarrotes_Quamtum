import '../common/store_time.dart';
import '../generated/protocol.dart';

/// Fechas: la API recibe y devuelve días de la tienda (hora de Lima), ambos
/// incluidos, como las promociones. Se guardan como instantes: startDate =
/// 00:00 del primer día y endDate = 00:00 del día siguiente al último (límite
/// exclusivo). Así "vigente" es start <= ahora < end; sin una de las dos, ese
/// lado queda abierto.

/// Se deduce del interruptor `active` y de los días; no se guarda.
enum BannerStatus { scheduled, active, expired, disabled }

BannerStatus bannerStatus(StoreBanner banner, DateTime now) {
  if (!banner.active) return BannerStatus.disabled;
  if (banner.startDate case final start? when now.isBefore(start)) {
    return BannerStatus.scheduled;
  }
  if (banner.endDate case final end? when !now.isBefore(end)) {
    return BannerStatus.expired;
  }
  return BannerStatus.active;
}

/// Días de la tienda (ambos incluidos, cada uno opcional) → los instantes que
/// se guardan.
({DateTime? startDate, DateTime? endDate}) toStoredBannerPeriod(
  String? startDay,
  String? endDay,
) => (
  startDate: startDay == null ? null : storeDayStart(startDay),
  endDate: endDay == null ? null : storeDayStart(addDays(endDay, 1)),
);

/// El primer día como se escribió, o null.
String? storedStartDay(DateTime? startDate) =>
    startDate == null ? null : storeDay(startDate);

/// El último día (incluido) como se escribió, o null.
String? storedEndDay(DateTime? endDate) =>
    endDate == null ? null : addDays(storeDay(endDate), -1);
