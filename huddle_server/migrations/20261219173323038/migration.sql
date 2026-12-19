BEGIN;

--
-- ACTION ALTER TABLE
--
ALTER TABLE "party_member" ADD COLUMN "riderName" text;
ALTER TABLE "party_member" ADD COLUMN "riderGender" text;
--
-- ACTION ALTER TABLE
--
ALTER TABLE "place" DROP COLUMN "demo";
ALTER TABLE "place" DROP COLUMN "custom";
--
-- ACTION ALTER TABLE
--
ALTER TABLE "profile" ADD COLUMN "womenOnlyPausedAt" timestamp without time zone;

--
-- MIGRATION VERSION FOR huddle
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('huddle', '20261219173323038', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261219173323038', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20261016112037532', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112037532', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_idp
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_idp', '20261125164232178', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261125164232178', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_core
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_core', '20261016112140362', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112140362', "timestamp" = now();


COMMIT;
