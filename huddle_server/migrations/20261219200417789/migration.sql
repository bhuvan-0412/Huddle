BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "group_access" (
    "id" bigserial PRIMARY KEY,
    "placeId" bigint NOT NULL,
    "profileId" bigint NOT NULL,
    "grantedAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE UNIQUE INDEX "group_access_unique_idx" ON "group_access" USING btree ("placeId", "profileId");

--
-- ACTION ALTER TABLE
--
DROP INDEX "place__name__unique_idx";
ALTER TABLE "place" ADD COLUMN "code" text;
ALTER TABLE "place" ADD COLUMN "closesAt" timestamp without time zone;
ALTER TABLE "place" ADD COLUMN "createdAt" timestamp without time zone;
CREATE UNIQUE INDEX "place__code__unique_idx" ON "place" USING btree ("code");
--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "group_access"
    ADD CONSTRAINT "group_access_fk_0"
    FOREIGN KEY("placeId")
    REFERENCES "place"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "group_access"
    ADD CONSTRAINT "group_access_fk_1"
    FOREIGN KEY("profileId")
    REFERENCES "profile"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR huddle
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('huddle', '20261219200417789', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261219200417789', "timestamp" = now();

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
