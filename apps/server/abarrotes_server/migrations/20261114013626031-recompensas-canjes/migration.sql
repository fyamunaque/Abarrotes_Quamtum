BEGIN;

--
-- Function: gen_random_uuid_v7()
-- Source: https://gist.github.com/kjmph/5bd772b2c2df145aa645b837da7eca74
-- License: MIT (copyright notice included on the generator source code).
--
create or replace function gen_random_uuid_v7()
returns uuid
as $$
begin
  -- use random v4 uuid as starting point (which has the same variant we need)
  -- then overlay timestamp
  -- then set version 7 by flipping the 2 and 1 bit in the version 4 string
  return encode(
    set_bit(
      set_bit(
        overlay(uuid_send(gen_random_uuid())
                placing substring(int8send(floor(extract(epoch from clock_timestamp()) * 1000)::bigint) from 3)
                from 1 for 6
        ),
        52, 1
      ),
      53, 1
    ),
    'hex')::uuid;
end
$$
language plpgsql
volatile;

--
-- ACTION ALTER TABLE
--
ALTER TABLE "order_items" ADD COLUMN "fromReward" boolean NOT NULL DEFAULT false;
--
-- ACTION ALTER TABLE
--
ALTER TABLE "orders" ADD COLUMN "rewardDiscountCents" bigint NOT NULL DEFAULT 0;
ALTER TABLE "orders" ADD COLUMN "rewardVoucherName" text;
--
-- ACTION CREATE TABLE
--
CREATE TABLE "reward_items" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "name" text NOT NULL,
    "description" text,
    "imageUrl" text,
    "type" text NOT NULL,
    "pointsCost" bigint NOT NULL,
    "active" boolean NOT NULL DEFAULT true,
    "startDate" timestamp without time zone,
    "endDate" timestamp without time zone,
    "amountCents" bigint,
    "percent" bigint,
    "maxDiscountCents" bigint,
    "minPurchaseCents" bigint,
    "productId" uuid,
    "quantity" bigint,
    "stock" bigint,
    "perCustomerLimit" bigint,
    "vipOnly" boolean NOT NULL DEFAULT false,
    "voucherValidityDays" bigint NOT NULL,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

--
-- ACTION ALTER TABLE
--
ALTER TABLE "reward_point_entries" ADD COLUMN "voucherId" uuid;
--
-- ACTION CREATE TABLE
--
CREATE TABLE "reward_vouchers" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "code" text NOT NULL,
    "userId" uuid NOT NULL,
    "itemId" uuid NOT NULL,
    "name" text NOT NULL,
    "type" text NOT NULL,
    "amountCents" bigint,
    "percent" bigint,
    "maxDiscountCents" bigint,
    "minPurchaseCents" bigint,
    "productId" uuid,
    "quantity" bigint,
    "pointsSpent" bigint NOT NULL,
    "status" text NOT NULL DEFAULT 'available'::text,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "expiresAt" timestamp without time zone NOT NULL,
    "orderId" uuid,
    "usedAt" timestamp without time zone,
    "deliveredByEmail" text,
    "cancelReason" text
);

-- Indexes
CREATE UNIQUE INDEX "reward_vouchers_code_idx" ON "reward_vouchers" USING btree ("code");
CREATE INDEX "reward_vouchers_user_status_idx" ON "reward_vouchers" USING btree ("userId", "status");
CREATE INDEX "reward_vouchers_order_idx" ON "reward_vouchers" USING btree ("orderId");

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "reward_items"
    ADD CONSTRAINT "reward_items_fk_0"
    FOREIGN KEY("productId")
    REFERENCES "products"("id")
    ON DELETE RESTRICT
    ON UPDATE CASCADE;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "reward_point_entries"
    ADD CONSTRAINT "reward_point_entries_fk_2"
    FOREIGN KEY("voucherId")
    REFERENCES "reward_vouchers"("id")
    ON DELETE RESTRICT
    ON UPDATE CASCADE;
--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "reward_vouchers"
    ADD CONSTRAINT "reward_vouchers_fk_0"
    FOREIGN KEY("userId")
    REFERENCES "users"("id")
    ON DELETE RESTRICT
    ON UPDATE CASCADE;
ALTER TABLE ONLY "reward_vouchers"
    ADD CONSTRAINT "reward_vouchers_fk_1"
    FOREIGN KEY("itemId")
    REFERENCES "reward_items"("id")
    ON DELETE RESTRICT
    ON UPDATE CASCADE;


--
-- MIGRATION VERSION FOR abarrotes
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('abarrotes', '20261114013626031-recompensas-canjes', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261114013626031-recompensas-canjes', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20260824182259319', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20260824182259319', "timestamp" = now();


COMMIT;
