/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_type_check

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'banners/banner_placement.dart' as _irrwx3hd;
import 'banners/store_banner.dart' as _irvbp6fj;
import 'categories/category.dart' as _iwxpkdmg;
import 'common/store_link_type.dart' as _ikgd1kpf;
import 'inventory/inventory_movement.dart' as _i976ojya;
import 'inventory/movement_type.dart' as _i0rwgybl;
import 'orders/delivery_fee_offer.dart' as _iay0gflk;
import 'orders/delivery_fee_status.dart' as _iu0x7zb0;
import 'orders/fulfillment_type.dart' as _iwaszz1h;
import 'orders/order.dart' as _ia2sbmwd;
import 'orders/order_item.dart' as _is46w9g4;
import 'orders/order_status.dart' as _ishke5og;
import 'products/product.dart' as _io8c7sps;
import 'promo_codes/order_promo_code_use.dart' as _ilzi4lsq;
import 'promo_codes/promo_code.dart' as _irp1jeb1;
import 'promo_codes/promo_code_allowed_email.dart' as _ibrrb5eh;
import 'promo_codes/promo_code_eligibility.dart' as _i7mkv7li;
import 'promo_codes/promo_code_redemption.dart' as _ij8s76rv;
import 'promotions/applied_promotion.dart' as _isxjjxbc;
import 'promotions/promotion.dart' as _i8z66r5b;
import 'promotions/promotion_audience.dart' as _ik9fivqg;
import 'promotions/promotion_recipient.dart' as _iyra33mk;
import 'promotions/promotion_type.dart' as _i09c7in8;
import 'rewards/reward_account.dart' as _i0uvk1zt;
import 'rewards/reward_entry_kind.dart' as _ismndb3h;
import 'rewards/reward_item.dart' as _ilm57orf;
import 'rewards/reward_item_type.dart' as _i1lay84n;
import 'rewards/reward_milestone.dart' as _ilbds6sy;
import 'rewards/reward_point_entry.dart' as _ifczaoe2;
import 'rewards/reward_rule.dart' as _ijkmh6cy;
import 'rewards/reward_rule_type.dart' as _in2lj77x;
import 'rewards/reward_settings.dart' as _ij2lfs45;
import 'rewards/reward_voucher.dart' as _iu41gdwp;
import 'rewards/reward_voucher_status.dart' as _ieopqphv;
import 'staff/audit_action.dart' as _i6v8ft9w;
import 'staff/audit_log.dart' as _ias3z63p;
import 'staff/permission.dart' as _iwx11llg;
import 'staff/role.dart' as _idva2d1t;
import 'staff/staff_member.dart' as _ihm1xmqc;
import 'store/store_settings.dart' as _ii46ae28;
import 'supplies/supply.dart' as _iae274dd;
import 'users/address_kind.dart' as _ic39mlk0;
import 'users/customer_address.dart' as _i0mol2w5;
import 'users/device_token.dart' as _ir35tcw0;
import 'users/user.dart' as _ih6cb19o;
import 'vip/vip_customer.dart' as _i4hmll1q;
export 'banners/banner_placement.dart';
export 'banners/store_banner.dart';
export 'categories/category.dart';
export 'common/store_link_type.dart';
export 'inventory/inventory_movement.dart';
export 'inventory/movement_type.dart';
export 'orders/delivery_fee_offer.dart';
export 'orders/delivery_fee_status.dart';
export 'orders/fulfillment_type.dart';
export 'orders/order.dart';
export 'orders/order_item.dart';
export 'orders/order_status.dart';
export 'products/product.dart';
export 'promo_codes/order_promo_code_use.dart';
export 'promo_codes/promo_code.dart';
export 'promo_codes/promo_code_allowed_email.dart';
export 'promo_codes/promo_code_eligibility.dart';
export 'promo_codes/promo_code_redemption.dart';
export 'promotions/applied_promotion.dart';
export 'promotions/promotion.dart';
export 'promotions/promotion_audience.dart';
export 'promotions/promotion_recipient.dart';
export 'promotions/promotion_type.dart';
export 'rewards/reward_account.dart';
export 'rewards/reward_entry_kind.dart';
export 'rewards/reward_item.dart';
export 'rewards/reward_item_type.dart';
export 'rewards/reward_milestone.dart';
export 'rewards/reward_point_entry.dart';
export 'rewards/reward_rule.dart';
export 'rewards/reward_rule_type.dart';
export 'rewards/reward_settings.dart';
export 'rewards/reward_voucher.dart';
export 'rewards/reward_voucher_status.dart';
export 'staff/audit_action.dart';
export 'staff/audit_log.dart';
export 'staff/permission.dart';
export 'staff/role.dart';
export 'staff/staff_member.dart';
export 'store/store_settings.dart';
export 'supplies/supply.dart';
export 'users/address_kind.dart';
export 'users/customer_address.dart';
export 'users/device_token.dart';
export 'users/user.dart';
export 'vip/vip_customer.dart';
export 'client.dart';

