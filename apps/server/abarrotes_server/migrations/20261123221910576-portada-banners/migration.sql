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
CREATE TABLE "banners" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "name" text NOT NULL,
    "placement" text NOT NULL,
    "desktopImageUrl" text,
    "phoneImageUrl" text,
    "targetType" text NOT NULL,
    "targetId" uuid,
    "targetSearch" text,
    "startDate" timestamp without time zone,
    "endDate" timestamp without time zone,
    "active" boolean NOT NULL DEFAULT false,
    "position" bigint NOT NULL DEFAULT 0,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedByUserId" uuid
);

-- Indexes
CREATE INDEX "banners_placement_position_idx" ON "banners" USING btree ("placement", "position");

--
-- ACTION ALTER TABLE
--
ALTER TABLE "store_settings" ADD COLUMN "noticeText" text;
ALTER TABLE "store_settings" ADD COLUMN "noticeTargetType" text;
ALTER TABLE "store_settings" ADD COLUMN "noticeTargetId" uuid;
ALTER TABLE "store_settings" ADD COLUMN "noticeTargetSearch" text;

--
-- MIGRATION VERSION FOR abarrotes
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('abarrotes', '20261123221910576-portada-banners', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261123221910576-portada-banners', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20260824182259319', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20260824182259319', "timestamp" = now();


COMMIT;
