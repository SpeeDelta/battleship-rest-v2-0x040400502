CREATE TABLE IF NOT EXISTS users (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    name TEXT,
    password_hash TEXT
);

INSERT INTO users (id, name, password_hash) VALUES (1, 'bean2', '$2y$10$OPOow5nX8acOM..8TgASnes30pjsP0NPjoCNBRReXHFu8nz2gxhhi');
INSERT INTO users (id, name, password_hash) VALUES (2, 'elfo2', '$2y$10$UMImr1tF2f4F6jt05XiNO.KoeIEUAoujZH30F9hWgNbQ368Lu0Dte');

CREATE TABLE IF NOT EXISTS "Ship" (
    "Id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    "Name" TEXT,
    "Technical_Name" TEXT,
    "Lenght" INTEGER
);

INSERT OR IGNORE INTO "Ship" ("Id", "Name", "Technical_Name", "Lenght") VALUES (1, 'Porte-avion', 'aircraft-carrier', 5);
INSERT OR IGNORE INTO "Ship" ("Id", "Name", "Technical_Name", "Lenght") VALUES (2, 'Croiseur', 'cruiser', 4);
INSERT OR IGNORE INTO "Ship" ("Id", "Name", "Technical_Name", "Lenght") VALUES (3, 'Contre-torpilleur', 'destroyer', 3);
INSERT OR IGNORE INTO "Ship" ("Id", "Name", "Technical_Name", "Lenght") VALUES (4, 'Contre-torpilleur', 'destroyer', 3);
INSERT OR IGNORE INTO "Ship" ("Id", "Name", "Technical_Name", "Lenght") VALUES (5, 'Torpilleur', 'torpedo-boat', 2);
