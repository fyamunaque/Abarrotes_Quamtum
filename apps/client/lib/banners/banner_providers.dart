import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/api_config.dart';
import 'banner_repository.dart';
import 'store_banner.dart';

/// Los banners desde el servidor. Los tests lo reemplazan por uno en memoria.
final bannerRepositoryProvider = Provider<BannerRepository>(
  (ref) => HttpBannerRepository(ref.watch(apiClientProvider)),
);

/// Los banners vigentes de la portada. Si no se pueden cargar, ninguno (la
/// portada muestra el de la marca) y sin reintentar.
final activeBannersProvider = FutureProvider<List<StoreBanner>>((ref) async {
  try {
    return await ref.watch(bannerRepositoryProvider).active();
  } on Object {
    return const [];
  }
}, retry: (_, _) => null);