class Protocol extends _isc.SerializationManager {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._();

  static String? getClassNameFromObjectJson(dynamic data) {
    if (data is! Map) return null;
    final className = data['__className__'] as String?;
    return className;
  }

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;

    final dataClassName = getClassNameFromObjectJson(data);
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _isc.DeserializationClassNameNotFoundException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _irrwx3hd.BannerPlacement) {
      return _irrwx3hd.BannerPlacement.fromJson(data) as T;
    }
    if (t == _irvbp6fj.StoreBanner) {
      return _irvbp6fj.StoreBanner.fromJson(data) as T;
    }
    if (t == _iwxpkdmg.Category) {
      return _iwxpkdmg.Category.fromJson(data) as T;
    }
    if (t == _ikgd1kpf.StoreLinkType) {
      return _ikgd1kpf.StoreLinkType.fromJson(data) as T;
    }
    if (t == _i976ojya.InventoryMovement) {
      return _i976ojya.InventoryMovement.fromJson(data) as T;
    }
    if (t == _i0rwgybl.MovementType) {
      return _i0rwgybl.MovementType.fromJson(data) as T;
    }
    if (t == _iay0gflk.DeliveryFeeOffer) {
      return _iay0gflk.DeliveryFeeOffer.fromJson(data) as T;
    }
    if (t == _iu0x7zb0.DeliveryFeeStatus) {
      return _iu0x7zb0.DeliveryFeeStatus.fromJson(data) as T;
    }
    if (t == _iwaszz1h.FulfillmentType) {
      return _iwaszz1h.FulfillmentType.fromJson(data) as T;
    }
    if (t == _ia2sbmwd.Order) {
      return _ia2sbmwd.Order.fromJson(data) as T;
    }
    if (t == _is46w9g4.OrderItem) {
      return _is46w9g4.OrderItem.fromJson(data) as T;
    }
    if (t == _ishke5og.OrderStatus) {
      return _ishke5og.OrderStatus.fromJson(data) as T;
    }
    if (t == _io8c7sps.Product) {
      return _io8c7sps.Product.fromJson(data) as T;
    }
    if (t == _ilzi4lsq.OrderPromoCodeUse) {
      return _ilzi4lsq.OrderPromoCodeUse.fromJson(data) as T;
    }
    if (t == _irp1jeb1.PromoCode) {
      return _irp1jeb1.PromoCode.fromJson(data) as T;
    }
    if (t == _ibrrb5eh.PromoCodeAllowedEmail) {
      return _ibrrb5eh.PromoCodeAllowedEmail.fromJson(data) as T;
    }
    if (t == _i7mkv7li.PromoCodeEligibility) {
      return _i7mkv7li.PromoCodeEligibility.fromJson(data) as T;
    }
    if (t == _ij8s76rv.PromoCodeRedemption) {
      return _ij8s76rv.PromoCodeRedemption.fromJson(data) as T;
    }
    if (t == _isxjjxbc.AppliedPromotion) {
      return _isxjjxbc.AppliedPromotion.fromJson(data) as T;
    }
    if (t == _i8z66r5b.Promotion) {
      return _i8z66r5b.Promotion.fromJson(data) as T;
    }
    if (t == _ik9fivqg.PromotionAudience) {
      return _ik9fivqg.PromotionAudience.fromJson(data) as T;
    }
    if (t == _iyra33mk.PromotionRecipient) {
      return _iyra33mk.PromotionRecipient.fromJson(data) as T;
    }
    if (t == _i09c7in8.PromotionType) {
      return _i09c7in8.PromotionType.fromJson(data) as T;
    }
    if (t == _i0uvk1zt.RewardAccount) {
      return _i0uvk1zt.RewardAccount.fromJson(data) as T;
    }
    if (t == _ismndb3h.RewardEntryKind) {
      return _ismndb3h.RewardEntryKind.fromJson(data) as T;
    }
    if (t == _ilm57orf.RewardItem) {
      return _ilm57orf.RewardItem.fromJson(data) as T;
    }
    if (t == _i1lay84n.RewardItemType) {
      return _i1lay84n.RewardItemType.fromJson(data) as T;
    }
    if (t == _ilbds6sy.RewardMilestone) {
      return _ilbds6sy.RewardMilestone.fromJson(data) as T;
    }
    if (t == _ifczaoe2.RewardPointEntry) {
      return _ifczaoe2.RewardPointEntry.fromJson(data) as T;
    }
    if (t == _ijkmh6cy.RewardRule) {
      return _ijkmh6cy.RewardRule.fromJson(data) as T;
    }
    if (t == _in2lj77x.RewardRuleType) {
      return _in2lj77x.RewardRuleType.fromJson(data) as T;
    }
    if (t == _ij2lfs45.RewardSettings) {
      return _ij2lfs45.RewardSettings.fromJson(data) as T;
    }
    if (t == _iu41gdwp.RewardVoucher) {
      return _iu41gdwp.RewardVoucher.fromJson(data) as T;
    }
    if (t == _ieopqphv.RewardVoucherStatus) {
      return _ieopqphv.RewardVoucherStatus.fromJson(data) as T;
    }
    if (t == _i6v8ft9w.AuditAction) {
      return _i6v8ft9w.AuditAction.fromJson(data) as T;
    }
    if (t == _ias3z63p.AuditLog) {
      return _ias3z63p.AuditLog.fromJson(data) as T;
    }
    if (t == _iwx11llg.Permission) {
      return _iwx11llg.Permission.fromJson(data) as T;
    }
    if (t == _idva2d1t.Role) {
      return _idva2d1t.Role.fromJson(data) as T;
    }
    if (t == _ihm1xmqc.StaffMember) {
      return _ihm1xmqc.StaffMember.fromJson(data) as T;
    }
    if (t == _ii46ae28.StoreSettings) {
      return _ii46ae28.StoreSettings.fromJson(data) as T;
    }
    if (t == _iae274dd.Supply) {
      return _iae274dd.Supply.fromJson(data) as T;
    }
    if (t == _ic39mlk0.AddressKind) {
      return _ic39mlk0.AddressKind.fromJson(data) as T;
    }
    if (t == _i0mol2w5.CustomerAddress) {
      return _i0mol2w5.CustomerAddress.fromJson(data) as T;
    }
    if (t == _ir35tcw0.DeviceToken) {
      return _ir35tcw0.DeviceToken.fromJson(data) as T;
    }
    if (t == _ih6cb19o.User) {
      return _ih6cb19o.User.fromJson(data) as T;
    }
    if (t == _i4hmll1q.VipCustomer) {
      return _i4hmll1q.VipCustomer.fromJson(data) as T;
    }
    if (t == _isc.getType<_irrwx3hd.BannerPlacement?>()) {
      return (data != null ? _irrwx3hd.BannerPlacement.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_irvbp6fj.StoreBanner?>()) {
      return (data != null ? _irvbp6fj.StoreBanner.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iwxpkdmg.Category?>()) {
      return (data != null ? _iwxpkdmg.Category.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ikgd1kpf.StoreLinkType?>()) {
      return (data != null ? _ikgd1kpf.StoreLinkType.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i976ojya.InventoryMovement?>()) {
      return (data != null ? _i976ojya.InventoryMovement.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i0rwgybl.MovementType?>()) {
      return (data != null ? _i0rwgybl.MovementType.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iay0gflk.DeliveryFeeOffer?>()) {
      return (data != null ? _iay0gflk.DeliveryFeeOffer.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iu0x7zb0.DeliveryFeeStatus?>()) {
      return (data != null ? _iu0x7zb0.DeliveryFeeStatus.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iwaszz1h.FulfillmentType?>()) {
      return (data != null ? _iwaszz1h.FulfillmentType.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ia2sbmwd.Order?>()) {
      return (data != null ? _ia2sbmwd.Order.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_is46w9g4.OrderItem?>()) {
      return (data != null ? _is46w9g4.OrderItem.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ishke5og.OrderStatus?>()) {
      return (data != null ? _ishke5og.OrderStatus.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_io8c7sps.Product?>()) {
      return (data != null ? _io8c7sps.Product.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ilzi4lsq.OrderPromoCodeUse?>()) {
      return (data != null ? _ilzi4lsq.OrderPromoCodeUse.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_irp1jeb1.PromoCode?>()) {
      return (data != null ? _irp1jeb1.PromoCode.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ibrrb5eh.PromoCodeAllowedEmail?>()) {
      return (data != null
              ? _ibrrb5eh.PromoCodeAllowedEmail.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_i7mkv7li.PromoCodeEligibility?>()) {
      return (data != null
              ? _i7mkv7li.PromoCodeEligibility.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_ij8s76rv.PromoCodeRedemption?>()) {
      return (data != null
              ? _ij8s76rv.PromoCodeRedemption.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_isxjjxbc.AppliedPromotion?>()) {
      return (data != null ? _isxjjxbc.AppliedPromotion.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i8z66r5b.Promotion?>()) {
      return (data != null ? _i8z66r5b.Promotion.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ik9fivqg.PromotionAudience?>()) {
      return (data != null ? _ik9fivqg.PromotionAudience.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iyra33mk.PromotionRecipient?>()) {
      return (data != null ? _iyra33mk.PromotionRecipient.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i09c7in8.PromotionType?>()) {
      return (data != null ? _i09c7in8.PromotionType.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i0uvk1zt.RewardAccount?>()) {
      return (data != null ? _i0uvk1zt.RewardAccount.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ismndb3h.RewardEntryKind?>()) {
      return (data != null ? _ismndb3h.RewardEntryKind.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ilm57orf.RewardItem?>()) {
      return (data != null ? _ilm57orf.RewardItem.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i1lay84n.RewardItemType?>()) {
      return (data != null ? _i1lay84n.RewardItemType.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ilbds6sy.RewardMilestone?>()) {
      return (data != null ? _ilbds6sy.RewardMilestone.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ifczaoe2.RewardPointEntry?>()) {
      return (data != null ? _ifczaoe2.RewardPointEntry.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ijkmh6cy.RewardRule?>()) {
      return (data != null ? _ijkmh6cy.RewardRule.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_in2lj77x.RewardRuleType?>()) {
      return (data != null ? _in2lj77x.RewardRuleType.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ij2lfs45.RewardSettings?>()) {
      return (data != null ? _ij2lfs45.RewardSettings.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iu41gdwp.RewardVoucher?>()) {
      return (data != null ? _iu41gdwp.RewardVoucher.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ieopqphv.RewardVoucherStatus?>()) {
      return (data != null
              ? _ieopqphv.RewardVoucherStatus.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_i6v8ft9w.AuditAction?>()) {
      return (data != null ? _i6v8ft9w.AuditAction.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ias3z63p.AuditLog?>()) {
      return (data != null ? _ias3z63p.AuditLog.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iwx11llg.Permission?>()) {
      return (data != null ? _iwx11llg.Permission.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_idva2d1t.Role?>()) {
      return (data != null ? _idva2d1t.Role.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ihm1xmqc.StaffMember?>()) {
      return (data != null ? _ihm1xmqc.StaffMember.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ii46ae28.StoreSettings?>()) {
      return (data != null ? _ii46ae28.StoreSettings.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iae274dd.Supply?>()) {
      return (data != null ? _iae274dd.Supply.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ic39mlk0.AddressKind?>()) {
      return (data != null ? _ic39mlk0.AddressKind.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i0mol2w5.CustomerAddress?>()) {
      return (data != null ? _i0mol2w5.CustomerAddress.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ir35tcw0.DeviceToken?>()) {
      return (data != null ? _ir35tcw0.DeviceToken.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ih6cb19o.User?>()) {
      return (data != null ? _ih6cb19o.User.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i4hmll1q.VipCustomer?>()) {
      return (data != null ? _i4hmll1q.VipCustomer.fromJson(data) : null) as T;
    }
    if (t == List<_io8c7sps.Product>) {
      return (data as List)
              .map((e) => deserialize<_io8c7sps.Product>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_io8c7sps.Product>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_io8c7sps.Product>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_is46w9g4.OrderItem>) {
      return (data as List)
              .map((e) => deserialize<_is46w9g4.OrderItem>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_is46w9g4.OrderItem>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_is46w9g4.OrderItem>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_iay0gflk.DeliveryFeeOffer>) {
      return (data as List)
              .map((e) => deserialize<_iay0gflk.DeliveryFeeOffer>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_iay0gflk.DeliveryFeeOffer>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_iay0gflk.DeliveryFeeOffer>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_isxjjxbc.AppliedPromotion>) {
      return (data as List)
              .map((e) => deserialize<_isxjjxbc.AppliedPromotion>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_isxjjxbc.AppliedPromotion>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_isxjjxbc.AppliedPromotion>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_i976ojya.InventoryMovement>) {
      return (data as List)
              .map((e) => deserialize<_i976ojya.InventoryMovement>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_i976ojya.InventoryMovement>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_i976ojya.InventoryMovement>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_i8z66r5b.Promotion>) {
      return (data as List)
              .map((e) => deserialize<_i8z66r5b.Promotion>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_i8z66r5b.Promotion>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_i8z66r5b.Promotion>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_ibrrb5eh.PromoCodeAllowedEmail>) {
      return (data as List)
              .map((e) => deserialize<_ibrrb5eh.PromoCodeAllowedEmail>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_ibrrb5eh.PromoCodeAllowedEmail>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_ibrrb5eh.PromoCodeAllowedEmail>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_iyra33mk.PromotionRecipient>) {
      return (data as List)
              .map((e) => deserialize<_iyra33mk.PromotionRecipient>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_iyra33mk.PromotionRecipient>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_iyra33mk.PromotionRecipient>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_iwx11llg.Permission>) {
      return (data as List)
              .map((e) => deserialize<_iwx11llg.Permission>(e))
              .toList()
          as T;
    }
    if (t == List<_ihm1xmqc.StaffMember>) {
      return (data as List)
              .map((e) => deserialize<_ihm1xmqc.StaffMember>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_ihm1xmqc.StaffMember>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_ihm1xmqc.StaffMember>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_ia2sbmwd.Order>) {
      return (data as List).map((e) => deserialize<_ia2sbmwd.Order>(e)).toList()
          as T;
    }
    if (t == _isc.getType<List<_ia2sbmwd.Order>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_ia2sbmwd.Order>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_i4hmll1q.VipCustomer>) {
      return (data as List)
              .map((e) => deserialize<_i4hmll1q.VipCustomer>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_i4hmll1q.VipCustomer>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_i4hmll1q.VipCustomer>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_ir35tcw0.DeviceToken>) {
      return (data as List)
              .map((e) => deserialize<_ir35tcw0.DeviceToken>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_ir35tcw0.DeviceToken>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_ir35tcw0.DeviceToken>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_ias3z63p.AuditLog>) {
      return (data as List)
              .map((e) => deserialize<_ias3z63p.AuditLog>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_ias3z63p.AuditLog>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_ias3z63p.AuditLog>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_ii46ae28.StoreSettings>) {
      return (data as List)
              .map((e) => deserialize<_ii46ae28.StoreSettings>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_ii46ae28.StoreSettings>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_ii46ae28.StoreSettings>(e))
                    .toList()
              : null)
          as T;
    }
    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _irrwx3hd.BannerPlacement => 'BannerPlacement',
      _irvbp6fj.StoreBanner => 'StoreBanner',
      _iwxpkdmg.Category => 'Category',
      _ikgd1kpf.StoreLinkType => 'StoreLinkType',
      _i976ojya.InventoryMovement => 'InventoryMovement',
      _i0rwgybl.MovementType => 'MovementType',
      _iay0gflk.DeliveryFeeOffer => 'DeliveryFeeOffer',
      _iu0x7zb0.DeliveryFeeStatus => 'DeliveryFeeStatus',
      _iwaszz1h.FulfillmentType => 'FulfillmentType',
      _ia2sbmwd.Order => 'Order',
      _is46w9g4.OrderItem => 'OrderItem',
      _ishke5og.OrderStatus => 'OrderStatus',
      _io8c7sps.Product => 'Product',
      _ilzi4lsq.OrderPromoCodeUse => 'OrderPromoCodeUse',
      _irp1jeb1.PromoCode => 'PromoCode',
      _ibrrb5eh.PromoCodeAllowedEmail => 'PromoCodeAllowedEmail',
      _i7mkv7li.PromoCodeEligibility => 'PromoCodeEligibility',
      _ij8s76rv.PromoCodeRedemption => 'PromoCodeRedemption',
      _isxjjxbc.AppliedPromotion => 'AppliedPromotion',
      _i8z66r5b.Promotion => 'Promotion',
      _ik9fivqg.PromotionAudience => 'PromotionAudience',
      _iyra33mk.PromotionRecipient => 'PromotionRecipient',
      _i09c7in8.PromotionType => 'PromotionType',
      _i0uvk1zt.RewardAccount => 'RewardAccount',
      _ismndb3h.RewardEntryKind => 'RewardEntryKind',
      _ilm57orf.RewardItem => 'RewardItem',
      _i1lay84n.RewardItemType => 'RewardItemType',
      _ilbds6sy.RewardMilestone => 'RewardMilestone',
      _ifczaoe2.RewardPointEntry => 'RewardPointEntry',
      _ijkmh6cy.RewardRule => 'RewardRule',
      _in2lj77x.RewardRuleType => 'RewardRuleType',
      _ij2lfs45.RewardSettings => 'RewardSettings',
      _iu41gdwp.RewardVoucher => 'RewardVoucher',
      _ieopqphv.RewardVoucherStatus => 'RewardVoucherStatus',
      _i6v8ft9w.AuditAction => 'AuditAction',
      _ias3z63p.AuditLog => 'AuditLog',
      _iwx11llg.Permission => 'Permission',
      _idva2d1t.Role => 'Role',
      _ihm1xmqc.StaffMember => 'StaffMember',
      _ii46ae28.StoreSettings => 'StoreSettings',
      _iae274dd.Supply => 'Supply',
      _ic39mlk0.AddressKind => 'AddressKind',
      _i0mol2w5.CustomerAddress => 'CustomerAddress',
      _ir35tcw0.DeviceToken => 'DeviceToken',
      _ih6cb19o.User => 'User',
      _i4hmll1q.VipCustomer => 'VipCustomer',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst('abarrotes.', '');
    }

    switch (data) {
      case _irrwx3hd.BannerPlacement():
        return 'BannerPlacement';
      case _irvbp6fj.StoreBanner():
        return 'StoreBanner';
      case _iwxpkdmg.Category():
        return 'Category';
      case _ikgd1kpf.StoreLinkType():
        return 'StoreLinkType';
      case _i976ojya.InventoryMovement():
        return 'InventoryMovement';
      case _i0rwgybl.MovementType():
        return 'MovementType';
      case _iay0gflk.DeliveryFeeOffer():
        return 'DeliveryFeeOffer';
      case _iu0x7zb0.DeliveryFeeStatus():
        return 'DeliveryFeeStatus';
      case _iwaszz1h.FulfillmentType():
        return 'FulfillmentType';
      case _ia2sbmwd.Order():
        return 'Order';
      case _is46w9g4.OrderItem():
        return 'OrderItem';
      case _ishke5og.OrderStatus():
        return 'OrderStatus';
      case _io8c7sps.Product():
        return 'Product';
      case _ilzi4lsq.OrderPromoCodeUse():
        return 'OrderPromoCodeUse';
      case _irp1jeb1.PromoCode():
        return 'PromoCode';
      case _ibrrb5eh.PromoCodeAllowedEmail():
        return 'PromoCodeAllowedEmail';
      case _i7mkv7li.PromoCodeEligibility():
        return 'PromoCodeEligibility';
      case _ij8s76rv.PromoCodeRedemption():
        return 'PromoCodeRedemption';
      case _isxjjxbc.AppliedPromotion():
        return 'AppliedPromotion';
      case _i8z66r5b.Promotion():
        return 'Promotion';
      case _ik9fivqg.PromotionAudience():
        return 'PromotionAudience';
      case _iyra33mk.PromotionRecipient():
        return 'PromotionRecipient';
      case _i09c7in8.PromotionType():
        return 'PromotionType';
      case _i0uvk1zt.RewardAccount():
        return 'RewardAccount';
      case _ismndb3h.RewardEntryKind():
        return 'RewardEntryKind';
      case _ilm57orf.RewardItem():
        return 'RewardItem';
      case _i1lay84n.RewardItemType():
        return 'RewardItemType';
      case _ilbds6sy.RewardMilestone():
        return 'RewardMilestone';
      case _ifczaoe2.RewardPointEntry():
        return 'RewardPointEntry';
      case _ijkmh6cy.RewardRule():
        return 'RewardRule';
      case _in2lj77x.RewardRuleType():
        return 'RewardRuleType';
      case _ij2lfs45.RewardSettings():
        return 'RewardSettings';
      case _iu41gdwp.RewardVoucher():
        return 'RewardVoucher';
      case _ieopqphv.RewardVoucherStatus():
        return 'RewardVoucherStatus';
      case _i6v8ft9w.AuditAction():
        return 'AuditAction';
      case _ias3z63p.AuditLog():
        return 'AuditLog';
      case _iwx11llg.Permission():
        return 'Permission';
      case _idva2d1t.Role():
        return 'Role';
      case _ihm1xmqc.StaffMember():
        return 'StaffMember';
      case _ii46ae28.StoreSettings():
        return 'StoreSettings';
      case _iae274dd.Supply():
        return 'Supply';
      case _ic39mlk0.AddressKind():
        return 'AddressKind';
      case _i0mol2w5.CustomerAddress():
        return 'CustomerAddress';
      case _ir35tcw0.DeviceToken():
        return 'DeviceToken';
      case _ih6cb19o.User():
        return 'User';
      case _i4hmll1q.VipCustomer():
        return 'VipCustomer';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'BannerPlacement') {
      return deserialize<_irrwx3hd.BannerPlacement>(data['data']);
    }
    if (dataClassName == 'StoreBanner') {
      return deserialize<_irvbp6fj.StoreBanner>(data['data']);
    }
    if (dataClassName == 'Category') {
      return deserialize<_iwxpkdmg.Category>(data['data']);
    }
    if (dataClassName == 'StoreLinkType') {
      return deserialize<_ikgd1kpf.StoreLinkType>(data['data']);
    }
    if (dataClassName == 'InventoryMovement') {
      return deserialize<_i976ojya.InventoryMovement>(data['data']);
    }
    if (dataClassName == 'MovementType') {
      return deserialize<_i0rwgybl.MovementType>(data['data']);
    }
    if (dataClassName == 'DeliveryFeeOffer') {
      return deserialize<_iay0gflk.DeliveryFeeOffer>(data['data']);
    }
    if (dataClassName == 'DeliveryFeeStatus') {
      return deserialize<_iu0x7zb0.DeliveryFeeStatus>(data['data']);
    }
    if (dataClassName == 'FulfillmentType') {
      return deserialize<_iwaszz1h.FulfillmentType>(data['data']);
    }
    if (dataClassName == 'Order') {
      return deserialize<_ia2sbmwd.Order>(data['data']);
    }
    if (dataClassName == 'OrderItem') {
      return deserialize<_is46w9g4.OrderItem>(data['data']);
    }
    if (dataClassName == 'OrderStatus') {
      return deserialize<_ishke5og.OrderStatus>(data['data']);
    }
    if (dataClassName == 'Product') {
      return deserialize<_io8c7sps.Product>(data['data']);
    }
    if (dataClassName == 'OrderPromoCodeUse') {
      return deserialize<_ilzi4lsq.OrderPromoCodeUse>(data['data']);
    }
    if (dataClassName == 'PromoCode') {
      return deserialize<_irp1jeb1.PromoCode>(data['data']);
    }
    if (dataClassName == 'PromoCodeAllowedEmail') {
      return deserialize<_ibrrb5eh.PromoCodeAllowedEmail>(data['data']);
    }
    if (dataClassName == 'PromoCodeEligibility') {
      return deserialize<_i7mkv7li.PromoCodeEligibility>(data['data']);
    }
    if (dataClassName == 'PromoCodeRedemption') {
      return deserialize<_ij8s76rv.PromoCodeRedemption>(data['data']);
    }
    if (dataClassName == 'AppliedPromotion') {
      return deserialize<_isxjjxbc.AppliedPromotion>(data['data']);
    }
    if (dataClassName == 'Promotion') {
      return deserialize<_i8z66r5b.Promotion>(data['data']);
    }
    if (dataClassName == 'PromotionAudience') {
      return deserialize<_ik9fivqg.PromotionAudience>(data['data']);
    }
    if (dataClassName == 'PromotionRecipient') {
      return deserialize<_iyra33mk.PromotionRecipient>(data['data']);
    }
    if (dataClassName == 'PromotionType') {
      return deserialize<_i09c7in8.PromotionType>(data['data']);
    }
    if (dataClassName == 'RewardAccount') {
      return deserialize<_i0uvk1zt.RewardAccount>(data['data']);
    }
    if (dataClassName == 'RewardEntryKind') {
      return deserialize<_ismndb3h.RewardEntryKind>(data['data']);
    }
    if (dataClassName == 'RewardItem') {
      return deserialize<_ilm57orf.RewardItem>(data['data']);
    }
    if (dataClassName == 'RewardItemType') {
      return deserialize<_i1lay84n.RewardItemType>(data['data']);
    }
    if (dataClassName == 'RewardMilestone') {
      return deserialize<_ilbds6sy.RewardMilestone>(data['data']);
    }
    if (dataClassName == 'RewardPointEntry') {
      return deserialize<_ifczaoe2.RewardPointEntry>(data['data']);
    }
    if (dataClassName == 'RewardRule') {
      return deserialize<_ijkmh6cy.RewardRule>(data['data']);
    }
    if (dataClassName == 'RewardRuleType') {
      return deserialize<_in2lj77x.RewardRuleType>(data['data']);
    }
    if (dataClassName == 'RewardSettings') {
      return deserialize<_ij2lfs45.RewardSettings>(data['data']);
    }
    if (dataClassName == 'RewardVoucher') {
      return deserialize<_iu41gdwp.RewardVoucher>(data['data']);
    }
    if (dataClassName == 'RewardVoucherStatus') {
      return deserialize<_ieopqphv.RewardVoucherStatus>(data['data']);
    }
    if (dataClassName == 'AuditAction') {
      return deserialize<_i6v8ft9w.AuditAction>(data['data']);
    }
    if (dataClassName == 'AuditLog') {
      return deserialize<_ias3z63p.AuditLog>(data['data']);
    }
    if (dataClassName == 'Permission') {
      return deserialize<_iwx11llg.Permission>(data['data']);
    }
    if (dataClassName == 'Role') {
      return deserialize<_idva2d1t.Role>(data['data']);
    }
    if (dataClassName == 'StaffMember') {
      return deserialize<_ihm1xmqc.StaffMember>(data['data']);
    }
    if (dataClassName == 'StoreSettings') {
      return deserialize<_ii46ae28.StoreSettings>(data['data']);
    }
    if (dataClassName == 'Supply') {
      return deserialize<_iae274dd.Supply>(data['data']);
    }
    if (dataClassName == 'AddressKind') {
      return deserialize<_ic39mlk0.AddressKind>(data['data']);
    }
    if (dataClassName == 'CustomerAddress') {
      return deserialize<_i0mol2w5.CustomerAddress>(data['data']);
    }
    if (dataClassName == 'DeviceToken') {
      return deserialize<_ir35tcw0.DeviceToken>(data['data']);
    }
    if (dataClassName == 'User') {
      return deserialize<_ih6cb19o.User>(data['data']);
    }
    if (dataClassName == 'VipCustomer') {
      return deserialize<_i4hmll1q.VipCustomer>(data['data']);
    }
    return super.deserializeByClassName(data);
  }

  @override
  String getModuleName() => 'abarrotes';

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
