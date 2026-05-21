## Zadatak 1

Cassandra koristi port 9042 za povezivanje preko CQL-a. Taj port koriste cqlsh i aplikacije koje se spajaju na bazu podataka.

Za razliku od Neo4j baze, Cassandra nema web sučelje za pregled podataka jer je namijenjena radu kroz CQL naredbe i aplikacijske drivere. Fokus joj je na distribuiranom radu i velikoj brzini obrade podataka.

## Zadatak 2

Partition key je važan jer Cassandra pomoću njega određuje na kojem će se čvoru podaci spremiti. Dobro odabran partition key omogućuje ravnomjernu raspodjelu podataka i brze upite.

Ako svi zapisi imaju isti partition key nastaje hot partition problem. Tada se svi podaci spremaju na isti čvor, što može uzrokovati spore upite i preopterećenje jednog dijela klastera.

Kod UPSERT semantike Cassandra ne prijavljuje grešku ako već postoji zapis s istim primary key-em. Novi podaci automatski prepisuju stare vrijednosti za isti ključ.

## Zadatak 4

Query s ALLOW FILTERING je problematičan u produkciji jer Cassandra mora pregledati veliki broj zapisa kako bi pronašla odgovarajuće podatke. Kod velikih tablica to može značajno usporiti sustav i opteretiti klaster.

Partition key određuje gdje će se podaci spremiti u klasteru, dok clustering column određuje kako će podaci biti sortirani unutar particije. U ovoj vježbi korisnik_id je partition key, a created_at clustering column pa možemo brzo dohvatiti narudžbe određenog korisnika sortirane po datumu.

Kod UPDATE naredbe Cassandra ne provjerava postoji li zapis nego automatski radi UPSERT. Ako primary key ne postoji, kreira se novi red s vrijednostima koje su navedene u UPDATE naredbi.

## Zadatak 5

Tombstone je oznaka kojom Cassandra bilježi da je podatak obrisan. DELETE naredba ne uklanja podatak odmah nego ostavlja tombstone zapis kako bi svi čvorovi u klasteru znali da je podatak uklonjen.

Kasnije tijekom Compaction procesa Cassandra trajno briše podatke i tombstone zapise iz memorije i storagea.

## Zadatak 6

Secondary Index koristi se kada želimo pretraživati po stupcu koji nije partition key, primjerice po dostupnosti proizvoda. Dobar je za jednostavne i manje zahtjevne upite.

Materialized View koristi se kada često trebamo drugačiji način pristupa podacima. U ovoj vježbi omogućava brzo dohvaćanje narudžbi po statusu bez korištenja ALLOW FILTERING.

Materialized View nije bilo moguće kreirati jer je opcija disabled u zadanoj Cassandra Docker konfiguraciji. Query je izvršen, ali Cassandra zahtijeva ručno uključivanje Materialized Views u cassandra.yaml konfiguraciji.

CHECK constraint nije bilo moguće kreirati jer korištena Cassandra konfiguracija ne podržava tu funkcionalnost. Query je ispravno napisan, ali Cassandra vraća SyntaxException grešku.


## Zavrsni

Tablice knjiga, clan, posudba i recenzija dizajnirane su prema očekivanim obrascima pristupa.
Tablica knjiga koristi knjiga_id kao partition key jer se svaka knjiga dohvaća ili ažurira po svom jedinstvenom identifikatoru (npr. kod provjere dostupnosti ili dohvaćanja detalja knjige). clan koristi clan_id kao partition key, što omogućuje brzu identifikaciju članova pri posudbi ili provjeri statusa članstva, a omogućuje i eventualnu regionalnu distribuciju članova po clusterima.

Tablica posudba koristi kompozitni ključ (clan_id, knjiga_id), što omogućuje brz pristup svim posudbama jednog člana (primjer: popis svih njegovih trenutnih i prošlih posudbi, provjera ima li posuđenih knjiga koje nije vratio) te efikasno grupira zapise po članu. Dodatne informacije, poput datuma posudbe ili povratka, olakšavaju izvještavanje i implementaciju logike (npr. koliko dugo je neka knjiga posuđena).
Tablica recenzija koristi (knjiga_id, clan_id) kao primarni ključ jer se najčešće prikazuju sve recenzije određene knjige, a također dozvoljava brzu detekciju ima li je korisnik već recenzirao.

Korištenje Cassandra baze izvrsno je rješenje kada se radi o knjižnicama (ili lancima knjižnica) s velikim brojem korisnika i knjiga, gdje istovremeno može biti upisano ili pretraživano tisuće novih posudbi, rezervacija, recenzija ili članova. Cassandra omogućuje horizontalnu ekspanziju bez degradacije performansi — primjerice, kada više gradskih knjižnica koristi centralizirani sustav i visoki write throughput, što je teško skalirati kod tradicionalnog SQL sustava kao što je PostgreSQL.

TTL (Time-To-Live) je korišten za zapise vezane uz rezervacije knjiga (npr. rezervacija traje 24h, nakon čega automatski nestaje iz sustava bez posebnog backend procesa), što je elegantno i jednostavno riješeno u Cassandri.
BATCH operacije omogućuju atomsku obradu kad korisnik, primjerice, istovremeno posuđuje knjigu (inserta se nova posudba), a knjiga biva označena kao nedostupna.

Posebna prednost NoSQL pristupa u ovom slučaju je mogućnost vrlo brze pretrage po raznim poljima (npr. dostupnosti knjige, recenzijama, članovima) uz pomoć sekundarnih indeksa i materialized viewa.
Problem koji bi bio teško riješiv relacijskom bazom je skalabilno pisanje i učestalo ažuriranje velikih količina posudbi, rezervacija i recenzija (npr. u nacionalnim/gradskim mrežama knjižnica s tisućama korisnika koji istovremeno podižu i vraćaju knjige).

Zaključno, Cassandra je idealan izbor za kritične sustave u kojima su performanse pri masovnom zapisu (i dohvaćanju po poznatom ključu) važnije od kompleksne relacijske analitike — upravo kao u primjeru moderne digitalizirane biblioteke.