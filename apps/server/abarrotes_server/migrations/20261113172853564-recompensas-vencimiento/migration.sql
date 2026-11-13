BEGIN;

--
-- ACTION ALTER TABLE
--
ALTER TABLE "reward_settings" ALTER COLUMN "inactivityMonths" DROP DEFAULT;

--
-- MIGRATION VERSION FOR abarrotes
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('abarrotes', '20261113172853564-recompensas-vencimiento', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261113172853564-recompensas-vencimiento', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20260824182259319', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20260824182259319', "timestamp" = now();


COMMIT;
