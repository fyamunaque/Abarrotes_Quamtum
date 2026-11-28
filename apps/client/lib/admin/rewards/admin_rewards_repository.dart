import '../../common/api_client.dart';
import '../../common/page_list.dart';
import 'admin_rewards.dart';

/// Las recompensas desde el panel: ver pide `rewards.view`; cambiar,
/// `rewards.manage`. Los errores salen como `ApiFailure` con el mensaje del
/// servidor (p. ej. "El saldo no puede quedar negativo").
abstract interface class AdminRewardsRepository {
  Future<AdminRewardSettings> settings();
  Future<AdminRewardSettings> saveSettings(AdminRewardSettings settings);

  /// Las reglas, las más nuevas primero.
  Future<List<AdminRewardRule>> rules();
  Future<AdminRewardRule> createRule(AdminRewardRule rule);
  Future<AdminRewardRule> updateRule(AdminRewardRule rule);

  /// Solo si nunca dio puntos (si no, 409: se apaga).
  Future<void> deleteRule(String id);

  /// Los clientes por nombre, con su saldo; [search] busca en el nombre y el
  /// correo.
  Future<PageList<AdminRewardCustomer>> customers({
    String search = '',
    int page = 1,
  });
  Future<AdminRewardCustomerDetail> customer(String userId);

  /// Da (o quita, con [points] negativos) puntos con [reason].
  Future<AdminRewardCustomerDetail> adjust(
    String userId, {
    required int points,
    required String reason,
  });
  Future<AdminRewardSummary> summary();

  /// El catálogo, los más nuevos primero, con los vales dados de cada uno.
  Future<List<AdminRewardItem>> items();

  /// Crea un premio (la foto subida va después, con [uploadItemImage]).
  Future<AdminRewardItem> createItem(AdminRewardItem item);
  Future<AdminRewardItem> updateItem(AdminRewardItem item);
  Future<AdminRewardItem> uploadItemImage(
    String id,
    List<int> bytes, {
    required String contentType,
  });
  Future<AdminRewardItem> removeItemImage(String id);

  /// El vale con [code] (escrito como sea), con su cliente; 404 si no
  /// existe. Pide `rewards.deliver`.
  Future<AdminRewardVoucher> voucherByCode(String code);

  /// Entrega en la tienda el premio del vale [id] (`rewards.deliver`).
  Future<AdminRewardVoucher> deliverVoucher(String id);

  /// Anula el vale [id] con [reason]: sus puntos vuelven
  /// (`rewards.manage`).
  Future<AdminRewardVoucher> cancelVoucher(String id, {required String reason});
}

/// [AdminRewardsRepository] contra `/rewards/*` de apps/server.
class HttpAdminRewardsRepository implements AdminRewardsRepository {
  HttpAdminRewardsRepository(this._api);

  final AuthedApi _api;

  @override
  Future<AdminRewardSettings> settings() async {
    final json = await _api.get(
      '/rewards/settings',
      fallback: 'No se pudo cargar la configuración de recompensas.',
    );
    return decodeResponse(() => AdminRewardSettings.fromJson(json));
  }

  @override
  Future<AdminRewardSettings> saveSettings(AdminRewardSettings settings) async {
    final json = await _api.patch(
      '/rewards/settings',
      settings.toJson(),
      fallback: 'No se pudo guardar la configuración.',
    );
    return decodeResponse(() => AdminRewardSettings.fromJson(json));
  }

  @override
  Future<List<AdminRewardRule>> rules() async {
    final json = await _api.get(
      '/rewards/rules',
      fallback: 'No se pudieron cargar las reglas.',
    );
    return decodeResponse(
      () => [
        for (final rule in json as List<Object?>)
          AdminRewardRule.fromJson(rule),
      ],
    );
  }

  @override
  Future<AdminRewardRule> createRule(AdminRewardRule rule) async {
    final json = await _api.post(
      '/rewards/rules',
      rule.toBody(creating: true),
      fallback: 'No se pudo crear la regla.',
    );
    return decodeResponse(() => AdminRewardRule.fromJson(json));
  }

  @override
  Future<AdminRewardRule> updateRule(AdminRewardRule rule) async {
    final json = await _api.patch(
      '/rewards/rules/${Uri.encodeComponent(rule.id!)}',
      rule.toBody(creating: false),
      fallback: 'No se pudo guardar la regla.',
    );
    return decodeResponse(() => AdminRewardRule.fromJson(json));
  }

  @override
  Future<void> deleteRule(String id) => _api.delete(
    '/rewards/rules/${Uri.encodeComponent(id)}',
    fallback: 'No se pudo borrar la regla.',
  );

  @override
  Future<PageList<AdminRewardCustomer>> customers({
    String search = '',
    int page = 1,
  }) async {
    final json = await _api.get(
      '/rewards/customers',
      query: {
        'page': '$page',
        if (search.trim().isNotEmpty) 'search': search.trim(),
      },
      fallback: 'No se pudieron cargar los clientes.',
    );
    return decodeResponse(() => decodePage(json, AdminRewardCustomer.fromJson));
  }

