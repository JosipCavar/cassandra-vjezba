# Cassandra Vježba — Biblioteka

Završni zadatak: Modeliranje i rad s bazom podataka Cassandra na primjeru sustava za vođenje biblioteke.

---

## Sadržaj

- [Opis projekta](#opis-projekta)
- [Struktura tablica](#struktura-tablica)
- [Pokretanje](#pokretanje)
- [Korištenje](#korištenje)
- [Zaustavljanje i čišćenje](#zaustavljanje-i-čišćenje)

---

## Opis projekta

Ovaj projekt prikazuje kako izmodelirati bibliotečki sustav koristeći Cassandra NoSQL bazu kroz izradu i upotrebu tablica za knjige, članove, posudbe, recenzije i rezervacije.

Tablice su dizajnirane prema stvarnim obrascima pristupa:
- **knjiga** koristi `knjiga_id` kao ključ radi efikasne pretrage i ažuriranja.
- **clan** koristi `clan_id` kao primarni ključ radi brze identifikacije korisnika.
- **posudba** koristi kombinirani ključ `(clan_id, knjiga_id)` za efikasno grupiranje i pretragu posudbi po članu.
- **recenzija** koristi `(knjiga_id, clan_id)` kako bi omogućila brz prikaz recenzija za svaku knjigu.
- **rezervacija** implementira primjer korištenja TTL-a (time-to-live) za automatsko brisanje privremenih podataka.

Demonstrirane su i napredne funkcionalnosti kao što su agregacijski upiti, SECONDARY INDEX, MATERIALIZED VIEW te BATCH operacije.

---

## Struktura tablica (ukratko)

- **knjiga** (`knjiga_id`, `naslov`, `autor`, `godina_izdanja`, `zanr`, `dostupna`)
- **clan** (`clan_id`, `ime`, `prezime`, `email`, `datum_pristupanja`, `aktivan`)
- **posudba** (`clan_id`, `knjiga_id`, `datum_posudbe`, `datum_povrata`, `status`)
- **recenzija** (`knjiga_id`, `clan_id`, `ocjena`, `komentar`, `datum`)
- **rezervacija** (`clan_id`, `knjiga_id`, `datum_rezervacije`, `status`)

---

## Pokretanje

**Pokreni Cassandru (Docker Compose):**
```bash
docker compose up -d
```
Pričekaj dok Cassandra postane spremna (30–60 sekundi). Provjeri status:
```bash
docker compose ps
```
Status mora biti `healthy`.

---

## Korištenje

**Spajanje na `cqlsh`:**
```bash
docker exec -it cassandra-vjezba-cassandra-1 cqlsh
```

**Pokretanje svih upita iz datoteke:**
```bash
docker exec -i cassandra-vjezba-cassandra-1 cqlsh < queries.cql
```

Ili pojedinačne upite možeš copy-pasteati direktno u `cqlsh` konzolu.

---

## Zaustavljanje i brisanje podataka

**Zaustavi Cassandru:**
```bash
docker compose down
```

**Za kompletno brisanje containera i podataka:**
```bash
docker compose down -v
```

---

**Napomena:**  
Ne zaboravi enkodirati stvarne UUID vrijednosti prilikom rada s insertima i updateima, prema demo podacima koje kreiraš u `queries.cql`.