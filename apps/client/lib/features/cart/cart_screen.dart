import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../addresses/address_providers.dart';
import '../../cart/cart.dart';
import '../../cart/cart_address_provider.dart';
import '../../cart/cart_provider.dart';
import '../../cart/cart_quote_provider.dart';
import '../../cart/cart_voucher_provider.dart';
import '../../cart/checkout_provider.dart';
import '../../common/money.dart';
import '../../orders/fulfillment.dart';
import '../../orders/order.dart';
import '../../orders/quote.dart';
import '../../rewards/rewards_providers.dart';
import '../../router/routes.dart';
import '../../session/session.dart';
import '../../session/session_provider.dart';
import '../../store/store_providers.dart';
import '../../theme/motion.dart';
import '../catalog/line_total_pill.dart';
import '../catalog/promo_tag.dart';
import '../catalog/product_photo.dart';
import '../catalog/product_tile.dart';
import '../shared/brand.dart';
import '../shared/cart_bar.dart';
import '../shared/error_message.dart';
import '../shared/info_line.dart';
import '../shared/press_scale.dart';
import '../shared/quantity_stepper.dart';
import '../shared/store_details.dart';
import '../shared/verify_email_notice.dart';
import '../shared/vip_tag.dart';
import '../../theme/palette.dart';
import 'address_picker.dart';
import 'cart_ticket.dart';
import 'voucher_picker.dart';

