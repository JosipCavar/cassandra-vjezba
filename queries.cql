Zadatak 1

SELECT now() FROM system.local;

Korak 2 - Keyspace

CREATE KEYSPACE IF NOT EXISTS vjezba
WITH replication = {
  'class': 'SimpleStrategy',
  'replication_factor': 1
};

USE vjezba;

-- Korak 2 - Tablice

CREATE TABLE narudzbe (
  korisnik_id UUID,
  created_at TIMESTAMP,
  narudzba_id UUID,
  ukupno DECIMAL,
  status TEXT,
  grad TEXT,
  PRIMARY KEY (korisnik_id, created_at)
) WITH CLUSTERING ORDER BY (created_at DESC);

CREATE TABLE proizvodi (
  id UUID PRIMARY KEY,
  naziv TEXT,
  cijena DECIMAL,
  kategorija TEXT,
  dostupnost BOOLEAN
);

CREATE TABLE recenzije (
  proizvod_id UUID,
  korisnik_id UUID,
  ocjena INT,
  komentar TEXT,
  created_at TIMESTAMP,
  PRIMARY KEY (proizvod_id, korisnik_id)
);

DESCRIBE TABLES;
DESCRIBE TABLE narudzbe;

-- Dodatna tablica

CREATE TABLE pregledi_proizvoda (
  korisnik_id UUID,
  datum_pregleda TIMESTAMP,
  proizvod_id UUID,
  uredaj TEXT,
  PRIMARY KEY (korisnik_id, datum_pregleda)
) WITH CLUSTERING ORDER BY (datum_pregleda DESC);

-- Korak 3 - Proizvodi

INSERT INTO proizvodi (id, naziv, cijena, kategorija, dostupnost)
VALUES (uuid(), 'Laptop Pro 15', 1299.99, 'elektronika', true);

INSERT INTO proizvodi (id, naziv, cijena, kategorija, dostupnost)
VALUES (uuid(), 'Bežične slušalice', 149.99, 'elektronika', true);

INSERT INTO proizvodi (id, naziv, cijena, kategorija, dostupnost)
VALUES (uuid(), 'Ergonomska stolica', 349.00, 'namjestaj', true);

INSERT INTO proizvodi (id, naziv, cijena, kategorija, dostupnost)
VALUES (uuid(), 'Mehanička tipkovnica', 89.99, 'elektronika', false);

INSERT INTO proizvodi (id, naziv, cijena, kategorija, dostupnost)
VALUES (uuid(), 'Monitor 27"', 499.00, 'elektronika', true);

INSERT INTO proizvodi (id, naziv, cijena, kategorija, dostupnost)
VALUES (uuid(), 'Radni stol', 279.00, 'namjestaj', true);

SELECT * FROM proizvodi;


SELECT * FROM recenzije;

-- Korak 3 - Recenzije

INSERT INTO recenzije (
proizvod_id,
korisnik_id,
ocjena,
komentar,
created_at
)
VALUES (
UUID_LAPTOPA,
11111111-1111-1111-1111-111111111111,
5,
'Odličan laptop, brz i tih.',
toTimestamp(now())
);

INSERT INTO recenzije (
proizvod_id,
korisnik_id,
ocjena,
komentar,
created_at
)
VALUES (
UUID_LAPTOPA,
22222222-2222-2222-2222-222222222222,
4,
'Dobra kupnja, baterija mogla bolja.',
toTimestamp(now())
);

INSERT INTO recenzije (
proizvod_id,
korisnik_id,
ocjena,
komentar,
created_at
)
VALUES (
UUID_STOLICE,
11111111-1111-1111-1111-111111111111,
5,
'Spasila mi je leđa!',
toTimestamp(now())
);

SELECT * FROM recenzije;

-- UPSERT test

INSERT INTO narudzbe (
korisnik_id,
created_at,
narudzba_id,
ukupno,
status,
grad
)
VALUES (
44444444-4444-4444-4444-444444444444,
'2026-05-20 10:00:00',
uuid(),
100.00,
'u_obradi',
'Mostar'
);

SELECT * FROM narudzbe
WHERE korisnik_id = 44444444-4444-4444-4444-444444444444;

INSERT INTO narudzbe (
korisnik_id,
created_at,
narudzba_id,
ukupno,
status,
grad
)
VALUES (
44444444-4444-4444-4444-444444444444,
'2026-05-20 10:00:00',
uuid(),
999.99,
'isporuceno',
'Mostar'
);

SELECT * FROM narudzbe
WHERE korisnik_id = 44444444-4444-4444-4444-444444444444;

-- Korak 4 - SELECT upiti

SELECT *
FROM narudzbe
WHERE korisnik_id = 33333333-3333-3333-3333-333333333333;

SELECT *
FROM narudzbe
WHERE korisnik_id = 33333333-3333-3333-3333-333333333333
ORDER BY created_at ASC;

SELECT *
FROM narudzbe
WHERE status = 'isporuceno'
ALLOW FILTERING;

-- TTL test

INSERT INTO narudzbe (
korisnik_id,
created_at,
narudzba_id,
ukupno,
status,
grad
)
VALUES (
55555555-5555-5555-5555-555555555555,
toTimestamp(now()),
uuid(),
9.99,
'test',
'Mostar'
)
USING TTL 30;

SELECT TTL(status), status, grad
FROM narudzbe
WHERE korisnik_id = 55555555-5555-5555-5555-555555555555;

SELECT *
FROM narudzbe
WHERE korisnik_id = 55555555-5555-5555-5555-555555555555;




-- LWT

