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
ALTER TABLE "orders" ADD COLUMN "pointsEarned" bigint;
--
-- ACTION CREATE TABLE
--
CREATE TABLE "reward_accounts" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "userId" uuid NOT NULL,
    "balance" bigint NOT NULL DEFAULT 0,
    "lastActivityAt" timestamp without time zone NOT NULL,
    "referralCode" text NOT NULL,
    "referredByUserId" uuid,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE UNIQUE INDEX "reward_accounts_user_idx" ON "reward_accounts" USING btree ("userId");
CREATE UNIQUE INDEX "reward_accounts_referral_code_idx" ON "reward_accounts" USING btree ("referralCode");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "reward_point_entries" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "userId" uuid NOT NULL,
    "points" bigint NOT NULL,
    "kind" text NOT NULL,
    "ruleId" uuid,
    "orderId" uuid,
    "staffEmail" text,
    "reason" text,
    "idempotencyKey" text,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE UNIQUE INDEX "reward_point_entries_key_idx" ON "reward_point_entries" USING btree ("idempotencyKey");
CREATE INDEX "reward_point_entries_user_idx" ON "reward_point_entries" USING btree ("userId", "createdAt");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "reward_rules" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "name" text NOT NULL,
    "type" text NOT NULL,
    "active" boolean NOT NULL DEFAULT true,
    "startDate" timestamp without time zone,
    "endDate" timestamp without time zone,
    "pointsPerStep" bigint,
    "stepCents" bigint,
    "minPurchaseCents" bigint,
    "productId" uuid,
    "categoryId" uuid,
    "pointsPerUnit" bigint,
    "multiplierPercent" bigint,
    "milestone" text,
    "points" bigint,
    "inviterPoints" bigint,
    "inviteePoints" bigint,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

--
-- ACTION CREATE TABLE
--
CREATE TABLE "reward_settings" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "singleton" boolean NOT NULL DEFAULT true,
    "enabled" boolean NOT NULL DEFAULT false,
    "inactivityMonths" bigint DEFAULT 12,
    "vipMultiplierPercent" bigint NOT NULL DEFAULT 100,
    "pointsName" text NOT NULL DEFAULT 'puntos'::text,
    "updatedAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedByUserId" uuid
);

-- Indexes
CREATE UNIQUE INDEX "reward_settings_singleton_idx" ON "reward_settings" USING btree ("singleton");

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "reward_accounts"
    ADD CONSTRAINT "reward_accounts_fk_0"
    FOREIGN KEY("userId")
    REFERENCES "users"("id")
    ON DELETE RESTRICT
    ON UPDATE CASCADE;
ALTER TABLE ONLY "reward_accounts"
    ADD CONSTRAINT "reward_accounts_fk_1"
    FOREIGN KEY("referredByUserId")
    REFERENCES "users"("id")
    ON DELETE RESTRICT
    ON UPDATE CASCADE;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "reward_point_entries"
    ADD CONSTRAINT "reward_point_entries_fk_0"
    FOREIGN KEY("userId")
    REFERENCES "users"("id")
    ON DELETE RESTRICT
    ON UPDATE CASCADE;
ALTER TABLE ONLY "reward_point_entries"
    ADD CONSTRAINT "reward_point_entries_fk_1"
    FOREIGN KEY("ruleId")
    REFERENCES "reward_rules"("id")
    ON DELETE RESTRICT
    ON UPDATE CASCADE;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "reward_rules"
    ADD CONSTRAINT "reward_rules_fk_0"
    FOREIGN KEY("productId")
    REFERENCES "products"("id")
    ON DELETE RESTRICT
    ON UPDATE CASCADE;
ALTER TABLE ONLY "reward_rules"
    ADD CONSTRAINT "reward_rules_fk_1"
    FOREIGN KEY("categoryId")
    REFERENCES "categories"("id")
    ON DELETE RESTRICT
    ON UPDATE CASCADE;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "reward_settings"
    ADD CONSTRAINT "reward_settings_fk_0"
    FOREIGN KEY("updatedByUserId")
    REFERENCES "users"("id")
    ON DELETE SET NULL
    ON UPDATE CASCADE;


--
-- MIGRATION VERSION FOR abarrotes
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('abarrotes', '20261113172025924-recompensas-puntos', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261113172025924-recompensas-puntos', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20260824182259319', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20260824182259319', "timestamp" = now();


COMMIT;
