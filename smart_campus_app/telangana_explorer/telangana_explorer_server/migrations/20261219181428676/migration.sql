BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "emergency_contact" (
    "id" bigserial PRIMARY KEY,
    "userId" text NOT NULL,
    "name" text NOT NULL,
    "relation" text NOT NULL,
    "phone" text NOT NULL,
    "createdAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "emergency_contact_user_idx" ON "emergency_contact" USING btree ("userId");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "favourite_place" (
    "id" bigserial PRIMARY KEY,
    "userId" text NOT NULL,
    "placeName" text NOT NULL,
    "savedAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "favourite_place_user_place_idx" ON "favourite_place" USING btree ("userId", "placeName");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "sos_alert" (
    "id" bigserial PRIMARY KEY,
    "userId" text NOT NULL,
    "message" text NOT NULL,
    "latitude" double precision,
    "longitude" double precision,
    "mapsUrl" text,
    "createdAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "sos_alert_user_created_idx" ON "sos_alert" USING btree ("userId", "createdAt");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "user_profile" (
    "id" bigserial PRIMARY KEY,
    "userId" text NOT NULL,
    "displayName" text NOT NULL,
    "updatedAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "user_profile_user_idx" ON "user_profile" USING btree ("userId");


--
-- MIGRATION VERSION FOR telangana_explorer
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('telangana_explorer', '20261219181428676', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261219181428676', "timestamp" = now();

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
