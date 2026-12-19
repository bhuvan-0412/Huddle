BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "ride_feedback" (
    "id" bigserial PRIMARY KEY,
    "partyId" bigint NOT NULL,
    "profileId" bigint NOT NULL,
    "again" boolean NOT NULL,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE UNIQUE INDEX "ride_feedback_unique_idx" ON "ride_feedback" USING btree ("partyId", "profileId");

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "ride_feedback"
    ADD CONSTRAINT "ride_feedback_fk_0"
    FOREIGN KEY("partyId")
    REFERENCES "party"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "ride_feedback"
    ADD CONSTRAINT "ride_feedback_fk_1"
    FOREIGN KEY("profileId")
    REFERENCES "profile"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR huddle
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('huddle', '20261219232859641', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261219232859641', "timestamp" = now();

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