/// El carrito: cambiar cantidades, quitar productos, ver el total y hacer el
/// pedido. El total sale de la cotización del servidor ([cartQuoteProvider],
/// con las promociones de la cuenta: cada línea con lo que ahorra, los
/// regalos y los descuentos); mientras llega, o si falla (con un aviso),
/// es la estimación con los precios del catálogo. El precio final lo pone
/// el servidor al hacer el pedido.
///
/// En un teléfono (menos de [checkoutBarBelow]), el total y "Confirmar
/// pedido" van en una barra fija abajo: no hace falta bajar hasta el final.
class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});

  /// Por debajo de este ancho, la barra fija.
  static const checkoutBarBelow = 720.0;

  /// Desde este ancho, las líneas a la izquierda y, al lado, la entrega, el
  /// ticket y "Confirmar pedido" (el mismo de Mis pedidos lado a lado).
  static const twoColumnsFrom = 1100.0;

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  final _addressField = GlobalKey();

  /// El nombre del vale elegido, de la última cotización que lo aplicó.
  String? _voucherName;

  @override
  void initState() {
    super.initState();
    ref.listenManual(
      cartQuoteProvider,
      (_, quoted) => _dropUnusableVoucher(quoted),
      fireImmediately: true,
    );
  }

  /// Si la cotización del carrito de ahora no pudo aplicar el vale elegido
  /// (p. ej. ya no llega a la compra mínima), lo quita, con un aviso: así no
  /// se vuelve a aplicar solo si el carrito cambia otra vez.
  void _dropUnusableVoucher(AsyncValue<Quote?> quoted) {
    if (quoted.isLoading || quoted.hasError) return;
    final chosen = ref.read(cartVoucherProvider);
    final quote = quoteFor(
      ref.read(cartProvider),
      quoted.value,
      owner: quoteOwner(ref.read(sessionProvider)),
    );
    if (chosen == null || quote == null) return;
    if (quote.voucher case final applied?) {
      // Para nombrarlo si después deja de servir (ya no viene en la lista).
      if (applied.id == chosen) _voucherName = applied.name;
      return;
    }
    final name = _voucherName;
    // Fuera del armado de la pantalla: cambiar el vale la vuelve a armar.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || ref.read(cartVoucherProvider) != chosen) return;
      ref.read(cartVoucherProvider.notifier).choose(null);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              name == null
                  ? 'Quitamos tu vale: ya no sirve para este carrito.'
                  : 'Quitamos el vale "$name": ya no sirve para este carrito.',
            ),
          ),
        );
    });
  }

  /// Hace el pedido; a domicilio, a la dirección que muestra el carrito. Sin
  /// ninguna guardada, no lo manda: dice que falta y lleva la pantalla
  /// hasta el formulario (desde la barra puede no estar a la vista). Si la
  /// lista no terminó de cargar, va la elegida con "Cambiar" o, sin ella, el
  /// servidor usa la principal.
  Future<void> _confirm() async {
    final checkout = ref.read(checkoutProvider);
    if (checkout.busy) return;
    final notifier = ref.read(checkoutProvider.notifier);
    String? addressId;
    if (checkout.fulfillmentType == FulfillmentType.delivery) {
      final addresses = ref.read(myAddressesProvider).value;
      if (addresses != null) {
        final address = cartAddressOf(addresses, ref.read(cartAddressProvider));
        if (address == null) {
          notifier.fail(missingDeliveryAddress);
          if (_addressField.currentContext case final field?) {
            await Scrollable.ensureVisible(
              field,
              alignment: 0.3,
              duration: NeilsMotion.reduced(context)
                  ? Duration.zero
                  : NeilsMotion.scrollTo,
            );
          }
          return;
        }
        addressId = address.id;
      } else {
        // La lista todavía carga (o no cargó): va la que eligió con
        // "Cambiar", si eligió una; si no, el servidor usa la principal.
        addressId = ref.read(cartAddressProvider);
      }
    }
    final order = await notifier.confirm(addressId: addressId);
    if (order != null && mounted) context.go(Routes.myOrdersWithNew(order.id));
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartProvider);
    final quoted = ref.watch(cartQuoteProvider);
    final quote = shownQuote(cart, quoted, ref.watch(sessionProvider));
    final quoteFailed = quoted.hasError && !quoted.isLoading;
    // A domicilio, el envío: el estimado se suma al total (fuera de la zona,
    // no: la tienda dirá si llega).
    final toDoor =
        ref.watch(checkoutProvider.select((c) => c.fulfillmentType)) ==
        FulfillmentType.delivery;
    // Si la cotización es de otra dirección (se acaba de cambiar), su
    // envío no es el de esta: "Calculando el envío…" hasta que llegue.
    final pending =
        quote != null &&
        quote.addressId != ref.watch(cartDeliveryAddressIdProvider);
    final shipping = pending ? null : quote?.delivery;
    final outsideZone = shipping?.outsideZone ?? false;
    final TicketDelivery? delivery = toDoor
        ? (
            estimateCents: outsideZone ? null : shipping?.estimateCents,
            outsideZone: outsideZone,
            pending: pending,
          )
        : null;
    final totalCents =
        (quote?.totalCents ?? cart.totalCents) + (delivery?.estimateCents ?? 0);
    final width = MediaQuery.sizeOf(context).width;
    final withBar = !cart.isEmpty && width < CartScreen.checkoutBarBelow;
    final twoColumns = width >= CartScreen.twoColumnsFrom;
    final lines = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProductRows(
          children: [
            for (final line in cart.lines)
              _CartLineTile(
                line,
                quoted: quote?.lineOf(line.product.id),
                key: ValueKey(line.product.id),
              ),
            for (final gift in quote?.gifts ?? const <OrderLine>[])
              _GiftLine(
                gift,
                voucherName: gift.fromReward ? quote?.voucher?.name : null,
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (quoteFailed)
          const _QuoteNotice(
            'No pudimos calcular las promociones. El total final se '
            'confirma al pedir.',
          )
        else
          for (final notice in quote?.notices ?? const <String>[])
            _QuoteNotice(notice),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed: () => context.go(Routes.myCodesFrom(Routes.cart)),
            icon: const Icon(Icons.confirmation_number_outlined),
            label: const Text('¿Tienes un código?'),
          ),
        ),
        // Los vales de recompensas que sirven para este carrito.
        VoucherButton(quote: quote),
      ],
    );
    final summary = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CartTicket(
          subtotalCents: quote?.subtotalCents ?? cart.totalCents,
          discountCents: quote?.promotionDiscountCents ?? 0,
          totalCents: totalCents,
          voucherName: quote?.voucher?.name,
          voucherDiscountCents: quote?.voucherDiscountCents ?? 0,
          delivery: delivery,
        ),
        if (quote?.pointsEstimate case final points? when points > 0)
          _PointsNote(points),
        const SizedBox(height: 24),
        _Checkout(
          addressField: _addressField,
          // Con la barra, el botón y el error van en ella.
          onConfirm: withBar ? null : _confirm,
        ),
      ],
    );
    return PublicScaffold(
      title: 'Carrito',
      maxWidth: twoColumns ? 1120 : 720,
      // El aviso del correo va en el checkout, donde hace falta.
      showVerifyEmail: false,
      showCartBar: false,
      bottomBar: withBar
          ? _CheckoutBar(totalCents: totalCents, onConfirm: _confirm)
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Carrito', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          if (cart.isEmpty)
            const _EmptyCart()
          else if (twoColumns)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 5, child: lines),
                const SizedBox(width: 28),
                Expanded(flex: 4, child: summary),
              ],
            )
          else ...[
            lines,
            const SizedBox(height: 16),
            summary,
          ],
        ],
      ),
    );
  }
}

