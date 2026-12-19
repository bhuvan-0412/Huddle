BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "email_check" (
    "id" bigserial PRIMARY KEY,
    "profileId" bigint NOT NULL,
    "email" text NOT NULL,
    "codeHash" text NOT NULL,
    "expiresAt" timestamp without time zone NOT NULL,
    "attempts" bigint NOT NULL DEFAULT 0,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE INDEX "email_check_profile_created_idx" ON "email_check" USING btree ("profileId", "createdAt");

--
-- ACTION ALTER TABLE
--
ALTER TABLE "party" ADD COLUMN "openAtMeet" boolean NOT NULL DEFAULT false;
ALTER TABLE "party" ADD COLUMN "practice" boolean NOT NULL DEFAULT false;
--
-- ACTION ALTER TABLE
--
ALTER TABLE "profile" ADD COLUMN "practice" boolean NOT NULL DEFAULT false;
ALTER TABLE "profile" ADD COLUMN "verifiedEmail" text;
ALTER TABLE "profile" ADD COLUMN "emailVerifiedAt" timestamp without time zone;
CREATE UNIQUE INDEX "profile__verifiedEmail__unique_idx" ON "profile" USING btree ("verifiedEmail");
--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "email_check"
    ADD CONSTRAINT "email_check_fk_0"
    FOREIGN KEY("profileId")
    REFERENCES "profile"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR huddle
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('huddle', '20261219144741625', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261219144741625', "timestamp" = now();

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
