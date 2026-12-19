BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "chat_messages" (
    "id" bigserial PRIMARY KEY,
    "sender" text NOT NULL,
    "messageText" text NOT NULL,
    "intent" text,
    "needsClarification" boolean NOT NULL,
    "createdAt" timestamp without time zone NOT NULL
);

--
-- ACTION CREATE TABLE
--
CREATE TABLE "customers" (
    "id" bigserial PRIMARY KEY,
    "name" text NOT NULL,
    "phone" text NOT NULL,
    "dueAmount" double precision NOT NULL,
    "lastRemindedAt" timestamp without time zone,
    "reminderCount" bigint NOT NULL
);

--
-- ACTION CREATE TABLE
--
CREATE TABLE "payment_logs" (
    "id" bigserial PRIMARY KEY,
    "customerId" bigint NOT NULL,
    "customerName" text NOT NULL,
    "amountPaid" double precision NOT NULL,
    "paymentMode" text NOT NULL,
    "createdAt" timestamp without time zone NOT NULL
);

--
-- ACTION CREATE TABLE
--
CREATE TABLE "products" (
    "id" bigserial PRIMARY KEY,
    "name" text NOT NULL,
    "unit" text NOT NULL,
    "price" double precision NOT NULL,
    "stockQty" double precision NOT NULL,
    "lowStockLevel" double precision NOT NULL,
    "supplierName" text,
    "supplierPhone" text
);

--
-- ACTION CREATE TABLE
--
CREATE TABLE "restock_drafts" (
    "id" bigserial PRIMARY KEY,
    "supplierName" text NOT NULL,
    "itemsJson" text NOT NULL,
    "summaryText" text NOT NULL,
    "status" text NOT NULL,
    "createdAt" timestamp without time zone NOT NULL,
    "approvedAt" timestamp without time zone
);

--
-- ACTION CREATE TABLE
--
CREATE TABLE "shop_orders" (
    "id" bigserial PRIMARY KEY,
    "customerName" text NOT NULL,
    "customerId" bigint,
    "itemsJson" text NOT NULL,
    "itemsSummary" text NOT NULL,
    "totalAmount" double precision NOT NULL,
    "paymentStatus" text NOT NULL,
    "rawMessage" text,
    "createdAt" timestamp without time zone NOT NULL
);


--
-- MIGRATION VERSION FOR shopsaathi
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('shopsaathi', '20261219092117797', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261219092117797', "timestamp" = now();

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
