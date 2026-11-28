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
import 'package:serverpod/protocol.dart' as _isp;
import 'package:serverpod/serverpod.dart' as _is;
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

class Protocol extends _is.DatabaseSerializationManager {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._();

  static List<_isp.TableDefinition> get targetTableDefinitions => [
    _isp.TableDefinition(
      name: 'audit_logs',
      dartName: 'AuditLog',
      schema: 'public',
      module: 'abarrotes',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(
          name: 'actorUserId',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isp.ColumnDefinition(
          name: 'action',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:AuditAction',
        ),
        _isp.ColumnDefinition(
          name: 'targetEmail',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'details',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'audit_logs_fk_0',
          columns: ['actorUserId'],
          referenceTable: 'users',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.cascade,
          onDelete: _isp.ForeignKeyAction.setNull,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'audit_logs_created_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'createdAt',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'banners',
      dartName: 'StoreBanner',
      schema: 'public',
      module: 'abarrotes',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(
          name: 'name',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'placement',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:BannerPlacement',
        ),
        _isp.ColumnDefinition(
          name: 'desktopImageUrl',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'phoneImageUrl',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'targetType',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:StoreLinkType',
        ),
        _isp.ColumnDefinition(
          name: 'targetId',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isp.ColumnDefinition(
          name: 'targetSearch',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'startDate',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'endDate',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'active',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _isp.ColumnDefinition(
          name: 'position',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
        _isp.ColumnDefinition(
          name: 'updatedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
        _isp.ColumnDefinition(
          name: 'updatedByUserId',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'banners_placement_position_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'placement',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'position',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'categories',
      dartName: 'Category',
      schema: 'public',
      module: 'abarrotes',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(
          name: 'name',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'description',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'imageUrl',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'categories_name_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'name',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'customer_addresses',
      dartName: 'CustomerAddress',
      schema: 'public',
      module: 'abarrotes',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(
          name: 'userId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'kind',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:AddressKind',
        ),
        _isp.ColumnDefinition(
          name: 'name',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'line',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'details',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'reference',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'latitude',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: true,
          dartType: 'double?',
        ),
        _isp.ColumnDefinition(
          name: 'longitude',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: true,
          dartType: 'double?',
        ),
        _isp.ColumnDefinition(
          name: 'isDefault',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
        _isp.ColumnDefinition(
          name: 'updatedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'customer_addresses_fk_0',
          columns: ['userId'],
          referenceTable: 'users',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.cascade,
          onDelete: _isp.ForeignKeyAction.restrict,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'customer_addresses_user_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'userId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'delivery_fee_offers',
      dartName: 'DeliveryFeeOffer',
      schema: 'public',
      module: 'abarrotes',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(
          name: 'orderId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'fromCustomer',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
        ),
        _isp.ColumnDefinition(
          name: 'amountCents',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'comment',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'staffUserId',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'delivery_fee_offers_fk_0',
          columns: ['orderId'],
          referenceTable: 'orders',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.cascade,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'delivery_fee_offers_order_created_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'orderId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'createdAt',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'device_tokens',
      dartName: 'DeviceToken',
      schema: 'public',
      module: 'abarrotes',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(
          name: 'token',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'platform',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
        _isp.ColumnDefinition(
          name: 'updatedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
        _isp.ColumnDefinition(
          name: 'userId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'device_tokens_fk_0',
          columns: ['userId'],
          referenceTable: 'users',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.cascade,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'device_tokens_token_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'token',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'device_tokens_user_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'userId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'inventory_movements',
      dartName: 'InventoryMovement',
      schema: 'public',
      module: 'abarrotes',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(
          name: 'type',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:MovementType',
        ),
        _isp.ColumnDefinition(
          name: 'quantity',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'reason',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
        _isp.ColumnDefinition(
          name: 'productId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'userId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'orderId',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'inventory_movements_fk_0',
          columns: ['productId'],
          referenceTable: 'products',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.cascade,
          onDelete: _isp.ForeignKeyAction.restrict,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'inventory_movements_fk_1',
          columns: ['userId'],
          referenceTable: 'users',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.cascade,
          onDelete: _isp.ForeignKeyAction.restrict,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'inventory_movements_fk_2',
          columns: ['orderId'],
          referenceTable: 'orders',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.cascade,
          onDelete: _isp.ForeignKeyAction.restrict,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'inventory_movements_order_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'orderId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'order_items',
      dartName: 'OrderItem',
      schema: 'public',
      module: 'abarrotes',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(
          name: 'quantity',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'unitPriceCents',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'listUnitPriceCents',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'lineTotalCents',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'isGift',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _isp.ColumnDefinition(
          name: 'fromReward',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _isp.ColumnDefinition(
          name: 'promotions',
          columnType: _isp.ColumnType.json,
          isNullable: true,
          dartType: 'List<protocol:AppliedPromotion>?',
        ),
        _isp.ColumnDefinition(
          name: 'orderId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'productId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'order_items_fk_0',
          columns: ['orderId'],
          referenceTable: 'orders',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.cascade,
          onDelete: _isp.ForeignKeyAction.restrict,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'order_items_fk_1',
          columns: ['productId'],
          referenceTable: 'products',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.cascade,
          onDelete: _isp.ForeignKeyAction.restrict,
          matchType: null,
        ),
      ],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'order_promo_code_uses',
      dartName: 'OrderPromoCodeUse',
      schema: 'public',
      module: 'abarrotes',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(
          name: 'orderId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'redemptionId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'order_promo_code_uses_fk_0',
          columns: ['orderId'],
          referenceTable: 'orders',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.cascade,
          onDelete: _isp.ForeignKeyAction.restrict,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'order_promo_code_uses_fk_1',
          columns: ['redemptionId'],
          referenceTable: 'promo_code_redemptions',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.cascade,
          onDelete: _isp.ForeignKeyAction.restrict,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'order_promo_code_uses_pair_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'orderId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'redemptionId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'order_promo_code_uses_redemption_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'redemptionId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'orders',
      dartName: 'Order',
      schema: 'public',
      module: 'abarrotes',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(
          name: 'number',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'status',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:OrderStatus',
          columnDefault: '\'pendingConfirmation\'',
        ),
        _isp.ColumnDefinition(
          name: 'fulfillmentType',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:FulfillmentType',
          columnDefault: '\'delivery\'',
        ),
        _isp.ColumnDefinition(
          name: 'totalCents',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'subtotalCents',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'discountCents',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'deliveryAddress',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'deliveryAddressLabel',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'deliveryDetails',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'deliveryReference',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'deliveryLatitude',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: true,
          dartType: 'double?',
        ),
        _isp.ColumnDefinition(
          name: 'deliveryLongitude',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: true,
          dartType: 'double?',
        ),
        _isp.ColumnDefinition(
          name: 'deliveryFeeStatus',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:DeliveryFeeStatus',
          columnDefault: '\'notNeeded\'',
        ),
        _isp.ColumnDefinition(
          name: 'deliveryFeeCents',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'deliveryFeeEstimateCents',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'deliveryDistanceMeters',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'cancelReason',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'pickupCode',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'readyForPickupAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'deliveryCode',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'deliveredWithoutCodeReason',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'pointsEarned',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'rewardDiscountCents',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'rewardVoucherName',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
        _isp.ColumnDefinition(
          name: 'updatedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
        _isp.ColumnDefinition(
          name: 'customerId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'orders_fk_0',
          columns: ['customerId'],
          referenceTable: 'users',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.cascade,
          onDelete: _isp.ForeignKeyAction.restrict,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'orders_pickup_code_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'pickupCode',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'orders_delivery_code_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'deliveryCode',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'orders_number_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'number',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'products',
      dartName: 'Product',
      schema: 'public',
      module: 'abarrotes',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(
          name: 'name',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'description',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'sku',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'priceCents',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'imageUrl',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'active',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'true',
        ),
        _isp.ColumnDefinition(
          name: 'currentStock',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'minStock',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'expirationDate',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
        _isp.ColumnDefinition(
          name: 'categoryId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'products_fk_0',
          columns: ['categoryId'],
          referenceTable: 'categories',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.cascade,
          onDelete: _isp.ForeignKeyAction.restrict,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'products_sku_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'sku',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'promo_code_allowed_emails',
      dartName: 'PromoCodeAllowedEmail',
      schema: 'public',
      module: 'abarrotes',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(
          name: 'promoCodeId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'email',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'promo_code_allowed_emails_fk_0',
          columns: ['promoCodeId'],
          referenceTable: 'promo_codes',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.cascade,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'promo_code_allowed_emails_pair_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'promoCodeId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'email',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'promo_code_redemptions',
      dartName: 'PromoCodeRedemption',
      schema: 'public',
      module: 'abarrotes',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(
          name: 'promoCodeId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'userId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'activatedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'expiresAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'promo_code_redemptions_fk_0',
          columns: ['promoCodeId'],
          referenceTable: 'promo_codes',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.cascade,
          onDelete: _isp.ForeignKeyAction.restrict,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'promo_code_redemptions_fk_1',
          columns: ['userId'],
          referenceTable: 'users',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.cascade,
          onDelete: _isp.ForeignKeyAction.restrict,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'promo_code_redemptions_pair_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'promoCodeId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'userId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'promo_code_redemptions_user_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'userId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'promo_codes',
      dartName: 'PromoCode',
      schema: 'public',
      module: 'abarrotes',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(
          name: 'code',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'active',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'true',
        ),
        _isp.ColumnDefinition(
          name: 'startDate',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'endDate',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'benefitDays',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'maxRedemptions',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'usesPerCustomer',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'minPurchaseCents',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'newCustomersOnly',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _isp.ColumnDefinition(
          name: 'eligibility',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:PromoCodeEligibility',
          columnDefault: '\'everyone\'',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'promo_codes_code_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'code',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'promotion_recipients',
      dartName: 'PromotionRecipient',
      schema: 'public',
      module: 'abarrotes',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(
          name: 'promotionId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'vipCustomerId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'promotion_recipients_fk_0',
          columns: ['promotionId'],
          referenceTable: 'promotions',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.cascade,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'promotion_recipients_fk_1',
          columns: ['vipCustomerId'],
          referenceTable: 'vip_customers',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.cascade,
          onDelete: _isp.ForeignKeyAction.restrict,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'promotion_recipients_pair_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'promotionId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'vipCustomerId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'promotions',
      dartName: 'Promotion',
      schema: 'public',
      module: 'abarrotes',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(
          name: 'type',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:PromotionType',
          columnDefault: '\'specialPrice\'',
        ),
        _isp.ColumnDefinition(
          name: 'promoPriceCents',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'percent',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'buyQuantity',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'payQuantity',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'giftProductId',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isp.ColumnDefinition(
          name: 'giftQuantity',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'startDate',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'endDate',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'active',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'true',
        ),
        _isp.ColumnDefinition(
          name: 'productId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'audience',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:PromotionAudience',
          columnDefault: '\'everyone\'',
        ),
        _isp.ColumnDefinition(
          name: 'promoCodeId',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isp.ColumnDefinition(
          name: 'title',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'promotions_fk_0',
          columns: ['giftProductId'],
          referenceTable: 'products',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.cascade,
          onDelete: _isp.ForeignKeyAction.restrict,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'promotions_fk_1',
          columns: ['productId'],
          referenceTable: 'products',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.cascade,
          onDelete: _isp.ForeignKeyAction.restrict,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'promotions_fk_2',
          columns: ['promoCodeId'],
          referenceTable: 'promo_codes',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.cascade,
          onDelete: _isp.ForeignKeyAction.restrict,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'promotions_promo_code_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'promoCodeId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'reward_accounts',
      dartName: 'RewardAccount',
      schema: 'public',
      module: 'abarrotes',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(
          name: 'userId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'balance',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'lastActivityAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'referralCode',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'referredByUserId',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'reward_accounts_fk_0',
          columns: ['userId'],
          referenceTable: 'users',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.cascade,
          onDelete: _isp.ForeignKeyAction.restrict,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'reward_accounts_fk_1',
          columns: ['referredByUserId'],
          referenceTable: 'users',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.cascade,
          onDelete: _isp.ForeignKeyAction.restrict,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'reward_accounts_user_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'userId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'reward_accounts_referral_code_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'referralCode',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'reward_items',
      dartName: 'RewardItem',
      schema: 'public',
      module: 'abarrotes',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(
          name: 'name',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'description',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'imageUrl',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'type',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:RewardItemType',
        ),
        _isp.ColumnDefinition(
          name: 'pointsCost',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'active',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'true',
        ),
        _isp.ColumnDefinition(
          name: 'startDate',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'endDate',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'amountCents',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'percent',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'maxDiscountCents',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'minPurchaseCents',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'productId',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isp.ColumnDefinition(
          name: 'quantity',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'stock',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'perCustomerLimit',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'vipOnly',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _isp.ColumnDefinition(
          name: 'voucherValidityDays',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'reward_items_fk_0',
          columns: ['productId'],
          referenceTable: 'products',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.cascade,
          onDelete: _isp.ForeignKeyAction.restrict,
          matchType: null,
        ),
      ],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'reward_point_entries',
      dartName: 'RewardPointEntry',
      schema: 'public',
      module: 'abarrotes',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(
          name: 'userId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'points',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'kind',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:RewardEntryKind',
        ),
        _isp.ColumnDefinition(
          name: 'ruleId',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isp.ColumnDefinition(
          name: 'orderId',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isp.ColumnDefinition(
          name: 'voucherId',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isp.ColumnDefinition(
          name: 'staffEmail',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'reason',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'idempotencyKey',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'reward_point_entries_fk_0',
          columns: ['userId'],
          referenceTable: 'users',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.cascade,
          onDelete: _isp.ForeignKeyAction.restrict,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'reward_point_entries_fk_1',
          columns: ['ruleId'],
          referenceTable: 'reward_rules',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.cascade,
          onDelete: _isp.ForeignKeyAction.restrict,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'reward_point_entries_fk_2',
          columns: ['voucherId'],
          referenceTable: 'reward_vouchers',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.cascade,
          onDelete: _isp.ForeignKeyAction.restrict,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'reward_point_entries_key_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'idempotencyKey',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'reward_point_entries_user_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'userId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'createdAt',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'reward_rules',
      dartName: 'RewardRule',
      schema: 'public',
      module: 'abarrotes',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(
          name: 'name',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'type',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:RewardRuleType',
        ),
        _isp.ColumnDefinition(
          name: 'active',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'true',
        ),
        _isp.ColumnDefinition(
          name: 'startDate',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'endDate',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'pointsPerStep',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'stepCents',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'minPurchaseCents',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'productId',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isp.ColumnDefinition(
          name: 'categoryId',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isp.ColumnDefinition(
          name: 'pointsPerUnit',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'multiplierPercent',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'milestone',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'protocol:RewardMilestone?',
        ),
        _isp.ColumnDefinition(
          name: 'points',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'inviterPoints',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'inviteePoints',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'reward_rules_fk_0',
          columns: ['productId'],
          referenceTable: 'products',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.cascade,
          onDelete: _isp.ForeignKeyAction.restrict,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'reward_rules_fk_1',
          columns: ['categoryId'],
          referenceTable: 'categories',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.cascade,
          onDelete: _isp.ForeignKeyAction.restrict,
          matchType: null,
        ),
      ],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'reward_settings',
      dartName: 'RewardSettings',
      schema: 'public',
      module: 'abarrotes',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(
          name: 'singleton',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'true',
        ),
        _isp.ColumnDefinition(
          name: 'enabled',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _isp.ColumnDefinition(
          name: 'inactivityMonths',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'vipMultiplierPercent',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '100',
        ),
        _isp.ColumnDefinition(
          name: 'pointsName',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
          columnDefault: '\'puntos\'',
        ),
        _isp.ColumnDefinition(
          name: 'updatedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
        _isp.ColumnDefinition(
          name: 'updatedByUserId',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'reward_settings_fk_0',
          columns: ['updatedByUserId'],
          referenceTable: 'users',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.cascade,
          onDelete: _isp.ForeignKeyAction.setNull,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'reward_settings_singleton_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'singleton',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'reward_vouchers',
      dartName: 'RewardVoucher',
      schema: 'public',
      module: 'abarrotes',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(
          name: 'code',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'userId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'itemId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'name',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'type',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:RewardItemType',
        ),
        _isp.ColumnDefinition(
          name: 'amountCents',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'percent',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'maxDiscountCents',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'minPurchaseCents',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'productId',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isp.ColumnDefinition(
          name: 'quantity',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'pointsSpent',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'status',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:RewardVoucherStatus',
          columnDefault: '\'available\'',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
        _isp.ColumnDefinition(
          name: 'expiresAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'orderId',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isp.ColumnDefinition(
          name: 'usedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'deliveredByEmail',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'cancelReason',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'reward_vouchers_fk_0',
          columns: ['userId'],
          referenceTable: 'users',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.cascade,
          onDelete: _isp.ForeignKeyAction.restrict,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'reward_vouchers_fk_1',
          columns: ['itemId'],
          referenceTable: 'reward_items',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.cascade,
          onDelete: _isp.ForeignKeyAction.restrict,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'reward_vouchers_code_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'code',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'reward_vouchers_user_status_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'userId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'status',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'reward_vouchers_order_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'orderId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'staff_members',
      dartName: 'StaffMember',
      schema: 'public',
      module: 'abarrotes',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(
          name: 'email',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'roleId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'addedByUserId',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
        _isp.ColumnDefinition(
          name: 'active',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'true',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'staff_members_fk_0',
          columns: ['roleId'],
          referenceTable: 'staff_roles',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.cascade,
          onDelete: _isp.ForeignKeyAction.restrict,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'staff_members_fk_1',
          columns: ['addedByUserId'],
          referenceTable: 'users',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.cascade,
          onDelete: _isp.ForeignKeyAction.setNull,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'staff_members_email_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'email',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'staff_members_role_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'roleId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'staff_roles',
      dartName: 'Role',
      schema: 'public',
      module: 'abarrotes',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(
          name: 'name',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'permissions',
          columnType: _isp.ColumnType.json,
          isNullable: false,
          dartType: 'List<protocol:Permission>',
        ),
        _isp.ColumnDefinition(
          name: 'isSystem',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _isp.ColumnDefinition(
          name: 'active',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'true',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'staff_roles_name_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'name',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'store_settings',
      dartName: 'StoreSettings',
      schema: 'public',
      module: 'abarrotes',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(
          name: 'singleton',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'true',
        ),
        _isp.ColumnDefinition(
          name: 'name',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'address',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'reference',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'phone',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'openingHours',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'pickupInstructions',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'latitude',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: true,
          dartType: 'double?',
        ),
        _isp.ColumnDefinition(
          name: 'longitude',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: true,
          dartType: 'double?',
        ),
        _isp.ColumnDefinition(
          name: 'deliveryBaseCents',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'deliveryPerKmCents',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'deliveryRoadFactorPercent',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '130',
        ),
        _isp.ColumnDefinition(
          name: 'deliveryZoneMeters',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'freeDeliveryFromCents',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'noticeText',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'noticeTargetType',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'protocol:StoreLinkType?',
        ),
        _isp.ColumnDefinition(
          name: 'noticeTargetId',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isp.ColumnDefinition(
          name: 'noticeTargetSearch',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'updatedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
        _isp.ColumnDefinition(
          name: 'updatedByUserId',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'store_settings_fk_0',
          columns: ['updatedByUserId'],
          referenceTable: 'users',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.cascade,
          onDelete: _isp.ForeignKeyAction.setNull,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'store_settings_singleton_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'singleton',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'supplies',
      dartName: 'Supply',
      schema: 'public',
      module: 'abarrotes',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(
          name: 'name',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'unit',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'quantity',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'minQuantity',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'users',
      dartName: 'User',
      schema: 'public',
      module: 'abarrotes',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(
          name: 'firebaseUid',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'email',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'emailVerified',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _isp.ColumnDefinition(
          name: 'name',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'phone',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'address',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'dni',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'termsVersion',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'termsAcceptedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'users_firebase_uid_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'firebaseUid',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'users_email_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'email',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'users_dni_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'dni',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'vip_customers',
      dartName: 'VipCustomer',
      schema: 'public',
      module: 'abarrotes',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(
          name: 'email',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'active',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'true',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
        _isp.ColumnDefinition(
          name: 'addedByUserId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'vip_customers_fk_0',
          columns: ['addedByUserId'],
          referenceTable: 'users',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.cascade,
          onDelete: _isp.ForeignKeyAction.restrict,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'vip_customers_email_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'email',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    ..._isp.Protocol.targetTableDefinitions,
  ];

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
      } on _is.DeserializationClassNameNotFoundException catch (_) {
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
    if (t == _is.getType<_irrwx3hd.BannerPlacement?>()) {
      return (data != null ? _irrwx3hd.BannerPlacement.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_irvbp6fj.StoreBanner?>()) {
      return (data != null ? _irvbp6fj.StoreBanner.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iwxpkdmg.Category?>()) {
      return (data != null ? _iwxpkdmg.Category.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ikgd1kpf.StoreLinkType?>()) {
      return (data != null ? _ikgd1kpf.StoreLinkType.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i976ojya.InventoryMovement?>()) {
      return (data != null ? _i976ojya.InventoryMovement.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i0rwgybl.MovementType?>()) {
      return (data != null ? _i0rwgybl.MovementType.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iay0gflk.DeliveryFeeOffer?>()) {
      return (data != null ? _iay0gflk.DeliveryFeeOffer.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iu0x7zb0.DeliveryFeeStatus?>()) {
      return (data != null ? _iu0x7zb0.DeliveryFeeStatus.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iwaszz1h.FulfillmentType?>()) {
      return (data != null ? _iwaszz1h.FulfillmentType.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ia2sbmwd.Order?>()) {
      return (data != null ? _ia2sbmwd.Order.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_is46w9g4.OrderItem?>()) {
      return (data != null ? _is46w9g4.OrderItem.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ishke5og.OrderStatus?>()) {
      return (data != null ? _ishke5og.OrderStatus.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_io8c7sps.Product?>()) {
      return (data != null ? _io8c7sps.Product.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ilzi4lsq.OrderPromoCodeUse?>()) {
      return (data != null ? _ilzi4lsq.OrderPromoCodeUse.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_irp1jeb1.PromoCode?>()) {
      return (data != null ? _irp1jeb1.PromoCode.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ibrrb5eh.PromoCodeAllowedEmail?>()) {
      return (data != null
              ? _ibrrb5eh.PromoCodeAllowedEmail.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_i7mkv7li.PromoCodeEligibility?>()) {
      return (data != null
              ? _i7mkv7li.PromoCodeEligibility.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_ij8s76rv.PromoCodeRedemption?>()) {
      return (data != null
              ? _ij8s76rv.PromoCodeRedemption.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_isxjjxbc.AppliedPromotion?>()) {
      return (data != null ? _isxjjxbc.AppliedPromotion.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i8z66r5b.Promotion?>()) {
      return (data != null ? _i8z66r5b.Promotion.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ik9fivqg.PromotionAudience?>()) {
      return (data != null ? _ik9fivqg.PromotionAudience.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iyra33mk.PromotionRecipient?>()) {
      return (data != null ? _iyra33mk.PromotionRecipient.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i09c7in8.PromotionType?>()) {
      return (data != null ? _i09c7in8.PromotionType.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i0uvk1zt.RewardAccount?>()) {
      return (data != null ? _i0uvk1zt.RewardAccount.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ismndb3h.RewardEntryKind?>()) {
      return (data != null ? _ismndb3h.RewardEntryKind.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ilm57orf.RewardItem?>()) {
      return (data != null ? _ilm57orf.RewardItem.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i1lay84n.RewardItemType?>()) {
      return (data != null ? _i1lay84n.RewardItemType.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ilbds6sy.RewardMilestone?>()) {
      return (data != null ? _ilbds6sy.RewardMilestone.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ifczaoe2.RewardPointEntry?>()) {
      return (data != null ? _ifczaoe2.RewardPointEntry.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ijkmh6cy.RewardRule?>()) {
      return (data != null ? _ijkmh6cy.RewardRule.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_in2lj77x.RewardRuleType?>()) {
      return (data != null ? _in2lj77x.RewardRuleType.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ij2lfs45.RewardSettings?>()) {
      return (data != null ? _ij2lfs45.RewardSettings.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iu41gdwp.RewardVoucher?>()) {
      return (data != null ? _iu41gdwp.RewardVoucher.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ieopqphv.RewardVoucherStatus?>()) {
      return (data != null
              ? _ieopqphv.RewardVoucherStatus.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_i6v8ft9w.AuditAction?>()) {
      return (data != null ? _i6v8ft9w.AuditAction.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ias3z63p.AuditLog?>()) {
      return (data != null ? _ias3z63p.AuditLog.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iwx11llg.Permission?>()) {
      return (data != null ? _iwx11llg.Permission.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_idva2d1t.Role?>()) {
      return (data != null ? _idva2d1t.Role.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ihm1xmqc.StaffMember?>()) {
      return (data != null ? _ihm1xmqc.StaffMember.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ii46ae28.StoreSettings?>()) {
      return (data != null ? _ii46ae28.StoreSettings.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iae274dd.Supply?>()) {
      return (data != null ? _iae274dd.Supply.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ic39mlk0.AddressKind?>()) {
      return (data != null ? _ic39mlk0.AddressKind.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i0mol2w5.CustomerAddress?>()) {
      return (data != null ? _i0mol2w5.CustomerAddress.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ir35tcw0.DeviceToken?>()) {
      return (data != null ? _ir35tcw0.DeviceToken.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ih6cb19o.User?>()) {
      return (data != null ? _ih6cb19o.User.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i4hmll1q.VipCustomer?>()) {
      return (data != null ? _i4hmll1q.VipCustomer.fromJson(data) : null) as T;
    }
    if (t == List<_io8c7sps.Product>) {
      return (data as List)
              .map((e) => deserialize<_io8c7sps.Product>(e))
              .toList()
          as T;
    }
    if (t == _is.getType<List<_io8c7sps.Product>?>()) {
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
    if (t == _is.getType<List<_is46w9g4.OrderItem>?>()) {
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
    if (t == _is.getType<List<_iay0gflk.DeliveryFeeOffer>?>()) {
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
    if (t == _is.getType<List<_isxjjxbc.AppliedPromotion>?>()) {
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
    if (t == _is.getType<List<_i976ojya.InventoryMovement>?>()) {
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
    if (t == _is.getType<List<_i8z66r5b.Promotion>?>()) {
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
    if (t == _is.getType<List<_ibrrb5eh.PromoCodeAllowedEmail>?>()) {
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
    if (t == _is.getType<List<_iyra33mk.PromotionRecipient>?>()) {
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
    if (t == _is.getType<List<_ihm1xmqc.StaffMember>?>()) {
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
    if (t == _is.getType<List<_ia2sbmwd.Order>?>()) {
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
    if (t == _is.getType<List<_i4hmll1q.VipCustomer>?>()) {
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
    if (t == _is.getType<List<_ir35tcw0.DeviceToken>?>()) {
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
    if (t == _is.getType<List<_ias3z63p.AuditLog>?>()) {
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
    if (t == _is.getType<List<_ii46ae28.StoreSettings>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_ii46ae28.StoreSettings>(e))
                    .toList()
              : null)
          as T;
    }
    try {
      return _isp.Protocol().deserialize<T>(data, t);
    } on _is.DeserializationTypeNotFoundException catch (_) {}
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
    className = _isp.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.') ? className : 'serverpod.$className';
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
    if (dataClassName.startsWith('serverpod.')) {
      data['className'] = dataClassName.substring(10);
      return _isp.Protocol().deserializeByClassName(data);
    }
    return super.deserializeByClassName(data);
  }

  @override
  _is.Table? getTableForType(Type t) {
    {
      var table = _isp.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    switch (t) {
      case _irvbp6fj.StoreBanner:
        return _irvbp6fj.StoreBanner.t;
      case _iwxpkdmg.Category:
        return _iwxpkdmg.Category.t;
      case _i976ojya.InventoryMovement:
        return _i976ojya.InventoryMovement.t;
      case _iay0gflk.DeliveryFeeOffer:
        return _iay0gflk.DeliveryFeeOffer.t;
      case _ia2sbmwd.Order:
        return _ia2sbmwd.Order.t;
      case _is46w9g4.OrderItem:
        return _is46w9g4.OrderItem.t;
      case _io8c7sps.Product:
        return _io8c7sps.Product.t;
      case _ilzi4lsq.OrderPromoCodeUse:
        return _ilzi4lsq.OrderPromoCodeUse.t;
      case _irp1jeb1.PromoCode:
        return _irp1jeb1.PromoCode.t;
      case _ibrrb5eh.PromoCodeAllowedEmail:
        return _ibrrb5eh.PromoCodeAllowedEmail.t;
      case _ij8s76rv.PromoCodeRedemption:
        return _ij8s76rv.PromoCodeRedemption.t;
      case _i8z66r5b.Promotion:
        return _i8z66r5b.Promotion.t;
      case _iyra33mk.PromotionRecipient:
        return _iyra33mk.PromotionRecipient.t;
      case _i0uvk1zt.RewardAccount:
        return _i0uvk1zt.RewardAccount.t;
      case _ilm57orf.RewardItem:
        return _ilm57orf.RewardItem.t;
      case _ifczaoe2.RewardPointEntry:
        return _ifczaoe2.RewardPointEntry.t;
      case _ijkmh6cy.RewardRule:
        return _ijkmh6cy.RewardRule.t;
      case _ij2lfs45.RewardSettings:
        return _ij2lfs45.RewardSettings.t;
      case _iu41gdwp.RewardVoucher:
        return _iu41gdwp.RewardVoucher.t;
      case _ias3z63p.AuditLog:
        return _ias3z63p.AuditLog.t;
      case _idva2d1t.Role:
        return _idva2d1t.Role.t;
      case _ihm1xmqc.StaffMember:
        return _ihm1xmqc.StaffMember.t;
      case _ii46ae28.StoreSettings:
        return _ii46ae28.StoreSettings.t;
      case _iae274dd.Supply:
        return _iae274dd.Supply.t;
      case _i0mol2w5.CustomerAddress:
        return _i0mol2w5.CustomerAddress.t;
      case _ir35tcw0.DeviceToken:
        return _ir35tcw0.DeviceToken.t;
      case _ih6cb19o.User:
        return _ih6cb19o.User.t;
      case _i4hmll1q.VipCustomer:
        return _i4hmll1q.VipCustomer.t;
    }
    return null;
  }

  @override
  List<_isp.TableDefinition> getTargetTableDefinitions() =>
      targetTableDefinitions;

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
    try {
      return _isp.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