  @override
  Future<AdminRewardCustomerDetail> customer(String userId) async {
    final json = await _api.get(
      '/rewards/customers/${Uri.encodeComponent(userId)}',
      fallback: 'No se pudo cargar el cliente.',
    );
    return decodeResponse(() => AdminRewardCustomerDetail.fromJson(json));
  }

  @override
  Future<AdminRewardCustomerDetail> adjust(
    String userId, {
    required int points,
    required String reason,
  }) async {
    final json = await _api.post(
      '/rewards/customers/${Uri.encodeComponent(userId)}/adjustments',
      {'points': points, 'reason': reason.trim()},
      fallback: 'No se pudieron mover los puntos.',
    );
    return decodeResponse(() => AdminRewardCustomerDetail.fromJson(json));
  }

  @override
  Future<AdminRewardSummary> summary() async {
    final json = await _api.get(
      '/rewards/summary',
      fallback: 'No se pudo cargar el resumen de recompensas.',
    );
    return decodeResponse(
      () => switch (json) {
        {
              'earned': final int earned,
              'redeemed': final int redeemed,
              'expired': final int expired,
              'adjusted': final int adjusted,
            } &&
            final Map<String, Object?> map =>
          (
            earned: earned,
            redeemed: redeemed,
            expired: expired,
            adjusted: adjusted,
            refunded: map['refunded'] as int? ?? 0,
            availableVouchers: map['availableVouchers'] as int? ?? 0,
            topItems: switch (map['topItems']) {
              final List<Object?> items => [
                for (final item in items)
                  switch (item) {
                    {
                      'id': final String id,
                      'name': final String name,
                      'redeemed': final int redeemed,
                    } =>
                      (id: id, name: name, redeemed: redeemed),
                    _ => throw FormatException('No es un premio', item),
                  },
              ],
              _ => const <AdminTopItem>[],
            },
          ),
        _ => throw FormatException('No es el resumen de recompensas', json),
      },
    );
  }

  @override
  Future<List<AdminRewardItem>> items() async {
    final json = await _api.get(
      '/rewards/items',
      fallback: 'No se pudo cargar el catálogo.',
    );
    return decodeResponse(
      () => [
        for (final item in json as List<Object?>)
          AdminRewardItem.fromJson(item),
      ],
    );
  }

  @override
  Future<AdminRewardItem> createItem(AdminRewardItem item) async {
    final json = await _api.post(
      '/rewards/items',
      item.toBody(creating: true),
      fallback: 'No se pudo crear el premio.',
    );
    return decodeResponse(() => AdminRewardItem.fromJson(json));
  }

  @override
  Future<AdminRewardItem> updateItem(AdminRewardItem item) async {
    final json = await _api.patch(
      '/rewards/items/${Uri.encodeComponent(item.id!)}',
      item.toBody(creating: false),
      fallback: 'No se pudo guardar el premio.',
    );
    return decodeResponse(() => AdminRewardItem.fromJson(json));
  }

  @override
  Future<AdminRewardItem> uploadItemImage(
    String id,
    List<int> bytes, {
    required String contentType,
  }) async {
    final json = await _api.putBytes(
      '/rewards/items/${Uri.encodeComponent(id)}/image',
      bytes,
      contentType: contentType,
      fallback: 'No se pudo subir la foto.',
    );
    return decodeResponse(() => AdminRewardItem.fromJson(json));
  }

  @override
  Future<AdminRewardItem> removeItemImage(String id) async {
    final json = await _api.delete(
      '/rewards/items/${Uri.encodeComponent(id)}/image',
      fallback: 'No se pudo quitar la foto.',
    );
    return decodeResponse(() => AdminRewardItem.fromJson(json));
  }

  @override
  Future<AdminRewardVoucher> voucherByCode(String code) async {
    final normalized = code.replaceAll(RegExp(r'\s'), '').toUpperCase();
    final json = await _api.get(
      '/rewards/vouchers/by-code/${Uri.encodeComponent(normalized)}',
      fallback: 'No se pudo buscar el vale.',
    );
    return decodeResponse(() => AdminRewardVoucher.fromJson(json));
  }

  @override
  Future<AdminRewardVoucher> deliverVoucher(String id) async {
    final json = await _api.post(
      '/rewards/vouchers/${Uri.encodeComponent(id)}/deliver',
      null,
      fallback: 'No se pudo entregar el premio.',
    );
    return decodeResponse(() => AdminRewardVoucher.fromJson(json));
  }

  @override
  Future<AdminRewardVoucher> cancelVoucher(
    String id, {
    required String reason,
  }) async {
    final json = await _api.post(
      '/rewards/vouchers/${Uri.encodeComponent(id)}/cancel',
      {'reason': reason},
      fallback: 'No se pudo anular el vale.',
    );
    return decodeResponse(() => AdminRewardVoucher.fromJson(json));
  }
}