/// Ingresar y volver al carrito.
void _signInForCart(BuildContext context) => context.go(
  Uri(path: Routes.login, queryParameters: {'from': Routes.cart}).toString(),
);

/// Una línea del carrito. Con [quoted] (la de la cotización), su precio, su
/// total y lo que ahorra cada promoción ("2x1 −S/ 24.90").
class _CartLineTile extends ConsumerWidget {
  const _CartLineTile(this.line, {this.quoted, super.key});

  final CartLine line;
  final OrderLine? quoted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final product = line.product;
    final cart = ref.read(cartProvider.notifier);
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox.square(
                  dimension: 72,
                  child: ProductPhoto(
                    product.imageUrl,
                    name: product.name,
                    colorKey: product.category?.id,
                    initialSize: 28,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      productTitle(product),
                      style: theme.textTheme.titleSmall,
                    ),
                    Wrap(
                      spacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          '${formatSoles(quoted?.unitPriceCents ?? product.finalPriceCents)} c/u',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        if (product.vipPrice && ref.watch(isVipProvider))
                          const VipTag(),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Quitar del carrito',
                icon: const Icon(Icons.delete_outline),
                onPressed: () => cart.remove(product.id),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              QuantityStepper(
                quantity: line.quantity,
                max: product.maxQuantity,
                dense: true,
                onChanged: (quantity) => cart.setQuantity(product.id, quantity),
              ),
              const Spacer(),
              LineTotalPill(quoted?.lineTotalCents ?? line.totalCents),
            ],
          ),
          for (final promotion in quoted?.promotions ?? const [])
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Text(
                '${promotion.label} −${formatSoles(promotion.savedCents)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: context.palette.positive,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Un regalo de la cotización: "1 × Sal 1 kg" y "Regalo". El de un vale
/// dice de cuál ([voucherName]).
class _GiftLine extends StatelessWidget {
  const _GiftLine(this.gift, {this.voucherName});

  final OrderLine gift;
  final String? voucherName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          SizedBox.square(
            dimension: 72,
            child: Icon(
              Icons.card_giftcard_outlined,
              size: 32,
              color: context.palette.brandText,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${gift.quantity} × ${gift.name}',
                  style: theme.textTheme.titleSmall,
                ),
                if (voucherName case final name?)
                  Text(
                    'De tu vale: $name',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: context.palette.inkMuted,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // La etiqueta de los regalos, como la de las promociones.
          const PromoTag.gift(),
          const SizedBox(width: 8),
          const LineTotalPill(0),
        ],
      ),
    );
  }
}

/// Un aviso de la cotización ("Solo quedaba 1 de Sal 1 kg para regalo") o
/// de que no se pudo cotizar.
class _QuoteNotice extends StatelessWidget {
  const _QuoteNotice(this.text);

  final String text;

  @override
  Widget build(BuildContext context) =>
      InfoLine(icon: Icons.info_outline, text: text);
}

/// Desde este ancho, las opciones de entrega llevan su ícono.
const _segmentIconsMinWidth = 440.0;

/// Cómo llega el pedido (a domicilio o para recoger en la tienda) y
/// "Confirmar pedido". A domicilio, la dirección guardada
/// ([CartAddressPicker]); con recojo, dónde y cuándo recogerlo. Sin cuenta,
/// lleva a ingresar y vuelve aquí.
///
/// Sin [onConfirm] (en el teléfono), sin el botón ni el error: van en la
/// barra fija ([_CheckoutBar]).
class _Checkout extends ConsumerWidget {
  const _Checkout({required this.addressField, required this.onConfirm});

