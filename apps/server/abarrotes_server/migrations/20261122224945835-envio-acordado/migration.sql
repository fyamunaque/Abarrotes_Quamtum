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
-- ACTION CREATE TABLE
--
CREATE TABLE "delivery_fee_offers" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "orderId" uuid NOT NULL,
    "fromCustomer" boolean NOT NULL,
    "amountCents" bigint NOT NULL,
    "comment" text,
    "staffUserId" uuid,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE INDEX "delivery_fee_offers_order_created_idx" ON "delivery_fee_offers" USING btree ("orderId", "createdAt");

--
-- ACTION ALTER TABLE
--
ALTER TABLE "orders" ADD COLUMN "deliveryFeeStatus" text NOT NULL DEFAULT 'notNeeded'::text;
ALTER TABLE "orders" ADD COLUMN "deliveryFeeCents" bigint NOT NULL DEFAULT 0;
ALTER TABLE "orders" ADD COLUMN "deliveryFeeEstimateCents" bigint;
ALTER TABLE "orders" ADD COLUMN "deliveryDistanceMeters" bigint;
ALTER TABLE "orders" ADD COLUMN "cancelReason" text;
--
-- ACTION ALTER TABLE
--
ALTER TABLE "store_settings" ADD COLUMN "deliveryBaseCents" bigint NOT NULL DEFAULT 0;
ALTER TABLE "store_settings" ADD COLUMN "deliveryPerKmCents" bigint NOT NULL DEFAULT 0;
ALTER TABLE "store_settings" ADD COLUMN "deliveryRoadFactorPercent" bigint NOT NULL DEFAULT 130;
ALTER TABLE "store_settings" ADD COLUMN "deliveryZoneMeters" bigint;
ALTER TABLE "store_settings" ADD COLUMN "freeDeliveryFromCents" bigint;
--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "delivery_fee_offers"
    ADD CONSTRAINT "delivery_fee_offers_fk_0"
    FOREIGN KEY("orderId")
    REFERENCES "orders"("id")
    ON DELETE CASCADE
    ON UPDATE CASCADE;


--
-- MIGRATION VERSION FOR abarrotes
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('abarrotes', '20261122224945835-envio-acordado', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261122224945835-envio-acordado', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20260824182259319', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20260824182259319', "timestamp" = now();


COMMIT;
