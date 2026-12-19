BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "group_going" (
    "id" bigserial PRIMARY KEY,
    "placeId" bigint NOT NULL,
    "profileId" bigint NOT NULL,
    "areaId" bigint NOT NULL,
    "updatedAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE UNIQUE INDEX "group_going_unique_idx" ON "group_going" USING btree ("placeId", "profileId");

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "group_going"
    ADD CONSTRAINT "group_going_fk_0"
    FOREIGN KEY("placeId")
    REFERENCES "place"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "group_going"
    ADD CONSTRAINT "group_going_fk_1"
    FOREIGN KEY("profileId")
    REFERENCES "profile"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "group_going"
    ADD CONSTRAINT "group_going_fk_2"
    FOREIGN KEY("areaId")
    REFERENCES "area"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR huddle
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('huddle', '20261219221124127', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261219221124127', "timestamp" = now();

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