  /// La dirección de entrega, para llevar la pantalla hasta ella.
  final GlobalKey addressField;

  final VoidCallback? onConfirm;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final checkout = ref.watch(checkoutProvider);
    final notifier = ref.read(checkoutProvider.notifier);
    final onConfirm = this.onConfirm;
    return switch (ref.watch(sessionProvider)) {
      SessionLoading() => const SizedBox.shrink(),
      SignedOut() when onConfirm == null => const SizedBox.shrink(),
      SignedOut() => FilledButton(
        onPressed: () => _signInForCart(context),
        child: const Text('Ingresar para confirmar'),
      ),
      SignedIn(:final user) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_missingToOrder(user) case final missing?) ...[
            _MissingToOrder(user, missing),
            const SizedBox(height: 16),
          ],
          Semantics(
            header: true,
            child: Text(
              '¿Cómo quieres recibirlo?',
              style: theme.textTheme.titleMedium,
            ),
          ),
          const SizedBox(height: 8),
          // En un teléfono, sin íconos: así cada opción entra en una línea.
          LayoutBuilder(
            builder: (context, constraints) {
              final icons = constraints.maxWidth >= _segmentIconsMinWidth;
              return SegmentedButton<FulfillmentType>(
                segments: [
                  ButtonSegment(
                    value: FulfillmentType.delivery,
                    label: const Text('Entrega a domicilio'),
                    icon: icons
                        ? const Icon(Icons.local_shipping_outlined)
                        : null,
                  ),
                  ButtonSegment(
                    value: FulfillmentType.pickup,
                    label: const Text('Recoger en tienda'),
                    icon: icons ? const Icon(Icons.storefront_outlined) : null,
                  ),
                ],
                selected: {checkout.fulfillmentType},
                showSelectedIcon: false,
                onSelectionChanged: checkout.busy
                    ? null
                    : (selected) => notifier.choose(selected.single),
              );
            },
          ),
          const SizedBox(height: 16),
          if (checkout.fulfillmentType == FulfillmentType.delivery)
            CartAddressPicker(key: addressField, enabled: !checkout.busy)
          else
            const _PickupSummary(),
          if (onConfirm != null) ...[
            if (checkout.error case final error?) ...[
              const SizedBox(height: 16),
              _CheckoutError(error),
            ],
            const SizedBox(height: 16),
            _ConfirmButton(
              busy: checkout.busy,
              onPressed: _missingToOrder(user) == null ? onConfirm : null,
            ),
          ],
        ],
      ),
    };
  }
}

/// En el teléfono: el total y "Confirmar pedido" (o "Ingresar para
/// confirmar"), fijos abajo de la pantalla. Arriba, el error del último
/// intento.
class _CheckoutBar extends ConsumerWidget {
  const _CheckoutBar({required this.totalCents, required this.onConfirm});

  final int totalCents;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final checkout = ref.watch(checkoutProvider);
    final session = ref.watch(sessionProvider);
    final count = ref.watch(cartProvider.select((cart) => cart.count));
    return Material(
      color: theme.colorScheme.surfaceContainerLowest,
      shape: Border(top: BorderSide(color: theme.colorScheme.outlineVariant)),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (session case SignedIn(:final user)
                  when _missingToOrder(user) != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    _missingToOrder(user)!.short,
                    style: theme.textTheme.bodyMedium,
                  ),
                )
              else if (checkout.error case final error?
                  when session is SignedIn)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _CheckoutError(error),
                ),
              // Toda la barra es el botón, con el total y la cantidad.
              switch (session) {
                SessionLoading() => CartBar(
                  label: 'Confirmar pedido',
                  count: count,
                  totalCents: totalCents,
                  totalLabel: 'Total estimado',
                  onPressed: null,
                ),
                SignedOut() => CartBar(
                  label: 'Ingresar para confirmar',
                  count: count,
                  totalCents: totalCents,
                  totalLabel: 'Total estimado',
                  onPressed: () => _signInForCart(context),
                ),
                SignedIn(:final user) => CartBar(
                  label: 'Confirmar pedido',
                  count: count,
                  totalCents: totalCents,
                  totalLabel: 'Total estimado',
                  busy: checkout.busy,
                  onPressed: _missingToOrder(user) == null ? onConfirm : null,
                ),
              },
            ],
          ),
        ),
      ),
    );
  }
}

