import 'package:abarrotes_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('El modelo de los banners', (sessionBuilder, _) {
    late Session session;

    setUp(() => session = sessionBuilder.build());

    test('un banner nuevo está apagado y primero en su lugar', () async {
      final saved = await StoreBanner.db.insertRow(
        session,
        StoreBanner(
          name: 'Semana del embutido',
          placement: BannerPlacement.carousel,
          targetType: StoreLinkType.promotions,
        ),
      );

      final read = (await StoreBanner.db.findById(session, saved.id!))!;
      expect(read.active, isFalse);
      expect(read.position, 0);
      expect(read.placement, BannerPlacement.carousel);
      expect(read.targetType, StoreLinkType.promotions);
      expect(
        (
          read.desktopImageUrl,
          read.phoneImageUrl,
          read.startDate,
          read.endDate,
        ),
        (null, null, null, null),
      );
      expect(BannerPlacement.middle.toJson(), 'middle');
      expect(StoreLinkType.search.toJson(), 'search');
    });

    test('la tienda arranca sin aviso', () {
      final settings = StoreSettings(name: 'Tienda', address: 'Av. 1');

      expect(
        (
          settings.noticeText,
          settings.noticeTargetType,
          settings.noticeTargetId,
          settings.noticeTargetSearch,
        ),
        (null, null, null, null),
      );
    });
  });
}