INSERT INTO proizvodi (
id,
naziv,
cijena,
kategorija,
dostupnost
)
VALUES (
UUID_PROIZVODA,
'Novi proizvod',
49.99,
'ostalo',
true
)
IF NOT EXISTS;

-- DELETE

DELETE FROM narudzbe
WHERE korisnik_id = 33333333-3333-3333-3333-333333333333
AND created_at = '2026-05-20 23:28:21.948000+0000';

SELECT *
FROM narudzbe
WHERE korisnik_id = 33333333-3333-3333-3333-333333333333;

Korak 6

CREATE INDEX idx_dostupnost
ON proizvodi (dostupnost);

SELECT naziv, cijena
FROM proizvodi
WHERE dostupnost = true;

CREATE MATERIALIZED VIEW narudzbe_po_statusu AS
SELECT *
FROM narudzbe
WHERE status IS NOT NULL
AND korisnik_id IS NOT NULL
AND created_at IS NOT NULL
PRIMARY KEY (status, korisnik_id, created_at)
WITH CLUSTERING ORDER BY (korisnik_id ASC, created_at DESC);

SELECT SUM(ukupno) AS ukupna_potrosnja
FROM narudzbe
WHERE korisnik_id = 33333333-3333-3333-3333-333333333333;

SELECT AVG(ukupno) AS prosjecna_narudzba
FROM narudzbe
WHERE korisnik_id = 33333333-3333-3333-3333-333333333333;


Zavrsni Zadatak

CREATE KEYSPACE IF NOT EXISTS biblioteka
  WITH replication = {'class': 'SimpleStrategy', 'replication_factor': 1};

USE biblioteka;

CREATE TABLE knjiga (
  knjiga_id UUID PRIMARY KEY,
  naslov TEXT,
  autor TEXT,
  godina_izdanja INT,
  zanr TEXT,
  dostupna BOOLEAN
);

CREATE TABLE clan (
  clan_id UUID PRIMARY KEY,
  ime TEXT,
  prezime TEXT,
  email TEXT,
  datum_pristupanja TIMESTAMP,
  aktivan BOOLEAN
);

CREATE TABLE posudba (
  clan_id UUID,
  knjiga_id UUID,
  datum_posudbe TIMESTAMP,
  datum_povrata TIMESTAMP,
  status TEXT,
  PRIMARY KEY (clan_id, knjiga_id)
);

CREATE TABLE recenzija (
  knjiga_id UUID,
  clan_id UUID,
  ocjena INT,
  komentar TEXT,
  datum TIMESTAMP,
  PRIMARY KEY (knjiga_id, clan_id)
);

DESCRIBE TABLES;
DESCRIBE TABLE knjiga;

CREATE TABLE IF NOT EXISTS rezervacija (
  clan_id UUID,
  knjiga_id UUID,
  datum_rezervacije TIMESTAMP,
  status TEXT,
  PRIMARY KEY (clan_id, datum_rezervacije)
);

INSERT INTO recenzija (knjiga_id, clan_id, ocjena, komentar, datum)
VALUES (11111111-2222-3333-4444-555555555555, aaaaaaaa-bbbb-cccc-dddd-eeeeeeeeeeee, 5, 'Odlična knjiga!', toTimestamp(now()));

INSERT INTO recenzija (knjiga_id, clan_id, ocjena, komentar, datum)
VALUES (99999999-aaaa-bbbb-cccc-dddddddddddd, 12345678-aaaa-bbbb-cccc-dddddddddddd, 4, 'Zanimljiva priča.', toTimestamp(now()));

UPDATE posudba
SET status = 'aktivan', datum_povrata = toTimestamp(now())
WHERE clan_id = e59b1ee6-92a2-44c2-85a9-1c62e994b0ae
  AND knjiga_id = 82c2d8ab-ea7b-48fa-b95d-bd9d5ddd4c9e;


DELETE FROM recenzija
WHERE knjiga_id = 82c2d8ab-ea7b-48fa-b95d-bd9d5ddd4c9e
  AND clan_id = e59b1ee6-92a2-44c2-85a9-1c62e994b0ae;

SELECT COUNT(*) FROM knjiga WHERE dostupna = true ALLOW FILTERING;

SELECT AVG(ocjena) AS prosjecna_ocjena, COUNT(*) AS broj_recenzija
FROM recenzija
WHERE knjiga_id = 82c2d8ab-ea7b-48fa-b95d-bd9d5ddd4c9e;


SELECT COUNT(*) FROM posudba WHERE clan_id = e59b1ee6-92a2-44c2-85a9-1c62e994b0ae;

SELECT AVG(ocjena) FROM recenzija_po_clanu WHERE clan_id = e59b1ee6-92a2-44c2-85a9-1c62e994b0ae;

INSERT INTO rezervacija (clan_id, knjiga_id, datum_rezervacije, status)
VALUES (e59b1ee6-92a2-44c2-85a9-1c62e994b0ae, 11111111-2222-3333-4444-555555555555, toTimestamp(now()), 'aktivan')
USING TTL 86400;

SELECT status, TTL(status)
FROM rezervacija
WHERE clan_id = e59b1ee6-92a2-44c2-85a9-1c62e994b0ae;

BEGIN BATCH
  UPDATE knjiga SET dostupna = false WHERE knjiga_id = 11111111-2222-3333-4444-555555555555;
  INSERT INTO posudba (clan_id, knjiga_id, datum_posudbe, datum_povrata, status)
    VALUES (e59b1ee6-92a2-44c2-85a9-1c62e994b0ae, 11111111-2222-3333-4444-555555555555, toTimestamp(now()), null, 'aktivan');
APPLY BATCH;