class _ConfirmButton extends StatelessWidget {
  const _ConfirmButton({required this.busy, required this.onPressed});

  final bool busy;

  /// Null: desactivado (p. ej. falta confirmar el correo).
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      enabled: !busy,
      child: FilledButton(
        onPressed: busy ? null : onPressed,
        child: busy
            ? const SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Text('Confirmar pedido'),
      ),
    );
  }
}

/// Lo que le falta a una cuenta para pedir: lo mismo que revisa el servidor
/// (`POST /orders` responde 403 sin esto).
enum _Missing {
  email('Para pedir, confirma tu correo.'),
  profile('Para pedir, completa tu cuenta.');

  const _Missing(this.short);

  /// Para la barra del teléfono, al lado del botón desactivado.
  final String short;
}

_Missing? _missingToOrder(SessionUser user) => !user.emailVerified
    ? _Missing.email
    : !user.profileComplete
    ? _Missing.profile
    : null;

/// Antes del formulario, qué falta para pedir: el aviso para confirmar el
/// correo (reenviarlo y "Ya lo verifiqué"), o completar la cuenta en "Mi
/// cuenta", que vuelve al carrito.
class _MissingToOrder extends StatelessWidget {
  const _MissingToOrder(this.user, this.missing);

  final SessionUser user;
  final _Missing missing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return switch (missing) {
      _Missing.email => VerifyEmailNotice(
        user,
        key: ValueKey(user.id),
        title: 'Para hacer pedidos, confirma tu correo.',
      ),
      _Missing.profile => DecoratedBox(
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerLowest,
          border: Border.all(color: theme.colorScheme.outlineVariant),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const InfoLine(
                icon: Icons.person_outline,
                text:
                    'Para hacer pedidos, completa tu cuenta: tu celular y '
                    'aceptar los términos.',
              ),
              const SizedBox(height: 8),
              FilledButton.tonal(
                onPressed: () => context.go(Routes.myAccountFrom(Routes.cart)),
                child: const Text('Completar mi cuenta'),
              ),
            ],
          ),
        ),
      ),
    };
  }
}

/// Por qué no salió el pedido, con el mensaje del servidor si lo hay.
class _CheckoutError extends StatelessWidget {
  const _CheckoutError(this.error);

  final Object error;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      liveRegion: true,
      child: Text(
        errorMessage(error, 'No se pudo hacer el pedido.'),
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.error,
        ),
      ),
    );
  }
}

/// Con recojo: el pedido se recoge en la tienda, dónde y cuándo, y cómo
/// (el código que se da al confirmar).
class _PickupSummary extends ConsumerWidget {
  const _PickupSummary();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final store = ref.watch(storeSettingsProvider);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLowest,
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Recoges tu pedido en ${storeNameOf(store)}',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            const StoreDetails(),
            const SizedBox(height: 4),
            Text(
              'No hay costo de envío. Te avisamos cuando esté listo y, al '
              'confirmarlo, te damos un código para mostrar en caja.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyCart extends StatelessWidget {
  const _EmptyCart();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          Icon(
            Icons.shopping_cart_outlined,
            size: 48,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 12),
          Text(
            'Tu carrito está vacío.',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => context.go(Routes.catalog),
            child: const Text('Ver el catálogo'),
          ),
        ],
      ),
    );
  }
}

/// Debajo del ticket: cuántos puntos daría el pedido al recibirlo (lo
/// estima el servidor en la cotización).
class _PointsNote extends ConsumerWidget {
  const _PointsNote(this.points);

  final int points;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = ref.watch(rewardsMeProvider).value?.pointsName ?? 'puntos';
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: InfoLine(
        icon: Icons.redeem_outlined,
        text: 'Con este pedido ganas unos $points $name al recibirlo.',
      ),
    );
  }
}
