import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/auth_providers.dart';
import '../../banners/banner_providers.dart';
import '../../banners/store_banner.dart';
import 'admin_banner_repository.dart';

final adminBannerRepositoryProvider = Provider<AdminBannerRepository>(
  (ref) => HttpAdminBannerRepository(ref.watch(authedApiProvider)),
);

/// Los banners del panel. Cada cambio los vuelve a pedir, y también los de la
/// portada ([activeBannersProvider]).
final adminBannersProvider =
    AsyncNotifierProvider.autoDispose<AdminBannersNotifier, List<StoreBanner>>(
      AdminBannersNotifier.new,
    );

class AdminBannersNotifier extends AsyncNotifier<List<StoreBanner>> {
  AdminBannerRepository get _repository =>
      ref.read(adminBannerRepositoryProvider);

  @override
  Future<List<StoreBanner>> build() =>
      ref.watch(adminBannerRepositoryProvider).list();

  Future<StoreBanner> create(
    BannerDraft draft, {
    Map<BannerVariant, String> imageUrls = const {},
  }) => _changed(_repository.create(draft, imageUrls: imageUrls));

  Future<StoreBanner> save(
    String id, {
    required BannerDraft draft,
    required bool active,
    Map<BannerVariant, String> imageUrls = const {},
  }) => _changed(
    _repository.update(id, draft: draft, active: active, imageUrls: imageUrls),
  );

  Future<void> delete(String id) => _changed(_repository.delete(id));

  Future<List<StoreBanner>> reorder(
    BannerPlacement placement,
    List<String> ids,
  ) => _changed(_repository.reorder(placement, ids));

  Future<StoreBanner> uploadImage(
    String id,
    BannerVariant variant,
    List<int> bytes, {
    required String contentType,
  }) => _changed(
    _repository.uploadImage(id, variant, bytes, contentType: contentType),
  );

  Future<StoreBanner> removeImage(String id, BannerVariant variant) =>
      _changed(_repository.removeImage(id, variant));

  Future<T> _changed<T>(Future<T> change) async {
    final result = await change;
    ref
      ..invalidateSelf()
      ..invalidate(activeBannersProvider);
    return result;
  }
}
